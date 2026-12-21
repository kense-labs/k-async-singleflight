# 有限域契约验证

- 实现提交 `f8669e9de4bfb4eb579858d92fce9d849e431581`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为同键并发请求合并器(singleflight)，首个请求者成为执行领导者，同键并发到达者自动合并为等待者，完成后释放槽位。
- [独立判据及枚举](model.k) 生成 8 个观察值，期望为真的有 4 个，为假的有 4 个。
- 输入边界为容量 1..2 下对相同键与不同键发起并发加入，核对首槽(slot 0)合并、等待计数与满表拒绝。
- 契约文件 SHA-256 为 `bc9eb337ab84d945abc43f9849f3442e0ca6c48f4c2ba14b7327f1651c3abe95`。

## 结果

```text
states: 15 generated, 8 distinct, 0 left on queue, depth 2
actions (times enabled): Done=7 Evaluate=7
VERDICT: PASS
states: 17 generated, 9 distinct, 0 left on queue, depth 2
actions (times enabled): Done=8 Evaluate=8
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if idx >= 0` 改为 `if idx > 0` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
