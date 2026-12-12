# k-template-html

K 语言的上下文转义模板库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

只支持 HTML 文本节点中的变量替换。拒绝模板中的标签和缺失变量，不支持属性、脚本和 URL 上下文。

## 使用

```k
import template_html from "kense-labs/k-template-html@main";
```

[实际接口](template_html.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为8 种输入与 0 到 7 字节输出预算。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
