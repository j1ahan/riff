"""DataFusion mutants after the validation of counterexamples against DuckDB's full result (proto/runs/dfcounter_duck)."""
import json, collections
tot = collections.Counter(); per = {}
for w in ("tpch10", "jcch10", "job", "jobc", "secedgar", "tpcds10"):
    out = {}
    for l in open(f"proto/runs/dfmut/{w}/mutants.jsonl"):
        r = json.loads(l)
        if r.get("kind"):
            out[(r["q"], r["kind"], json.dumps(r["site"]))] = r["outcome"]
    c = collections.Counter(out.values())
    rows = order = 0
    for l in open(f"proto/runs/dfcounter_duck/{w}/results.jsonl"):
        r = json.loads(l)
        if r["found"]:
            if str(r.get("how", "")).startswith("order keys"):
                order += 1
            else:
                rows += 1
    d = c["differs"]
    per[w] = {"mutants": sum(c.values()), "differs": d, "same": c["same"], "rows": rows, "order": order}
    print(w, per[w], "| conservative:", rows, "/", d + rows, "=", round(100 * rows / (d + rows), 1), "%")
    for k, v in per[w].items():
        tot[k] += v
D, R, O = tot["differs"], tot["rows"], tot["order"]
print("TOTAL", dict(tot), "| conservative:", R, "/", D + R, "=", round(100 * R / (D + R), 1), "% | with order-only:", R + O, "/", D + R + O, "=", round(100 * (R + O) / (D + R + O), 1), "%")
json.dump({"per_workload": per, "total": dict(tot)}, open("proto/runs/dfcounter_duck/stats_1220.json", "w"), indent=1)
