import std;
import distributed_snapshot from "..";

fn main() {
    var st = distributed_snapshot::SnapReceiver { installed_term: 1, installed_idx: 10, received_chunks: 0 };
    let crc = distributed_snapshot::expected_crc(2, 20, 2);
    let r1 = distributed_snapshot::load_snapshot(st, 2, 20, 0, 2, crc);
    assert(r1.ok && !r1.installed && st.installed_idx == 10 && st.received_chunks == 1);
    let r2 = distributed_snapshot::load_snapshot(st, 2, 20, 1, 2, crc);
    assert(r2.ok && r2.installed && st.installed_term == 2 && st.installed_idx == 20);

    let bad = distributed_snapshot::load_snapshot(st, 1, 5, 0, 1, crc);
    assert(!bad.ok && bad.rc == 1);
    assert(distributed_snapshot::snapshot_diagnostic(bad.rc) == "stale snapshot term or index");
    // diagnostic coverage
    assert(distributed_snapshot::snapshot_diagnostic(0) == "ok");
    assert(distributed_snapshot::snapshot_diagnostic(1) == "stale snapshot term or index");
    assert(distributed_snapshot::snapshot_diagnostic(2) == "non-contiguous snapshot chunk index");
    assert(distributed_snapshot::snapshot_diagnostic(99) == "corrupted snapshot checksum");
    assert(distributed_snapshot::snapshot_diagnostic(-1) == "corrupted snapshot checksum");
    // edge coverage
    let crc3 = distributed_snapshot::expected_crc(3, 30, 2);
    let e_gap = distributed_snapshot::load_snapshot(st, 3, 30, 1, 2, crc3);
    assert(!e_gap.ok && e_gap.rc == 2);
    let e_crc = distributed_snapshot::load_snapshot(st, 3, 30, 0, 2, crc3 + 1);
    assert(!e_crc.ok && e_crc.rc == 3);
    print("E2E OK");
}
