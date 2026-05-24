# NHANES source data manifest

## Public data source

The project uses 2017--2018 NHANES public-use XPT files from the CDC/NCHS NHANES data repository.

## Modules used

| Module | XPT file | Role |
|---|---|---|
| Demographics | `DEMO_J.XPT` | age, sex, race/ethnicity, education, income, survey design variables |
| Blood pressure examination | `BPX_J.XPT` | systolic/diastolic BP readings |
| Blood pressure questionnaire | `BPQ_J.XPT` | high blood pressure diagnosis and medication variables |
| Body measures | `BMX_J.XPT` | BMI |
| Diabetes questionnaire | `DIQ_J.XPT` | diabetes status |
| Smoking questionnaire | `SMQ_J.XPT` | ever smoking |
| Medical conditions | `MCQ_J.XPT` | cardiovascular disease history proxy |

## Reproducible download

The R code downloads from URLs of the form:

```text
https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/<FILE>.XPT
```

Example:

```text
https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/DEMO_J.XPT
```

## Why raw XPT files are not included

The files are public and should be downloaded directly from CDC to ensure version transparency. The scripts perform this automatically when run.
