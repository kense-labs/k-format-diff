namespace format_diff_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn _k_find(s: const u8[:], n: const u8[:]) -> i64 {
    if n.len == 0 { return 0; }
    var i: i64 = 0;
    while i + n.len <= s.len {
        var ok = true;
        for j in n.len { if _k_at(s[..], i + j) != _k_at(n[..], j) { ok = false; break; } }
        if ok { return i; }
        i += 1;
    }
    return -1;
}
inline fn parse_range(tok: const u8[:]) -> i64, i64, bool {
    let a_s, b_s, has_c = split_once(tok, ',');
    var a: i64 = 0;
    if a_s.len == 0 { return 0, 0, false; }
    for i in a_s.len {
        if a_s[i] < 48 || a_s[i] > 57 { return 0, 0, false; }
        a = a * 10 + (a_s[i] as i64 - 48);
    }
    if !has_c {
        return a, 1, true;
    }
    if b_s.len == 0 { return 0, 0, false; }
    var b: i64 = 0;
    for i in b_s.len {
        if b_s[i] < 48 || b_s[i] > 57 { return 0, 0, false; }
        b = b * 10 + (b_s[i] as i64 - 48);
    }
    return a, b, true;
}
