# NHANES Hypertension Medication Use and Blood Pressure Control RWE Analysis

This project analyzes NHANES 2017--2018 public health survey/examination data to evaluate the association between current antihypertensive medication use and blood pressure control among adults with hypertension or suspected hypertension.

## Groups compared

| Group | Definition |
|---|---|
| Exposure | Current antihypertensive medication use from NHANES BPQ questionnaire |
| Comparator | No current antihypertensive medication use |

## Why this is the final version

Earlier drafts used different row sets for propensity-score prediction, outcome modeling, and weighting because missing covariates were handled after model fitting. That can create length mismatch errors or make diagnostics refer to a different analytic population.

The final version fixes this by constructing one complete-case modeling cohort first. Propensity-score estimation, IPTW, SMD diagnostics, survey-weighted GLM, sensitivity threshold analysis, and AIPW are all run on the same rows.

## Main workflow

1. Download NHANES public-use XPT files.
2. Merge demographic, BP exam, BP questionnaire, BMI, diabetes, smoking, and medical-condition modules by `SEQN`.
3. Define exposure, outcomes, hypertension cohort, and covariates.
4. Report missingness and cohort flow.
5. Fit propensity score and stabilized IPTW.
6. Check balance using SMD/love plot.
7. Fit NHANES complex-survey weighted logistic models.
8. Run `<140/90` threshold sensitivity.
9. Estimate AIPW risk difference on the same complete-case cohort.
10. Export plots and resume-ready outputs.

## Run

See [`RUN_ORDER.md`](RUN_ORDER.md). Main notebook:

```text
notebooks/03_nhanes_hypertension_pipeline.Rmd
```

Main script:

```bash
Rscript code/nhanes_hypertension_pipeline.R
```

## Interpretation

NHANES is cross-sectional and treatment is not randomized. Use observational-association wording. This project demonstrates RWE workflow, complex survey analysis, TFL-style outputs, and sensitivity analysis; it does not prove medication efficacy.

## Documentation versions

The `docs/` folder contains four audience-specific report versions:

- `docs/academic_report_en.md` - academic English report.
- `docs/academic_report_zh.md` - academic Chinese report.
- `docs/presentation_brief_en.md` - English briefing version for medical/business stakeholders.
- `docs/presentation_brief_zh.md` - 中文汇报版，适合给医学团队、老板或在职人士快速过项目。
