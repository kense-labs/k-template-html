import std;
import template_html from "..";

fn main() {
    var out: u8[>..] = [];
    assert(template_html::render_safe("x={{ a }}", ["a"], ["<&\"'"], 64, out) && out[..] == "x=&lt;&amp;&quot;&#39;");
    assert(!template_html::render_safe("{{oops", ["a"], [""], 20, out) && out[..] == "x=&lt;&amp;&quot;&#39;");
    assert(!template_html::render_safe("<script>{{a}}</script>", ["a"], ["x"], 64, out));

    // Context-aware HTML rendering
    var html: u8[>..] = [];
    assert(template_html::render_html("<a href=\"{{url}}\" title=\"{{t}}\">{{body}}</a>", ["url", "t", "body"], ["https://k.dev", "a=b", "<b>"], 128, html));
    assert(html[..] == "<a href=\"https://k.dev\" title=\"a&#61;b\">&lt;b&gt;</a>");
    var bad: u8[>..] = [];
    assert(!template_html::render_html("<a href=\"{{url}}\">x</a>", ["url"], ["javascript:alert(1)"], 128, bad) && bad.len == 0);

    // URL safety & JS string escaping
    assert(template_html::is_safe_url("https://example.com"));
    assert(template_html::is_safe_url("/relative/path"));
    assert(!template_html::is_safe_url("javascript:void(0)"));
    assert(!template_html::is_safe_url("DATA:text/html,hi"));
    var js: u8[>..] = [];
    template_html::escape_js_string("a\"<b\n", js);
    assert(js[..] == "a\\\"\\u003cb\\n");
    var attr: u8[>..] = [];
    template_html::escape_attr("x=`1`", attr);
    assert(attr[..] == "x&#61;&#96;1&#96;");
    print("E2E OK");
}
