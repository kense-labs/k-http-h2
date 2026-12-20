import std;
import http_h2 from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for client_i in 2 {
        let is_cli = client_i == 1;
        let first_id = if is_cli { 3 } else { 4 };
        for next_id in 0..8 {
            for cap in 1..3 {
                var c = http_h2::new_conn(is_cli, cap);
                let init = http_h2::open_stream(c, first_id, false);
                assert(init.ok);
                let r = http_h2::open_stream(c, next_id, false);
                let parity_ok = next_id > 0 && ((next_id % 2 == 1) == is_cli);
                let exp = parity_ok && next_id > first_id && cap >= 2;
                let post = if exp {
                    r.rc == 0 && c.active_streams == 2 && c.last_stream_id == next_id
                } else {
                    r.rc != 0 && c.active_streams == 1 && c.last_stream_id == first_id
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
