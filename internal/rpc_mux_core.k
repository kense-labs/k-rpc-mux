namespace rpc_mux_core;
import std;

inline fn next_chan_id(is_client: bool, last_id: i64) -> i64 {
    if last_id == 0 {
        return if is_client { 1 } else { 2 };
    }
    return last_id + 2;
}
