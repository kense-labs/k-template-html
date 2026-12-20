# k-template-html

K0362 · 上下文转义模板 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

只支持 HTML 文本节点中的变量替换。拒绝模板中的标签和缺失变量，不支持属性、脚本和 URL 上下文。

## 架构与安装

公开接口与实现位于 [`template_html.k`](template_html.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import template_html;`：

```sh
k add kense-labs/k-template-html --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](template_html.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：8 种输入与 0 到 7 字节输出预算。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
