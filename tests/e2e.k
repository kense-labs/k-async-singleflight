import std;
import async_singleflight from "..";

fn main() {
    var sf = async_singleflight::SingleFlight { cap: 2, .. };
    var j1 = async_singleflight::FlightJoin { .. };
    var j2 = async_singleflight::FlightJoin { .. };
    // 01: leader + coalesced follower on key 7
    assert(async_singleflight::join_request(sf, 7, j1) == 0 && j1.is_leader && j1.slot == 0);
    assert(async_singleflight::join_request(sf, 7, j2) == 0 && !j2.is_leader && j2.slot == 0 && j2.waiters == 2 && sf.in_flight == 1);

    // 02: fill second slot then third distinct key rejected
    var j3 = async_singleflight::FlightJoin { .. };
    assert(async_singleflight::join_request(sf, 8, j3) == 0 && j3.is_leader);
    let rc_full = async_singleflight::join_request(sf, 9, j3);
    assert(rc_full == 2 && async_singleflight::singleflight_diagnostic(rc_full) == "singleflight table full");

    // 03: complete resolves both waiters and frees slot
    var w: i64 = 0;
    assert(async_singleflight::is_in_flight(sf, 7) && async_singleflight::waiter_count(sf, 7) == 2 && async_singleflight::in_flight_count(sf) == 2);
    assert(async_singleflight::complete_request(sf, 7, w) == 0 && w == 2 && sf.in_flight == 1);
    assert(!async_singleflight::is_in_flight(sf, 7) && async_singleflight::waiter_count(sf, 7) == 0);
    assert(async_singleflight::forget_key(sf, 8) && !async_singleflight::forget_key(sf, 8) && async_singleflight::in_flight_count(sf) == 0);
    assert(async_singleflight::join_request(sf, 10, j1) == 0 && async_singleflight::in_flight_count(sf) == 1);
    async_singleflight::reset(sf);
    assert(async_singleflight::in_flight_count(sf) == 0 && !async_singleflight::is_in_flight(sf, 10));
    print("E2E OK");
}
