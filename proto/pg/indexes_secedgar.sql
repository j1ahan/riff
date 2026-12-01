-- SEC-EDGAR: the composite primary keys of scripts/secedgar_init.sql (the schema LingoDB is given). No other index:
-- the benchmark defines none.
ALTER TABLE tag ADD PRIMARY KEY (tag, version);
ALTER TABLE pre ADD PRIMARY KEY (adsh, report, line);
