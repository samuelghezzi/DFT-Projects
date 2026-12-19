# K-point convergence for cubic FAPbI₃

The [notebook](02_kpoints_convergence_reviewed.ipynb) uses AiiDA and Quantum ESPRESSO to run fixed-geometry SCF calculations on progressively denser Γ-centered k-point meshes. It reuses the structure, pseudopotentials, cutoffs, and electronic settings of a successful reference calculation. It tracks jobs in an AiiDA group, plots total-energy differences, and exports a [CSV table](02_kpoints_convergence.csv).

## Run the notebook

Use JupyterLab with AiiDA, aiida-quantumespresso, pandas, and Matplotlib. Set `PROFILE` and `REFERENCE_PK` for your setup. Review the mesh, offset, and inherited scheduler settings before setting `SUBMIT_JOBS = True`. Start the AiiDA daemon before submitting jobs. Leave submission disabled when checking existing results.

## Results

All seven tested meshes finished successfully for a 12-atom cubic cell at `ecutwfc = 60 Ry` and `ecutrho = 240 Ry`. The table gives absolute total-energy differences relative to the **9×9×9** mesh.

| K-point mesh | ΔE (meV/atom) |
| --- | ---: |
| 2×2×2 | 56.584 |
| 3×3×3 | 10.514 |
| 4×4×4 | 3.150 |
| 5×5×5 | 0.938 |
| 6×6×6 | 0.353 |
| 8×8×8 | 0.065 |
| 9×9×9 | 0.000 |

**5×5×5 (AiiDA PK 736)** is the coarsest tested mesh that meets the **1 meV/atom** threshold. All three finer sampled meshes also meet it. This result applies to total energy for this geometry and cutoff pair. Check forces, stress, or band edges separately if they determine the next calculation.
