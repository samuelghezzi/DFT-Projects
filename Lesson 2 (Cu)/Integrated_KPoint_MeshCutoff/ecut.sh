for i in `seq -w 1 1 20`; do   # use 40 60 80 100...360 380 400 as the cutoff energy for testing

for j in `seq -w 40 20 200`; do
mkdir "${i}-${j}"; cp *.psf "${i}-${j}"        
cd "${i}-${j}"
echo "Running for ${i} k points with mesh cutoff ${j} Ry..."
cat >ecut.fdf<<EOF


        # -- NAME & LABEL --

SystemName      MeshCutoff
SystemLabel     Cu

        # -- MATERIAL --

NumberOfAtoms    1
NumberOfSpecies  1

%block ChemicalSpeciesLabel
    1    29  Cu
%endblock ChemicalSpeciesLabel

       # -- CELL & ATOMIC POSITIONS

LatticeConstant 1.0 Ang
%block LatticeVectors
0.0		1.8		1.8
1.8		0.0		1.8
1.8		1.8		0.0
%endblock LatticeVectors

AtomicCoordinatesFormat Fractional
%block AtomicCoordinatesAndAtomicSpecies
	0.00	0.00	0.00	1
%endblock AtomicCoordinatesAndAtomicSpecies


       # --MONKHORST PACK --

%block kgrid_Monkhorst_Pack
$i   0   0      0
0    $i   0     0
0    0   $i      0
%endblock kgrid_Monkhorst_Pack


       # --SELF CONSISTENT FIELD - -

MeshCutoff           $j Ry
PAO.BasisSize        DZP    # or DZP
PAO.BasisType        split
SolutionMethod       diagon
XC.authors           PBE       
XC.functional        GGA
MaxSCFIterations     200
DM.Tolerance         1.d-6    # 0.01 eV
DM.MixingWeight      0.05   
DM.NumberPulay       5  
Diag.ParallelOverK   T

		# --MOLECULAR DYNAMICS or CONJUGATE GRADIENT METHOD --       
                                                                                            
MD.TypeOfRun         cg     # cg: stuctural optimization
MD.NumCGsteps        0    # maximum number of cg minimization moves
MD.MaxCGDispl        0.05  Ang   
MD.MaxForceTol       0.02 eV/Ang
MD.VariableCell      T      # T: true, cell relaxation; otherwise: F
MD.ConstantVolume    F   

MD.UseSaveXV         T      # read the atomic positions stored in the SystemLabel.XV file
MD.UseSaveCG         F      # read the cg history information stored in the SystemLabel.CG file; used for continuation of the interrupted CG runs
WriteMDHistory       T      # store the atomic coordinates and energy,temperature, etc. in the SystemLabel.MD and SystemLabel.MDE


		# -- SPIN --

SpinPolarized        F      #If spin polarized, use T
DM.InitSpinAF        F      #gives the antiferromagnetic order if T, otherwise all spin up if F



       # -- SAVING DENSITY MATRIX FOR POST RUN --

ON.UseSAVELWF        F
DM.UseSaveDM         F
UseSaveData          F
LongOutput           T



       # -- PROJECTED DOS & BAND STRUCTURE --

%block ProjectedDensityOfStates      #to write the Total DOS and PDOS on the basis orbitals, between two given energies
-15.00 15.00 0.1 500 eV              # energy window from -15 to 15 eV; with gaussian smearing of 0.1 eV; 500 points in the histogram.
%endblock ProjectedDensityOfStates

%block PDOS.kgrid_Monkhorst_Pack
    64   0   0      0
    0    64   0     0
    0    0   64      0
%endblock block PDOS.kgrid_Monkhorst_Pack

BandLinesScale       ReciprocalLatticeVectors
%block BandLines
1     0.000000  0.000000  0.000000    \Gamma
100   0.000000  0.500000  0.000000    M
100   -0.333333 0.666666  0.000000    K
100   0.000000  0.000000  0.000000    \Gamma
%endblock BandLines



       # --Others--

WriteHirshfeldPop   T
WriteVoronoiPop     T
WriteMullikenPop    1

EOF

siesta ecut.fdf > ecut.fdf.sout
E=`grep "siesta:         Total =" ecut.fdf.sout | tail -1| awk '{printf "%12.6f \n", $4}'`    # read the total energy of the system
echo $i $j $E >> ../Energy_ecut.dat
cd ../
done
done