namespace async_singleflight_core;
import std;

inline fn find_key(keys: const i64[16]&, active: const bool[16]&, cap: i64, key: i64) -> i64 {
    for i in cap {
        if active[(i) & 15] && keys[(i) & 15] == key { return i; }
    }
    return -1;
}

inline fn find_slot(active: const bool[16]&, cap: i64) -> i64 {
    for i in cap {
        if !active[(i) & 15] { return i; }
    }
    return -1;
}

inline fn find_key_or_slot(keys: const i64[16]&, active: const bool[16]&, cap: i64, key: i64, free_out: i64&) -> i64 {
    var free: i64 = -1;
    for i in cap {
        if active[(i) & 15] {
            if keys[(i) & 15] == key { return i; }
        } else if free < 0 {
            free = i;
        }
    }
    free_out = free;
    return -1;
}
