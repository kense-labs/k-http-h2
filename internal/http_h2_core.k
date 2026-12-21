namespace http_h2_core;
import std;

let MAX_WINDOW: i64 = 2147483647;

inline fn valid_parity(is_client: bool, stream_id: i64) -> bool {
    if stream_id <= 0 { return false; }
    if is_client { return (stream_id % 2) == 1; }
    return (stream_id % 2) == 0;
}

inline fn check_window_add(cur: i64, delta: i64) -> bool {
    if delta <= 0 { return false; }
    return cur <= MAX_WINDOW - delta;
}
