select count(*) as n, sum(r.v) as sv, sum(s.w) as sw
from r, s
where r.k = s.k
