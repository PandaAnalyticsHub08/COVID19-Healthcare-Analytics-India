USE covid19_healthcare;
create or replace view vw_national_covid_kpi as
select
    sum(new_cases) as total_cases,
    sum(new_deaths) as total_deaths,
    sum(new_recovered) as total_recovered,
    sum(new_tests) as total_tests,
    round(
        sum(new_deaths) /
        nullif(sum(new_cases), 0) * 100,
        2
    ) as cfr_pct,
    round(
        sum(new_recovered) /
        nullif(sum(new_cases), 0) * 100,
        2
    ) as recovery_rate,
    round(
        sum(new_cases) /
        nullif(sum(new_tests), 0) * 100,
        2
    ) as positivity_rate
from national_daily_overview;

select *
from vw_national_covid_kpi;

