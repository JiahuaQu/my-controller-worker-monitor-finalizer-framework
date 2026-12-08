# Reuse guide / 未来项目使用指南

核心思想：将科学计算与任务调度、监测、结果登记分离。每个任务独立运行，失败可追溯，成功可验证，不擅自改变科学数据。

## 新项目实施步骤
1. 定义独立任务单位（library、sample、slide、patient 或 model seed）；明确跨任务依赖，不能将联合分析随意拆开。
2. 建立 master manifest，记录稳定唯一 ID、输入路径、纳入状态、预期输出、版本与数据来源。保留原始清单。
3. 修改 Worker：明确科学参数、输入检查、失败条件、输出格式和验证规则。同步修改 common.R 的 validate_payload；多文件输出需增加完成标记及全部文件验证。
4. 修改 Controller：配置资源、超时、路径和任务选择；保留独立进程、锁、逐任务日志及增量 summary。扩展 fingerprint 到参考模型、辅助代码、环境和参数。
5. Monitor 只读；在独立 session 查看进度与失败原因，不删除锁或修改结果。
6. 先测试一个正常任务、一个故意失败任务、失败后继续、重复运行、输入改变、输出损坏、锁冲突和中断恢复。通过后再扩大规模。
7. Finalizer 在生产运行停止后验证成功结果并发布新 master snapshot，失败保留待处理；不要覆盖旧记录。

## Applications
| Project | Worker unit | Validation |
|---|---|---|
| scRNA-seq QC | library | retained cells, counts, QC metrics |
| Cell annotation | library | cell IDs, labels, sidecar rows |
| TCR matching | library | barcode mapping, clonotype identity |
| Foundation model inference | dataset | embedding shape, finite values, model version |
| Spatial analysis | slide/FOV | cell IDs, coordinates, segmentation provenance |
| cNMF | independent seed/rank | convergence and factor dimensions; aggregate jointly as required |

## Prompt for future projects
Design a manifest-driven Controller–Worker–Monitor–Finalizer workflow. First specify task independence, input/output contract, scientific validation, provenance, resource limits, failure isolation, cache invalidation, atomic publication and test plan. Keep monitoring read-only and finalization separate. Adapt the worker and validators to the scientific question. Do not silently remove cells or alter raw data. Distinguish implemented and proposed features.

## Limitations
The starter is a demonstration, not a validated production package. Serial process execution is intentional. No automatic retries, scheduler submission, distributed lock lease, multi-artifact transaction or full environment fingerprint. The included CI smoke test must be run before claiming runtime validation.
