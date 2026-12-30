-- Compare raw data with transformed groups, including subtotals.
create temp table audit as
with base as (
 select case when limit_bal>=300000 then 4 when limit_bal>=200000 then 3 when limit_bal>=100000 then 2 else 1 end b,
 case when pay_0>1 then 2 else pay_0 end s, "default payment next month" y from raw
), expected as (
 select b,s,count(*) n,sum(y) events from base group by cube(b,s)
), actual as (
 select BandKey b,StatusKey s,count(*) n,sum(Outcome) events from Clients group by cube(BandKey,StatusKey)
)
select coalesce(e.b,a.b) BandKey,coalesce(e.s,a.s) StatusKey,e.n raw_clients,a.n model_input_clients,e.events raw_defaults,a.events model_input_defaults,
round(100*e.events/e.n,4) rate_pct,coalesce(e.n=a.n and e.events=a.events,false) matched
from expected e full join actual a on e.b is not distinct from a.b and e.s is not distinct from a.s;
copy (select * from audit order by BandKey, StatusKey) to 'reconciliation.csv' (header);
