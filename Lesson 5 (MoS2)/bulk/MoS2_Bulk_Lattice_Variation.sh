#!/bin/bash
set -e

# ---- EDIT THESE TWO ----
PP1="Mo.psf"
PP2="S.psf"     # <-- put your exact pseudopotential filename here
NP=8               # mpi ranks

# k-grid and cutoff (keep fixed for EOS)
K=10
ECUT="200 Ry"

# Reference lattice constant for fcc primitive vectors (a/2) in Angstrom
# For Cu, conventional a ~ 3.61 Å -> a/2 ~ 1.805 Å
LCREF=3.166

# Scale factors
SCALES="0.90 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99 1.00 1.01 1.02 1.03 1.04 1.05 1.06 1.07 1.08 1.09 1.10"

OUT="MoS2_bulk_EOS_VDW.dat"
echo "scale  LatticeConstant_A  Etot_eV  Pressure_kbar" > "$OUT"

if [ ! -f "$PP1" ]; then
  echo "ERROR: pseudopotential '$PP1' not found in this directory."
  echo "Run: ls *.psf  and set PP1=... accordingly."
  exit 1
fi

if [ ! -f "$PP2" ]; then
  echo "ERROR: pseudopotential '$PP2' not found in this directory."
  echo "Run: ls *.psf  and set PP2=... accordingly."
  exit 1
fi

for s in $SCALES; do
  # compute LC = LCREF * s using awk
  LC=$(awk -v a="$LCREF" -v b="$s" 'BEGIN{printf "%.8f", a*b}')

  dir="scale_${s}"
  mkdir -p "$dir"
  cp "$PP1" "$dir/"
  #cd "$dir"
  cp "$PP2" "$dir/"
  cd "$dir"

  cat > eos.fdf <<EOF
       # -- NAME & LABEL --

SystemName      Conv
SystemLabel     MoS2

        # -- MATERIAL --

NumberOfAtoms    6
NumberOfSpecies  2

%block ChemicalSpeciesLabel
  1  16 S
  2  42 Mo
%endblock ChemicalSpeciesLabel

       # -- CELL & ATOMIC POSITIONS

LatticeConstant 1.0 Ang

%block LatticeParameters
  $LC $LC 13.38 90 90 120
%endblock LatticeParameters

AtomicCoordinatesFormat Fractional
%block AtomicCoordinatesAndAtomicSpecies
0.66666667  0.33333333  0.25000000  2
0.33333333  0.66666667  0.75000000  2
0.66666667  0.33333333  0.63308200  1
0.33333333  0.66666667  0.36691800  1
0.66666667  0.33333333  0.86691800  1
0.33333333  0.66666667  0.13308200  1
%endblock AtomicCoordinatesAndAtomicSpecies


       # --MONKHORST PACK --

%block kgrid_Monkhorst_Pack
  $K  0  0  0.0
  0  $K  0  0.0
  0   0  1  0.0
%endblock kgrid_Monkhorst_Pack


       # --SELF CONSISTENT FIELD - -

MeshCutoff           $ECUT Ry
PAO.BasisSize        DZP    # or DZP
PAO.BasisType        split
SolutionMethod       diagon
XC.authors           KBM
XC.functional        VDW
MaxSCFIterations     200
DM.Tolerance         1.d-6    # 0.01 eV
ElectronicTemperature	      500 K
DM.MixingWeight      0.05   
DM.NumberPulay       5  
Diag.ParallelOverK   T

		# --MOLECULAR DYNAMICS or CONJUGATE GRADIENT METHOD --       
                                                                                            
MD.TypeOfRun         cg     # cg: stuctural optimization
MD.NumCGsteps        0    # maximum number of cg minimization moves
MD.MaxCGDispl        0.05  Ang   
MD.MaxForceTol       0.02 eV/Ang
MD.VariableCell      F      # T: true, cell relaxation; otherwise: F
MD.ConstantVolume    F   

MD.UseSaveXV         F      # read the atomic positions stored in the SystemLabel.XV file
MD.UseSaveCG         F      # read the cg history information stored in the SystemLabel.CG file; used for continuation of the interrupted CG runs
WriteMDHistory       T      # store the atomic coordinates and energy,temperature, etc. in the SystemLabel.MD and SystemLabel.MDE


		# -- SPIN --

SpinPolarized	F
#Spin          		non-polarized     # non-polarized for non-magnetic
#DM.InitSpin.AF		F	   # gives the antiferromagnetic order if T, otherwise all spin up if F


# Fix the total spin to 0 to prevent falling back to FM
#Spin.Fix                T
#Spin.Total              0.0
#%block DM.InitSpin
#  1  +
#  2  -
#%endblock DM.InitSpin

       # -- SAVING DENSITY MATRIX FOR POST RUN --

ON.UseSAVELWF        F
DM.UseSaveDM         F
UseSaveData          F
LongOutput           T


       # --Others--

WriteHirshfeldPop   T
WriteVoronoiPop     T
WriteMullikenPop    1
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
