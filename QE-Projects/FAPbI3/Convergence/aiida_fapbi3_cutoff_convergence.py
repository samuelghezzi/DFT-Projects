#!/usr/bin/env python3
"""
AiiDA cutoff-convergence study for FAPbI3 using Quantum ESPRESSO pw.x.

Usage
-----
1) Edit the CONFIGURATION section below.
2) Make sure the AiiDA daemon is running:
       verdi daemon start
3) Submit all SCF calculations:
       python aiida_fapbi3_cutoff_convergence.py submit
4) Monitor:
       verdi process list
5) After they finish, collect the energies:
       python aiida_fapbi3_cutoff_convergence.py collect
"""

from pathlib import Path
import sys

from aiida import load_profile, orm
from aiida.engine import submit
from aiida_pseudo.data.pseudo.upf import UpfData
from ase.io import read as ase_read


# ============================================================
# CONFIGURATION -- EDIT THESE VALUES
# ============================================================

# Find your configured QE code with: verdi code list
CODE_LABEL = "pw@localhost"

# Your CIF file
CIF_FILE = Path("FAPbI3_perfect_cubic_300K.cif")

# Folder containing your UPF files
PSEUDO_DIR = Path("./pseudo")

# UPF filenames used for each element
PSEUDO_FILES = {
    "C": "C.UPF",
    "N": "N.UPF",
    "H": "H.UPF",
    "Pb": "Pb.UPF",
    "I": "I.UPF",
}

# Wavefunction cutoffs to test, in Ry
ECUTWFC_VALUES = [30, 40, 50, 60, 70, 80]

# Keep ecutrho / ecutwfc fixed during the test.
# The paper used 240/40 = 6 for its FAPbI3 dissociation calculations.
ECUTRHO_FACTOR = 6.0

# Fixed k-point mesh during the cutoff test.
# Equivalent to a shifted 1x1x2 mesh.
KPOINT_MESH = [1, 1, 2]
KPOINT_OFFSET = [0.5, 0.5, 0.5]

# AiiDA group used to keep all calculations together
GROUP_LABEL = "FAPbI3_cutoff_convergence"

# Local execution settings.
# If your AiiDA code was configured to use MPI, change WITH_MPI to True.
WITH_MPI = False
NUM_MACHINES = 1
MAX_WALLCLOCK_SECONDS = 6 * 60 * 60


# ============================================================
# HELPERS
# ============================================================

def load_or_create_pseudo(path: Path):
    """Load an identical UPF from the AiiDA database or create/store it."""
    if not path.is_file():
        raise FileNotFoundError(f"Pseudopotential not found: {path}")

    pseudo = UpfData.get_or_create(path)
    if not pseudo.is_stored:
        pseudo.store()
    return pseudo


def build_structure():
    """Read the CIF with ASE and convert it to an AiiDA StructureData."""
    if not CIF_FILE.is_file():
        raise FileNotFoundError(
            f"CIF file not found: {CIF_FILE.resolve()}\n"
            "Set CIF_FILE to the correct path."
        )

    atoms = ase_read(CIF_FILE)
    structure = orm.StructureData(ase=atoms)

    # DFT requires explicit occupancies. Abort if the imported AiiDA structure
    # contains alloy/disordered kinds instead of single fully occupied elements.
    for kind in structure.kinds:
        if len(kind.symbols) != 1:
            raise ValueError(
                f"Kind '{kind.name}' contains multiple species {kind.symbols}. "
                "Resolve partial/disordered occupancy before running DFT."
            )

    structure.label = "FAPbI3_from_CIF"
    structure.description = f"Imported from {CIF_FILE.name} for cutoff convergence"
    structure.store()

    return structure


def build_pseudos(structure):
    """
    Return a dictionary mapping every AiiDA kind name to the appropriate UPF.
    This also works if the CIF generates kind names different from bare symbols.
    """
    pseudos_by_element = {
        element: load_or_create_pseudo(PSEUDO_DIR / filename)
        for element, filename in PSEUDO_FILES.items()
    }

    pseudos = {}
    for kind in structure.kinds:
        element = kind.symbols[0]
        if element not in pseudos_by_element:
            raise KeyError(
                f"No pseudopotential configured for element '{element}' "
                f"(AiiDA kind '{kind.name}')."
            )
        pseudos[kind.name] = pseudos_by_element[element]

    return pseudos


def build_kpoints():
    """Create and store the fixed k-point mesh used for every cutoff."""
    kpoints = orm.KpointsData()
    kpoints.set_kpoints_mesh(KPOINT_MESH, offset=KPOINT_OFFSET)
    kpoints.label = "FAPbI3_cutoff_test_kpoints"
    kpoints.store()
    return kpoints


# ============================================================
# SUBMISSION
# ============================================================

def submit_calculations():
    code = orm.load_code(CODE_LABEL)
    structure = build_structure()
    pseudos = build_pseudos(structure)
    kpoints = build_kpoints()

    group, created = orm.Group.collection.get_or_create(label=GROUP_LABEL)
    if created:
        print(f"Created AiiDA group: {GROUP_LABEL}")
    else:
        print(f"Using existing AiiDA group: {GROUP_LABEL}")

    print(f"\nStructure formula: {structure.get_formula()}")
    print(f"Number of atoms:   {len(structure.sites)}")
    print(f"K-point mesh:      {KPOINT_MESH}, offset={KPOINT_OFFSET}")
    print(f"QE code:           {code.full_label}\n")

    submitted = []

    for ecutwfc in ECUTWFC_VALUES:
        ecutrho = ECUTRHO_FACTOR * ecutwfc

        parameters = {
            "CONTROL": {
                "calculation": "scf",
                "restart_mode": "from_scratch",
            },
            "SYSTEM": {
                "ecutwfc": float(ecutwfc),
                "ecutrho": float(ecutrho),
                "occupations": "fixed",
            },
            "ELECTRONS": {
                "conv_thr": 1.0e-8,
                "mixing_beta": 0.3,
            },
        }

        builder = code.get_builder()
        builder.structure = structure
        builder.pseudos = pseudos
        builder.parameters = orm.Dict(parameters)
        builder.kpoints = kpoints

        builder.metadata.label = f"FAPbI3_ecut_{ecutwfc:03d}Ry"
        builder.metadata.description = (
            f"FAPbI3 SCF cutoff convergence: "
            f"ecutwfc={ecutwfc} Ry, ecutrho={ecutrho:g} Ry"
        )

        builder.metadata.options = {
            "resources": {
                "num_machines": NUM_MACHINES,
            },
            "max_wallclock_seconds": MAX_WALLCLOCK_SECONDS,
            "withmpi": WITH_MPI,
        }

        node = submit(builder)
        group.add_nodes(node)
        submitted.append(node)

        print(
            f"Submitted PK={node.pk:<6}  "
            f"ecutwfc={ecutwfc:>3} Ry  "
            f"ecutrho={ecutrho:>5g} Ry"
        )

    print("\nAll calculations submitted.")
    print("Monitor them with:")
    print("    verdi process list")
    print("\nAfter they finish, run:")
    print(f"    python {Path(__file__).name} collect")


# ============================================================
# RESULTS
# ============================================================

def collect_results():
    try:
        group = orm.load_group(GROUP_LABEL)
    except Exception as exc:
        raise RuntimeError(
            f"Could not load group '{GROUP_LABEL}'. "
            "Have you submitted the calculations first?"
        ) from exc

    rows = []

    for node in group.nodes:
        # Only consider calculations that have the expected input.
        if not hasattr(node.inputs, "parameters"):
            continue

        parameters = node.inputs.parameters.get_dict()
        system = parameters.get("SYSTEM", {})
        ecutwfc = system.get("ecutwfc")
        ecutrho = system.get("ecutrho")

        if ecutwfc is None:
            continue

        if node.is_finished_ok and "output_parameters" in node.outputs:
            output = node.outputs.output_parameters.get_dict()
            energy = output.get("energy")
            energy_units = output.get("energy_units", "eV")
            status = "OK"
        elif node.is_finished:
            energy = None
            energy_units = ""
            status = f"FAILED({node.exit_status})"
        else:
            energy = None
            energy_units = ""
            status = str(node.process_state)

        rows.append(
            {
                "pk": node.pk,
                "ecutwfc": float(ecutwfc),
                "ecutrho": float(ecutrho),
                "energy": energy,
                "units": energy_units,
                "status": status,
            }
        )

    rows.sort(key=lambda row: row["ecutwfc"])

    print("\nCutoff-convergence results")
    print("-" * 78)
    print(
        f"{'PK':>7} {'ecutwfc (Ry)':>14} {'ecutrho (Ry)':>14} "
        f"{'Energy':>20} {'Status':>15}"
    )
    print("-" * 78)

    for row in rows:
        if row["energy"] is None:
            energy_text = "-"
        else:
            energy_text = f"{row['energy']:.10f} {row['units']}"

        print(
            f"{row['pk']:>7} "
            f"{row['ecutwfc']:>14.1f} "
            f"{row['ecutrho']:>14.1f} "
            f"{energy_text:>20} "
            f"{row['status']:>15}"
        )

    # If all successful energies are in eV, calculate differences from the
    # highest-cutoff successful calculation.
    successful = [
        row for row in rows
        if row["energy"] is not None and row["units"].lower() == "ev"
    ]

    if successful:
        reference = max(successful, key=lambda row: row["ecutwfc"])
        e_ref = reference["energy"]

        # The structure for this study is expected to be available as an input.
        # Use the first successful node to get the atom count.
        node_ref = orm.load_node(reference["pk"])
        natoms = len(node_ref.inputs.structure.sites)

        print(
            f"\nReference: {reference['ecutwfc']:.0f} Ry "
            f"(PK={reference['pk']}, E={e_ref:.10f} eV)"
        )
        print("\nEnergy difference relative to the highest cutoff:")
        print("-" * 57)
        print(
            f"{'ecutwfc (Ry)':>14} {'Delta E (meV)':>17} "
            f"{'Delta E (meV/atom)':>22}"
        )
        print("-" * 57)

        for row in successful:
            delta_mev = (row["energy"] - e_ref) * 1000.0
            delta_mev_atom = delta_mev / natoms
            print(
                f"{row['ecutwfc']:>14.1f} "
                f"{delta_mev:>17.6f} "
                f"{delta_mev_atom:>22.6f}"
            )

    print()


# ============================================================
# MAIN
# ============================================================

def main():
    load_profile()

    if len(sys.argv) != 2 or sys.argv[1] not in {"submit", "collect"}:
        print(
            f"Usage:\n"
            f"  python {Path(__file__).name} submit\n"
            f"  python {Path(__file__).name} collect"
        )
        sys.exit(1)

    if sys.argv[1] == "submit":
        submit_calculations()
    else:
        collect_results()


if __name__ == "__main__":
    main()
