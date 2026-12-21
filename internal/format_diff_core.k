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
inline fn find_byte_from(s: const u8[:], start: i64, end: i64, target: u8) -> i64 {
    var i = start;
    while i < end {
        if s[i] == target {
            return i;
        }
        i += 1;
    }
    return -1;
}

inline fn find_end_hunk(s: const u8[:], start: i64, end: i64) -> i64 {
    var i = start;
    let lim = end - 3;
    while i <= lim {
        if s[i] == 32 && s[i + 1] == 64 && s[i + 2] == 64 {
            return i;
        }
        i += 1;
    }
    return -1;
}

inline fn append_u64_63(out: u8[..63]&, v: i64) {
    if v == 0 {
        out.push(48);
        return;
    }
    var buf: u8[20] = [0; 20];
    var n: i64 = 0;
    var x = v;
    while x > 0 {
        buf[n] = (48 + (x % 10)) as u8;
        x = x / 10;
        n += 1;
    }
    var i = n - 1;
    while i >= 0 {
        out.push(buf[i]);
        i -= 1;
    }
}

inline fn parse_range(tok: const u8[:]) -> i64, i64, bool {
    let n = tok.len;
    if n == 0 { return 0, 0, false; }
    var i: i64 = 0;
    var a: i64 = 0;
    var ad: i64 = 0;
    while i < n && tok[i] != 44 {
        let ch = tok[i];
        if ch < 48 || ch > 57 { return 0, 0, false; }
        a = a * 10 + (ch as i64 - 48);
        ad += 1;
        i += 1;
    }
    if ad == 0 { return 0, 0, false; }
    if i >= n {
        return a, 1, true;
    }
    i += 1;
    if i >= n { return 0, 0, false; }
    var b: i64 = 0;
    while i < n {
        let ch = tok[i];
        if ch < 48 || ch > 57 { return 0, 0, false; }
        b = b * 10 + (ch as i64 - 48);
        i += 1;
    }
    return a, b, true;
}
