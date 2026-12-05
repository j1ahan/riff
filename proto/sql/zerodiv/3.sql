select count(*) as n, sum(r.v % r.g) as d
from r
where exists (select 1 from t where t.id = r.g and t.id > 0)
