namespace async_singleflight;
import std;
import .internal.async_singleflight_core;

struct FlightJoin {
    slot:      i64  = -1,
    is_leader: bool = false,
    waiters:   i64  = 0,
}

struct SingleFlight {
    cap:       i64      = 8,
    in_flight: i64      = 0,
    keys:      i64[16]  = [0; 16],
    waiters:   i64[16]  = [0; 16],
    active:    bool[16] = [false; 16],
}

inline fn singleflight_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid key or capacity"; }
    return "singleflight table full";
}

inline fn join_request(sf: SingleFlight&, key: i64, out: FlightJoin&) -> i64 {
    out = FlightJoin { .. };
    if key <= 0 || sf.cap < 1 || sf.cap > 16 { return 1; }
    let idx = async_singleflight_core::find_key(sf.keys, sf.active, sf.cap, key);
    if idx >= 0 {
        sf.waiters[(idx) & 15] += 1;
        out = FlightJoin { slot: idx, is_leader: false, waiters: sf.waiters[(idx) & 15] };
        return 0;
    }
    let free = async_singleflight_core::find_slot(sf.active, sf.cap);
    if free < 0 { return 2; }
    sf.active[(free) & 15] = true;
    sf.keys[(free) & 15] = key;
    sf.waiters[(free) & 15] = 1;
    sf.in_flight += 1;
    out = FlightJoin { slot: free, is_leader: true, waiters: 1 };
    return 0;
}

inline fn complete_request(sf: SingleFlight&, key: i64, resolved_waiters: i64&) -> i64 {
    resolved_waiters = 0;
    let idx = async_singleflight_core::find_key(sf.keys, sf.active, sf.cap, key);
    if idx < 0 { return 1; }
    resolved_waiters = sf.waiters[(idx) & 15];
    sf.active[(idx) & 15] = false;
    sf.keys[(idx) & 15] = 0;
    sf.waiters[(idx) & 15] = 0;
    sf.in_flight -= 1;
    return 0;
}
