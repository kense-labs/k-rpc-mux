import std;
import rpc_mux from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let credits = [63, 64, 4096];
    for cap in 1..3 {
        for used in 0..cap + 1 {
            for ci in 3 {
                for closed in 2 {
                    var s = rpc_mux::new_session(true, cap);
                    s.active = used;
                    s.closed = closed == 1;
                    let r = rpc_mux::open_channel(s, credits[ci]);
                    let exp = closed == 0 && credits[ci] >= 64 && used < cap;
                    let post = if exp {
                        r.rc == 0 && r.channel_id == 1 && s.active == used + 1
                    } else {
                        r.rc != 0 && s.active == used
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
