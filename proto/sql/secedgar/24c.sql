-- SEC-EDGAR Q24 binding v2 ['USD', '20230101', '20241231'] (GenDB-V benchmarks/sec-edgar; ORDER BY made total with tie-breakers); DuckDB rows 12
SELECT n.tag, n.version, COUNT(*) AS cnt, SUM(n.value) AS total
FROM num n
LEFT JOIN pre p ON n.tag = p.tag AND n.version = p.version AND n.adsh = p.adsh
WHERE n.uom = 'USD' AND n.ddate BETWEEN 20230101 AND 20241231
      AND n.value IS NOT NULL
      AND p.adsh IS NULL
GROUP BY n.tag, n.version
HAVING COUNT(*) > 10
ORDER BY cnt DESC, n.tag, n.version
LIMIT 100;
