# NHANES hypertension medication and BP control causal/RWE analysis
# Final version: all PS, weighting, outcome model, and survey-weighted analyses use the same complete-case cohort.
# Run in R/RStudio. Outputs will be saved under results/nhanes_hypertension.

options(survey.lonely.psu = "adjust")

packages <- c("haven", "dplyr", "tidyr", "ggplot2", "broom", "survey")
for (p in packages) {
  if (!requireNamespace(p, quietly = TRUE)) {
    install.packages(p, repos = "https://cloud.r-project.org")
  }
}
invisible(lapply(packages, library, character.only = TRUE))

outdir <- "outputs_reproduced"
dir.create(outdir, recursive = TRUE, showWarnings = FALSE)

xpt <- function(file) {
  url <- paste0("https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/", file, ".XPT")
  message("Downloading ", url)
  haven::read_xpt(url)
}

safe_select <- function(df, vars) {
  vars <- intersect(vars, names(df))
  df %>% dplyr::select(dplyr::all_of(vars))
}

binary_yes_no <- function(x, yes = 1, no = 2) {
  dplyr::case_when(
    x == yes ~ 1,
    x == no  ~ 0,
    TRUE ~ NA_real_
  )
}

clean_factor <- function(x, missing_codes = c(7, 9, 77, 99, 777, 999)) {
  x_num <- suppressWarnings(as.numeric(x))
  x_chr <- as.character(x)
  x_chr[!is.na(x_num) & x_num %in% missing_codes] <- NA_character_
  factor(x_chr)
}

coarse_education <- function(x) {
  # NHANES DMDEDUC2: 1 <9th, 2 9-11th, 3 HS/GED, 4 some college/AA, 5 college+, 7/9 missing
  dplyr::case_when(
    x %in% c(1, 2) ~ "Less than high school",
    x == 3 ~ "High school/GED",
    x == 4 ~ "Some college/AA",
    x == 5 ~ "College graduate or above",
    TRUE ~ NA_character_
  ) %>% factor()
}

coarse_income <- function(x) {
  # NHANES INDHHIN2: broad household income groups; 77/99 missing
  dplyr::case_when(
    x %in% c(1, 2, 3, 4, 13) ~ "Low",
    x %in% c(5, 6, 7, 12) ~ "Middle",
    x %in% c(8, 9, 10, 14, 15) ~ "High",
    TRUE ~ NA_character_
  ) %>% factor()
}

DEMO <- xpt("DEMO_J") %>% safe_select(c("SEQN", "RIDAGEYR", "RIAGENDR", "RIDRETH3", "DMDEDUC2", "INDHHIN2", "WTMEC2YR", "SDMVSTRA", "SDMVPSU"))
BPX  <- xpt("BPX_J")  %>% safe_select(c("SEQN", "BPXSY1", "BPXSY2", "BPXSY3", "BPXDI1", "BPXDI2", "BPXDI3"))
BPQ  <- xpt("BPQ_J")  %>% safe_select(c("SEQN", "BPQ020", "BPQ030", "BPQ040A", "BPQ050A", "BPQ080"))
BMX  <- xpt("BMX_J")  %>% safe_select(c("SEQN", "BMXBMI"))
DIQ  <- xpt("DIQ_J")  %>% safe_select(c("SEQN", "DIQ010"))
SMQ  <- xpt("SMQ_J")  %>% safe_select(c("SEQN", "SMQ020"))
MCQ  <- xpt("MCQ_J")  %>% safe_select(c("SEQN", "MCQ160B", "MCQ160C", "MCQ160D", "MCQ160E", "MCQ160F"))

ana_raw <- DEMO %>%
  left_join(BPX, by = "SEQN") %>%
  left_join(BPQ, by = "SEQN") %>%
  left_join(BMX, by = "SEQN") %>%
  left_join(DIQ, by = "SEQN") %>%
  left_join(SMQ, by = "SEQN") %>%
  left_join(MCQ, by = "SEQN") %>%
  mutate(
    age = RIDAGEYR,
    female = binary_yes_no(RIAGENDR, yes = 2, no = 1),
    race = clean_factor(RIDRETH3),
    education = coarse_education(DMDEDUC2),
    income = coarse_income(INDHHIN2),
    bmi = BMXBMI,
    avg_sbp = rowMeans(dplyr::select(., BPXSY1, BPXSY2, BPXSY3), na.rm = TRUE),
    avg_dbp = rowMeans(dplyr::select(., BPXDI1, BPXDI2, BPXDI3), na.rm = TRUE),
    avg_sbp = ifelse(is.nan(avg_sbp), NA_real_, avg_sbp),
    avg_dbp = ifelse(is.nan(avg_dbp), NA_real_, avg_dbp),
    ever_hbp = binary_yes_no(BPQ020),
    anti_htn_med = dplyr::case_when(
      BPQ040A == 1 | BPQ050A == 1 ~ 1,
      BPQ040A == 2 | BPQ050A == 2 ~ 0,
      TRUE ~ NA_real_
    ),
    diabetes = dplyr::case_when(
      DIQ010 == 1 ~ 1,
      DIQ010 %in% c(2, 3) ~ 0,
      TRUE ~ NA_real_
    ),
    smoker_ever = binary_yes_no(SMQ020),
    cvd = ifelse(
      rowSums(dplyr::across(dplyr::any_of(c("MCQ160B", "MCQ160C", "MCQ160D", "MCQ160E", "MCQ160F")), ~ .x == 1), na.rm = TRUE) > 0,
      1, 0
    ),
    hypertensive = ifelse(avg_sbp >= 130 | avg_dbp >= 80 | ever_hbp == 1 | anti_htn_med == 1, 1, 0),
    bp_control_13080 = ifelse(avg_sbp < 130 & avg_dbp < 80, 1, 0),
    bp_control_14090 = ifelse(avg_sbp < 140 & avg_dbp < 90, 1, 0)
  )

# Main analytic cohort: adult hypertensive / suspected hypertensive participants with exposure and outcome observed.
ana <- ana_raw %>%
  filter(
    age >= 18,
    hypertensive == 1,
    !is.na(anti_htn_med),
    !is.na(bp_control_13080),
    !is.na(WTMEC2YR),
    !is.na(SDMVSTRA),
    !is.na(SDMVPSU)
  )

covars <- c("age", "female", "bmi", "diabetes", "smoker_ever", "cvd", "race", "education", "income")
model_vars <- c("anti_htn_med", "bp_control_13080", "bp_control_14090", "WTMEC2YR", "SDMVSTRA", "SDMVPSU", covars)

missingness_tbl <- ana %>%
  summarise(across(all_of(model_vars), ~ sum(is.na(.x)))) %>%
  pivot_longer(everything(), names_to = "variable", values_to = "missing_n") %>%
  mutate(analytic_n_before_complete_case = nrow(ana), missing_pct = missing_n / nrow(ana))
write.csv(missingness_tbl, file.path(outdir, "missingness_covariates.csv"), row.names = FALSE)

# Complete-case model cohort. This is the key fix: all PS/outcome/weighting steps use the same rows.
ana_model <- ana %>%
  filter(if_all(all_of(model_vars), ~ !is.na(.x))) %>%
  droplevels()

if (nrow(ana_model) == 0) {
  stop("No complete-case rows remain for the causal model. Check variable definitions/missingness.")
}
if (length(unique(ana_model$anti_htn_med)) < 2) {
  stop("Complete-case data contains only one exposure group. Cannot fit PS model.")
}

cohort_flow <- data.frame(
  metric = c(
    "analytic_n_before_complete_case",
    "model_complete_case_n",
    "excluded_for_model_missing_covariates",
    "treated_n",
    "control_n",
    "treated_rate",
    "control_13080_treated",
    "control_13080_untreated",
    "control_14090_treated",
    "control_14090_untreated"
  ),
  value = c(
    nrow(ana),
    nrow(ana_model),
    nrow(ana) - nrow(ana_model),
    sum(ana_model$anti_htn_med == 1),
    sum(ana_model$anti_htn_med == 0),
    mean(ana_model$anti_htn_med),
    mean(ana_model$bp_control_13080[ana_model$anti_htn_med == 1]),
    mean(ana_model$bp_control_13080[ana_model$anti_htn_med == 0]),
    mean(ana_model$bp_control_14090[ana_model$anti_htn_med == 1]),
    mean(ana_model$bp_control_14090[ana_model$anti_htn_med == 0])
  )
)
write.csv(cohort_flow, file.path(outdir, "cohort_flow.csv"), row.names = FALSE)

smd_numeric <- function(x, t, w = NULL) {
  if (is.null(w)) w <- rep(1, length(x))
  ok <- !is.na(x) & !is.na(t) & !is.na(w)
  x <- as.numeric(x[ok]); t <- t[ok]; w <- w[ok]
  if (length(unique(t)) < 2) return(NA_real_)
  wm <- function(v, ww) sum(v * ww) / sum(ww)
  m1 <- wm(x[t == 1], w[t == 1]); m0 <- wm(x[t == 0], w[t == 0])
  v1 <- wm((x[t == 1] - m1)^2, w[t == 1]); v0 <- wm((x[t == 0] - m0)^2, w[t == 0])
  (m1 - m0) / sqrt((v1 + v0) / 2 + 1e-12)
}

# Propensity score model. Coarse education/income categories reduce sparse-cell separation.
ps_formula <- as.formula(paste("anti_htn_med ~", paste(covars, collapse = " + ")))
ps_model <- glm(ps_formula, data = ana_model, family = binomial(), control = glm.control(maxit = 100))

ana_model$ps_raw <- predict(ps_model, newdata = ana_model, type = "response")
ana_model$ps <- pmin(pmax(ana_model$ps_raw, 0.02), 0.98)

p_t <- mean(ana_model$anti_htn_med == 1)
ana_model$iptw <- ifelse(ana_model$anti_htn_med == 1, p_t / ana_model$ps, (1 - p_t) / (1 - ana_model$ps))
q <- quantile(ana_model$iptw, c(0.01, 0.99), na.rm = TRUE)
ana_model$iptw_trim <- pmin(pmax(ana_model$iptw, q[[1]]), q[[2]])

weight_summary <- data.frame(
  metric = c("ps_min", "ps_p01", "ps_median", "ps_p99", "ps_max", "iptw_min", "iptw_p99", "iptw_max", "iptw_trim_min", "iptw_trim_max"),
  value = c(
    min(ana_model$ps, na.rm = TRUE),
    quantile(ana_model$ps, 0.01, na.rm = TRUE),
    median(ana_model$ps, na.rm = TRUE),
    quantile(ana_model$ps, 0.99, na.rm = TRUE),
    max(ana_model$ps, na.rm = TRUE),
    min(ana_model$iptw, na.rm = TRUE),
    quantile(ana_model$iptw, 0.99, na.rm = TRUE),
    max(ana_model$iptw, na.rm = TRUE),
    min(ana_model$iptw_trim, na.rm = TRUE),
    max(ana_model$iptw_trim, na.rm = TRUE)
  )
)
write.csv(weight_summary, file.path(outdir, "ps_weight_summary.csv"), row.names = FALSE)

smd_vars <- c("age", "bmi", "female", "diabetes", "smoker_ever", "cvd")
smd_tbl <- data.frame(variable = smd_vars, smd_before = NA_real_, smd_after = NA_real_)
for (i in seq_len(nrow(smd_tbl))) {
  v <- smd_tbl$variable[i]
  smd_tbl$smd_before[i] <- smd_numeric(ana_model[[v]], ana_model$anti_htn_med)
  smd_tbl$smd_after[i] <- smd_numeric(ana_model[[v]], ana_model$anti_htn_med, ana_model$iptw_trim)
}
write.csv(smd_tbl, file.path(outdir, "table1_smd.csv"), row.names = FALSE)

# Survey design + IPTW combined weights.
ana_model$combined_weight <- ana_model$WTMEC2YR * ana_model$iptw_trim
des <- svydesign(
  ids = ~SDMVPSU,
  strata = ~SDMVSTRA,
  weights = ~combined_weight,
  data = ana_model,
  nest = TRUE
)

# Robust OR/95% CI extractor for survey-weighted logistic regression.
# This avoids occasional NA confidence intervals from broom::tidy(..., conf.int=TRUE) on svyglm objects.
tidy_svyglm_or <- function(fit, outcome_label = NA_character_) {
  beta <- stats::coef(fit)
  se <- sqrt(diag(stats::vcov(fit)))
  z <- beta / se
  p <- 2 * stats::pnorm(abs(z), lower.tail = FALSE)
  out <- data.frame(
    outcome = outcome_label,
    term = names(beta),
    estimate_log_or = as.numeric(beta),
    std.error = as.numeric(se),
    statistic = as.numeric(z),
    p.value = as.numeric(p),
    estimate = exp(as.numeric(beta)),
    conf.low = exp(as.numeric(beta) - 1.96 * as.numeric(se)),
    conf.high = exp(as.numeric(beta) + 1.96 * as.numeric(se)),
    row.names = NULL
  )
  out
}

fit_weighted <- svyglm(
  bp_control_13080 ~ anti_htn_med + age + female + bmi + diabetes + smoker_ever + cvd + race + education + income,
  design = des,
  family = quasibinomial()
)

res <- tidy_svyglm_or(fit_weighted, outcome_label = "BP control <130/80")
write.csv(res, file.path(outdir, "weighted_logistic_model_results.csv"), row.names = FALSE)

# Sensitivity outcome: BP control under 140/90 threshold.
fit_weighted_14090 <- svyglm(
  bp_control_14090 ~ anti_htn_med + age + female + bmi + diabetes + smoker_ever + cvd + race + education + income,
  design = des,
  family = quasibinomial()
)
res_14090 <- tidy_svyglm_or(fit_weighted_14090, outcome_label = "BP control <140/90")
write.csv(res_14090, file.path(outdir, "weighted_logistic_model_results_14090.csv"), row.names = FALSE)

# AIPW for binary outcome, implemented on the same complete-case cohort.
# Outcome model is fit once on full cohort, then counterfactual predictions are generated by setting treatment to 1 or 0.
outcome_formula <- as.formula(paste("bp_control_13080 ~ anti_htn_med +", paste(covars, collapse = " + ")))
outcome_model <- glm(outcome_formula, data = ana_model, family = binomial(), control = glm.control(maxit = 100))
new1 <- ana_model; new1$anti_htn_med <- 1
new0 <- ana_model; new0$anti_htn_med <- 0
mu1 <- pmin(pmax(predict(outcome_model, newdata = new1, type = "response"), 0.001), 0.999)
mu0 <- pmin(pmax(predict(outcome_model, newdata = new0, type = "response"), 0.001), 0.999)
y <- ana_model$bp_control_13080
t <- ana_model$anti_htn_med
e <- ana_model$ps
psi <- (mu1 - mu0) + t * (y - mu1) / e - (1 - t) * (y - mu0) / (1 - e)
aipw_est <- mean(psi, na.rm = TRUE)
aipw_se <- sd(psi, na.rm = TRUE) / sqrt(sum(!is.na(psi)))
write.csv(
  data.frame(
    estimand = "AIPW risk difference: anti-hypertensive medication vs none",
    estimate = aipw_est,
    se = aipw_se,
    ci_low = aipw_est - 1.96 * aipw_se,
    ci_high = aipw_est + 1.96 * aipw_se,
    n = sum(!is.na(psi))
  ),
  file.path(outdir, "aipw_results.csv"),
  row.names = FALSE
)

# Crude comparison for transparent reporting.
crude_tbl <- ana_model %>%
  group_by(anti_htn_med) %>%
  summarise(
    n = n(),
    bp_control_13080_rate = mean(bp_control_13080),
    bp_control_14090_rate = mean(bp_control_14090),
    mean_sbp = mean(avg_sbp, na.rm = TRUE),
    mean_dbp = mean(avg_dbp, na.rm = TRUE),
    .groups = "drop"
  )
write.csv(crude_tbl, file.path(outdir, "crude_group_summary.csv"), row.names = FALSE)

# Plots.
png(file.path(outdir, "ps_overlap.png"), width = 900, height = 550)
print(
  ggplot(ana_model, aes(x = ps, fill = factor(anti_htn_med))) +
    geom_histogram(alpha = 0.5, position = "identity", bins = 30) +
    labs(fill = "Anti-HTN med", x = "Propensity score", title = "Propensity score overlap") +
    theme_minimal()
)
dev.off()

png(file.path(outdir, "love_plot.png"), width = 850, height = 550)
print(
  ggplot(smd_tbl, aes(y = reorder(variable, abs(smd_before)))) +
    geom_point(aes(x = smd_before), size = 3) +
    geom_point(aes(x = smd_after), size = 3, shape = 17) +
    geom_vline(xintercept = c(-0.1, 0.1), linetype = "dashed") +
    labs(x = "Standardized mean difference", y = "", title = "Covariate balance before/after IPTW") +
    theme_minimal()
)
dev.off()

# Simple one-row forest plot for main weighted OR and AIPW RD.
main_or <- res %>% filter(term == "anti_htn_med") %>% mutate(method = "Survey + IPTW logistic OR")

if (nrow(main_or) != 1 || any(!is.finite(unlist(main_or[, c("estimate", "conf.low", "conf.high")])))) {
  stop("Main OR/CI for anti_htn_med is missing. Check weighted_logistic_model_results.csv and model convergence.")
}

aipw_plot <- data.frame(
  method = "AIPW risk difference",
  estimate = aipw_est,
  conf.low = aipw_est - 1.96 * aipw_se,
  conf.high = aipw_est + 1.96 * aipw_se
)
write.csv(main_or, file.path(outdir, "main_effect_weighted_or.csv"), row.names = FALSE)
write.csv(aipw_plot, file.path(outdir, "main_effect_aipw_rd.csv"), row.names = FALSE)

png(file.path(outdir, "forest_plot_weighted_or.png"), width = 850, height = 450)
print(
  ggplot(main_or, aes(x = method, y = estimate, ymin = conf.low, ymax = conf.high)) +
    geom_pointrange() +
    geom_hline(yintercept = 1, linetype = "dashed") +
    coord_flip() +
    labs(y = "Odds ratio for BP control <130/80", x = "", title = "Main weighted logistic estimate") +
    theme_minimal()
)
dev.off()

message("Done. Results saved to ", outdir)
message("Analytic cohort before complete-case filtering: ", nrow(ana))
message("Complete-case causal model cohort: ", nrow(ana_model))
message("Excluded for missing model covariates: ", nrow(ana) - nrow(ana_model))
