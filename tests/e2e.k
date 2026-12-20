import std;
import rpc_hedge from "..";

fn main() {
    // 01: fast primary skips replica; slow primary loses to hedged replica
    let r1 = rpc_hedge::first_success(true, 30, true, 20, 50, 200);
    assert(r1.ok && r1.winner == 1 && !r1.replica_launched && r1.cancelled == 0);
    let r2 = rpc_hedge::first_success(true, 180, true, 40, 50, 200);
    assert(r2.ok && r2.winner == 2 && r2.latency_ms == 90 && r2.replica_launched && r2.cancelled == 1);

    // 02: diagnostics for invalid timings and double failure/timeout
    let e1 = rpc_hedge::first_success(true, 0, true, 20, 50, 200);
    assert(!e1.ok && e1.rc == 1 && rpc_hedge::hedge_diagnostic(e1.rc) == "invalid_hedge_timings");
    let e2 = rpc_hedge::first_success(false, 80, true, 160, 50, 200);
    assert(!e2.ok && e2.rc == 2 && rpc_hedge::hedge_diagnostic(e2.rc) == "all_hedged_attempts_failed_or_timed_out");

    // 03: primary completes exactly at deadline
    let r3 = rpc_hedge::first_success(true, 200, false, 40, 50, 200);
    assert(r3.ok && r3.winner == 1 && r3.latency_ms == 200);
    // diagnostic coverage
    assert(rpc_hedge::hedge_diagnostic(0) == "ok");
    assert(rpc_hedge::hedge_diagnostic(1) == "invalid_hedge_timings");
    assert(rpc_hedge::hedge_diagnostic(2) == "all_hedged_attempts_failed_or_timed_out");
    assert(rpc_hedge::hedge_diagnostic(99) == "unknown_hedge_error");
    assert(rpc_hedge::hedge_diagnostic(-1) == "unknown_hedge_error");
    print("E2E OK");
}
