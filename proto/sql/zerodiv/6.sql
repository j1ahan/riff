select r.g, count(*) as n, min(r.v % r.g) as d
from r, s, t
where r.j = s.j and s.j = t.j and r.g = t.id and t.id > 0 and r.v / r.g < s.w
group by r.g
order by r.g
