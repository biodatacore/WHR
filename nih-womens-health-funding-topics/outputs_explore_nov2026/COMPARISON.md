# Total WHR figures, Oct 31 freeze vs Nov 30 refresh

Numbers are read from the pipeline outputs of each run. The Oct 31 column is the shipped v11e cache (RePORTER freeze 2026-10-31). The Nov 30 column rebuilds FY2026 and adds FY2027 from a RePORTER API v2 pull; FY2013-2025 are the shipped files, unchanged. Classification rules are unchanged.

## What was pulled

pull_started_utc 2026-12-13T03:56:24Z
pull_finished_utc 2026-12-13T04:04:35Z
freeze_date_added_to 2026-11-30
note RePORTER has no as-of snapshot. date_added on or before the freeze day is kept. Field values are those returned at pull time.
api_years 2026,2027
fy 2026 agency_list_meta_sum 70030 csv_rows 70030
fy 2026 all_agencies_meta_total 70031
fy 2027 agency_list_meta_sum 574 csv_rows 574
fy 2027 all_agencies_meta_total 574

The API has no as-of snapshot. The pull keeps records whose date_added is on or before 2026-11-30 and returns field values as of the pull (2026-12-13). Records added on or after 2026-12-01 are excluded. A live unbounded count on that day was 72,820 FY2026 records and 2,113 FY2027 records, of which 2,789 and 1,539 had date_added on or after 2026-12-01.

NIH fiscal year 2026 is 1 October 2025 through 30 September 2026. Awards in October and November 2026 are fiscal year 2027. The fetch is by fiscal year, so refreshing FY2026 makes that year more complete and does not include those awards. FY2027 is carried as a new partial year. Both FY2026 and FY2027 are marked incomplete on the figures: FY2026 is still a partial close-out (no intramural projects in either pull; December additions were left out by the date bound), and FY2027 covers only records added through 30 November 2026. The OLS window stays 2013-2026, the pipeline's main period. FY2027 is drawn on the figures and is not folded into that trend.

The documented FY2026 record count for the 2026-10-31 freeze is 69,809. This pull saved 70,030 FY2026 records (70,031 across every agency) and 574 FY2027 records.

## Record counts by fiscal year

| FY | NIH projects, Oct 31 | NIH projects, Nov 30 | WHR project-years, Oct 31 | WHR project-years, Nov 30 | API records, Nov 30 |
|---|---:|---:|---:|---:|---:|
| 2013 | 55618 | 55618 | 4525 | 4525 |  |
| 2014 | 55377 | 55377 | 4552 | 4552 |  |
| 2015 | 55726 | 55726 | 4507 | 4507 |  |
| 2016 | 57655 | 57655 | 4584 | 4584 |  |
| 2017 | 58606 | 58606 | 4731 | 4731 |  |
| 2018 | 61744 | 61744 | 5163 | 5163 |  |
| 2019 | 63559 | 63559 | 5407 | 5407 |  |
| 2020 | 66450 | 66450 | 5627 | 5627 |  |
| 2021 | 67666 | 67666 | 5795 | 5795 |  |
| 2022 | 68862 | 68862 | 6016 | 6016 |  |
| 2023 | 69569 | 69569 | 6237 | 6237 |  |
| 2024 | 68561 | 68561 | 6145 | 6145 |  |
| 2025 | 62743 | 62743 | 5681 | 5681 |  |
| 2026 | 57536 | 57747 | 5171 | 5184 | 70030 |
| 2027 |  | 294 |  | 31 | 574 |

WHR project-years FY2013-2026, from figure1_values: Oct 31 74141; Nov 30 74154. Including FY2027: 74185. The pipeline id whr_project_years counts every year in the run, so on the refresh it includes FY2027.

## Validation coverage of newly added grants

Newly added NIH project-years: 229 in FY2026 (not in the Oct 31 feature file) and 294 in FY2027, 523 in total. Removed FY2026 project-years: 18.
Of the 523 newly added project-years, 0 appear in the pooled manual-review sample (400 project-years, FY2013-2025) and 523 do not.
Those project-years are 512 core projects. 0 of those core projects appear in the validation sample; 512 do not.

## Headline numbers

| id | Oct 31 | Nov 30 | Difference |
|---|---:|---:|---:|
| pooled_1315 | 9.021843 | 9.021843 | 0.000000 |
| pooled_2325 | 8.934466 | 8.934466 | 0.000000 |
| ols_allnih_1326_slope | 0.017525 | 0.016878 | -0.000647 |
| ols_allnih_1326_lo | -0.048275 | -0.048451 | -0.000176 |
| ols_allnih_1326_hi | 0.083324 | 0.082207 | -0.001117 |
| ols_allnih_1325_slope | 0.001545 | 0.001545 | 0.000000 |
| ols_allnih_1325_lo | -0.066973 | -0.066973 | 0.000000 |
| ols_allnih_1325_hi | 0.070064 | 0.070064 | 0.000000 |
| whr_project_years | 74141.000000 | 74185.000000 | 44.000000 |
| v3_pct_min | 8.067356 | 8.067356 | 0.000000 |
| v3_pct_max | 9.389814 | 10.632725 | 1.242910 |

Headline text rounds the pooled shares to 9.02% and 8.93% and the 2013-2026 slope to three decimals. whr_project_years on the Nov 30 run includes FY2027.

## Figure 1 (values drawn)

| FY | NIH $B Oct 31 | NIH $B Nov 30 | WHR $B Oct 31 | WHR $B Nov 30 | WHR % Oct 31 | WHR % Nov 30 | WHR n Oct 31 | WHR n Nov 30 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2013 | 26.322 | 26.322 | 2.472 | 2.472 | 9.390 | 9.390 | 4525 | 4525 |
| 2014 | 27.183 | 27.183 | 2.434 | 2.434 | 8.955 | 8.955 | 4552 | 4552 |
| 2015 | 27.275 | 27.275 | 2.382 | 2.382 | 8.733 | 8.733 | 4507 | 4507 |
| 2016 | 30.134 | 30.134 | 2.431 | 2.431 | 8.067 | 8.067 | 4584 | 4584 |
| 2017 | 30.700 | 30.700 | 2.609 | 2.609 | 8.497 | 8.497 | 4731 | 4731 |
| 2018 | 32.890 | 32.890 | 2.789 | 2.789 | 8.479 | 8.479 | 5163 | 5163 |
| 2019 | 34.922 | 34.922 | 2.985 | 2.985 | 8.548 | 8.548 | 5407 | 5407 |
| 2020 | 39.763 | 39.763 | 3.229 | 3.229 | 8.122 | 8.122 | 5627 | 5627 |
| 2021 | 41.309 | 41.309 | 3.548 | 3.548 | 8.588 | 8.588 | 5795 | 5795 |
| 2022 | 42.297 | 42.297 | 3.718 | 3.718 | 8.791 | 8.791 | 6016 | 6016 |
| 2023 | 43.673 | 43.673 | 3.862 | 3.862 | 8.843 | 8.843 | 6237 | 6237 |
| 2024 | 42.728 | 42.728 | 3.772 | 3.772 | 8.828 | 8.828 | 6145 | 6145 |
| 2025 | 42.167 | 42.167 | 3.853 | 3.853 | 9.137 | 9.137 | 5681 | 5681 |
| 2026 | 37.144 | 37.242 | 3.440 | 3.440 | 9.261 | 9.238 | 5171 | 5184 |
| 2027 |  | 0.151 |  | 0.016 |  | 10.633 |  | 31 |

Figure 1 prints each share to one decimal. FY2026 and FY2027 are hatched.

## Figure 2 (every plotted share, % of WHR)

| Panel | FY | Series | Oct 31 | Nov 30 | Difference, pp |
|---|---:|---|---:|---:|---:|
| A | 2013 | Cross-cutting | 19.300 | 19.300 | 0.000 |
| A | 2014 | Cross-cutting | 21.088 | 21.088 | 0.000 |
| A | 2015 | Cross-cutting | 20.295 | 20.295 | 0.000 |
| A | 2016 | Cross-cutting | 20.033 | 20.033 | 0.000 |
| A | 2017 | Cross-cutting | 20.501 | 20.501 | 0.000 |
| A | 2018 | Cross-cutting | 21.525 | 21.525 | 0.000 |
| A | 2019 | Cross-cutting | 22.668 | 22.668 | 0.000 |
| A | 2020 | Cross-cutting | 22.383 | 22.383 | 0.000 |
| A | 2021 | Cross-cutting | 25.578 | 25.578 | 0.000 |
| A | 2022 | Cross-cutting | 25.416 | 25.416 | 0.000 |
| A | 2023 | Cross-cutting | 24.924 | 24.924 | 0.000 |
| A | 2024 | Cross-cutting | 25.975 | 25.975 | 0.000 |
| A | 2025 | Cross-cutting | 24.409 | 24.409 | 0.000 |
| A | 2026 | Cross-cutting | 24.482 | 24.491 | 0.009 |
| A | 2027 | Cross-cutting |  | 25.237 |  |
| A | 2013 | Predominant | 56.001 | 56.001 | 0.000 |
| A | 2014 | Predominant | 55.750 | 55.750 | 0.000 |
| A | 2015 | Predominant | 55.462 | 55.462 | 0.000 |
| A | 2016 | Predominant | 54.566 | 54.566 | 0.000 |
| A | 2017 | Predominant | 53.497 | 53.497 | 0.000 |
| A | 2018 | Predominant | 54.302 | 54.302 | 0.000 |
| A | 2019 | Predominant | 51.761 | 51.761 | 0.000 |
| A | 2020 | Predominant | 52.041 | 52.041 | 0.000 |
| A | 2021 | Predominant | 50.230 | 50.230 | 0.000 |
| A | 2022 | Predominant | 49.355 | 49.355 | 0.000 |
| A | 2023 | Predominant | 49.655 | 49.655 | 0.000 |
| A | 2024 | Predominant | 49.066 | 49.066 | 0.000 |
| A | 2025 | Predominant | 50.104 | 50.104 | 0.000 |
| A | 2026 | Predominant | 50.395 | 50.384 | -0.011 |
| A | 2027 | Predominant |  | 55.538 |  |
| A | 2013 | Profound | 12.844 | 12.844 | 0.000 |
| A | 2014 | Profound | 13.204 | 13.204 | 0.000 |
| A | 2015 | Profound | 12.872 | 12.872 | 0.000 |
| A | 2016 | Profound | 14.080 | 14.080 | 0.000 |
| A | 2017 | Profound | 14.855 | 14.855 | 0.000 |
| A | 2018 | Profound | 14.694 | 14.694 | 0.000 |
| A | 2019 | Profound | 15.910 | 15.910 | 0.000 |
| A | 2020 | Profound | 16.244 | 16.244 | 0.000 |
| A | 2021 | Profound | 16.390 | 16.390 | 0.000 |
| A | 2022 | Profound | 17.699 | 17.699 | 0.000 |
| A | 2023 | Profound | 18.216 | 18.216 | 0.000 |
| A | 2024 | Profound | 18.275 | 18.275 | 0.000 |
| A | 2025 | Profound | 19.435 | 19.435 | 0.000 |
| A | 2026 | Profound | 19.691 | 19.655 | -0.036 |
| A | 2027 | Profound |  | 18.641 |  |
| A | 2013 | Unclassified | 11.854 | 11.854 | 0.000 |
| A | 2014 | Unclassified | 9.957 | 9.957 | 0.000 |
| A | 2015 | Unclassified | 11.371 | 11.371 | 0.000 |
| A | 2016 | Unclassified | 11.322 | 11.322 | 0.000 |
| A | 2017 | Unclassified | 11.147 | 11.147 | 0.000 |
| A | 2018 | Unclassified | 9.479 | 9.479 | 0.000 |
| A | 2019 | Unclassified | 9.660 | 9.660 | 0.000 |
| A | 2020 | Unclassified | 9.332 | 9.332 | 0.000 |
| A | 2021 | Unclassified | 7.802 | 7.802 | 0.000 |
| A | 2022 | Unclassified | 7.529 | 7.529 | 0.000 |
| A | 2023 | Unclassified | 7.205 | 7.205 | 0.000 |
| A | 2024 | Unclassified | 6.684 | 6.684 | 0.000 |
| A | 2025 | Unclassified | 6.052 | 6.052 | 0.000 |
| A | 2026 | Unclassified | 5.432 | 5.470 | 0.038 |
| A | 2027 | Unclassified |  | 0.584 |  |
| B | 2013 | Female cancers | 30.135 | 30.135 | 0.000 |
| B | 2014 | Female cancers | 32.083 | 32.083 | 0.000 |
| B | 2015 | Female cancers | 31.789 | 31.789 | 0.000 |
| B | 2016 | Female cancers | 32.153 | 32.153 | 0.000 |
| B | 2017 | Female cancers | 32.064 | 32.064 | 0.000 |
| B | 2018 | Female cancers | 31.271 | 31.271 | 0.000 |
| B | 2019 | Female cancers | 28.800 | 28.800 | 0.000 |
| B | 2020 | Female cancers | 29.012 | 29.012 | 0.000 |
| B | 2021 | Female cancers | 26.320 | 26.320 | 0.000 |
| B | 2022 | Female cancers | 26.219 | 26.219 | 0.000 |
| B | 2023 | Female cancers | 26.495 | 26.495 | 0.000 |
| B | 2024 | Female cancers | 25.004 | 25.004 | 0.000 |
| B | 2025 | Female cancers | 25.211 | 25.211 | 0.000 |
| B | 2026 | Female cancers | 22.505 | 22.508 | 0.003 |
| B | 2027 | Female cancers |  | 11.045 |  |
| B | 2013 | Female-predominant conditions | 4.106 | 4.106 | 0.000 |
| B | 2014 | Female-predominant conditions | 4.216 | 4.216 | 0.000 |
| B | 2015 | Female-predominant conditions | 4.212 | 4.212 | 0.000 |
| B | 2016 | Female-predominant conditions | 4.162 | 4.162 | 0.000 |
| B | 2017 | Female-predominant conditions | 3.987 | 3.987 | 0.000 |
| B | 2018 | Female-predominant conditions | 4.309 | 4.309 | 0.000 |
| B | 2019 | Female-predominant conditions | 3.816 | 3.816 | 0.000 |
| B | 2020 | Female-predominant conditions | 4.166 | 4.166 | 0.000 |
| B | 2021 | Female-predominant conditions | 3.803 | 3.803 | 0.000 |
| B | 2022 | Female-predominant conditions | 3.958 | 3.958 | 0.000 |
| B | 2023 | Female-predominant conditions | 3.513 | 3.513 | 0.000 |
| B | 2024 | Female-predominant conditions | 3.704 | 3.704 | 0.000 |
| B | 2025 | Female-predominant conditions | 3.778 | 3.778 | 0.000 |
| B | 2026 | Female-predominant conditions | 4.166 | 4.162 | -0.003 |
| B | 2027 | Female-predominant conditions |  | 3.750 |  |
| B | 2013 | Gynecologic and reproductive conditions | 9.023 | 9.023 | 0.000 |
| B | 2014 | Gynecologic and reproductive conditions | 9.098 | 9.098 | 0.000 |
| B | 2015 | Gynecologic and reproductive conditions | 8.801 | 8.801 | 0.000 |
| B | 2016 | Gynecologic and reproductive conditions | 8.990 | 8.990 | 0.000 |
| B | 2017 | Gynecologic and reproductive conditions | 8.516 | 8.516 | 0.000 |
| B | 2018 | Gynecologic and reproductive conditions | 8.652 | 8.652 | 0.000 |
| B | 2019 | Gynecologic and reproductive conditions | 8.486 | 8.486 | 0.000 |
| B | 2020 | Gynecologic and reproductive conditions | 8.227 | 8.227 | 0.000 |
| B | 2021 | Gynecologic and reproductive conditions | 8.279 | 8.279 | 0.000 |
| B | 2022 | Gynecologic and reproductive conditions | 8.076 | 8.076 | 0.000 |
| B | 2023 | Gynecologic and reproductive conditions | 7.995 | 7.995 | 0.000 |
| B | 2024 | Gynecologic and reproductive conditions | 8.620 | 8.620 | 0.000 |
| B | 2025 | Gynecologic and reproductive conditions | 8.753 | 8.753 | 0.000 |
| B | 2026 | Gynecologic and reproductive conditions | 9.926 | 9.945 | 0.019 |
| B | 2027 | Gynecologic and reproductive conditions |  | 28.493 |  |
| B | 2013 | Maternal health | 12.867 | 12.867 | 0.000 |
| B | 2014 | Maternal health | 10.763 | 10.763 | 0.000 |
| B | 2015 | Maternal health | 10.835 | 10.835 | 0.000 |
| B | 2016 | Maternal health | 9.320 | 9.320 | 0.000 |
| B | 2017 | Maternal health | 8.713 | 8.713 | 0.000 |
| B | 2018 | Maternal health | 9.814 | 9.814 | 0.000 |
| B | 2019 | Maternal health | 10.631 | 10.631 | 0.000 |
| B | 2020 | Maternal health | 10.736 | 10.736 | 0.000 |
| B | 2021 | Maternal health | 12.083 | 12.083 | 0.000 |
| B | 2022 | Maternal health | 11.865 | 11.865 | 0.000 |
| B | 2023 | Maternal health | 12.543 | 12.543 | 0.000 |
| B | 2024 | Maternal health | 12.388 | 12.388 | 0.000 |
| B | 2025 | Maternal health | 13.084 | 13.084 | 0.000 |
| B | 2026 | Maternal health | 14.193 | 14.168 | -0.026 |
| B | 2027 | Maternal health |  | 13.908 |  |
| C | 2013 | Alzheimer's / dementia | 0.356 | 0.356 | 0.000 |
| C | 2014 | Alzheimer's / dementia | 0.298 | 0.298 | 0.000 |
| C | 2015 | Alzheimer's / dementia | 0.410 | 0.410 | 0.000 |
| C | 2016 | Alzheimer's / dementia | 0.663 | 0.663 | 0.000 |
| C | 2017 | Alzheimer's / dementia | 1.383 | 1.383 | 0.000 |
| C | 2018 | Alzheimer's / dementia | 0.942 | 0.942 | 0.000 |
| C | 2019 | Alzheimer's / dementia | 1.449 | 1.449 | 0.000 |
| C | 2020 | Alzheimer's / dementia | 1.844 | 1.844 | 0.000 |
| C | 2021 | Alzheimer's / dementia | 1.938 | 1.938 | 0.000 |
| C | 2022 | Alzheimer's / dementia | 2.449 | 2.449 | 0.000 |
| C | 2023 | Alzheimer's / dementia | 2.562 | 2.562 | 0.000 |
| C | 2024 | Alzheimer's / dementia | 2.756 | 2.756 | 0.000 |
| C | 2025 | Alzheimer's / dementia | 2.788 | 2.788 | 0.000 |
| C | 2026 | Alzheimer's / dementia | 2.900 | 2.918 | 0.019 |
| C | 2027 | Alzheimer's / dementia |  | 0.000 |  |
| C | 2013 | Autoimmune disease | 3.684 | 3.684 | 0.000 |
| C | 2014 | Autoimmune disease | 3.978 | 3.978 | 0.000 |
| C | 2015 | Autoimmune disease | 3.414 | 3.414 | 0.000 |
| C | 2016 | Autoimmune disease | 3.929 | 3.929 | 0.000 |
| C | 2017 | Autoimmune disease | 3.934 | 3.934 | 0.000 |
| C | 2018 | Autoimmune disease | 4.229 | 4.229 | 0.000 |
| C | 2019 | Autoimmune disease | 4.351 | 4.351 | 0.000 |
| C | 2020 | Autoimmune disease | 4.540 | 4.540 | 0.000 |
| C | 2021 | Autoimmune disease | 5.037 | 5.037 | 0.000 |
| C | 2022 | Autoimmune disease | 4.118 | 4.118 | 0.000 |
| C | 2023 | Autoimmune disease | 3.894 | 3.894 | 0.000 |
| C | 2024 | Autoimmune disease | 4.177 | 4.177 | 0.000 |
| C | 2025 | Autoimmune disease | 4.676 | 4.676 | 0.000 |
| C | 2026 | Autoimmune disease | 4.788 | 4.788 | 0.000 |
| C | 2027 | Autoimmune disease |  | 10.050 |  |
| C | 2013 | Cardiovascular disease | 3.071 | 3.071 | 0.000 |
| C | 2014 | Cardiovascular disease | 3.229 | 3.229 | 0.000 |
| C | 2015 | Cardiovascular disease | 3.104 | 3.104 | 0.000 |
| C | 2016 | Cardiovascular disease | 3.473 | 3.473 | 0.000 |
| C | 2017 | Cardiovascular disease | 3.451 | 3.451 | 0.000 |
| C | 2018 | Cardiovascular disease | 3.646 | 3.646 | 0.000 |
| C | 2019 | Cardiovascular disease | 3.810 | 3.810 | 0.000 |
| C | 2020 | Cardiovascular disease | 3.826 | 3.826 | 0.000 |
| C | 2021 | Cardiovascular disease | 3.823 | 3.823 | 0.000 |
| C | 2022 | Cardiovascular disease | 4.788 | 4.788 | 0.000 |
| C | 2023 | Cardiovascular disease | 5.129 | 5.129 | 0.000 |
| C | 2024 | Cardiovascular disease | 4.947 | 4.947 | 0.000 |
| C | 2025 | Cardiovascular disease | 5.422 | 5.422 | 0.000 |
| C | 2026 | Cardiovascular disease | 5.197 | 5.203 | 0.006 |
| C | 2027 | Cardiovascular disease |  | 2.358 |  |
| C | 2013 | Depression / anxiety | 2.452 | 2.452 | 0.000 |
| C | 2014 | Depression / anxiety | 2.210 | 2.210 | 0.000 |
| C | 2015 | Depression / anxiety | 2.232 | 2.232 | 0.000 |
| C | 2016 | Depression / anxiety | 2.061 | 2.061 | 0.000 |
| C | 2017 | Depression / anxiety | 2.490 | 2.490 | 0.000 |
| C | 2018 | Depression / anxiety | 2.230 | 2.230 | 0.000 |
| C | 2019 | Depression / anxiety | 2.585 | 2.585 | 0.000 |
| C | 2020 | Depression / anxiety | 2.566 | 2.566 | 0.000 |
| C | 2021 | Depression / anxiety | 2.574 | 2.574 | 0.000 |
| C | 2022 | Depression / anxiety | 2.488 | 2.488 | 0.000 |
| C | 2023 | Depression / anxiety | 2.710 | 2.710 | 0.000 |
| C | 2024 | Depression / anxiety | 2.762 | 2.762 | 0.000 |
| C | 2025 | Depression / anxiety | 2.538 | 2.538 | 0.000 |
| C | 2026 | Depression / anxiety | 2.977 | 2.976 | -0.001 |
| C | 2027 | Depression / anxiety |  | 4.577 |  |
| C | 2013 | Diabetes / obesity | 2.733 | 2.733 | 0.000 |
| C | 2014 | Diabetes / obesity | 2.912 | 2.912 | 0.000 |
| C | 2015 | Diabetes / obesity | 3.020 | 3.020 | 0.000 |
| C | 2016 | Diabetes / obesity | 3.259 | 3.259 | 0.000 |
| C | 2017 | Diabetes / obesity | 2.937 | 2.937 | 0.000 |
| C | 2018 | Diabetes / obesity | 3.052 | 3.052 | 0.000 |
| C | 2019 | Diabetes / obesity | 3.139 | 3.139 | 0.000 |
| C | 2020 | Diabetes / obesity | 2.972 | 2.972 | 0.000 |
| C | 2021 | Diabetes / obesity | 2.646 | 2.646 | 0.000 |
| C | 2022 | Diabetes / obesity | 2.965 | 2.965 | 0.000 |
| C | 2023 | Diabetes / obesity | 2.840 | 2.840 | 0.000 |
| C | 2024 | Diabetes / obesity | 2.753 | 2.753 | 0.000 |
| C | 2025 | Diabetes / obesity | 2.892 | 2.892 | 0.000 |
| C | 2026 | Diabetes / obesity | 2.939 | 2.872 | -0.067 |
| C | 2027 | Diabetes / obesity |  | 0.000 |  |
| D | 2013 | Breast | 20.864 | 20.864 | 0.000 |
| D | 2014 | Breast | 20.996 | 20.996 | 0.000 |
| D | 2015 | Breast | 21.131 | 21.131 | 0.000 |
| D | 2016 | Breast | 20.738 | 20.738 | 0.000 |
| D | 2017 | Breast | 20.055 | 20.055 | 0.000 |
| D | 2018 | Breast | 19.907 | 19.907 | 0.000 |
| D | 2019 | Breast | 18.157 | 18.157 | 0.000 |
| D | 2020 | Breast | 17.964 | 17.964 | 0.000 |
| D | 2021 | Breast | 15.838 | 15.838 | 0.000 |
| D | 2022 | Breast | 15.645 | 15.645 | 0.000 |
| D | 2023 | Breast | 15.614 | 15.614 | 0.000 |
| D | 2024 | Breast | 14.565 | 14.565 | 0.000 |
| D | 2025 | Breast | 15.012 | 15.012 | 0.000 |
| D | 2026 | Breast | 13.961 | 13.961 | -0.000 |
| D | 2027 | Breast |  | 9.323 |  |
| D | 2013 | Cervical/HPV | 2.583 | 2.583 | 0.000 |
| D | 2014 | Cervical/HPV | 2.713 | 2.713 | 0.000 |
| D | 2015 | Cervical/HPV | 2.659 | 2.659 | 0.000 |
| D | 2016 | Cervical/HPV | 2.934 | 2.934 | 0.000 |
| D | 2017 | Cervical/HPV | 3.538 | 3.538 | 0.000 |
| D | 2018 | Cervical/HPV | 2.965 | 2.965 | 0.000 |
| D | 2019 | Cervical/HPV | 3.244 | 3.244 | 0.000 |
| D | 2020 | Cervical/HPV | 3.368 | 3.368 | 0.000 |
| D | 2021 | Cervical/HPV | 3.686 | 3.686 | 0.000 |
| D | 2022 | Cervical/HPV | 4.171 | 4.171 | 0.000 |
| D | 2023 | Cervical/HPV | 4.281 | 4.281 | 0.000 |
| D | 2024 | Cervical/HPV | 3.919 | 3.919 | 0.000 |
| D | 2025 | Cervical/HPV | 3.659 | 3.659 | 0.000 |
| D | 2026 | Cervical/HPV | 2.701 | 2.701 | -0.001 |
| D | 2027 | Cervical/HPV |  | 0.000 |  |
| D | 2013 | Contraception | 0.870 | 0.870 | 0.000 |
| D | 2014 | Contraception | 1.091 | 1.091 | 0.000 |
| D | 2015 | Contraception | 1.117 | 1.117 | 0.000 |
| D | 2016 | Contraception | 1.177 | 1.177 | 0.000 |
| D | 2017 | Contraception | 0.950 | 0.950 | 0.000 |
| D | 2018 | Contraception | 1.138 | 1.138 | 0.000 |
| D | 2019 | Contraception | 1.229 | 1.229 | 0.000 |
| D | 2020 | Contraception | 1.115 | 1.115 | 0.000 |
| D | 2021 | Contraception | 1.128 | 1.128 | 0.000 |
| D | 2022 | Contraception | 1.112 | 1.112 | 0.000 |
| D | 2023 | Contraception | 1.098 | 1.098 | 0.000 |
| D | 2024 | Contraception | 1.264 | 1.264 | 0.000 |
| D | 2025 | Contraception | 1.060 | 1.060 | 0.000 |
| D | 2026 | Contraception | 0.858 | 0.863 | 0.005 |
| D | 2027 | Contraception |  | 0.000 |  |
| D | 2013 | Endometriosis | 0.280 | 0.280 | 0.000 |
| D | 2014 | Endometriosis | 0.286 | 0.286 | 0.000 |
| D | 2015 | Endometriosis | 0.280 | 0.280 | 0.000 |
| D | 2016 | Endometriosis | 0.286 | 0.286 | 0.000 |
| D | 2017 | Endometriosis | 0.183 | 0.183 | 0.000 |
| D | 2018 | Endometriosis | 0.212 | 0.212 | 0.000 |
| D | 2019 | Endometriosis | 0.302 | 0.302 | 0.000 |
| D | 2020 | Endometriosis | 0.334 | 0.334 | 0.000 |
| D | 2021 | Endometriosis | 0.384 | 0.384 | 0.000 |
| D | 2022 | Endometriosis | 0.456 | 0.456 | 0.000 |
| D | 2023 | Endometriosis | 0.477 | 0.477 | 0.000 |
| D | 2024 | Endometriosis | 0.531 | 0.531 | 0.000 |
| D | 2025 | Endometriosis | 0.623 | 0.623 | 0.000 |
| D | 2026 | Endometriosis | 0.688 | 0.688 | -0.000 |
| D | 2027 | Endometriosis |  | 0.000 |  |
| D | 2013 | Fibroids | 0.641 | 0.641 | 0.000 |
| D | 2014 | Fibroids | 0.636 | 0.636 | 0.000 |
| D | 2015 | Fibroids | 0.532 | 0.532 | 0.000 |
| D | 2016 | Fibroids | 0.697 | 0.697 | 0.000 |
| D | 2017 | Fibroids | 0.654 | 0.654 | 0.000 |
| D | 2018 | Fibroids | 0.690 | 0.690 | 0.000 |
| D | 2019 | Fibroids | 0.773 | 0.773 | 0.000 |
| D | 2020 | Fibroids | 0.740 | 0.740 | 0.000 |
| D | 2021 | Fibroids | 0.741 | 0.741 | 0.000 |
| D | 2022 | Fibroids | 0.653 | 0.653 | 0.000 |
| D | 2023 | Fibroids | 0.628 | 0.628 | 0.000 |
| D | 2024 | Fibroids | 0.571 | 0.571 | 0.000 |
| D | 2025 | Fibroids | 0.633 | 0.633 | 0.000 |
| D | 2026 | Fibroids | 0.592 | 0.592 | -0.000 |
| D | 2027 | Fibroids |  | 3.737 |  |
| D | 2013 | Gyn oncology (general) | 0.877 | 0.877 | 0.000 |
| D | 2014 | Gyn oncology (general) | 1.713 | 1.713 | 0.000 |
| D | 2015 | Gyn oncology (general) | 1.780 | 1.780 | 0.000 |
| D | 2016 | Gyn oncology (general) | 1.527 | 1.527 | 0.000 |
| D | 2017 | Gyn oncology (general) | 1.417 | 1.417 | 0.000 |
| D | 2018 | Gyn oncology (general) | 1.446 | 1.446 | 0.000 |
| D | 2019 | Gyn oncology (general) | 1.074 | 1.074 | 0.000 |
| D | 2020 | Gyn oncology (general) | 1.131 | 1.131 | 0.000 |
| D | 2021 | Gyn oncology (general) | 0.985 | 0.985 | 0.000 |
| D | 2022 | Gyn oncology (general) | 1.024 | 1.024 | 0.000 |
| D | 2023 | Gyn oncology (general) | 1.128 | 1.128 | 0.000 |
| D | 2024 | Gyn oncology (general) | 1.113 | 1.113 | 0.000 |
| D | 2025 | Gyn oncology (general) | 1.137 | 1.137 | 0.000 |
| D | 2026 | Gyn oncology (general) | 1.069 | 1.069 | -0.000 |
| D | 2027 | Gyn oncology (general) |  | 0.000 |  |
| D | 2013 | Infertility/ART | 2.528 | 2.528 | 0.000 |
| D | 2014 | Infertility/ART | 2.489 | 2.489 | 0.000 |
| D | 2015 | Infertility/ART | 2.423 | 2.423 | 0.000 |
| D | 2016 | Infertility/ART | 2.454 | 2.454 | 0.000 |
| D | 2017 | Infertility/ART | 2.478 | 2.478 | 0.000 |
| D | 2018 | Infertility/ART | 2.616 | 2.616 | 0.000 |
| D | 2019 | Infertility/ART | 2.547 | 2.547 | 0.000 |
| D | 2020 | Infertility/ART | 2.598 | 2.598 | 0.000 |
| D | 2021 | Infertility/ART | 2.662 | 2.662 | 0.000 |
| D | 2022 | Infertility/ART | 2.396 | 2.396 | 0.000 |
| D | 2023 | Infertility/ART | 2.630 | 2.630 | 0.000 |
| D | 2024 | Infertility/ART | 2.818 | 2.818 | 0.000 |
| D | 2025 | Infertility/ART | 2.598 | 2.598 | 0.000 |
| D | 2026 | Infertility/ART | 2.788 | 2.787 | -0.001 |
| D | 2027 | Infertility/ART |  | 13.947 |  |
| D | 2013 | Menopause | 2.131 | 2.131 | 0.000 |
| D | 2014 | Menopause | 1.915 | 1.915 | 0.000 |
| D | 2015 | Menopause | 1.886 | 1.886 | 0.000 |
| D | 2016 | Menopause | 1.990 | 1.990 | 0.000 |
| D | 2017 | Menopause | 2.236 | 2.236 | 0.000 |
| D | 2018 | Menopause | 1.873 | 1.873 | 0.000 |
| D | 2019 | Menopause | 1.966 | 1.966 | 0.000 |
| D | 2020 | Menopause | 1.629 | 1.629 | 0.000 |
| D | 2021 | Menopause | 1.648 | 1.648 | 0.000 |
| D | 2022 | Menopause | 1.693 | 1.693 | 0.000 |
| D | 2023 | Menopause | 1.586 | 1.586 | 0.000 |
| D | 2024 | Menopause | 1.655 | 1.655 | 0.000 |
| D | 2025 | Menopause | 1.951 | 1.951 | 0.000 |
| D | 2026 | Menopause | 2.521 | 2.519 | -0.002 |
| D | 2027 | Menopause |  | 6.657 |  |
| D | 2013 | Osteoporosis | 0.938 | 0.938 | 0.000 |
| D | 2014 | Osteoporosis | 0.895 | 0.895 | 0.000 |
| D | 2015 | Osteoporosis | 0.901 | 0.901 | 0.000 |
| D | 2016 | Osteoporosis | 0.797 | 0.797 | 0.000 |
| D | 2017 | Osteoporosis | 0.936 | 0.936 | 0.000 |
| D | 2018 | Osteoporosis | 1.336 | 1.336 | 0.000 |
| D | 2019 | Osteoporosis | 0.884 | 0.884 | 0.000 |
| D | 2020 | Osteoporosis | 1.228 | 1.228 | 0.000 |
| D | 2021 | Osteoporosis | 0.889 | 0.889 | 0.000 |
| D | 2022 | Osteoporosis | 1.033 | 1.033 | 0.000 |
| D | 2023 | Osteoporosis | 0.928 | 0.928 | 0.000 |
| D | 2024 | Osteoporosis | 0.938 | 0.938 | 0.000 |
| D | 2025 | Osteoporosis | 0.733 | 0.733 | 0.000 |
| D | 2026 | Osteoporosis | 0.791 | 0.791 | -0.000 |
| D | 2027 | Osteoporosis |  | 0.000 |  |
| D | 2013 | Ovarian | 5.009 | 5.009 | 0.000 |
| D | 2014 | Ovarian | 5.596 | 5.596 | 0.000 |
| D | 2015 | Ovarian | 4.976 | 4.976 | 0.000 |
| D | 2016 | Ovarian | 5.911 | 5.911 | 0.000 |
| D | 2017 | Ovarian | 6.171 | 6.171 | 0.000 |
| D | 2018 | Ovarian | 6.020 | 6.020 | 0.000 |
| D | 2019 | Ovarian | 5.626 | 5.626 | 0.000 |
| D | 2020 | Ovarian | 5.630 | 5.630 | 0.000 |
| D | 2021 | Ovarian | 5.206 | 5.206 | 0.000 |
| D | 2022 | Ovarian | 4.761 | 4.761 | 0.000 |
| D | 2023 | Ovarian | 4.748 | 4.748 | 0.000 |
| D | 2024 | Ovarian | 4.573 | 4.573 | 0.000 |
| D | 2025 | Ovarian | 4.317 | 4.317 | 0.000 |
| D | 2026 | Ovarian | 3.728 | 3.733 | 0.005 |
| D | 2027 | Ovarian |  | 0.000 |  |
| D | 2013 | PCOS | 0.360 | 0.360 | 0.000 |
| D | 2014 | PCOS | 0.263 | 0.263 | 0.000 |
| D | 2015 | PCOS | 0.336 | 0.336 | 0.000 |
| D | 2016 | PCOS | 0.347 | 0.347 | 0.000 |
| D | 2017 | PCOS | 0.333 | 0.333 | 0.000 |
| D | 2018 | PCOS | 0.334 | 0.334 | 0.000 |
| D | 2019 | PCOS | 0.294 | 0.294 | 0.000 |
| D | 2020 | PCOS | 0.267 | 0.267 | 0.000 |
| D | 2021 | PCOS | 0.214 | 0.214 | 0.000 |
| D | 2022 | PCOS | 0.190 | 0.190 | 0.000 |
| D | 2023 | PCOS | 0.207 | 0.207 | 0.000 |
| D | 2024 | PCOS | 0.193 | 0.193 | 0.000 |
| D | 2025 | PCOS | 0.224 | 0.224 | 0.000 |
| D | 2026 | PCOS | 0.333 | 0.333 | -0.000 |
| D | 2027 | PCOS |  | 0.000 |  |
| D | 2013 | Uterine/endometrial | 0.796 | 0.796 | 0.000 |
| D | 2014 | Uterine/endometrial | 1.079 | 1.079 | 0.000 |
| D | 2015 | Uterine/endometrial | 1.247 | 1.247 | 0.000 |
| D | 2016 | Uterine/endometrial | 1.036 | 1.036 | 0.000 |
| D | 2017 | Uterine/endometrial | 0.924 | 0.924 | 0.000 |
| D | 2018 | Uterine/endometrial | 0.980 | 0.980 | 0.000 |
| D | 2019 | Uterine/endometrial | 0.770 | 0.770 | 0.000 |
| D | 2020 | Uterine/endometrial | 0.976 | 0.976 | 0.000 |
| D | 2021 | Uterine/endometrial | 0.677 | 0.677 | 0.000 |
| D | 2022 | Uterine/endometrial | 0.709 | 0.709 | 0.000 |
| D | 2023 | Uterine/endometrial | 0.816 | 0.816 | 0.000 |
| D | 2024 | Uterine/endometrial | 0.866 | 0.866 | 0.000 |
| D | 2025 | Uterine/endometrial | 1.143 | 1.143 | 0.000 |
| D | 2026 | Uterine/endometrial | 1.052 | 1.052 | -0.000 |
| D | 2027 | Uterine/endometrial |  | 1.722 |  |
| D | 2013 | Vulvovaginal/pelvic floor | 2.341 | 2.341 | 0.000 |
| D | 2014 | Vulvovaginal/pelvic floor | 2.485 | 2.485 | 0.000 |
| D | 2015 | Vulvovaginal/pelvic floor | 2.299 | 2.299 | 0.000 |
| D | 2016 | Vulvovaginal/pelvic floor | 2.208 | 2.208 | 0.000 |
| D | 2017 | Vulvovaginal/pelvic floor | 1.781 | 1.781 | 0.000 |
| D | 2018 | Vulvovaginal/pelvic floor | 1.883 | 1.883 | 0.000 |
| D | 2019 | Vulvovaginal/pelvic floor | 1.485 | 1.485 | 0.000 |
| D | 2020 | Vulvovaginal/pelvic floor | 1.624 | 1.624 | 0.000 |
| D | 2021 | Vulvovaginal/pelvic floor | 1.597 | 1.597 | 0.000 |
| D | 2022 | Vulvovaginal/pelvic floor | 1.607 | 1.607 | 0.000 |
| D | 2023 | Vulvovaginal/pelvic floor | 1.424 | 1.424 | 0.000 |
| D | 2024 | Vulvovaginal/pelvic floor | 1.636 | 1.636 | 0.000 |
| D | 2025 | Vulvovaginal/pelvic floor | 1.684 | 1.684 | 0.000 |
| D | 2026 | Vulvovaginal/pelvic floor | 2.198 | 2.214 | 0.017 |
| D | 2027 | Vulvovaginal/pelvic floor |  | 4.151 |  |

## Every key number written by the pipeline

| id | Oct 31 | Nov 30 | Difference |
|---|---:|---:|---:|
| aapc_allnih_1326 | -0.234744 | -0.239945 | -0.005201 |
| aapc_allnih_1326_hi | 0.063501 | 0.056313 | -0.007188 |
| aapc_allnih_1326_lo | -0.532100 | -0.535325 | -0.003226 |
| alz_cat_whr_1315 | 0.354372 | 0.354372 | 0.000000 |
| alz_cat_whr_2325 | 2.701446 | 2.701446 | 0.000000 |
| breast_share_whr_1315 | 20.995575 | 20.995575 | 0.000000 |
| breast_share_whr_2325 | 15.067727 | 15.067727 | 0.000000 |
| cat_nih_1315_Cross-cutting | 1.824477 | 1.824477 | 0.000000 |
| cat_nih_1315_Predominant | 5.028869 | 5.028869 | 0.000000 |
| cat_nih_1315_Profound | 1.170452 | 1.170452 | 0.000000 |
| cat_nih_1315_Unclassified | 0.998044 | 0.998044 | 0.000000 |
| cat_nih_2325_Cross-cutting | 2.242244 | 2.242244 | 0.000000 |
| cat_nih_2325_Predominant | 4.432585 | 4.432585 | 0.000000 |
| cat_nih_2325_Profound | 1.665753 | 1.665753 | 0.000000 |
| cat_nih_2325_Unclassified | 0.593884 | 0.593884 | 0.000000 |
| cat_pred_whr_1315 | 55.741043 | 55.741043 | 0.000000 |
| cat_pred_whr_2325 | 49.612196 | 49.612196 | 0.000000 |
| cat_pred_whr_trend | -0.639878 | -0.639878 | 0.000000 |
| cat_pred_whr_trend_hi | -0.527259 | -0.527259 | 0.000000 |
| cat_pred_whr_trend_lo | -0.752496 | -0.752496 | 0.000000 |
| cat_prof_whr_1315 | 12.973538 | 12.973538 | 0.000000 |
| cat_prof_whr_2325 | 18.644130 | 18.644130 | 0.000000 |
| cat_prof_whr_trend | 0.559076 | 0.559076 | 0.000000 |
| cat_prof_whr_trend_hi | 0.607447 | 0.607447 | 0.000000 |
| cat_prof_whr_trend_lo | 0.510705 | 0.510705 | 0.000000 |
| cat_whr_1315_Cross-cutting | 20.222888 | 20.222888 | 0.000000 |
| cat_whr_1315_Predominant | 55.741043 | 55.741043 | 0.000000 |
| cat_whr_1315_Profound | 12.973538 | 12.973538 | 0.000000 |
| cat_whr_1315_Unclassified | 11.062531 | 11.062531 | 0.000000 |
| cat_whr_2325_Cross-cutting | 25.096559 | 25.096559 | 0.000000 |
| cat_whr_2325_Predominant | 49.612196 | 49.612196 | 0.000000 |
| cat_whr_2325_Profound | 18.644130 | 18.644130 | 0.000000 |
| cat_whr_2325_Unclassified | 6.647115 | 6.647115 | 0.000000 |
| cvd_any_whr_1315 | 6.550789 | 6.550789 | 0.000000 |
| cvd_any_whr_2325 | 12.634664 | 12.634664 | 0.000000 |
| cvd_whr_1315 | 3.134516 | 3.134516 | 0.000000 |
| cvd_whr_2325 | 5.167458 | 5.167458 | 0.000000 |
| cvd_whr_trend | 0.195958 | 0.195958 | 0.000000 |
| cvd_whr_trend_hi | 0.233995 | 0.233995 | 0.000000 |
| cvd_whr_trend_lo | 0.157921 | 0.157921 | 0.000000 |
| femcancer_1315 | 2.787923 | 2.787923 | 0.000000 |
| femcancer_2325 | 2.232565 | 2.232565 | 0.000000 |
| femcancer_trend | -0.058465 | -0.058465 | 0.000000 |
| femcancer_trend_hi | -0.047962 | -0.047962 | 0.000000 |
| femcancer_trend_lo | -0.068968 | -0.068968 | 0.000000 |
| fempred_change | 0.268448 | 0.268448 | 0.000000 |
| femspec_change | -0.055556 | -0.055556 | 0.000000 |
| femspec_trend_p | 0.309478 | 0.309478 | 0.000000 |
| grp_1315_2 | 0.992141 | 0.992141 | 0.000000 |
| grp_1315_3 | 2.787923 | 2.787923 | 0.000000 |
| grp_1315_4 | 1.043172 | 1.043172 | 0.000000 |
| grp_1315_5 | 1.799294 | 1.799294 | 0.000000 |
| grp_1315_6 | 0.575525 | 0.575525 | 0.000000 |
| grp_1315_7 | 1.003846 | 1.003846 | 0.000000 |
| grp_1315_G | 0.819942 | 0.819942 | 0.000000 |
| grp_2325_2 | 1.007343 | 1.007343 | 0.000000 |
| grp_2325_3 | 2.232565 | 2.232565 | 0.000000 |
| grp_2325_4 | 1.311620 | 1.311620 | 0.000000 |
| grp_2325_5 | 2.099164 | 2.099164 | 0.000000 |
| grp_2325_6 | 0.917815 | 0.917815 | 0.000000 |
| grp_2325_7 | 0.601573 | 0.601573 | 0.000000 |
| grp_2325_G | 0.764387 | 0.764387 | 0.000000 |
| grp_change_2 | 0.015202 | 0.015202 | 0.000000 |
| grp_change_3 | -0.555358 | -0.555358 | 0.000000 |
| grp_change_4 | 0.268448 | 0.268448 | 0.000000 |
| grp_change_5 | 0.299870 | 0.299870 | 0.000000 |
| grp_change_6 | 0.342290 | 0.342290 | 0.000000 |
| grp_change_7 | -0.402273 | -0.402273 | 0.000000 |
| grp_change_G | -0.055556 | -0.055556 | 0.000000 |
| imp_notext_musd | 1228.619251 | 1228.619251 | 0.000000 |
| imp_notext_n | 47.000000 | 47.000000 | 0.000000 |
| imp_rate_observed_pct | 6.390658 | 6.390658 | 0.000000 |
| imp_sens_added_musd | 78.516857 | 78.516857 | 0.000000 |
| maternal_change | 0.015202 | 0.015202 | 0.000000 |
| maternal_exclkey_change | 0.112585 | 0.112585 | 0.000000 |
| maternal_exclkey_trend | 0.015502 | 0.015502 | 0.000000 |
| maternal_exclkey_trend_hi | 0.023078 | 0.023078 | 0.000000 |
| maternal_exclkey_trend_lo | 0.007926 | 0.007926 | 0.000000 |
| maternal_trend | 0.007111 | 0.007111 | 0.000000 |
| maternal_trend_p | 0.568872 | 0.568872 | 0.000000 |
| mean_diff_nasemcomp_vs_nasem_1323 | 0.132596 | 0.132596 | 0.000000 |
| mean_diff_vs_nasem_1323 | -0.223438 | -0.223438 | 0.000000 |
| nasemcomp_pct_max | 9.741430 | 10.975719 | 1.234289 |
| nasemcomp_pct_min | 8.371441 | 8.371441 | 0.000000 |
| nasemcomp_pct_min_v | 8.371441 | 8.371441 | 0.000000 |
| nih_B_2013 | 26.322201 | 26.322201 | 0.000000 |
| nih_B_2023 | 43.673189 | 43.673189 | 0.000000 |
| ols_allnih_1325_hi | 0.070064 | 0.070064 | 0.000000 |
| ols_allnih_1325_lo | -0.066973 | -0.066973 | 0.000000 |
| ols_allnih_1325_slope | 0.001545 | 0.001545 | 0.000000 |
| ols_allnih_1326_hi | 0.083324 | 0.082207 | -0.001117 |
| ols_allnih_1326_lo | -0.048275 | -0.048451 | -0.000176 |
| ols_allnih_1326_slope | 0.017525 | 0.016878 | -0.000647 |
| ols_allnih_1326_strict_slope | 0.121203 | 0.121061 | -0.000143 |
| other_change | -0.402273 | -0.402273 | 0.000000 |
| pooled_1315 | 9.021843 | 9.021843 | 0.000000 |
| pooled_2325 | 8.934466 | 8.934466 | 0.000000 |
| pooled_excl3m_1315 | 9.021843 | 9.021843 | 0.000000 |
| pooled_excl3m_2325 | 8.766697 | 8.766697 | 0.000000 |
| pooled_exclkey_1315 | 8.678465 | 8.678465 | 0.000000 |
| pooled_exclkey_2325 | 8.597269 | 8.597269 | 0.000000 |
| pooled_imp_sens_2325 | 8.967778 | 8.967778 | 0.000000 |
| seg_allnih_1326_first_apc | -4.540457 | -4.528440 | 0.012017 |
| seg_allnih_1326_second_apc | 1.094450 | 1.083781 | -0.010668 |
| sexdiffgrp_change | 0.299870 | 0.299870 | 0.000000 |
| strict_pct_max | 5.142011 | 7.959716 | 2.817704 |
| strict_pct_min | 3.275921 | 3.275921 | 0.000000 |
| sub_whr_change_alzheimer | 2.391154 | 2.391154 | 0.000000 |
| sub_whr_change_breast | -5.927848 | -5.927848 | 0.000000 |
| sub_whr_change_cervical | 1.302169 | 1.302169 | 0.000000 |
| sub_whr_change_cohorts | -2.781027 | -2.781027 | 0.000000 |
| sub_whr_change_equity | 3.057162 | 3.057162 | 0.000000 |
| sub_whr_change_hiv | -1.569744 | -1.569744 | 0.000000 |
| sub_whr_change_ovarian | -0.647803 | -0.647803 | 0.000000 |
| sub_whr_change_postpartum | 1.508735 | 1.508735 | 0.000000 |
| sub_whr_change_sexdiffbio | 2.650041 | 2.650041 | 0.000000 |
| sub_whr_change_substance | 1.120026 | 1.120026 | 0.000000 |
| sub_whr_change_vulvo | -0.794786 | -0.794786 | 0.000000 |
| v3_pct_2013 | 9.389814 | 9.389814 | 0.000000 |
| v3_pct_2014 | 8.955279 | 8.955279 | 0.000000 |
| v3_pct_2015 | 8.733069 | 8.733069 | 0.000000 |
| v3_pct_2016 | 8.067356 | 8.067356 | 0.000000 |
| v3_pct_2017 | 8.497035 | 8.497035 | 0.000000 |
| v3_pct_2018 | 8.478561 | 8.478561 | 0.000000 |
| v3_pct_2019 | 8.547897 | 8.547897 | 0.000000 |
| v3_pct_2020 | 8.121525 | 8.121525 | 0.000000 |
| v3_pct_2021 | 8.587750 | 8.587750 | 0.000000 |
| v3_pct_2022 | 8.790854 | 8.790854 | 0.000000 |
| v3_pct_2023 | 8.843040 | 8.843040 | 0.000000 |
| v3_pct_2024 | 8.828452 | 8.828452 | 0.000000 |
| v3_pct_2025 | 9.136584 | 9.136584 | 0.000000 |
| v3_pct_2026 | 9.260650 | 9.238011 | -0.022639 |
| v3_pct_2027 |  | 10.632725 |  |
| v3_pct_imp_2020 | 8.211278 | 8.211278 | 0.000000 |
| v3_pct_imp_2024 | 8.928688 | 8.928688 | 0.000000 |
| v3_pct_max | 9.389814 | 10.632725 | 1.242910 |
| v3_pct_min | 8.067356 | 8.067356 | 0.000000 |
| violence_1315 | 0.575525 | 0.575525 | 0.000000 |
| violence_2325 | 0.917815 | 0.917815 | 0.000000 |
| violence_change | 0.342290 | 0.342290 | 0.000000 |
| whr_n_groups | 6.000000 | 6.000000 | 0.000000 |
| whr_n_subtopics | 35.000000 | 35.000000 | 0.000000 |
| whr_project_years | 74141.000000 | 74185.000000 | 44.000000 |
