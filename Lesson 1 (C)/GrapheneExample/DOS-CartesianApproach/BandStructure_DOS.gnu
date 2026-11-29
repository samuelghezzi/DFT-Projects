set term postscript eps enhanced
set output 'graphene.band_dos.eps'
set multiplot

xmin=0.0 ; xmax=2.131934
ymin=-10 ; ymax=10
G1=xmin ; M = 0.780343;K=1.230873;G2=xmax

set nokey
set title "                  Band structure and DOS of graphene"
set size 0.6,1.0
set rmargin 0
set xrange [xmin:xmax]
set yrange [ymin:ymax]
set arrow from M, ymin to  M,ymax nohead lt 5 lw 1
set arrow from K, ymin to  K,ymax nohead lt 5 lw 1
set ylabel 'E - E_F (eV)'
set xtics ('{/Symbol G}' G1,'M' M, 'K' K,'{/Symbol G}' G2)
set ytics ymin,2,ymax font 'Helvetica, 12'
plot 'bands.dat' u 1:($2+4.0492862278057995) w lines lw 2

set title " "
set origin 0.6,0
set lmargin 0.5
set size 0.35,1.0
set yr[-10:10]
set xr[0:0.85]
set noarrow
set ytics ( " " 0)
set ytics nomirror
set xtics ( " " 0)
set noylabel
p  'graphene.DOS' u 2:($1+4.0492862278057995) w lines lw 2 

unset multiplot