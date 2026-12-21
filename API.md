# 上下文转义模板接口草案

建议导入名为 `template_html`。以下为讨论用伪签名，未承诺 K ABI。

```text
escape(s: const u8[:], out: u8[>..]&)
escape_attr(s: const u8[:], out: u8[>..]&)
escape_js_string(s: const u8[:], out: u8[>..]&)
is_safe_url(url: const u8[:]) -> bool
render_safe(source: const u8[:], names: const u8[:][:], values: const u8[:][:], limit: i64, out: u8[>..]&) -> bool
render_html(source: const u8[:], names: const u8[:][:], values: const u8[:][:], limit: i64, out: u8[>..]&) -> bool
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模板源与变量表，首个夹具使用「为上下文转义模板构造最小有效模板源与变量表，调用 render_safe。对照组覆盖空变量、嵌套列表和带引号数据」 |
| 成功 | 返回渲染结果及诊断，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。递归超过预算时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
