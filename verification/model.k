import std;
import distributed_snapshot from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for term in 1..3 {
        for cno in 0..2 {
            for total in 1..3 {
                for bad_c in 0..2 {
                    var st = distributed_snapshot::SnapReceiver { installed_term: 2, installed_idx: 5, received_chunks: 0 };
                    let crc = distributed_snapshot::expected_crc(term, 10, total) + bad_c;
                    let exp = term >= 2 && cno == 0 && bad_c == 0;
                    let winst = exp && total == 1;
                    let r = distributed_snapshot::load_snapshot(st, term, 10, cno, total, crc);
                    let post = if exp {
                        r.rc == 0 && r.installed == winst && st.installed_idx == (if winst { 10 } else { 5 })
                    } else {
                        r.rc > 0 && !r.installed && st.installed_idx == 5
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
