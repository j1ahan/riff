-- SEC-EDGAR Q1 binding v0 [] (GenDB-V benchmarks/sec-edgar; ORDER BY made total with tie-breakers); DuckDB rows 14
SELECT stmt, rfile, COUNT(*) AS cnt,
       COUNT(DISTINCT adsh) AS num_filings,
       AVG(line) AS avg_line_num
FROM pre
WHERE stmt IS NOT NULL
GROUP BY stmt, rfile
ORDER BY cnt DESC, stmt, rfile;
