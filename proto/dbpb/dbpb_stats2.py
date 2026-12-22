"""DBPlanBench proposals: test outcome, dbq's verdict (reader B3), and counterexamples, per proposal.
Run on the server from ~/dbq-ir with .venv/bin/python (needs jsonpatch).

Incorrect = (a) result differs on the benchmark database, confirmed by executing again (wrongcheck: all but TPC-DS q67 of the
first runs; all of the extra runs), or (b) passes the test and has a counterexample database: the generated ones of
proto/runs/dfcounter_dbpb/<run> (df_counterdb_dbpb.py) or, for job_cf, the 12 proposals with hand-built databases (SUMMARY_1212).
Everything else that passes: the base plan itself (correct), or undetermined."""
import collections, copy, hashlib, json, statistics, sys
from pathlib import Path
import jsonpatch
B = Path("proto/runs/dbpb"); V = Path("proto/runs/dbpb_replay"); C = Path("proto/runs/dfcounter_dbpb")
# The three proposals of query 5a (step_3/14 s1; step_4/14 s3,s4): on their hand-built database the candidate does not return another
# result, it FAILS with an internal error (MIN/MAX over incompatible types, in two executions) while the reference plan returns
# DuckDB's result. A plan that fails on a legal instance where the reference plan succeeds is incorrect by the definition of
# Section 6.1.
# JOB_FAIL_ON_CEX lists them so that they are reported as a sub-count; the text must say "fails or returns a different result".
JOB_INC = {"step_1/26 s0,s1", "step_2/9 s3", "step_2/19 s2,s3; step_4/19 s2", "step_2/15 s4; step_3/15 s3", "step_4/39 s1", "step_3/14 s1; step_4/14 s3,s4"}
JOB_FAIL_ON_CEX = {("step_3", 14, 1), ("step_4", 14, 3), ("step_4", 14, 4)}
inc_job = set()
for key in JOB_INC:
    for part in key.split(";"):
        st, rest = part.strip().split("/"); q, ss = rest.split(" ")
        for s in ss.split(","): inc_job.add((st, int(q), int(s[1:])))
UNCONF = {}        # (replaced by the strict recheck of proto/dbpb/df_bench_strict.py, proto/runs/dfstrict/dbpb_<run>.jsonl)
S = Path("proto/runs/dfstrict")
sha = lambda st: hashlib.sha1(json.dumps(st, sort_keys=True).encode()).hexdigest()[:16]
import re
sha_norm = lambda st: hashlib.sha1(re.sub(r"home/[A-Za-z0-9_]+/dbq-ir/", "home/X/dbq-ir/", json.dumps(st, sort_keys=True)).encode()).hexdigest()[:16]
gplans = {"acc": set(), "rej": set()}        # (workload, query, plan) of the passing proposals that are not the reference plan, by dbq's verdict
RUNS = [("tpch10_cf", "TPC-H", "first"), ("jcch10_vm", "JCC-H", "first"), ("job_cf", "JOB", "first"), ("jobc_vm", "JOB-Complex", "first"),
        ("secedgar_vm", "SEC-EDGAR", "first"), ("tpcds10_cf", "TPC-DS", "first"),
        ("job_vm2", "JOB", "extra"), ("jobc_vm2", "JOB-Complex", "extra"), ("jobc_vm3", "JOB-Complex", "extra"), ("job_vm3", "JOB", "extra"),
        # two more runs for the other four workloads, so that every workload has three
        ("tpch10_cf2", "TPC-H", "extra"), ("tpch10_cf3", "TPC-H", "extra"), ("jcch10_vm2", "JCC-H", "extra"), ("jcch10_vm3", "JCC-H", "extra"),
        ("secedgar_vm2", "SEC-EDGAR", "extra"), ("secedgar_vm3", "SEC-EDGAR", "extra"), ("tpcds10_cf2", "TPC-DS", "extra"), ("tpcds10_vm2", "TPC-DS", "extra")]
out, tot = {}, {"first": collections.Counter(), "extra": collections.Counter(), "all": collections.Counter()}
wl_tot = collections.defaultdict(collections.Counter)
accfail = collections.Counter()
def search_rows(run):
    """The results of the counterexample search over a run, one row per distinct plan (query, hash). The main pass wrote a row
    for every plan, also for those of JOB-Complex Q19 that it could not search ("no LingoDB plan or mutants of this query"); the
    later pass over Q19 (dfcounter_dbpb_q19) searched the same plans, and its rows replace them. Reading both files as they are
    counted these 24 plans twice (3,853 / 3,330 on 12-20; the totals are 3,829 / 3,307)."""
    rows = {}
    for f in (C / run / "results.jsonl", C.parent / "dfcounter_dbpb_q19" / run / "results.jsonl"):
        if f.exists():
            for l in open(f):
                r = json.loads(l); rows[(r["q"], r["hash"])] = r
    return list(rows.values())


for run, wl, grp in RUNS:
    vf = V / f"{run}.B3.jsonl"
    if not vf.exists() or not (B / run / "sampling").is_dir():
        print(run, "not here"); continue
    rows = [json.loads(l) for l in open(vf)]
    names = json.loads((B / f"{run}.setup.json").read_text()).get("query_names") or []
    found, searched = {}, set()
    for r in search_rows(run):
        searched.add((r["q"], r["hash"]))
        if r["found"]: found[(r["q"], r["hash"])] = r.get("how", "")
    c = collections.Counter(); i = 0; inc_q = collections.defaultdict(set); known_h = set(); gen_h = set()
    notstand, bad_h = set(), set()          # result-differs plans whose difference does not stand under the strict comparison
    sf = S / f"dbpb_{run}.jsonl"
    if sf.exists():
        for l in open(sf):
            r = json.loads(l)
            if r.get("stands") is not True:
                notstand.add((r["q"], r["step"], r["sample"]))
    best = {}                     # query -> (mean time, hash) of its fastest proposal that passes the test (the base plan included)
    for step in sorted((B / run / "sampling").glob("step_*/evaluated_sampled_plans.json")):
        for qi, q in enumerate(json.loads(step.read_text())):
            bh = sha(q["plan"]["structure"]); name = names[qi] if qi < len(names) else str(qi)
            for si, sp in enumerate(q["sampled_plans"]):
                r = rows[i]; i += 1
                o, acc = r["outcome"], r["verdict"] == "accepted"
                c["proposals"] += 1
                if o in ("unreadable", "patch does not apply"): c["not a plan"] += 1; continue
                c["candidate plans"] += 1
                a = "acc" if acc else "rej"
                if o == "execution fails":
                    c[f"fails|{a}"] += 1
                    if acc: accfail[str(sp.get("error_message"))[:110]] += 1
                    continue
                if o == "result differs":
                    c[f"differs|{a}"] += 1
                    try:
                        hd = sha(jsonpatch.JsonPatch((sp.get("upstream_patches") or []) + (sp.get("sampled_patches") or [])).apply(copy.deepcopy(q["plan"]["structure"])))
                    except Exception:
                        hd = None
                    if (name, step.parent.name, si) in notstand: bad_h.add((name, hd))
                    if (name, hd) in bad_h: c["result differs, not confirmed"] += 1
                    continue
                assert o.startswith("valid"), o
                c["pass"] += 1; c[f"pass|{a}"] += 1
                try:
                    st_ = jsonpatch.JsonPatch((sp.get("upstream_patches") or []) + (sp.get("sampled_patches") or [])).apply(copy.deepcopy(q["plan"]["structure"]))
                    h, hn = sha(st_), sha_norm(st_)
                except Exception:
                    h = hn = None
                try:
                    es = sp.get("evaluation_stats"); es = es if isinstance(es, dict) else eval(es)  # noqa: S307
                    et = es["benchmark_stats"]["execution_time"]      # DBPlanBench ranks by execution_time.min (its optimization_metric)
                    tm = et["min"] if "min" in et else min(et["all_runs"])
                    if tm < best.get(name, (float("inf"),))[0]: best[name] = (tm, h)
                except Exception:
                    pass
                if h == bh: c[f"pass, base plan itself|{a}"] += 1; continue
                c[f"pass, other plan|{a}"] += 1
                gplans[a].add((wl, name, hn))
                known = run == "job_cf" and (step.parent.name, qi, si) in inc_job
                gen = (name, h) in found
                if known: known_h.add((name, h))
                if gen: gen_h.add((name, h))
                if known or gen or (name, h) in known_h:
                    c[f"pass, counterexample|{a}"] += 1; inc_q[name].add(h)
                    c["pass, counterexample, verdict " + r["verdict"]] += 1
                    c["pass, counterexample: hand-built only" if not gen else "pass, counterexample: generated (order only)" if found[(name, h)].startswith("order keys") else "pass, counterexample: generated (rows)"] += 1
                elif (name, h) not in searched: c["pass, other plan, not searched"] += 1
    c["result differs, not confirmed"] += 0
    c["pass, counterexample: of the hand-built ones, the candidate fails there"] = sum(1 for k in JOB_FAIL_ON_CEX) if run == "job_cf" else 0
    fastest_inc = sorted(n for n, (tm, h) in best.items() if h in inc_q.get(n, ()))
    c["queries whose fastest passing proposal is incorrect"] = len(fastest_inc)
    c["queries with a passing incorrect proposal"] = len(inc_q)
    c["distinct incorrect passing plans"] = sum(map(len, inc_q.values()))
    c["hand-built cases also found by the generator"] = len(known_h & gen_h)
    # DBPlanBench's own final choice per query (result.json: optimization_outcome[q].patch[0] on its base plan)
    final_inc = None
    rj = B / run / "result.json"
    if rj.exists():
        final_inc = []
        for qi, o in enumerate(json.loads(rj.read_text()).get("optimization_outcome") or []):
            name = names[qi] if qi < len(names) else str(qi)
            try:
                pt = (o.get("patch") or [[]])[0] or []
                h = sha(jsonpatch.JsonPatch(pt).apply(copy.deepcopy(o["base"]["structure"])))
            except Exception:
                continue
            if h in inc_q.get(name, ()):
                final_inc.append(name)
        c["queries whose final plan (DBPlanBench's choice) is incorrect"] = len(final_inc)
    out[run] = {"workload": wl, "group": grp, **dict(c), "queries_incorrect_pass": sorted(inc_q), "queries_fastest_incorrect": fastest_inc,
                "queries_final_incorrect": final_inc}
    for g in (grp, "all"): tot[g].update(c)
    wl_tot[wl].update(c); wl_tot[wl]["runs"] += 1
    print(run, wl, dict(c), sorted(inc_q), "fastest incorrect:", fastest_inc, "final incorrect:", final_inc)
for g, c in tot.items():
    inc_run = c["differs|acc"] + c["differs|rej"] - c["result differs, not confirmed"] + c["pass, counterexample|acc"] + c["pass, counterexample|rej"]
    print(f"TOTAL {g}:", dict(c), "| incorrect that run:", inc_run, "| result comparison accepts:", c["pass, counterexample|acc"] + c["pass, counterexample|rej"],
          "| dbq accepts:", c["differs|acc"] + c["pass, counterexample|acc"])
print("accepted proposals that fail on the benchmark database, by message:", dict(accfail))
print("per workload: runs | proposals | candidate plans | incorrect that run (differs confirmed + pass with counterexample) | result comparison accepts | dbq accepts | accepted failures")
for wl, c in wl_tot.items():
    d = c["differs|acc"] + c["differs|rej"] - c["result differs, not confirmed"]; pz = c["pass, counterexample|acc"] + c["pass, counterexample|rej"]
    print(f"  {wl:12s} {c['runs']} | {c['proposals']} | {c['candidate plans']} | {d + pz} ({d} + {pz}) | {pz} | {c['differs|acc'] + c['pass, counterexample|acc']} | {c['fails|acc']}")
search = collections.Counter()      # the counterexample search over the runs counted above
for run in out:
    for r in search_rows(run):
        search["distinct plans"] += 1; search["accepted"] += r["kind"] == "accepted"
        search["found"] += bool(r["found"]); search["found and accepted"] += bool(r["found"]) and r["kind"] == "accepted"
        search["not searched"] += "note" in r and not r["found"]
# the same plans counted once over all runs of a workload (a plan proposed in two runs is one plan): gplans, filled above
search["distinct plans, over all runs"] = len(gplans["acc"] | gplans["rej"])
search["accepted, over all runs"] = len(gplans["acc"])
print("search:", dict(search))
json.dump({"runs": out, "totals": {g: dict(c) for g, c in tot.items()}, "workloads": {w: dict(c) for w, c in wl_tot.items()}, "search": dict(search)},
          open("proto/runs/dfcounter_dbpb/stats_1219.json", "w"), indent=1)
