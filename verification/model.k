import std;
import template_html from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let inputs = ["", "<", "&", "a", "'", "\"", "ab", ">"];
    let want = ["", "&lt;", "&amp;", "a", "&#39;", "&quot;", "ab", "&gt;"];
    for i in 64 {
        var out = str("=");
        let j = i % 8;
        let ok = template_html::render_safe("{{x}}", ["x"], [inputs[j]], i / 8, out);
        law(i, i / 8 >= want[j].len, ok, if ok { out[1..] == want[j] } else { out[..] == "=" });
    }
    var h = str("");
    let hok = template_html::render_html("<a href=\"{{u}}\">{{b}}</a>", ["u", "b"], ["https://k.dev", "<x>"], 64, h);
    law(64, true, hok, h[..] == "<a href=\"https://k.dev\">&lt;x&gt;</a>");
    var bad = str("");
    let bok = template_html::render_html("<a href=\"{{u}}\">x</a>", ["u"], ["javascript:1"], 64, bad);
    law(65, false, bok, bad.len == 0 && !template_html::is_safe_url("javascript:1") && template_html::is_safe_url("/ok"));
    var js = str("");
    template_html::escape_js_string("a<b\n", js);
    var attr = str("");
    template_html::escape_attr("a=b", attr);
    law(66, true, js[..] == "a\\u003cb\\n", attr[..] == "a&#61;b");
}
