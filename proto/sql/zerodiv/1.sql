select count(*) as n
from r, s, t
where r.k = s.k and r.g = t.id and t.id > 0 and s.w / r.g >= 4
