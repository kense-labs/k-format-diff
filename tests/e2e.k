import std;
import format_diff from "..";

fn main() {
    var h = format_diff::DiffHunk { .. };
    let patch = "@@ -1,2 +1,3 @@\n ctx\n-old\n+new1\n+new2";
    assert(format_diff::read_hunk(patch, h) == 0);
    assert(h.old_count == 2 && h.new_count == 3 && h.deleted == 1 && h.added == 2);

    // Count mismatch rejected
    let bad = "@@ -1,2 +1,4 @@\n ctx\n-old\n+new1";
    let rc_b = format_diff::read_hunk(bad, h);
    assert(rc_b == 3 && format_diff::diff_diagnostic(rc_b) == "hunk_line_count_mismatch");

    // Malformed headers, implicit 1-line ranges, blank trailing line
    assert(format_diff::read_hunk("bad", h) == 1);
    assert(format_diff::read_hunk("@@ -1,1 +1,1\n", h) == 1);
    assert(format_diff::read_hunk("@@ -1,1 1,1 @@\n", h) == 1);
    assert(format_diff::read_hunk("@@ -x +1 @@\n", h) == 1);
    assert(format_diff::read_hunk("@@ -1 +1 @@\n\n ctx\n", h) == 0 && h.old_count == 1 && h.new_count == 1);
    print("E2E OK");
}
