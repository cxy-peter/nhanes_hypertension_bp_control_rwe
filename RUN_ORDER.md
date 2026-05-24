# Run order: NHANES hypertension RWE project

## 0. Install R packages

```r
source("environment/install_r_packages.R")
```

## 1. Optional: pre-download public NHANES source files

```bash
Rscript code/download_nhanes_source_data.R
```

The main Rmd/script can also download files directly from CDC.

## 2. Run full analysis script

```bash
Rscript code/nhanes_hypertension_pipeline.R
```

Outputs are written to:

```text
outputs_reproduced/
```

## 3. Render the step-by-step notebook

Knit:

```text
notebooks/03_nhanes_hypertension_pipeline.Rmd
```

The notebook contains the complete data assembly process, variable definitions, cohort creation, propensity-score model, survey-weighted GLM, AIPW analysis, and plots.
