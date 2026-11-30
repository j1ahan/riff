select t.c, count(*) as n, sum(r.v + s.w) as x
from r, s, t
where r.k = s.k and s.j = t.j and t.c < 5
group by t.c
order by t.c
