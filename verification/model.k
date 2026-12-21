import std;
import async_singleflight from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for cap in 1..3 {
        for second_key in 0..4 {
            var sf = async_singleflight::SingleFlight { cap: cap, .. };
            var j0 = async_singleflight::FlightJoin { .. };
            let _ = async_singleflight::join_request(sf, 1, j0); // sits in slot 0
            let is_coalesced = second_key == 1;
            let want = second_key > 0 && (is_coalesced || cap >= 2);
            var j1 = async_singleflight::FlightJoin { .. };
            let rc = async_singleflight::join_request(sf, second_key, j1);
            var ok = true;
            if want {
                if rc != 0 { ok = false; }
                if is_coalesced && (j1.is_leader || j1.waiters != 2 || sf.in_flight != 1) { ok = false; }
                if !is_coalesced && (!j1.is_leader || j1.waiters != 1 || sf.in_flight != 2) { ok = false; }
            } else {
                if rc == 0 || sf.in_flight != 1 { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
    var sf2 = async_singleflight::SingleFlight { cap: 2, .. };
    var ja = async_singleflight::FlightJoin { .. };
    let _ = async_singleflight::join_request(sf2, 5, ja);
    let _ = async_singleflight::join_request(sf2, 5, ja);
    let ex_ok = async_singleflight::is_in_flight(sf2, 5) && async_singleflight::waiter_count(sf2, 5) == 2
        && async_singleflight::in_flight_count(sf2) == 1 && async_singleflight::forget_key(sf2, 5)
        && !async_singleflight::is_in_flight(sf2, 5) && async_singleflight::in_flight_count(sf2) == 0;
    let _ = async_singleflight::join_request(sf2, 6, ja);
    async_singleflight::reset(sf2);
    law(k, true, ex_ok, ex_ok && async_singleflight::in_flight_count(sf2) == 0);
}
