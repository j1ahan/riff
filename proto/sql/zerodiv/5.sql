select count(*) as n, sum(case when cast(s.w as decimal(12,2)) / cast(r.g as decimal(12,2)) >= 4 then 1 else 0 end) as d
from r, s, t
where r.k = s.k and r.g = t.id and t.id > 0
