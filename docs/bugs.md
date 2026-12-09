# Bug Table

| # | Bug injected | Caught by | Seeds | Notes |
|---|---|---|---|---|
| 1 | MOVIL clears the upper byte instead of keeping it| scoreboard: rt_data mismatch | Seed 1 | A write only becomes visible on the next read; needs a non-zero upper byte|
| 2 | Flags update only on a write | scoreboard and a_flags_load | 5 of 5 | |
| 3 | movi_higher has priority over movi_lower | scoreboard and a_movil_merge | 5 of 5 | Seed 4 was only caught by the directed items|