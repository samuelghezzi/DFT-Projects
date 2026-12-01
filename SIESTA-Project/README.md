# Computational Methods in Solid State Physics

This repository documents a series of practical exercise sessions in computational solid-state physics. The main goal is to investigate the structural, electronic and magnetic properties of different materials using **Density Functional Theory (DFT)** calculations performed with **SIESTA**.

The exercises explore how the choice of crystal structure, exchange–correlation functionals, spin polarisation and parameters influence the output of the calculations. Particular attention is given to the choice of computational parameters, the accuracy of the results, their physical interpretation and the limitations of DFT.

The overall objective is to develop a practical understanding of first-principles simulations, from preparing input files and selecting reliable computational parameters to interpreting the properties of metals, semiconductors, magnetic materials and layered systems.

## Exercise sessions

### 1. Copper (Cu) — Structural and electronic properties

Study of a face-centred cubic (FCC) metal using the Local Density Approximation (LDA) and the Generalised Gradient Approximation (GGA).

- Perform convergence tests with respect to the k-point grid and mesh cutoff.
- Determine the equilibrium lattice parameter from total energy and pressure calculations.
- Calculate and compare electronic band structures and density of states (DOS).
- Investigate the influence of the exchange–correlation functional on structural and electronic properties.

### 2. Silicon (Si) and Germanium (Ge) — Semiconductors and surface relaxation

Investigation of the electronic and structural properties of crystalline silicon and the relaxation of the Ge(100) surface.

- Compare LDA and GGA results for silicon, including equilibrium lattice parameters and electronic band structures.
- Identify the indirect band gap of silicon and discuss the limitations of these DFT approximations in predicting its value.
- Simulate the relaxation of a hydrogen-passivated germanium slab with constrained bottom atoms.
- Visualise atomic displacements and changes in surface bonding during relaxation.

### 3. Iron (Fe) and Nickel (Ni) — Magnetic properties and spin effects

Study of the influence of spin polarisation on BCC iron and FCC nickel using the GGA functional.

- Compare non-magnetic (NM), ferromagnetic (FM) and antiferromagnetic (AFM) configurations.
- Determine the energetically preferred magnetic configuration through total energy calculations.
- Analyse the effect of magnetism on equilibrium structural properties.
- Investigate spin-dependent band structures, exchange splitting and density of states.

### 4. Molybdenum disulphide (MoS₂) — Monolayer and bulk

Comparison of monolayer and bulk MoS₂, a layered transition metal dichalcogenide, using a van der Waals (vdW) exchange–correlation functional.

- Perform convergence tests and determine equilibrium lattice parameters.
- Investigate the influence of interlayer interactions and dimensionality on electronic properties.
- Compare the band structures and density of states of monolayer and bulk MoS₂.
- Examine the transition from a direct band gap in the monolayer to an indirect band gap in the bulk.

## Computational workflow

The main bulk and monolayer calculations follow a common workflow:

1. **System preparation:** define the crystal structure, atomic positions, basis set and exchange–correlation functional.
2. **Convergence tests:** select a suitable k-point grid and real-space mesh cutoff to balance numerical accuracy and computational cost.
3. **Structural optimisation:** determine equilibrium lattice parameters through total energy and pressure calculations or structural relaxation.
4. **Electronic structure:** calculate energy bands along selected reciprocal-space paths and evaluate the density of states.
5. **Analysis:** visualise the results, compare different computational approaches and interpret the underlying physical behaviour.

## Software and tools

| Tool | Purpose |
| --- | --- |
| SIESTA | DFT calculations and structural relaxation |
| Bash | Automation of repeated simulations and convergence tests |
| Gnuplot | Plotting and analysis of numerical results |
| XCrySDen | Visualisation of crystal structures and surface relaxation |
| LaTeX | Documentation of methods, results and discussion |

## Report

The [exercise report](Report_Samuel_Ghezzi.pdf) presents the computational methods, convergence tests, structural optimisation and electronic structure results for the four sessions. Each chapter discusses the corresponding simulations and their physical interpretation.

