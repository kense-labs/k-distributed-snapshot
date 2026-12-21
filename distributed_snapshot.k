namespace distributed_snapshot;

import std;
import .internal.distributed_snapshot_core;

struct SnapReceiver {
    installed_term:  i64 = 1,
    installed_idx:   i64 = 0,
    received_chunks: i64 = 0,
}

struct SnapReply {
    ok:        bool = false,
    rc:        i64  = 0,
    installed: bool = false,
    received:  i64  = 0,
}

inline fn snapshot_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "stale snapshot term or index"; }
    if rc == 2 { return "non-contiguous snapshot chunk index"; }
    return "corrupted snapshot checksum";
}

inline fn expected_crc(term: i64, idx: i64, total: i64) -> i64 {
    return distributed_snapshot_core::snap_crc(term, idx, total);
}

inline fn load_snapshot(st: SnapReceiver&, term: i64, snap_idx: i64, chunk_no: i64, total_chunks: i64, crc: i64) -> SnapReply {
    if total_chunks <= 0 || term < st.installed_term || (term == st.installed_term && snap_idx <= st.installed_idx) {
        return SnapReply { ok: false, rc: 1, installed: false, received: st.received_chunks };
    }
    if chunk_no != st.received_chunks {
        return SnapReply { ok: false, rc: 2, installed: false, received: st.received_chunks };
    }
    if crc != distributed_snapshot_core::snap_crc(term, snap_idx, total_chunks) {
        return SnapReply { ok: false, rc: 3, installed: false, received: st.received_chunks };
    }
    st.received_chunks += 1;
    if st.received_chunks == total_chunks {
        st.installed_term = term;
        st.installed_idx = snap_idx;
        st.received_chunks = 0;
        return SnapReply { ok: true, rc: 0, installed: true, received: total_chunks };
    }
    return SnapReply { ok: true, rc: 0, installed: false, received: st.received_chunks };
}
