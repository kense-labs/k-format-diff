namespace format_diff;

import std;
import .internal.format_diff_core;

struct DiffHunk {
    old_start: i64 = 0,
    old_count: i64 = 0,
    new_start: i64 = 0,
    new_count: i64 = 0,
    added:     i64 = 0,
    deleted:   i64 = 0,
}

inline fn diff_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_hunk_header"; }
    if rc == 2 { return "invalid_line_prefix"; }
    return "hunk_line_count_mismatch";
}

fn read_hunk(src: const u8[:], out: DiffHunk&) -> i64 {
    out = DiffHunk { .. };
    let hdr, body, ok_nl = split_once(src, '\n');
    if !ok_nl || !starts_with(hdr, "@@ -") {
        return 1;
    }
    let end_h = format_diff_core::_k_find(format_diff_core::_k_sub(hdr, 4, hdr.len), " @@");
    if end_h <= 0 {
        return 1;
    }
    let ranges = format_diff_core::_k_sub(hdr, 4, 4 + end_h);
    let old_s, plus_new, ok_sp = split_once(ranges, ' ');
    if !ok_sp || !starts_with(plus_new, "+") {
        return 1;
    }
    let old_st, old_cnt, ok_o = format_diff_core::parse_range(old_s);
    let new_st, new_cnt, ok_n = format_diff_core::parse_range(format_diff_core::_k_sub(plus_new, 1, plus_new.len));
    if !ok_o || !ok_n {
        return 1;
    }
    var seen_old: i64 = 0;
    var seen_new: i64 = 0;
    var added:    i64 = 0;
    var deleted:  i64 = 0;
    for raw in split(body, '\n') {
        if raw.len == 0 {
            continue;
        }
        let ch = raw[0];
        if ch == 32 {
            seen_old += 1;
            seen_new += 1;
        } else if ch == 45 {
            seen_old += 1;
            deleted += 1;
        } else if ch == 43 {
            seen_new += 1;
            added += 1;
        } else {
            return 2;
        }
    }
    if seen_old != old_cnt || seen_new != new_cnt {
        return 3;
    }
    out = DiffHunk {
        old_start: old_st,
        old_count: old_cnt,
        new_start: new_st,
        new_count: new_cnt,
        added:     added,
        deleted:   deleted,
    };
    return 0;
}
