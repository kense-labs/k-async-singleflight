namespace async_singleflight_core;
import std;

fn find_key(keys: i64[16], active: bool[16], cap: i64, key: i64) -> i64 {
    for i in cap {
        if active[i] && keys[i] == key { return i; }
    }
    return -1;
}

fn find_slot(active: bool[16], cap: i64) -> i64 {
    for i in cap {
        if !active[i] { return i; }
    }
    return -1;
}
