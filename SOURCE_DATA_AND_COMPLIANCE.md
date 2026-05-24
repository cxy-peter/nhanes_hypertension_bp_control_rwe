# Source data: NHANES hypertension RWE project

NHANES is public-use CDC/NCHS data. This project uses the 2017--2018 cycle.

Required modules:

```text
DEMO_J  demographics, survey weights/strata/PSU
BPX_J   blood pressure examination readings
BPQ_J   blood pressure questionnaire and medication-use questions
BMX_J   BMI
DIQ_J   diabetes questionnaire
SMQ_J   smoking questionnaire
MCQ_J   medical conditions / cardiovascular disease history
```

Raw XPT files are not bundled because they can be downloaded reproducibly from CDC. Use:

```bash
Rscript code/download_nhanes_source_data.R
```

or knit the notebook, which downloads directly through `haven::read_xpt()`.

No protected health information or restricted data are included.
