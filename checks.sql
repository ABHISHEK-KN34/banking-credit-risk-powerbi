select count(*),sum("default payment next month"),avg("default payment next month"),countif(bill_amt1<0),countif(pay_amt1=0) from raw;
select pay_0,count(*),sum("default payment next month") from raw group by 1 order by 1;
select limit_bal<100000 as low,case when pay_0>=2 then 2 else pay_0 end as delay,count(*),sum("default payment next month"),avg("default payment next month") from raw group by grouping sets ((1,2),(1),(2)) order by 1,2;
select Delay,count(*),sum(Outcome),avg(Outcome),avg(PriorMonths) from Clients join Status using(StatusKey) group by 1;
