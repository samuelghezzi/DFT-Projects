#!/bin/bash
set -e

# ---- EDIT THESE TWO ----
PP="Si_LDA.psf"     # <-- put your exact pseudopotential filename here
NP=8               # mpi ranks

# k-grid and cutoff (keep fixed for EOS)
K=20
ECUT="200 Ry"

# Reference lattice constant for fcc primitive vectors (a/2) in Angstrom
# For Cu, conventional a ~ 3.61 Å -> a/2 ~ 1.805 Å
LCREF=2.715

# Scale factors
SCALES="0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.10"

OUT="Cu_EOS_E_P.dat"
echo "# scale  LatticeConstant_A  Etot_eV  Pressure_kbar" > "$OUT"

if [ ! -f "$PP" ]; then
  echo "ERROR: pseudopotential '$PP' not found in this directory."
  echo "Run: ls *.psf  and set PP=... accordingly."
  exit 1
fi

for s in $SCALES; do
  # compute LC = LCREF * s using awk
  LC=$(awk -v a="$LCREF" -v b="$s" 'BEGIN{printf "%.8f", a*b}')

  dir="scale_${s}"
  mkdir -p "$dir"
  cp "$PP" "$dir/"
  cd "$dir"

  cat > eos.fdf <<EOF
SystemName      Si_EOS
SystemLabel     Si_LDA

NumberOfAtoms    2
NumberOfSpecies  1
%block ChemicalSpeciesLabel
  1  14  Si_LDA
%endblock ChemicalSpeciesLabel

LatticeConstant  $LC Ang
%block LatticeVectors
  0.0  1.0  1.0
  1.0  0.0  1.0
  1.0  1.0  0.0
%endblock LatticeVectors

AtomicCoordinatesFormat Fractional
%block AtomicCoordinatesAndAtomicSpecies
  0.0  0.0  0.0  1
  0.25 0.25 0.25 1
%endblock AtomicCoordinatesAndAtomicSpecies

%block kgrid_Monkhorst_Pack
  $K  0  0  0
  0  $K  0  0
  0   0 $K  0
%endblock kgrid_Monkhorst_Pack

# --SELF CONSISTENT FIELD - -

MeshCutoff           $ECUT
PAO.BasisSize        DZP
PAO.BasisType        split
SolutionMethod       diagon
XC.authors           PBE
XC.functional        GGA

ElectronicTemperature  300 K

MaxSCFIterations     200
DM.Tolerance         1.d-6
DM.MixingWeight      0.05
DM.NumberPulay       5
Diag.ParallelOverK   T
LongOutput           T

# --MOLECULAR DYNAMICS or CONJUGATE GRADIENT METHOD --

MD.TypeOfRun         cg
MD.MaxCGDispl        0.05  Ang   
MD.MaxForceTol       0.02 eV/Ang
MD.NumCGsteps        0
MD.VariableCell      F
MD.UseSaveXV         F
MD.UseSaveCG         F
WriteMDHistory       F
EOF

  echo "Running scale=$s  LC=$LC"
  mpirun -np $NP siesta < eos.fdf > eos.fdf.sout

  E=$(grep "siesta:         Total =" eos.fdf.sout | tail -1 | awk '{print $4}')

  # Pressure: different SIESTA builds print it differently.
  # Try a few common patterns; keep last number on the line.
  P=$(grep -i "kbar$" eos.fdf.sout | tail -1 | awk '{print $3}')
  if [ -z "$P" ]; then
    P="NaN"
  fi

  echo "$s  $LC  $E  $P" >> "../$OUT"

  cd ..
done

echo "Done -> $OUT"
