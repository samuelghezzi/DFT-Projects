# 00 — Initialization: FAPbI₃ DFT Calculations

## Overview

This notebook establishes and validates the computational environment for investigating the structural and electronic properties of formamidinium lead iodide (FAPbI₃) using Density Functional Theory (DFT). Calculations are performed using Quantum ESPRESSO, with AiiDA providing workflow management, automation and data provenance.

This initialization stage prepares the computational framework for subsequent convergence studies, structural optimization, electronic structure calculations and investigations of hole-induced degradation.

## Computational Environment

| Software | Version |
|---|---|
| AiiDA Core | 2.0.4 |
| AiiDA Quantum ESPRESSO | 4.0.0 |
| AiiDA Pseudo | 0.7.0 |
| ASE | 3.22.1 |
| SLURM | 21.08.5 |

Calculations are executed on a Linux virtual machine using the SLURM workload manager and managed through JupyterLab.

## Notebook Contents

- Verification of the Python environment and AiiDA configuration.
- Validation of the SLURM scheduler and Quantum ESPRESSO executables.
- Import and visualization of cubic and tetragonal FAPbI₃ starting structures.
- Analysis of lattice parameters, stoichiometry, periodicity and crystallographic symmetry.
- Conversion of atomic structures into AiiDA `StructureData` nodes.
- Identification and validation of PBE pseudopotentials.
- Submission and analysis of a preliminary self-consistent field (SCF) calculation.

## Initial Structures

| Structure | Atoms | Formula units | Volume (Å³/f.u.) |
|---|---:|---:|---:|
| α-FAPbI₃ | 12 | 1 | 254.433 |
| β-FAPbI₃ | 96 | 8 | 244.502 |

Both structures are retained as starting geometries for subsequent DFT calculations.

## Preliminary SCF Calculation

The initial SCF calculation was performed using the cubic FAPbI₃ starting structure and the following parameters:

| Parameter | Value |
|---|---|
| Exchange-correlation functional | GGA-PBE |
| Wavefunction cutoff | 40 Ry |
| Charge density cutoff | 240 Ry |
| K-point mesh | 2 × 2 × 2 |
| SCF convergence threshold | 10⁻⁸ Ry |
| MPI processes | 2 |

### Results

| Quantity | Result |
|---|---:|
| Exit status | 0 — Success |
| Total energy | −5177.75732 eV |
| Valence electrons | 54 |
| Electronic bands | 27 |
| SCF iterations | 12 |
| Computational time | 53.63 s |

The successful SCF calculation validates the integration of Quantum ESPRESSO, AiiDA and SLURM. The selected computational parameters are preliminary and have not yet been subjected to numerical convergence testing.

## Reproducibility

AiiDA node UUIDs are used to retrieve existing structures, pseudopotentials and calculation results. Automatic submission of new calculations is disabled by default to avoid duplicate jobs.

Machine-specific configuration parameters are marked within the notebook and must be adapted when reproducing the workflow on a different installation.

## Next Steps

The next stage, `01_cutoff_convergence.ipynb`, investigates the convergence of the wavefunction and charge density energy cutoffs.

## Reference

Hieulle et al., *Understanding and decoupling the role of wavelength and defects in light-induced degradation of metal-halide perovskites*, Energy & Environmental Science, 17, 284–295 (2024).

[DOI: 10.1039/D3EE03511E](https://doi.org/10.1039/D3EE03511E)
