for i in `seq -w 1 1 20`; do   # Number of k points

for j in `seq -w 40 20 200`; do  # Mesh cutoff
mkdir "${i}-${j}"; cp *.psf "${i}-${j}"        
cd "${i}-${j}"
echo "Running for ${i} k points with mesh cutoff ${j} Ry..."
cat >ecut.fdf<<EOF

       # --MONKHORST PACK --

%block kgrid_Monkhorst_Pack
$i   0   0      0
0    $i   0     0
0    0   $i      0
%endblock kgrid_Monkhorst_Pack


       # --SELF CONSISTENT FIELD - -

MeshCutoff           $j Ry

EOF

mpirun -np 6 siesta ecut.fdf > ecut.fdf.sout
E=`grep "siesta:         Total =" ecut.fdf.sout | tail -1| awk '{printf "%12.6f \n", $4}'`    # read the total energy of the system
echo $i $j $E >> ../Energy_ecut.dat
cd ../
done
done
