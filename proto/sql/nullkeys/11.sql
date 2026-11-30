select t.c, count(*) as n, count(u.id) as nu
from t left join u on u.h < t.c
group by t.c
order by t.c
