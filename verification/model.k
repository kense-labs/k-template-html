import std;
import template_html from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let inputs = ["", "<", "&", "a", "'", "\"", "ab", ">"]; let want = ["", "&lt;", "&amp;", "a", "&#39;", "&quot;", "ab", "&gt;"];
    for i in 64 { var out = str("="); let j = i % 8; let ok = template_html::render_safe("{{x}}", ["x"], [inputs[j]], i / 8, out);
        law(i, i / 8 >= want[j].len, ok, if ok { out[1..] == want[j] } else { out[..] == "=" }); }
}
