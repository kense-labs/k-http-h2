# 有限域契约验证

- 实现提交 `36d6b870e3d9f07ace6eda727167e9d8695ae5b4`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 9113 HTTP/2 流复用与流控状态机：校验客户端奇数/服务端偶数递增流 ID、并发流上限及发送窗口溢出防护。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 3 个，为假的有 29 个。
- 输入边界为客户端/服务端奇偶校验、流 ID 单调递增、并发上限与 WINDOW_UPDATE 2^31-1 溢出边界。
- 契约文件 SHA-256 为 `1d0ea2c6b4cecf7ffc790b1d0793b8b15d3d00ec86a95eabe1c5c533949141be`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `stream_id <= conn.last_stream_id` 改为 `stream_id < conn.last_stream_id` 后，第 9 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
