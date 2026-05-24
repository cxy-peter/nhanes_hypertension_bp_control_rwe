# 学术中文版报告 - NHANES 高血压用药与血压控制 RWE 分析

## 题目
美国成人当前降压药使用与血压控制：基于 NHANES 2017-2018 的复杂抽样真实世界分析

## 摘要
本 portfolio 项目使用 NHANES 2017-2018 公开问卷和体检数据，评估高血压或疑似高血压成人中，当前降压药使用与血压控制之间的关联。暴露组定义为基于 NHANES 血压问卷信息的当前降压药使用者，对照组为当前未使用降压药者。项目整合了人口学、血压体检、血压问卷、BMI、糖尿病、吸烟和既往疾病模块。分析队列包括 1,927 名成人，complete-case 建模队列包括 1,614 人，其中 1,474 人为用药者，140 人为未用药者。主分析中，survey-weighted IPTW logistic regression 估计用药者相较未用药者达到 BP control <130/80 的 OR 为 1.25，95% CI 为 0.63 至 2.49。AIPW 风险差为 -2.7 个百分点，95% CI 为 -13.4 至 8.0。加权后协变量平衡改善，最大绝对 SMD 从 1.18 降至 0.24。由于 NHANES 是横断面数据且治疗不是随机分配，结果应解释为观察性关联，而不是药物疗效证明。

## 研究问题
在 NHANES 2017-2018 中的高血压或疑似高血压成人中，当前降压药使用是否与血压控制相关？在控制可观测基线差异后，这一关联是否仍然存在？

## 暴露组与对照组

| 组别 | 定义 |
|---|---|
| 暴露组 | 基于 NHANES 问卷定义的当前降压药使用者 |
| 对照组 | 当前未使用降压药者 |
| 主要结局 | BP control <130/80 |
| 敏感性结局 | BP control <140/90 |

## 数据来源
NHANES 是美国公开健康调查数据，包含问卷、体检和实验室模块。本项目使用 2017-2018 cycle，并通过 `SEQN` 合并多个模块。仓库不保存原始 XPT 文件，因为 R Markdown notebook 和下载脚本可以从 CDC 公开端点自动下载。

## 方法
1. 下载 NHANES 人口学、体检、问卷、BMI、糖尿病、吸烟和疾病模块 XPT 文件。
2. 通过 `SEQN` 合并模块。
3. 根据血压体检读数计算平均 SBP/DBP。
4. 定义高血压或疑似高血压队列。
5. 定义降压药暴露、血压控制结局和基线协变量。
6. 在建模前先构建 complete-case cohort。
7. 估计 propensity score 和 IPTW。
8. 用 SMD 评估加权前后的协变量平衡。
9. 拟合复杂抽样 weighted logistic regression。
10. 使用 AIPW 风险差作为补充敏感性分析。

最终代码在 propensity-score estimation、weighting、survey GLM 和 AIPW 之前先构建同一批 complete-case 建模样本。早期版本如果在不同步骤使用不同样本行，可能导致 prediction length mismatch，或者使平衡性诊断与最终模型不一致。

## 结果

| 指标 | 结果 |
|---|---:|
| 分析队列 | 1,927 |
| Complete-case 建模队列 | 1,614 |
| 降压药使用者 | 1,474 |
| 未用药者 | 140 |
| 用药比例 | 91.3% |
| 因协变量缺失排除 | 313 |
| 加权前最大绝对 SMD | 1.18 |
| 加权后最大绝对 SMD | 0.24 |
| SMD 降低比例 | 79% |
| BP control <130/80 的 survey-weighted IPTW OR | 1.25 |
| 95% CI | 0.63 至 2.49 |
| AIPW 风险差 | -2.7 个百分点 |
| 95% CI | -13.4 至 8.0 个百分点 |

## 解释
调整后关联不确定。这个结果是合理的，因为横断面调查中的用药状态往往同时反映基础高血压严重程度、既往诊断、就医可及性和治疗适应证。该项目的价值不在于证明降压药疗效，而在于展示 RWE 数据分析流程：cohort construction、exposure/outcome definition、complex survey analysis、balance diagnostics、TFL-style output 和谨慎的观察性研究解释。

## 局限性
- NHANES 是横断面数据，时间顺序有限。
- 用药状态不是随机分配，可能反映更重的基础病情。
- 未用药对照组样本量较小。
- 仍可能存在残余混杂和自报误差。
- survey weighting 与 propensity weighting 结合需要谨慎解释。

## 可复现性
运行 `notebooks/03_nhanes_hypertension_pipeline.Rmd` 或 `code/nhanes_hypertension_pipeline.R`。公开 NHANES XPT 原始文件可由脚本自动下载。
