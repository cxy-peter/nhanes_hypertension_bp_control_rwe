# 汇报中文版 - NHANES 高血压用药与血压控制 RWE 项目

## 一句话结论
本项目使用 NHANES 公开问卷和体检数据，比较当前使用降压药的高血压成人与未使用降压药者；经过复杂抽样和倾向评分调整后，用药与血压控制的关联统计上不确定。

## 为什么这个项目重要
这个项目展示 RWE 实习中非常核心的一整套流程：cohort construction、暴露和结局定义、缺失检查、Table 1/TFL-style 输出、平衡性诊断、weighted regression、敏感性分析和谨慎解释。

## 哪两组比较

| 组别 | 定义 | Complete-case 模型样本量 |
|---|---|---:|
| 用药者 | 当前使用降压药 | 1,474 |
| 未用药者 | 当前未使用降压药 | 140 |

## 分析流程
1. 下载 NHANES 公开 XPT 文件。
2. 通过 SEQN 合并 DEMO、BPX、BPQ、BMX、DIQ、SMQ、MCQ 模块。
3. 定义高血压队列、降压药暴露、血压控制结局和协变量。
4. 在 PS 和 outcome modeling 前先构建 complete-case 建模队列。
5. 估计 propensity score 和 IPTW。
6. 检查加权前后的 SMD。
7. 运行 survey-weighted IPTW logistic regression。
8. 运行 AIPW 风险差和 <140/90 阈值敏感性分析。

## 关键结果
- 分析队列：1,927 名成人。
- Complete-case 建模队列：1,614 名成人。
- 降压药使用者：1,474；未用药者：140。
- 最大绝对 SMD 从 1.18 改善至 0.24。
- BP control <130/80 主分析 OR：1.25，95% CI 0.63 至 2.49。
- AIPW 风险差：-2.7 个百分点，95% CI -13.4 至 8.0。

## 给医学/业务团队的解释
该项目应作为 RWE workflow 项目，而不是药物疗效证明。降压药使用与诊断历史、疾病严重程度和就医可及性强相关，因此即使结果为不确定，也能体现对真实世界数据中混杂问题的识别和处理能力。

## 可放简历的表达
整合 NHANES 人口学、问卷、体检、BMI、糖尿病、吸烟和疾病模块，研究降压药使用与血压控制；输出 cohort flow、balance diagnostics、survey-weighted IPTW GLM、AIPW RD 和敏感性分析。
