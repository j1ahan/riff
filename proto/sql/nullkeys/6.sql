select count(*) as n, min(r.v) as mv
from r, s, t, u
where r.k = s.k and s.j = t.j and r.g = u.g and u.h = t.c and r.v > 100
