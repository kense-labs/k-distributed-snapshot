# 有限域契约验证

- 实现提交 `6944d2d21ba5f4f7c6ea2eb75391bc080cae5c25`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为分块状态快照原子安装器，校验快照任期/索引单调递增、块序号连续及完整性校验和，末块验证通过后才安装生效。
- [独立判据及枚举](model.k) 生成 16 个观察值，期望为真的有 2 个，为假的有 14 个。
- 输入边界为任期单调 0..1、块序连续 0..1、校验和有效 0..1 与总块数 1..2 共 24 组快照加载。
- 契约文件 SHA-256 为 `1d938470d26e75ad6b78ab5e2e3ef7ea4f0c390c4d02e16561aeeda674e319ef`。

## 结果

```text
states: 31 generated, 16 distinct, 0 left on queue, depth 2
actions (times enabled): Done=15 Evaluate=15
VERDICT: PASS
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if st.received_chunks == total_chunks {` 改为 `    if st.received_chunks >= 1 {` 后，第 10 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
