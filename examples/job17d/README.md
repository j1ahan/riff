# JOB query 17d on DuckDB

Query 17d of the Join Order Benchmark
([original SQL](https://github.com/gregrahn/join-order-benchmark/blob/master/17d.sql)) on DuckDB, as two plans in
the RIFF IR.

| File | Content |
|---|---|
| `optimizer.mlir` | DuckDB's own plan, lifted into the RIFF IR: the reference plan |
| `tuned.mlir` | the plan the tuning loop kept: proposed by Claude Haiku 5.5 and accepted by the verifier |
| `schedule.txt` | the schedule from which `tuned.mlir` is built out of `optimizer.mlir` |

Both plans contain the same scans, predicates and aggregation. The reference plan joins `k` (keyword), `mk`
(movie_keyword), `mc` (movie_companies) and `cn` (company_name) in a chain, then adds `ci` (cast_info), `n` (name) and
`t` (title) one at a time. The tuned plan joins `n` with `ci` first and joins that result with the chain, so `ci` is
reduced to the rows that match the predicate on `n` before it meets the chain; it also makes `cn` the build side of its join.

To check the pair with the verifier (after building the proofs, see `docs/RUN.md`):

```
cd proto
python -c "from lean_gate import Gate; print(Gate().check(open('../examples/job17d/optimizer.mlir').read(), open('../examples/job17d/tuned.mlir').read()))"
```

which prints `(True, 'accept')`.
