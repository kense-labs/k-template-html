import std;
import template_html from "..";

fn main() {
    var out: u8[>..] = []; assert(template_html::render_safe("x={{ a }}", ["a"], ["<&\"'"], 64, out) && out[..] == "x=&lt;&amp;&quot;&#39;");
    assert(!template_html::render_safe("{{oops", ["a"], [""], 20, out) && out[..] == "x=&lt;&amp;&quot;&#39;");
    assert(!template_html::render_safe("<script>{{a}}</script>", ["a"], ["x"], 64, out));
    print("E2E OK");
}
