#!/bin/bash
set -e

out="Energy_ecut_k.dat"
echo "ecut_Ry  k  E_eV" > "$out"

for i in $(seq -w 20 20 360); do
  for m in $(seq -w 4 2 30); do

    run_dir="ecut_${i}/k_${m}"
    mkdir -p "$run_dir"
    cp *.psf "$run_dir"/
    cd "$run_dir"

    cat > ecut.fdf <<EOF
SystemName      Conv_bulk
SystemLabel     MoS2_bulk

NumberOfAtoms    6
NumberOfSpecies  2
%block ChemicalSpeciesLabel
  1  16 S
  2  42 Mo
%endblock ChemicalSpeciesLabel

LatticeConstant 1.0 Ang
%block LatticeParameters
  3.166 3.166 13.38 90 90 120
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

%block kgrid_Monkhorst_Pack
  $m  0   0   0.0
  0   $m  0   0.0
  0   0   1  0.0
%endblock kgrid_Monkhorst_Pack

MeshCutoff           $i Ry
PAO.BasisSize        DZP
PAO.BasisType        split
SolutionMethod       diagon
XC.authors           KBM
XC.functional        VDW

ElectronicTemperature  500 K

MaxSCFIterations     300
DM.Tolerance         1.d-5
DM.MixingWeight      0.02
DM.NumberPulay       8
Diag.ParallelOverK   T
LongOutput           T

MD.TypeOfRun         cg
MD.NumCGsteps        0
MD.VariableCell      F
MD.UseSaveXV         F
MD.UseSaveCG         F
WriteMDHistory       F

SpinPolarized        F
DM.InitSpinAF        F
EOF

    echo "Running ecut=$i, k=$m in $run_dir"
    mpirun -np 8 siesta < ecut.fdf > ecut.fdf.sout

    E=$(grep "siesta:         Total =" ecut.fdf.sout | tail -1 | awk '{printf "%12.6f", $4}')
    echo "$i $m $E" >> "../../$out"
	echo -n "\[\$(date +%H:%M:%S)\]\ "
    cd - >/dev/null
  done
done
