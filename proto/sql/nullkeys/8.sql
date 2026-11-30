select count(*) as n, sum(r.v) as sv
from r, s
where r.k = s.k and r.j = s.j
