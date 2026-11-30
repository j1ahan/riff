select count(*) as n, sum(r.v) as sv
from r
where not exists (select * from s where s.k = r.k)
