namespace template_html;

import std;

inline fn escape(s: const u8[:], out: u8[>..]&) {
    for c in s { if c == '&' { out.append("&amp;"); } else if c == '<' { out.append("&lt;"); }
        else if c == '>' { out.append("&gt;"); } else if c == 34 { out.append("&quot;"); }
        else if c == 39 { out.append("&#39;"); } else { out.push(c); } }
}
fn render_safe(source: const u8[:], names: const u8[:][:], values: const u8[:][:], limit: i64, out: u8[>..]&) -> bool {
    if contains(source, 60) || contains(source, 62) { return false; }
    if names.len != values.len || limit < 0 { return false; }
    var tmp = str(""); var i = 0;
    while i < source.len {
        let pos = find(source[i..], "{{");
        if pos < 0 { tmp.append(source[i..]); break; }
        tmp.append(source[i..i + pos]); i += pos + 2;
        let end = find(source[i..], "}}"); if end < 0 { return false; }
        let key = trim(source[i..i + end]); if key.len == 0 { return false; }
        for c in key { if !((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '.') { return false; } }
        var found = false; for j in names.len { if names[j] == key { escape(values[j], tmp); found = true; break; } }
        if !found { return false; }
        i += end + 2;
    }
    if tmp.len > limit { return false; }
    out.append(tmp); return true;
}
