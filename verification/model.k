import std;
import format_diff from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for decl_old in 1..3 {
        for decl_new in 1..3 {
            for body_mode in 4 {
                for bad_pfx in 2 {
                    // body_mode: 0=(1ctx), 1=(1ctx,1add), 2=(1ctx,1del), 3=(1del,1add)
                    var s = str("@@ -1,");
                    s.push((48 + decl_old) as! u8);
                    s.append(" +1,");
                    s.push((48 + decl_new) as! u8);
                    s.append(" @@\n");
                    var real_old: i64 = 0;
                    var real_new: i64 = 0;
                    if bad_pfx == 1 {
                        s.append("?bad");
                    } else if body_mode == 0 {
                        s.append(" a");
                        real_old = 1; real_new = 1;
                    } else if body_mode == 1 {
                        s.append(" a\n+b");
                        real_old = 1; real_new = 2;
                    } else if body_mode == 2 {
                        s.append(" a\n-b");
                        real_old = 2; real_new = 1;
                    } else {
                        s.append("-a\n+b");
                        real_old = 1; real_new = 1;
                    }
                    let expected = bad_pfx == 0 && decl_old == real_old && decl_new == real_new;
                    var h = format_diff::DiffHunk { .. };
                    let rc = format_diff::read_hunk(s[..], h);
                    let actual = rc == 0;
                    let post = if expected {
                        h.old_count == decl_old && h.new_count == decl_new
                    } else {
                        h.old_count == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }

    let h2 = format_diff::DiffHunk { old_start: 1, old_count: 2, new_start: 1, new_count: 3, added: 2, deleted: 1 };
    var hdr: u8[..63] = "";
    let rcf = format_diff::format_hunk_header(h2, hdr);
    let cnt = format_diff::count_hunks("@@ -1,1 +1,1 @@\n a\n@@ -2,1 +2,1 @@\n b\n");
    law(idx, true, rcf == 0, hdr[..] == "@@ -1,2 +1,3 @@" && format_diff::net_line_delta(h2) == 1 && cnt == 2);
}
