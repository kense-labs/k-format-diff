namespace format_diff_core;

import std;

fn parse_range(tok: const u8[:]) -> i64, i64, bool {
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
