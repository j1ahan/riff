select count(*) as n, sum(case when r.v / r.g >= 4 then 1 else 0 end) as d
from r, t
where r.g = t.id and t.id > 0
