namespace distributed_snapshot_core;

import std;

inline fn snap_crc(term: i64, index: i64, total: i64) -> i64 {
    return (term * 31 + index * 17 + total * 7) % 1009;
}
