# Decimeter-Level Localization with a Single WiFi Access Point

**Reproduction and Sensitivity Analysis of Chronos**  
Brianna Martinez and Sameya Khan  
ECSE 4560 – Modern Communication Systems | Rensselaer Polytechnic Institute | Fall 2026

## Project Overview

This project investigates time-of-flight (ToF) and distance estimation using synthetic WiFi channel phase measurements across multiple frequencies. The MATLAB simulation reproduces the phase-ambiguity principle illustrated in Section 3 and Figure 2 of the Chronos paper and evaluates distance estimation, single- versus multi-frequency estimation, and the combined effect of phase noise and frequency count.

The implementation uses a simplified single-path model and a phase-consistency grid search. It is not a full implementation of the Chronos system. No physical WiFi access point, SDR, measured CSI, or external dataset is used.

## Repository Structure

```text
Chronos-WiFi-Localization/
├── README.md
├── code/
│   └── Chronos_Final_Simulation.m
├── Chronos_MATLAB_Plots/
│   ├── Figure1_ToF_Candidates.png
│   ├── Figure2_Distance_Validation.png
│   ├── Figure3_Single_vs_Multi_Baseline.png
│   ├── Figure4_Phase_Noise_Frequency_Count.png
│   ├── Chronos_Results.mat
│   └── Frequency_Noise_Results.csv
└── documents/
    └── ModComm Project Presentation (2).pdf
```


## Software and Hardware Requirements

- MATLAB: R2024b Update 7 (24.2.0.3070828), tested on Windows.
- Base MATLAB functions only; no additional toolboxes or external packages are used by the supplied script.
- A computer with MATLAB installed. No specialized wireless hardware is required.
- No external dataset is required. All phase measurements and noise samples are generated within the simulation.

## Setup and Execution

1. Download the repository as a ZIP file from GitHub and extract it, or clone the repository.
2. Open MATLAB and set the Current Folder to the repository root (the folder containing `README.md`).
3. Run the following commands in the MATLAB Command Window:

```matlab
addpath(fullfile(pwd, 'code'));
tic;
Chronos_Final_Simulation;
toc;
```

The script runs all four experiments in order and prints numerical results in the Command Window. All plots and numerical output files are saved in `Chronos_MATLAB_Plots/` relative to the current folder. Existing output files in that directory with the same names are overwritten locally on rerun. This does not change the GitHub repository unless the new files are committed and pushed or uploaded.

Expected total runtime: approximately 27 seconds (27.011498 seconds measured for one complete run with the default parameters on the project computer). Runtime may vary by computer.

The complete script should be run rather than individual sections in isolation, since later experiments reuse variables initialized earlier in the script.

## Reproducing the Results

All four results are produced by the command above. The output filenames use MATLAB experiment numbering. Match the plot titles below to the corresponding figures in the final report; confirm the report figure numbers before submission.

| Experiment | Generated output | Final report figure | Expected runtime |
| --- | --- | --- | --- |
| 1 – ToF candidate solutions | [Figure1_ToF_Candidates.png](Figure1_ToF_Candidates.png) | Time-of-Flight Candidate Solutions (report number to confirm) | Included in full run |
| 2 – Distance validation | [Figure2_Distance_Validation.png](Figure2_Distance_Validation.png) | Estimated vs. Actual Distance / Distance Error with Phase Noise (report number to confirm) | Included in full run |
| 3 – Single vs. multiple frequencies | [Figure3_Single_vs_Multi_Baseline.png](Figure3_Single_vs_Multi_Baseline.png) | Single-Frequency vs. Multi-Frequency Estimation (report number to confirm) | Included in full run |
| 4 – Phase noise and frequency count | [Figure4_Phase_Noise_Frequency_Count.png](Figure4_Phase_Noise_Frequency_Count.png) | Impact of Phase Noise and Frequency Count (report number to confirm) | Included in full run |

The script also saves:

- [Frequency_Noise_Results.csv](Frequency_Noise_Results.csv): pooled median absolute distance errors in centimeters for each phase-noise level and frequency count.
- [Chronos_Results.mat](Chronos_Results.mat): numerical results, simulation parameters, and shared noise samples used in Experiment 4.

## Recorded Verification Run

The project computer completed all four experiments using the default parameters. Experiment 1 reported a true ToF of 2.001385 ns and an estimated ToF of 2.002000 ns, with an absolute distance error of 0.01845 cm. The complete run evaluated 3,001 candidate delays on the main grid. These are synthetic simulation results, not hardware measurements.

## Simulation Parameters

| Parameter | Default value |
| --- | --- |
| Propagation speed | 299,792,458 m/s |
| WiFi center frequencies | 2.412, 2.462, 5.180, 5.300, 5.825 GHz |
| Reference distance | 0.6 m |
| Distance sweep | 0.3, 0.6, 0.9, 1.2, 1.5 m |
| Main ToF search grid | 0–6 ns, step 0.002 ns |
| Experiment 3 search grid | 0–3 ns, step 0.002 ns |
| Experiment 2 phase noise standard deviation | 0.10 rad |
| Experiment 4 phase noise standard deviations | 0, 0.1, 0.3, 0.5, 0.8 rad |
| Experiment 4 frequency counts | 2, 3, 4, 5 |
| Noise trials | 100 per distance and condition (per frequency combination in Experiment 4) |
| Random seed | 2026 (Twister; reset before Experiment 4) |

Parameters can be edited in the General Simulation Parameters section and the corresponding experiment sections of `code/Chronos_Final_Simulation.m`. Experiment 4 evaluates all combinations of each selected frequency count and uses shared Gaussian noise draws for the comparisons.

## Code Organization

`code/Chronos_Final_Simulation.m` is the main entry point. It contains four experiment sections, plotting and export commands, and the local helper function `estimateToFNs`, which performs the multi-frequency phase-consistency grid search.

## References and Code Acknowledgments

D. Vasisht, S. Kumar, and D. Katabi, “Decimeter-Level Localization with a Single WiFi Access Point,” 13th USENIX Symposium on Networked Systems Design and Implementation (NSDI), 2016, pp. 165–178.

[Original Chronos paper and presentation](https://www.usenix.org/conference/nsdi16/technical-sessions/presentation/vasisht)

The simulation is based on the phase/ToF estimation principle in Section 3 and Figure 2 of the paper. The project uses a simplified synthetic single-path model and a grid-search estimator, rather than reproducing the full Chronos hardware and algorithms.


## Project Documents

- Final presentation: [ModComm Project Presentation (2)](https://github.com/rpi-mcs-projects/Chronos-WiFi-Localization/blob/main/ModComm%20Project%20Presentation%20(2).pdf)

- Final report: [ModComm_Final_Report.pdf](https://github.com/rpi-mcs-projects/Chronos-WiFi-Localization/blob/main/ModComm_Final_Report.pdf)

