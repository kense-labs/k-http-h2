namespace http_h2;
import std;
import .internal.http_h2_core;

struct H2Conn {
    is_client:      bool = true,
    max_concurrent: i64  = 8,
    active_streams: i64  = 0,
    last_stream_id: i64  = 0,
    send_window:    i64  = 65535,
    goaway_seen:    bool = false,
}

struct H2Result {
    ok:        bool = false,
    rc:        i64  = 0,
    stream_id: i64  = 0,
    state:     i64  = 0, // 1=OPEN, 2=HALF_CLOSED_LOCAL, 3=CLOSED
    active:    i64  = 0,
    window:    i64  = 0,
}

inline fn new_conn(is_client: bool, max_concurrent: i64) -> H2Conn {
    var mc = max_concurrent;
    if mc < 1 { mc = 1; }
    if mc > 128 { mc = 128; }
    return H2Conn { is_client: is_client, max_concurrent: mc, .. };
}

inline fn h2_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "protocol_error_stream_parity"; }
    if rc == 2 { return "protocol_error_non_monotonic_stream_id"; }
    if rc == 3 { return "refused_stream_concurrency_limit"; }
    if rc == 4 { return "flow_control_window_overflow"; }
    if rc == 5 { return "goaway_active"; }
    return "unknown_h2_error";
}

inline fn open_stream(conn: H2Conn&, stream_id: i64, end_stream: bool) -> H2Result {
    if conn.goaway_seen {
        return H2Result { ok: false, rc: 5, active: conn.active_streams, window: conn.send_window, .. };
    }
    if !http_h2_core::valid_parity(conn.is_client, stream_id) {
        return H2Result { ok: false, rc: 1, active: conn.active_streams, window: conn.send_window, .. };
    }
    if stream_id <= conn.last_stream_id {
        return H2Result { ok: false, rc: 2, active: conn.active_streams, window: conn.send_window, .. };
    }
    if conn.active_streams >= conn.max_concurrent {
        return H2Result { ok: false, rc: 3, active: conn.active_streams, window: conn.send_window, .. };
    }
    conn.last_stream_id = stream_id;
    conn.active_streams += 1;
    let st = if end_stream { 2 } else { 1 };
    return H2Result {
        ok:        true,
        rc:        0,
        stream_id: stream_id,
        state:     st,
        active:    conn.active_streams,
        window:    conn.send_window,
    };
}

inline fn update_window(conn: H2Conn&, delta: i64) -> H2Result {
    if !http_h2_core::check_window_add(conn.send_window, delta) {
        return H2Result { ok: false, rc: 4, active: conn.active_streams, window: conn.send_window, .. };
    }
    conn.send_window += delta;
    return H2Result { ok: true, rc: 0, active: conn.active_streams, window: conn.send_window, .. };
}
