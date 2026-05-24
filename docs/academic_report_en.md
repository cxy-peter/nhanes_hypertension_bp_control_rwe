# Academic Report - NHANES Hypertension Medication Use and Blood Pressure Control RWE Analysis

## Title
Current Antihypertensive Medication Use and Blood Pressure Control Among U.S. Adults: A Complex-survey Real-world Analysis Using NHANES 2017-2018

## Abstract
This portfolio project uses NHANES 2017-2018 public-use survey and examination data to evaluate the association between current antihypertensive medication use and blood pressure control among adults with hypertension or suspected hypertension. The exposure group was current antihypertensive medication use based on NHANES blood pressure questionnaire information, and the comparator group was no current medication use. The project integrates demographics, blood pressure examination readings, blood pressure questionnaire variables, BMI, diabetes, smoking, and medical condition modules. The analytic cohort included 1,927 adults, and the complete-case modeling cohort included 1,614 adults, of whom 1,474 were medication users and 140 were non-users. The main survey-weighted IPTW logistic regression estimated an odds ratio of 1.25 for BP control <130/80 among medication users versus non-users (95% CI: 0.63 to 2.49). The AIPW risk difference was -2.7 percentage points (95% CI: -13.4 to 8.0). Covariate balance improved after weighting, with maximum absolute SMD reduced from 1.18 to 0.24. Because NHANES is cross-sectional and treatment is not randomized, the results should be interpreted as observational associations rather than proof of medication efficacy.

## Research Question
Among adults with hypertension or suspected hypertension in NHANES 2017-2018, is current antihypertensive medication use associated with blood pressure control after accounting for measured differences between users and non-users?

## Exposure and Comparator

| Group | Definition |
|---|---|
| Exposure | Current antihypertensive medication use from NHANES questionnaire information |
| Comparator | No current antihypertensive medication use |
| Primary outcome | BP control <130/80 |
| Sensitivity outcome | BP control <140/90 |

## Data Source
NHANES is a public-use U.S. health survey with questionnaire, examination, and laboratory components. This project uses the 2017-2018 cycle and merges modules by `SEQN`. The repository does not store raw XPT files because the R Markdown notebook and source-data script download them directly from CDC public endpoints.

## Methods
1. Download NHANES XPT files for demographic, examination, questionnaire, BMI, diabetes, smoking, and medical condition modules.
2. Merge all modules by `SEQN`.
3. Compute mean SBP/DBP from available BP examination readings.
4. Define hypertension/suspected hypertension cohort.
5. Define medication exposure, BP-control outcomes, and baseline covariates.
6. Construct a complete-case modeling cohort before fitting propensity scores or outcome models.
7. Estimate propensity scores and IPTW.
8. Evaluate covariate balance using standardized mean differences.
9. Fit complex-survey weighted logistic regression.
10. Estimate an AIPW risk difference as an additional sensitivity analysis.

The final code intentionally constructs one complete-case modeling cohort before propensity-score estimation, weighting, survey GLM, and AIPW. Earlier drafts could use different row sets across these steps, which can cause prediction-length mismatches or make diagnostics inconsistent with the final model.

## Results

| Metric | Result |
|---|---:|
| Analytic cohort | 1,927 |
| Complete-case modeling cohort | 1,614 |
| Medication users | 1,474 |
| Non-users | 140 |
| Treated rate | 91.3% |
| Excluded for missing covariates | 313 |
| Max absolute SMD before weighting | 1.18 |
| Max absolute SMD after weighting | 0.24 |
| SMD reduction | 79% |
| Survey-weighted IPTW OR for BP control <130/80 | 1.25 |
| 95% CI | 0.63 to 2.49 |
| AIPW risk difference | -2.7 pp |
| 95% CI | -13.4 to 8.0 pp |

## Interpretation
The adjusted association was statistically uncertain. This is not surprising: medication use in cross-sectional survey data reflects underlying hypertension severity, access to care, diagnosis history, and treatment indication. The value of this project is therefore methodological and workflow-oriented: it demonstrates cohort construction, exposure/outcome definition, complex-survey modeling, balance diagnostics, TFL-style outputs, and cautious interpretation of observational RWD.

## Limitations
- NHANES is cross-sectional, so temporality is limited.
- Medication use is not randomized and may indicate more severe underlying hypertension.
- The untreated comparator group is relatively small.
- Residual confounding and self-report measurement error may remain.
- Survey-weighted analysis and propensity weighting require careful interpretation.

## Reproducibility
Run `notebooks/03_nhanes_hypertension_pipeline.Rmd` or `code/nhanes_hypertension_pipeline.R`. Raw public NHANES XPT files can be downloaded automatically.
