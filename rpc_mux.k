namespace rpc_mux;
import std;
import .internal.rpc_mux_core;

struct MuxSession {
    is_client:    bool = true,
    max_channels: i64  = 8,
    active:       i64  = 0,
    last_id:      i64  = 0,
    closed:       bool = false,
}

struct ChannelResult {
    ok:         bool = false,
    rc:         i64  = 0,
    channel_id: i64  = 0,
    credit:     i64  = 0,
    active:     i64  = 0,
}

inline fn new_session(is_client: bool, max_channels: i64) -> MuxSession {
    var mc = if max_channels < 1 { 1 } else { max_channels };
    return MuxSession { is_client: is_client, max_channels: mc, .. };
}

inline fn mux_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "mux_session_closed"; }
    if rc == 2 { return "invalid_initial_credit"; }
    if rc == 3 { return "max_channels_reached"; }
    return "unknown_mux_error";
}

inline fn open_channel(m: MuxSession&, init_credit: i64) -> ChannelResult {
    if m.closed {
        return ChannelResult { ok: false, rc: 1, active: m.active, .. };
    }
    if init_credit < 64 || init_credit > 1048576 {
        return ChannelResult { ok: false, rc: 2, active: m.active, .. };
    }
    if m.active >= m.max_channels {
        return ChannelResult { ok: false, rc: 3, active: m.active, .. };
    }
    let cid = rpc_mux_core::next_chan_id(m.is_client, m.last_id);
    m.last_id = cid;
    m.active += 1;
    return ChannelResult { ok: true, rc: 0, channel_id: cid, credit: init_credit, active: m.active };
}

inline fn close_channel(m: MuxSession&) -> bool {
    if m.active <= 0 { return false; }
    m.active -= 1;
    return true;
}
