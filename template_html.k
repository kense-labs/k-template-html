namespace template_html;

import std;

inline fn is_key_char(c: u8) -> bool {
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '.';
}

inline fn is_valid_key(key: const u8[:]) -> bool {
    if key.len == 0 { return false; }
    for i in key.len {
        if !is_key_char(key[i]) { return false; }
    }
    return true;
}

inline fn trim_ascii(s: const u8[:]) -> const u8[:] {
    var lo: i64 = 0;
    var hi: i64 = s.len;
    while lo < hi && (s[lo] == ' ' || s[lo] == '\t' || s[lo] == '\r' || s[lo] == '\n') { lo += 1; }
    while hi > lo && (s[hi - 1] == ' ' || s[hi - 1] == '\t' || s[hi - 1] == '\r' || s[hi - 1] == '\n') { hi -= 1; }
    return s[lo..hi];
}

inline fn find_open(s: const u8[:], from: i64) -> i64 {
    var i = from;
    let n = s.len - 1;
    while i < n {
        if s[i] == '{' && s[i + 1] == '{' { return i; }
        i += 1;
    }
    return -1;
}

inline fn find_close(s: const u8[:], from: i64) -> i64 {
    var i = from;
    let n = s.len - 1;
    while i < n {
        if s[i] == '}' && s[i + 1] == '}' { return i; }
        i += 1;
    }
    return -1;
}

inline fn lookup_var(key: const u8[:], names: const u8[:][:]) -> i64 {
    for j in names.len {
        if names[j] == key { return j; }
    }
    return -1;
}

inline fn escape(s: const u8[:], out: u8[>..]&) {
    var start: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c <= '>' && (c == '&' || c == '<' || c == '>' || c == 34 || c == 39) {
            if i > start { out.append(s[start..i]); }
            if c == '&' { out.append("&amp;"); }
            else if c == '<' { out.append("&lt;"); }
            else if c == '>' { out.append("&gt;"); }
            else if c == 34 { out.append("&quot;"); }
            else { out.append("&#39;"); }
            start = i + 1;
        }
    }
    if start < s.len { out.append(s[start..s.len]); }
}

inline fn escape_attr(s: const u8[:], out: u8[>..]&) {
    var start: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c == '&' || c == '<' || c == '>' || c == 34 || c == 39 || c == 96 || c == '=' || c == '\n' || c == '\r' {
            if i > start { out.append(s[start..i]); }
            if c == '&' { out.append("&amp;"); }
            else if c == '<' { out.append("&lt;"); }
            else if c == '>' { out.append("&gt;"); }
            else if c == 34 { out.append("&quot;"); }
            else if c == 39 { out.append("&#39;"); }
            else if c == 96 { out.append("&#96;"); }
            else if c == '=' { out.append("&#61;"); }
            else if c == '\n' { out.append("&#10;"); }
            else { out.append("&#13;"); }
            start = i + 1;
        }
    }
    if start < s.len { out.append(s[start..s.len]); }
}

inline fn escape_js_string(s: const u8[:], out: u8[>..]&) {
    var start: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c == '\\' || c == 34 || c == 39 || c == '<' || c == '>' || c == '&' || c == '\n' || c == '\r' {
            if i > start { out.append(s[start..i]); }
            if c == '\\' { out.append("\\\\"); }
            else if c == 34 { out.append("\\\""); }
            else if c == 39 { out.append("\\x27"); }
            else if c == '<' { out.append("\\u003c"); }
            else if c == '>' { out.append("\\u003e"); }
            else if c == '&' { out.append("\\u0026"); }
            else if c == '\n' { out.append("\\n"); }
            else { out.append("\\r"); }
            start = i + 1;
        }
    }
    if start < s.len { out.append(s[start..s.len]); }
}

inline fn to_lower_ascii(c: u8) -> u8 {
    return if c >= 'A' && c <= 'Z' { c + 32 } else { c };
}

inline fn starts_with_ci(s: const u8[:], prefix: const u8[:]) -> bool {
    if s.len < prefix.len { return false; }
    for i in prefix.len {
        if to_lower_ascii(s[i]) != prefix[i] { return false; }
    }
    return true;
}

inline fn is_safe_url(url: const u8[:]) -> bool {
    let t = trim_ascii(url);
    if t.len == 0 { return true; }
    if t[0] == '/' || t[0] == '#' || t[0] == '?' { return true; }
    if starts_with_ci(t, "http://") || starts_with_ci(t, "https://") || starts_with_ci(t, "mailto:") {
        return true;
    }
    for i in t.len {
        let c = t[i];
        if c == ':' { return false; }
        if c == '/' || c == '?' || c == '#' { return true; }
    }
    return true;
}

inline fn render_safe(source: const u8[:], names: const u8[:][:], values: const u8[:][:], limit: i64, out: u8[>..]&) -> bool {
    if names.len != values.len || limit < 0 { return false; }
    for k in source.len {
        let c = source[k];
        if c == '<' || c == '>' { return false; }
    }
    let orig_len = out.len;
    var i: i64 = 0;
    while i < source.len {
        let pos = find_open(source, i);
        if pos < 0 {
            if (out.len - orig_len) + (source.len - i) > limit {
                out.resize(orig_len);
                return false;
            }
            out.append(source[i..source.len]);
            break;
        }
        if pos > i {
            if (out.len - orig_len) + (pos - i) > limit {
                out.resize(orig_len);
                return false;
            }
            out.append(source[i..pos]);
        }
        let tag_start = pos + 2;
        let end = find_close(source, tag_start);
        if end < 0 { out.resize(orig_len); return false; }
        let key = trim_ascii(source[tag_start..end]);
        if !is_valid_key(key) { out.resize(orig_len); return false; }
        let idx = lookup_var(key, names);
        if idx < 0 { out.resize(orig_len); return false; }
        escape(values[idx], out);
        if out.len - orig_len > limit { out.resize(orig_len); return false; }
        i = end + 2;
    }
    if out.len - orig_len > limit {
        out.resize(orig_len);
        return false;
    }
    return true;
}

inline fn ends_with_url_attr(prefix: const u8[:]) -> bool {
    let t = trim_ascii(prefix);
    if t.len < 6 { return false; }
    let q = t[t.len - 1];
    if q != 34 && q != 39 { return false; }
    let before_q = trim_ascii(t[0..t.len - 1]);
    if before_q.len < 4 || before_q[before_q.len - 1] != '=' { return false; }
    let name_part = trim_ascii(before_q[0..before_q.len - 1]);
    if name_part.len >= 4 {
        let tail4 = name_part[name_part.len - 4..name_part.len];
        if starts_with_ci(tail4, "href") { return true; }
    }
    if name_part.len >= 3 {
        let tail3 = name_part[name_part.len - 3..name_part.len];
        if starts_with_ci(tail3, "src") { return true; }
    }
    return false;
}

inline fn render_html(source: const u8[:], names: const u8[:][:], values: const u8[:][:], limit: i64, out: u8[>..]&) -> bool {
    if names.len != values.len || limit < 0 { return false; }
    let orig_len = out.len;
    var i: i64 = 0;
    var in_tag = false;
    var quote: u8 = 0;
    while i < source.len {
        let pos = find_open(source, i);
        let seg_end = if pos < 0 { source.len } else { pos };
        if seg_end > i {
            if (out.len - orig_len) + (seg_end - i) > limit {
                out.resize(orig_len);
                return false;
            }
            for k in i..seg_end {
                let c = source[k];
                if !in_tag {
                    if c == '<' { in_tag = true; quote = 0; }
                } else if quote != 0 {
                    if c == quote { quote = 0; }
                } else if c == 34 || c == 39 {
                    quote = c;
                } else if c == '>' {
                    in_tag = false;
                }
            }
            out.append(source[i..seg_end]);
        }
        if pos < 0 { break; }
        let tag_start = pos + 2;
        let end = find_close(source, tag_start);
        if end < 0 { out.resize(orig_len); return false; }
        let key = trim_ascii(source[tag_start..end]);
        if !is_valid_key(key) { out.resize(orig_len); return false; }
        let idx = lookup_var(key, names);
        if idx < 0 { out.resize(orig_len); return false; }
        if in_tag && quote != 0 {
            if ends_with_url_attr(source[0..pos]) {
                if !is_safe_url(values[idx]) {
                    out.resize(orig_len);
                    return false;
                }
            }
            escape_attr(values[idx], out);
        } else {
            escape(values[idx], out);
        }
        if out.len - orig_len > limit {
            out.resize(orig_len);
            return false;
        }
        i = end + 2;
    }
    if out.len - orig_len > limit {
        out.resize(orig_len);
        return false;
    }
    return true;
}
