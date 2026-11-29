#!/bin/bash
set -e

# ---- EDIT THESE TWO ----
PP="Fe_GGA.psf"     # <-- put your exact pseudopotential filename here
NP=8               # mpi ranks

# k-grid and cutoff (keep fixed for EOS)
K=14
ECUT="280 Ry"

# Reference lattice constant for fcc primitive vectors (a/2) in Angstrom
# For Cu, conventional a ~ 3.61 Å -> a/2 ~ 1.805 Å
LCREF=2.86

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
SystemName      Fe_EOS
SystemLabel     Fe_GGA

NumberOfAtoms    2
NumberOfSpecies  1
%block ChemicalSpeciesLabel
    1    26  Fe_GGA
%endblock ChemicalSpeciesLabel

       # -- CELL & ATOMIC POSITIONS
LatticeConstant  $LC Ang
%block LatticeVectors
1.000	0.000	0.000
0.000	1.000	0.000
0.000	0.000	1.000
%endblock LatticeVectors

AtomicCoordinatesFormat Fractional
%block AtomicCoordinatesAndAtomicSpecies
	0.00	0.00	0.00	1
	0.50	0.50	0.50	1
%endblock AtomicCoordinatesAndAtomicSpecies

       # --MONKHORST PACK --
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

ElectronicTemperature  1000 K

MaxSCFIterations     400
DM.Tolerance         1.d-3
DM.MixingWeight      0.02
DM.NumberPulay       10
Diag.ParallelOverK   T
LongOutput           T

		# -- SPIN --

SpinPolarized        T      #If spin polarized, use T
DM.InitSpinAF        T      #gives the antiferromagnetic order if T, otherwise all spin up if F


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
