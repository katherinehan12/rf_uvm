# Bug Table

| # | Bug injected | First caught | Check that caught it | Cause |
|---|---|---|---|---|
| 1 | MOVIL clears the upper byte instead of keeping it| t=265 (seed 1) | scoreboard: rt_data mismatch | A write only becomes visible on the next read; needs a non-zero upper byte|