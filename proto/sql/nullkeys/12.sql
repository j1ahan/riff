select count(*) as n
from t
where exists (select 1 from u where u.h < t.c)
