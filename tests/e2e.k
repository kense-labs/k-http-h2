import std;
import http_h2 from "..";

fn main() {
    // 01: open client odd streams and update window
    var c = http_h2::new_conn(true, 2);
    let r1 = http_h2::open_stream(c, 1, false);
    assert(r1.ok && r1.state == 1 && r1.active == 1);
    let r2 = http_h2::open_stream(c, 3, true);
    assert(r2.ok && r2.state == 2 && r2.active == 2);
    let w1 = http_h2::update_window(c, 1024);
    assert(w1.ok && w1.window == 66559);

    // 02: diagnostics for concurrency cap, wrong parity, duplicate ID, window overflow
    let e1 = http_h2::open_stream(c, 5, false);
    assert(!e1.ok && e1.rc == 3 && http_h2::h2_diagnostic(e1.rc) == "refused_stream_concurrency_limit");
    var c2 = http_h2::new_conn(true, 4);
    assert(http_h2::open_stream(c2, 3, false).ok);
    let e2 = http_h2::open_stream(c2, 3, false);
    assert(!e2.ok && e2.rc == 2 && http_h2::h2_diagnostic(e2.rc) == "protocol_error_non_monotonic_stream_id");
    let e3 = http_h2::open_stream(c2, 4, false);
    assert(!e3.ok && e3.rc == 1 && http_h2::h2_diagnostic(e3.rc) == "protocol_error_stream_parity");
    let e4 = http_h2::update_window(c2, 2147483647);
    assert(!e4.ok && e4.rc == 4 && http_h2::h2_diagnostic(e4.rc) == "flow_control_window_overflow");

    // 03: server push even stream IDs
    var s = http_h2::new_conn(false, 2);
    assert(http_h2::open_stream(s, 2, false).ok);
    print("E2E OK");
}
