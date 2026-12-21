namespace rpc_hedge;
import std;
import .internal.rpc_hedge_core;

struct HedgeOutcome {
    ok:               bool = false,
    rc:               i64  = 0,
    winner:           i64  = 0, // 1=primary, 2=replica
    latency_ms:       i64  = 0,
    replica_launched: bool = false,
    cancelled:        i64  = 0,
}

inline fn hedge_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_hedge_timings"; }
    if rc == 2 { return "all_hedged_attempts_failed_or_timed_out"; }
    return "unknown_hedge_error";
}

fn first_success(
    primary_ok:     bool,
    primary_ms:     i64,
    replica_ok:     bool,
    replica_ms:     i64,
    hedge_delay_ms: i64,
    deadline_ms:    i64,
) -> HedgeOutcome {
    if primary_ms <= 0 || replica_ms <= 0 || hedge_delay_ms <= 0 || deadline_ms <= 0 {
        return HedgeOutcome { ok: false, rc: 1, .. };
    }
    let launch_rep = primary_ms > hedge_delay_ms || !primary_ok;
    let p_win = primary_ms;
    let r_win = rpc_hedge_core::replica_finish(hedge_delay_ms, replica_ms);
    let p_valid = primary_ok && p_win <= deadline_ms;
    let r_valid = launch_rep && replica_ok && r_win <= deadline_ms;

    if p_valid && (!r_valid || p_win <= r_win) {
        return HedgeOutcome {
            ok:               true,
            rc:               0,
            winner:           1,
            latency_ms:       p_win,
            replica_launched: launch_rep,
            cancelled:        if launch_rep { 1 } else { 0 },
        };
    }
    if r_valid {
        return HedgeOutcome {
            ok:               true,
            rc:               0,
            winner:           2,
            latency_ms:       r_win,
            replica_launched: true,
            cancelled:        1,
        };
    }
    return HedgeOutcome {
        ok:               false,
        rc:               2,
        winner:           0,
        latency_ms:       deadline_ms,
        replica_launched: launch_rep,
        cancelled:        if launch_rep { 2 } else { 1 },
    };
}
