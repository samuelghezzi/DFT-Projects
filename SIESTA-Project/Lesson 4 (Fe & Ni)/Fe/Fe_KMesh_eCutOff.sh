#!/bin/bash
set -e

out="Energy_ecut_k.dat"
echo "ecut_Ry k E_eV" > "$out"

for i in $(seq -w 140 20 300); do
  for m in $(seq -w 6 2 18); do

    run_dir="ecut_${i}/k_${m}"
    mkdir -p "$run_dir"
    cp *.psf "$run_dir"/
    cd "$run_dir"

    cat > ecut.fdf <<EOF
        # -- NAME & LABEL --

SystemName      Conv_GGA
SystemLabel     Fe_GGA

        # -- MATERIAL --

NumberOfAtoms    2
NumberOfSpecies  1

%block ChemicalSpeciesLabel
    1    26  Fe_GGA
%endblock ChemicalSpeciesLabel

       # -- CELL & ATOMIC POSITIONS

LatticeConstant 2.86 Ang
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
$m   0   0      0
0    $m   0     0
0    0   $m      0
%endblock kgrid_Monkhorst_Pack


       # --SELF CONSISTENT FIELD - -

MeshCutoff           $i Ry
PAO.BasisSize        DZP    # or DZP
PAO.BasisType        split
SolutionMethod       diagon
XC.authors           PBE        
XC.functional        GGA
MaxSCFIterations     200
DM.Tolerance         1.d-6    # 0.01 eV
ElectronicTemperature	      300 K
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
WriteMDHistory       F      # store the atomic coordinates and energy,temperature, etc. in the SystemLabel.MD and SystemLabel.MDE


		# -- SPIN --

SpinPolarized        F      #If spin polarized, use T
DM.InitSpinAF        F      #gives the antiferromagnetic order if T, otherwise all spin up if F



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

    echo "Running ecut=$i, k=$m in $run_dir"
    mpirun -np 8 siesta < ecut.fdf > ecut.fdf.sout

    E=$(grep "siesta:         Total =" ecut.fdf.sout | tail -1 | awk '{printf "%12.6f", $4}')
    echo "$i $m $E" >> "../../$out"

    cd - >/dev/null
  done
done

