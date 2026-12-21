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

inline fn read_hunk(src: const u8[:], out: DiffHunk&) -> i64 {
    let n = src.len;
    let nl = format_diff_core::find_byte_from(src, 0, n, 10);
    if nl < 4 || src[0] != 64 || src[1] != 64 || src[2] != 32 || src[3] != 45 {
        out.old_start = 0; out.old_count = 0; out.new_start = 0; out.new_count = 0; out.added = 0; out.deleted = 0;
        return 1;
    }
    let end_h = format_diff_core::find_end_hunk(src, 4, nl);
    if end_h <= 4 {
        out.old_start = 0; out.old_count = 0; out.new_start = 0; out.new_count = 0; out.added = 0; out.deleted = 0;
        return 1;
    }
    let sp = format_diff_core::find_byte_from(src, 4, end_h, 32);
    if sp < 0 || sp + 1 >= end_h || src[sp + 1] != 43 {
        out.old_start = 0; out.old_count = 0; out.new_start = 0; out.new_count = 0; out.added = 0; out.deleted = 0;
        return 1;
    }
    let old_st, old_cnt, ok_o = format_diff_core::parse_range(src[4..sp]);
    let new_st, new_cnt, ok_n = format_diff_core::parse_range(src[sp + 2..end_h]);
    if !ok_o || !ok_n {
        out.old_start = 0; out.old_count = 0; out.new_start = 0; out.new_count = 0; out.added = 0; out.deleted = 0;
        return 1;
    }
    var seen_old: i64 = 0;
    var seen_new: i64 = 0;
    var added:    i64 = 0;
    var deleted:  i64 = 0;
    var pos = nl + 1;
    while pos < n {
        let eol = format_diff_core::find_byte_from(src, pos, n, 10);
        let line_end = if eol < 0 { n } else { eol };
        let next_pos = if eol < 0 { n } else { eol + 1 };
        if line_end > pos {
            let ch = src[pos];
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
                out.old_start = 0; out.old_count = 0; out.new_start = 0; out.new_count = 0; out.added = 0; out.deleted = 0;
                return 2;
            }
        }
        pos = next_pos;
    }
    if seen_old != old_cnt || seen_new != new_cnt {
        out.old_start = 0; out.old_count = 0; out.new_start = 0; out.new_count = 0; out.added = 0; out.deleted = 0;
        return 3;
    }
    out.old_start = old_st;
    out.old_count = old_cnt;
    out.new_start = new_st;
    out.new_count = new_cnt;
    out.added = added;
    out.deleted = deleted;
    return 0;
}

inline fn format_hunk_header(h: DiffHunk, out: u8[..63]&) -> i64 {
    if h.old_start < 0 || h.old_count < 0 || h.new_start < 0 || h.new_count < 0 {
        out = "";
        return 1;
    }
    out = "@@ -";
    format_diff_core::append_u64_63(out, h.old_start);
    out.push(44);
    format_diff_core::append_u64_63(out, h.old_count);
    out.append(" +");
    format_diff_core::append_u64_63(out, h.new_start);
    out.push(44);
    format_diff_core::append_u64_63(out, h.new_count);
    out.append(" @@");
    return 0;
}

inline fn count_hunks(patch: const u8[:]) -> i64 {
    var cnt: i64 = 0;
    let n = patch.len;
    var pos: i64 = 0;
    while pos < n {
        let eol = format_diff_core::find_byte_from(patch, pos, n, 10);
        let line_end = if eol < 0 { n } else { eol };
        let next_pos = if eol < 0 { n } else { eol + 1 };
        if line_end - pos >= 4 && patch[pos] == 64 && patch[pos + 1] == 64 && patch[pos + 2] == 32 && patch[pos + 3] == 45 {
            cnt += 1;
        }
        pos = next_pos;
    }
    return cnt;
}

inline fn net_line_delta(h: DiffHunk) -> i64 {
    return h.added - h.deleted;
}
