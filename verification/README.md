# 有限域契约验证

- 实现提交 `6728cac50f91c89abaac9b3de354e75ec0407536`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为只支持 HTML 文本节点中的变量替换。拒绝模板中的标签和缺失变量，不支持属性、脚本和 URL 上下文。
- [独立判据及枚举](model.k) 生成 67 个观察值，期望为真的有 39 个，为假的有 28 个。
- 输入边界为8 种输入与 0 到 7 字节输出预算。
- 契约文件 SHA-256 为 `c7fe438ee124fd5a1942653021a7b4ca1b3d2969222e99c660064c7c4ebfbceb`。

## 结果

```text
states: 133 generated, 67 distinct, 0 left on queue, depth 2
actions (times enabled): Done=66 Evaluate=66
VERDICT: PASS
states: 135 generated, 68 distinct, 0 left on queue, depth 2
actions (times enabled): Done=67 Evaluate=67
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if out.len - orig_len > limit { out.resize(orig_len); return false; }` 改为 `if out.len - orig_len >= limit { out.resize(orig_len); return false; }` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
