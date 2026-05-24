# Presentation Brief - NHANES Hypertension Medication and BP Control RWE

## One-sentence takeaway
This project uses public NHANES survey/examination data to compare adults with hypertension who currently use antihypertensive medication versus those who do not; after survey-weighted and propensity-adjusted analyses, the association with BP control was statistically uncertain.

## Why this matters
The project demonstrates the core workflow required in RWE internships: cohort construction, exposure and outcome definitions, missingness checks, Table 1/TFL-style outputs, balance diagnostics, weighted regression, sensitivity analysis, and cautious interpretation.

## Groups compared

| Group | Definition | N in complete-case model |
|---|---|---:|
| Medication users | Current antihypertensive medication use | 1,474 |
| Non-users | No current antihypertensive medication use | 140 |

## Analysis workflow
1. Download NHANES public XPT files.
2. Merge DEMO, BPX, BPQ, BMX, DIQ, SMQ, and MCQ modules by SEQN.
3. Define hypertension cohort, medication exposure, BP-control outcome, and covariates.
4. Build a complete-case modeling cohort before PS and outcome modeling.
5. Estimate propensity score and IPTW.
6. Check SMD before and after weighting.
7. Run survey-weighted IPTW logistic regression.
8. Run AIPW risk difference and <140/90 sensitivity analysis.

## Key results
- Analytic cohort: 1,927 adults.
- Complete-case model cohort: 1,614 adults.
- Medication users: 1,474; non-users: 140.
- Max absolute SMD improved from 1.18 to 0.24.
- Main OR for BP control <130/80: 1.25, 95% CI 0.63 to 2.49.
- AIPW risk difference: -2.7 pp, 95% CI -13.4 to 8.0.

## Interpretation for medical/business audience
This should be presented as a workflow project rather than a proof-of-effectiveness study. Medication use is tied to diagnosis history and disease severity, so a null or uncertain association is still meaningful as an example of confounding-aware RWD analysis.

## Suggested resume line
Integrated NHANES demographic, questionnaire, examination, BMI, diabetes, smoking, and medical-condition modules to study antihypertensive medication use and BP control; built cohort flow, balance diagnostics, survey-weighted IPTW GLM, AIPW RD, and sensitivity analyses.
