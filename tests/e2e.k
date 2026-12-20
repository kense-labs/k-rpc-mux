import std;
import rpc_mux from "..";

fn main() {
    // 01: open odd client channels up to capacity, close one, open another
    var s = rpc_mux::new_session(true, 2);
    let c1 = rpc_mux::open_channel(s, 1024);
    assert(c1.ok && c1.channel_id == 1 && c1.active == 1);
    let c2 = rpc_mux::open_channel(s, 2048);
    assert(c2.ok && c2.channel_id == 3 && c2.active == 2);

    // 02: diagnostics for max channels, bad credit, closed session
    let e1 = rpc_mux::open_channel(s, 1024);
    assert(!e1.ok && e1.rc == 3 && rpc_mux::mux_diagnostic(e1.rc) == "max_channels_reached");
    assert(rpc_mux::close_channel(s));
    let e2 = rpc_mux::open_channel(s, 32);
    assert(!e2.ok && e2.rc == 2 && rpc_mux::mux_diagnostic(e2.rc) == "invalid_initial_credit");
    s.closed = true;
    let e3 = rpc_mux::open_channel(s, 1024);
    assert(!e3.ok && e3.rc == 1 && rpc_mux::mux_diagnostic(e3.rc) == "mux_session_closed");

    // 03: server session allocates even IDs
    var sv = rpc_mux::new_session(false, 2);
    let sc = rpc_mux::open_channel(sv, 64);
    assert(sc.ok && sc.channel_id == 2);
    // diagnostic coverage
    assert(rpc_mux::mux_diagnostic(0) == "ok");
    assert(rpc_mux::mux_diagnostic(1) == "mux_session_closed");
    assert(rpc_mux::mux_diagnostic(2) == "invalid_initial_credit");
    assert(rpc_mux::mux_diagnostic(3) == "max_channels_reached");
    assert(rpc_mux::mux_diagnostic(99) == "unknown_mux_error");
    assert(rpc_mux::mux_diagnostic(-1) == "unknown_mux_error");
    print("E2E OK");
}
