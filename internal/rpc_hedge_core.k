namespace rpc_hedge_core;
import std;

inline fn replica_finish(hedge_delay: i64, replica_lat: i64) -> i64 {
    return hedge_delay + replica_lat;
}
