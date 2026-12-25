USE covid19_healthcare;
SHOW TABLES;
SELECT *
FROM national_daily_overview
LIMIT 10;
DESCRIBE national_daily_overview;
SELECT COUNT(*) AS total_records
FROM state_daily_cases;

SELECT *
FROM national_daily_overview
ORDER BY date ASC
LIMIT 10;
use covid19_healthcare;
select sum(new_cases) as Total_confirmed_case
from national_daily_overview;
select sum(new_deaths) as Total_number_of_death,sum(new_recovered) as Total_recoverd_case
from national_daily_overview;
SELECT Round(SUM(new_deaths) / NULLIF(SUM(new_cases), 0) * 100, 2)As case_fatality_rate,
ROUND(SUM(new_recovered) / NULLIF(SUM(new_cases), 0) * 100, 2)As  recovery_rate
From national_daily_overview;
Select Date,new_cases
from national_daily_overview
Order by new_cases desc
limit 1;

select distinct state from state_summary;
select state, total_cases 
from state_summary
order by Total_cases desc
limit 10 ;

select state, Total_deaths
from state_summary
order by total_deaths asc
limit 5;

SELECT state,
ROUND((total_cases / population) * 100000, 2) As cases_per_100k
From state_summary;

SELECT state,
ROUND((total_deaths / NULLIF(total_cases, 0)) * 100, 2)
AS case_fatality_rate,
RANK() OVER (
ORDER BY (total_deaths / NULLIF(total_cases, 0)) DESC
) AS state_rank
FROM state_summary
ORDER BY state_rank;
use covid19_healthcare;
select year(date) as year,
sum(new_cases) as Total_cases
from state_daily_cases
group by year(date)
order by year asc;

select state,
year(date) as year,
month(date) as month,
sum(new_cases) as total_cases
from state_daily_cases
group by state, year(date), month(date)
order by state, year, month;

with ranked_cases as (
    select state,
           date,
           new_cases,
           row_number() over (
               partition by state
               order by new_cases desc, date asc
           ) as rn
    from state_daily_cases
)
select state,
       date as peak_date,
       new_cases as highest_cases
from ranked_cases
where rn = 1;
select wave,
sum(new_cases) as total_cases
from national_daily_overview
group by wave
order by total_cases desc;

with monthly_cases as (
    select year(date) as year,
           month(date) as month,
           sum(new_cases) as total_cases
    from state_daily_cases
    group by year(date), month(date)
),
previous_cases as (
    select *,
           lag(total_cases) over (
               order by year, month
           ) as previous_month_cases
    from monthly_cases
)
select year,
       month,
       total_cases,
       previous_month_cases,
       round(
           (total_cases - previous_month_cases) /
           nullif(previous_month_cases, 0) * 100, 2
       ) as growth_percentage
from previous_cases
order by year, month;
select sum(dose1) as total_first_dose,
sum(dose2) as total_second_dose,
sum(booster) as total_booster_dose
from vaccination_monthly_by_state;

select state,
sum(dose1) + sum(dose2) + sum(booster) as total_vaccinations
from vaccination_monthly_by_state
group by state
order by total_vaccinations desc
limit 5;
select state,
       round(dose2_pct_population, 2) as second_dose_coverage
from vaccination_monthly_by_state
where month = (
    select max(month)
    from vaccination_monthly_by_state
)
and dose2_pct_population is not null
order by second_dose_coverage asc
limit 5;
use covid19_healthcare;
select month,
sum(dose1) as total_first_dose,
sum(dose2) as total_second_dose,
sum(booster) as total_booster,
sum(dose1) + sum(dose2) + sum(booster) as total_vaccinations
from vaccination_monthly_by_state
group by month
order by month asc;

select state,
	round(dose2_pct_population, 2) as vaccination_coverage,
       rank() over (
           order by dose2_pct_population desc
       ) as state_rank
from vaccination_monthly_by_state
where month = (
    select max(month)
    from vaccination_monthly_by_state
)
and dose2_pct_population is not null
order by state_rank;

select state,
sum(new_deaths) as total_deaths
from mortality_recovery_monthly
group by state
order by total_deaths desc;

select state,
       sum(new_recovered) as total_recoveries
from mortality_recovery_monthly
group by state
order by total_recoveries desc;

select state,
       round(
           sum(new_deaths) / nullif(sum(new_cases), 0) * 100,
           2
       ) as case_fatality_rate
from mortality_recovery_monthly
group by state
order by case_fatality_rate desc;


with recovery_data as (
    select state,
           sum(new_recovered) /
           nullif(sum(new_cases), 0) * 100 as recovery_rate
    from mortality_recovery_monthly
    group by state
)
select state,
       round(recovery_rate, 2) as recovery_rate,
       rank() over (
           order by recovery_rate desc
       ) as state_rank
from recovery_data
where recovery_rate is not null
order by state_rank;

select sum(tests_conducted) as total_tests
from testing_weekly_by_state;

select state,
       sum(tests_conducted) as total_tests
from testing_weekly_by_state
group by state
order by total_tests desc
limit 5;

select state,
       round(
           sum(positive_cases) /
           nullif(sum(tests_conducted), 0) * 100,
           2
       ) as positivity_rate
from testing_weekly_by_state
group by state
order by positivity_rate desc;

select state,
       sum(rtpcr_tests) as total_rtpcr_tests,
       sum(rat_tests) as total_rat_tests
from testing_weekly_by_state
group by state
order by state asc;

select week_start,
       round(
           sum(positive_cases) /
           nullif(sum(tests_conducted), 0) * 100,
           2
       ) as positivity_rate
from testing_weekly_by_state
group by week_start
having sum(tests_conducted) > 0
order by positivity_rate desc
limit 1;

select state,
       date,
       new_cases,
       z_score,
       spike_flag
from spike_detection_daily_state
where spike_flag = 1
order by state, date;

select state,
       sum(
           case
               when spike_flag = 1 then 1
               else 0
           end
       ) as total_spikes
from spike_detection_daily_state
group by state
order by total_spikes desc;

select state,
       count(*) as total_spikes
from spike_detection_daily_state
where spike_flag = 1
group by state
order by total_spikes desc
limit 1;

select state,
       date,
       new_cases,
       z_score
from spike_detection_daily_state
where z_score > 3
order by z_score desc;


select state,
       round(max(z_score), 2) as maximum_z_score,
       rank() over (
           order by max(z_score) desc
       ) as state_rank
from spike_detection_daily_state
group by state
having max(z_score) is not null
order by state_rank;

select sum(govt_beds) as total_government_beds
from healthcare_infrastructure;

select state,
       govt_beds as total_government_beds
from healthcare_infrastructure
order by govt_beds desc
limit 5;

select state,
       round(
           icu_beds / nullif(population, 0) * 100000,
           2
       ) as icu_beds_per_100k
from healthcare_infrastructure
order by icu_beds_per_100k desc;

select state,
       govt_beds,
       est_hospital_need,
       est_hospital_need - govt_beds as bed_shortage
from healthcare_infrastructure
where est_hospital_need > govt_beds
order by bed_shortage desc;

select state,
       govt_beds,
       est_hospital_need,
       round(bed_adequacy_ratio, 2) as bed_adequacy_ratio,
       case
           when bed_adequacy_ratio is null then 'Unknown'
           when bed_adequacy_ratio >= 1.0 then 'Adequate'
           when bed_adequacy_ratio >= 0.75 then 'Moderate Shortage'
           when bed_adequacy_ratio >= 0.50 then 'High Shortage'
           else 'Critical Shortage'
       end as healthcare_status
from healthcare_infrastructure
order by bed_adequacy_ratio asc;
use covid19_healthcare;
select age_group,
sum(cases) as total_cases
from age_demographics_by_state
group by age_group
order by total_cases desc;
select age_group,
sum(deaths) as total_deaths
from age_demographics_by_state
group by age_group
order by total_deaths desc
limit 1;

select age_group,
sum(cases) as total_cases,
sum(deaths) as total_deaths,
round(
sum(deaths) / nullif(sum(cases), 0) * 100, 2
) as cfr_pct
from age_demographics_by_state
group by age_group
order by cfr_pct desc;

select age_group,
       sum(cases) as total_cases,
       sum(hospitalized) as total_hospitalized,
       round(
           sum(hospitalized) / nullif(sum(cases), 0) * 100, 2
       ) as hospitalization_rate
from age_demographics_by_state
group by age_group
order by hospitalization_rate desc;

with age_cases as (
    select state_code,
           age_group,
           sum(cases) as total_cases
    from age_demographics_by_state
    group by state_code, age_group
),
ranked_age as (
    select *,
           dense_rank() over (
               partition by state_code
               order by total_cases desc
           ) as age_rank
    from age_cases
)
select state_code,
       age_group,
       total_cases,
       age_rank
from ranked_age
where age_rank = 1
order by state_code;

select state_code,
       sum(new_admissions) as total_admissions
from hospital_admissions_daily_state
group by state_code
order by total_admissions desc;

select state_code,
       sum(total_beds) as total_bed_days,
       sum(occupied_beds) as occupied_bed_days,
       round(
           sum(occupied_beds) / nullif(sum(total_beds), 0) * 100,
           2
       ) as occupancy_rate
from hospital_admissions_daily_state
group by state_code
order by occupancy_rate desc;

select state_code,
       date,
       total_beds,
       occupied_beds,
       round(
           occupied_beds / nullif(total_beds, 0) * 100,
           2
       ) as occupancy_rate
from hospital_admissions_daily_state
where occupied_beds / nullif(total_beds, 0) * 100 > 90
order by occupancy_rate desc;

select gender,
       sum(cases) as total_cases
from gender_demographics_by_state
group by gender
order by total_cases desc;

select gender,
       sum(cases) as total_cases,
       sum(deaths) as total_deaths,
       round(
           sum(deaths) / nullif(sum(cases), 0) * 100,
           2
       ) as cfr_pct
from gender_demographics_by_state
group by gender
order by cfr_pct desc;

select gender,
       sum(cases) as total_cases,
       round(
           sum(cases) / nullif(
               (select sum(cases)
                from gender_demographics_by_state), 0
           ) * 100,
           2
       ) as contribution_pct
from gender_demographics_by_state
group by gender
order by contribution_pct desc;

with gender_cases as (
    select state_code,
           gender,
           sum(cases) as total_cases
    from gender_demographics_by_state
    group by state_code, gender
),
ranked_gender as (
    select *,
           dense_rank() over (
               partition by state_code
               order by total_cases desc
           ) as gender_rank
    from gender_cases
)
select state_code,
       gender,
       total_cases,
       gender_rank
from ranked_gender
where gender_rank = 1
order by state_code;


with latest_vaccination as (
    select state_code,
           month,
           dose2_pct_population,
           row_number() over (
               partition by state_code
               order by month desc
           ) as rn
    from vaccination_monthly_by_state
)
select s.state,
       v.month,
       round(v.dose2_pct_population, 2) as vaccination_coverage,
       s.total_cases,
       s.total_deaths,
       round(
           s.total_deaths / nullif(s.total_cases, 0) * 100,
           2
       ) as cfr_pct
from state_summary as s
inner join latest_vaccination as v
    on s.state_code = v.state_code
where v.rn = 1
order by vaccination_coverage desc;

select s.state,
       s.total_cases,
       h.govt_beds,
       round(h.beds_per_1000, 2) as beds_per_1000
from state_summary as s
inner join healthcare_infrastructure as h
    on s.state_code = h.state_code
where s.total_cases > (
          select avg(total_cases)
          from state_summary
      )
  and h.beds_per_1000 < (
          select avg(beds_per_1000)
          from healthcare_infrastructure
      )
order by s.total_cases desc;

with testing_summary as (
    select state_code,
           sum(tests_conducted) as total_tests,
           sum(positive_cases) as total_positive_cases
    from testing_weekly_by_state
    group by state_code
),
hospital_summary as (
    select state_code,
           sum(new_admissions) as total_admissions
    from hospital_admissions_daily_state
    group by state_code
)
select s.state,
       t.total_tests,
       t.total_positive_cases,
       round(
           t.total_positive_cases /
           nullif(t.total_tests, 0) * 100,
           2
       ) as positivity_rate,
       h.total_admissions
from state_summary as s
inner join testing_summary as t
    on s.state_code = t.state_code
inner join hospital_summary as h
    on s.state_code = h.state_code
order by positivity_rate desc;

with spike_summary as (
    select state_code,
           sum(spike_flag) as total_spikes
    from spike_detection_daily_state
    group by state_code
),
occupancy_summary as (
    select state_code,
           sum(occupied_beds) /
           nullif(sum(total_beds), 0) * 100 as occupancy_rate
    from hospital_admissions_daily_state
    group by state_code
)
select s.state,
       sp.total_spikes,
       round(o.occupancy_rate, 2) as occupancy_rate
from state_summary as s
inner join spike_summary as sp
    on s.state_code = sp.state_code
inner join occupancy_summary as o
    on s.state_code = o.state_code
where sp.total_spikes > (
          select avg(total_spikes)
          from spike_summary
      )
  and o.occupancy_rate > 80
order by sp.total_spikes desc;


with latest_vaccination as (
    select state_code,
           dose2_pct_population,
           row_number() over (
               partition by state_code
               order by month desc
           ) as rn
    from vaccination_monthly_by_state
),
testing_summary as (
    select state_code,
           sum(tests_conducted) as total_tests,
           sum(positive_cases) as positive_cases
    from testing_weekly_by_state
    group by state_code
),
hospital_summary as (
    select state_code,
           sum(new_admissions) as total_admissions,
           sum(total_beds) as total_bed_days,
           sum(occupied_beds) as occupied_bed_days
    from hospital_admissions_daily_state
    group by state_code
)
select s.state,
       s.total_cases,
       s.total_deaths,
       s.total_recovered,
       round(
           s.total_deaths /
           nullif(s.total_cases, 0) * 100,
           2
       ) as cfr_pct,
       round(
           s.total_recovered /
           nullif(s.total_cases, 0) * 100,
           2
       ) as recovery_rate,
       round(v.dose2_pct_population, 2) as vaccination_coverage,
       t.total_tests,
       round(
           t.positive_cases /
           nullif(t.total_tests, 0) * 100,
           2
       ) as positivity_rate,
       h.govt_beds,
       h.icu_beds,
       round(h.beds_per_1000, 2) as beds_per_1000,
       a.total_admissions,
       round(
           a.occupied_bed_days /
           nullif(a.total_bed_days, 0) * 100,
           2
       ) as occupancy_rate
from state_summary as s
left join latest_vaccination as v
    on s.state_code = v.state_code
   and v.rn = 1
left join testing_summary as t
    on s.state_code = t.state_code
left join healthcare_infrastructure as h
    on s.state_code = h.state_code
left join hospital_summary as a
    on s.state_code = a.state_code
order by s.total_cases desc;

SELECT *
FROM vw_consolidated_healthcare;
SELECT COUNT(*) AS total_records
FROM vw_consolidated_healthcare;

select
    state_code,
    count(*) as duplicate_count
from vw_consolidated_healthcare
group by state_code
having count(*) > 1;

select
    state,
    total_cases,
    total_deaths,
    second_dose_coverage,
    bed_shortage,
    occupancy_rate
from vw_consolidated_healthcare
where bed_shortage > 0
order by bed_shortage desc
limit 10;
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.VIEWS
WHERE TABLE_SCHEMA = 'covid19_healthcare'
ORDER BY TABLE_NAME;

select count(*) as total_views
from information_schema.views
where table_schema = 'covid19_healthcare';

