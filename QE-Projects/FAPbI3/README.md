# DFT Investigation of Light-Induced Degradation in FAPbI₃ Perovskites

![Status](https://img.shields.io/badge/Status-Work%20in%20Progress-orange)
![Quantum ESPRESSO](https://img.shields.io/badge/Quantum%20ESPRESSO-DFT-blue)
![AiiDA](https://img.shields.io/badge/AiiDA-Computational%20Workflows-green)
![Python](https://img.shields.io/badge/Python-Scientific%20Computing-3776AB)

## Project Overview

This is an independent, self-directed project aimed at investigating the atomistic mechanisms underlying light-induced degradation in formamidinium lead iodide (FAPbI₃) perovskites using Density Functional Theory (DFT).

Inspired by the work of Hieulle et al. (2024), the project aims to reproduce selected computational results from the literature, with particular emphasis on the role of charge localization, iodine-related defects and their influence on material stability.

I am also using this project as an opportunity to further develop my first-principles modelling skills and gain hands-on experience with AiiDA for automated, reproducible computational workflows and data provenance management.

**This project is currently a work in progress.**

## Research Objectives

- Investigate the energetics of FAPbI₃ decomposition pathways.
- Study the influence of excess holes on material stability.
- Investigate hole localization in pristine and defective crystal structures.
- Model the formation of iodine dimers (I₂⁻) associated with Vₖ centres.
- Evaluate the energetics of defect formation.
- Compare computational results with published findings.

## Computational Methodology

The calculations are performed using Quantum ESPRESSO, with AiiDA and Python employed for workflow management, automation and data analysis.

The planned computational workflow includes:

1. Crystal structure preparation using ASE.
2. Energy cutoff and k-point convergence studies.
3. Structural optimization and supercell preparation.
4. Total energy and dissociation energy calculations.
5. Introduction of excess holes and iodine-related defects.
6. Charge density and localization analysis.
7. Defect formation energy calculations.
8. Comparison with literature results.

## Software and Tools

| Software | Application |
|---|---|
| Quantum ESPRESSO | First-principles calculations |
| AiiDA | Workflow automation and data provenance |
| ASE | Atomic structure manipulation |
| Python | Scientific computing and data analysis |
| Matplotlib | Data visualization |

## Reference Paper

Hieulle et al. (2024). *Understanding and decoupling the role of wavelength and defects in light-induced degradation of metal-halide perovskites.*

Energy & Environmental Science, 17, 284–295.

[DOI: 10.1039/D3EE03511E](https://doi.org/10.1039/D3EE03511E)

## Project Status

This repository is being progressively developed as part of my independent learning in computational materials science. Input files, AiiDA workflows, computational results and scientific interpretations will be added as the project progresses.
