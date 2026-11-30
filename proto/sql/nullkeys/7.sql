select r.g, count(*) as n
from r
where r.k is not null and r.v < (select avg(s.w) from s where s.k = r.k)
group by r.g
order by r.g
