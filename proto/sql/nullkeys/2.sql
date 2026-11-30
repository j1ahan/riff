select r.k, count(*) as n, sum(r.v) as sv
from r
where r.k in (select s.k from s where s.w > 10)
group by r.k
order by r.k
limit 50
