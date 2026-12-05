select count(*) as n, sum(r.v % r.g) as d
from r, t
where r.g = t.id and t.id > 0
