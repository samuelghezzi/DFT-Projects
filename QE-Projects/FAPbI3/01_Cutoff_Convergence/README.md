# FAPbI₃ plane-wave cutoff convergence

[Open the Jupyter notebook](01_Cutoff_Convergence_commented.ipynb) to test how the wavefunction cutoff (`ecutwfc`) and charge-density cutoff (`ecutrho`) affect the total SCF energy of cubic FAPbI₃. The scans reuse the reference structure, pseudopotentials, and k-point mesh.

## Run the notebook

Use JupyterLab on a VM with AiiDA, aiida-quantumespresso, a configured `pw.x` code, and a running AiiDA daemon. The Python kernel also needs pandas and Matplotlib.

1. Set `PROFILE` and `BASE_SCF_PK` to your AiiDA profile and a successful Quantum ESPRESSO SCF calculation.
2. Set `LAUNCH = True` to submit the wavefunction sweep. It tests 40–80 Ry in 10 Ry steps with `ecutrho = 8 × ecutwfc`.
3. Once a wavefunction cutoff candidate is available, run the density sweep at fixed `ecutwfc`. This cell defaults to `LAUNCH_RHO = True`. Set the relevant launch flag to `False` to refresh results without submitting jobs.

## Read the results

<p align="center">
  <img src="assets/ecutwfc.png" width="30%">
    <img src="assets/ecutrho.png" width="30%">

</p>

The tables show cutoff pairs, AiiDA PKs, job status, and total energies. Each plot shows the absolute energy difference from the highest tested cutoff in that sweep. The notebook recommends the lowest cutoff whose energy and all higher tested energies fall within **1 meV/atom** of the reference, with at least two higher points supporting the choice.
