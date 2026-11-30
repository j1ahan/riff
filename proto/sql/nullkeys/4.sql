select r.g, count(*) as n, count(s.w) as nw, sum(s.w) as sw
from r left join s on r.k = s.k
group by r.g
order by r.g
