select count(*) as n, sum(t.c) as sc
from t
where exists (select 1 from u where u.h < t.c)
