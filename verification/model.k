import std;
import rpc_hedge from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let p_ms = [40, 100, 120];
    let r_ms = [30, 80];
    for pok in 2 {
        for rok in 2 {
            for pi in 3 {
                for ri in 2 {
                    let r = rpc_hedge::first_success(pok == 1, p_ms[pi], rok == 1, r_ms[ri], 50, 100);
                    let launch = p_ms[pi] > 50 || pok == 0;
                    let pv = pok == 1 && p_ms[pi] <= 100;
                    let rv = launch && rok == 1 && (50 + r_ms[ri]) <= 100;
                    let exp = pv || rv;
                    let post = if exp {
                        r.rc == 0 && (r.winner == 1 || r.winner == 2) && r.latency_ms <= 100
                    } else {
                        r.rc == 2 && r.winner == 0
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
