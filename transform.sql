create table Clients as
select id as ClientID, limit_bal as CreditLimit, least(pay_0,2) as StatusKey,
case when limit_bal<100000 then 1 when limit_bal<200000 then 2 when limit_bal<300000 then 3 else 4 end as BandKey,
bill_amt1 as Statement, pay_amt1 as Payment,
((pay_2>0)::int+(pay_3>0)::int+(pay_4>0)::int+(pay_5>0)::int+(pay_6>0)::int) as PriorMonths,
"default payment next month" as Outcome from raw order by id;
create table Status as select * from (values (-2,'Code -2'),(-1,'Code -1'),(0,'Code 0'),(1,'1 month'),(2,'2+ months')) t(StatusKey,Delay);
create table Limits as select * from (values(1,'Under 100k'),(2,'100k to <200k'),(3,'200k to <300k'),(4,'300k and up')) t(BandKey,Band);
