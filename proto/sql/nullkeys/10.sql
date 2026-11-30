select count(*) as n, sum(t.c) as sc
from t
where not exists (select 1 from u where u.g > t.j + 5)
