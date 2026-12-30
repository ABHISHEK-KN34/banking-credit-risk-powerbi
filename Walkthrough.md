# Banking | Card portfolio risk

## Which clients warrant a closer review?

**Start with September delays of two months or more**  
3,130 clients account for 2,177 of 6,636 next-month defaults. Reviewing this group would cover 10.43% of clients and 32.81% of observed defaults. The within-group rate is 69.55%, compared with 22.12% overall.

**Consider the remaining workload**  
Adding one-month delays raises coverage to 51.67% at 22.73% of clients. Test the trade-off on newer data before choosing a threshold. These are historical outcomes, with no evidence of preventable loss.

## 01   Reproduce the dataset

**1   Keep the project together**  
Open Banking.pbip in Power BI Desktop. Keep both Banking folders, the three model CSVs and the project file together. The original folder has a local cache. The ZIP excludes it. Extract first and refresh. If you move the folder, use Home > Transform data > Edit parameters and set DataRoot to the full folder containing Clients.csv, without a final slash. Apply and refresh.

**2   Attribute the source**  
I-Cheng Yeh (2009), Default of Credit Card Clients, UCI Machine Learning Repository. https://doi.org/10.24432/C55S3H. Licensed under CC BY 4.0 at https://creativecommons.org/licenses/by/4.0/. The included source.zip is unchanged. Derived tables omit demographics, group statuses, band limits and count prior delays.

**3   Rebuild from the archive when needed**  
In the project folder with Python 3.12, run python -m pip install xlrd==2.0.2 duckdb==2.0.1 and then python rebuild.py. The script verifies the archive SHA-256, reads the second header row, stages numeric fields in DuckDB and executes transform.sql, checks.sql and audit.sql. It rewrites four CSV files. Desktop Refresh reads the three model CSVs directly. It does not run Python or fetch new data.

**4   Check the source before interpretation**  
All 30,000 IDs are unique. All fields passed the integer check, credit limits are positive and outcomes are binary. The September data contains 590 negative bills and 5,249 zero payments. Retain both. A negative statement may reflect a credit. Zero payment alone does not define a default.

**5   Protect the time boundary**  
PAY_0 records September status. PAY_2 through PAY_6 cover August back to April. Count positive codes across those five fields. Group September delays of 2 to 8 together. Keep -2, -1 and 0 separate because the source does not fully define every code. Use the following month only as the outcome.

## 02   Follow a filter through the model

**One outcome per client**  
The diagram is a Desktop capture. Clients contains one row per ID. Limits and Status filter it using BandKey and StatusKey. Both relationships are single-direction. The joins retained 30,000 rows. A monthly expansion would repeat the target unless outcomes were kept separate.

**Define the bands**  
The NT$ breakpoints of 100,000, 200,000 and 300,000 are design choices for exploration. Each boundary starts the next band. They have no policy significance. An independent calendar adds little to a single outcome period.

**Keep the meaning of each amount**  
CreditLimit is the allowed limit. Statement and Payment are BILL_AMT1 and PAY_AMT1. A statement, a payment and a credit limit describe different quantities. None supplies exposure at default or loss given default.

## 03   Explain the nine DAX measures

**Count the correct grain**  
Client count = COUNTROWS(Clients)
Defaults = SUM(Clients[Outcome])
The ID test makes a row count valid. The binary outcome test makes a sum valid.

**Divide inside the current filter context**  
Default rate = DIVIDE([Defaults], [Client count])
Totals recompute the fraction. The all-client rate uses 6,636 / 30,000. An unweighted average of the five group rates would overrepresent smaller groups.

**Keep the limit filter when measuring coverage**  
Coverage = DIVIDE([Defaults], CALCULATE([Defaults], REMOVEFILTERS('Status')))
Workload uses the same expression with Client count in both places. A prior-month selection remains active. For the under-100k group with 2+ months of delay, coverage is 1,295 / 3,412 and workload is 1,848 / 11,450.

**Describe prior behaviour**  
Prior delays averages the number of months with a positive delay code during April through August. Avg bill and Avg paid average signed statement amounts and payments in NT$. These averages are client-weighted.

**Distinguish zero events from missing rows**  
Scope combines the limit selection with the September group. ISEMPTY returns a clear-filters message when the client set is empty. DIVIDE returns blank without a denominator. A nonempty group with no defaults instead yields zero. Measures.dax contains the full formulas.

## 04   Compare volume with default rate

**Select Under 100k on Portfolio, then open History**  
The synced dropdown retains 11,450 clients, 3,412 defaults and a 29.80% rate. The table shows that Code 0 contributes 1,128 defaults despite a lower 17.62% rate. The 2+ group has more defaults among fewer clients.

**Read the horizontal axis carefully**  
The columns count prior delayed months from 0 to 5. They are separate groups of clients. The drop from three to four months is a reason to check sample sizes before describing a trend.

## 05   Drill into a September group

**Right-click the 2+ months row and choose Drill through > Cohort detail**  
The hidden page inherits both the status and the limit band. Use a data row or a status bar. A total has no single group to pass. The screenshot shows the actual Desktop menu.

**Navigate in edit mode**  
Ctrl+click an action button, or select it and press Ctrl+Enter. The bottom page tabs also open Portfolio and History. Use the drill-through menu to give the detail page its intended context.

## 06   Verify the inherited filters

**Read the label and hover over a column**  
Under 100k / 2+ months gives 1,848 clients, 1,295 defaults, a 70.08% rate and 37.95% of band defaults. The tooltip isolates 266 clients with one prior delayed month, including 178 defaults.

**Return without losing the band**  
Back to selection returned to History with Under 100k intact. Reset filters restored all 30,000 clients. The bookmark is for the main pages. Clear any extra filters you add manually in the Filters pane.

## 07   Reconcile and measure performance

**Desktop and SQL matched in three contexts**  
All clients  30,000 / 6,636 / 22.12%     |     Under 100k  11,450 / 3,412 / 29.80%     |     Under 100k with 2+  1,848 / 1,295 / 70.08%. The order is clients, defaults and rate. All 30 raw-to-transformed SQL checks passed. Blank keys in reconciliation.csv denote totals. Those 30 checks do not independently execute DAX.

**Optimize > Performance analyzer > Start recording > Refresh visuals > Stop**  
Both charts took 212 ms on the final unfiltered run. Earlier, under 100k, they took 251 and 250 ms. The count chart used 8 ms for DAX, 39 ms for display and 204 ms for Other. Clearing the band took 197 and 196 ms for the charts. Timings overlap. Different filters and cache states prevent a speedup claim.

## 08   Give the 90-second demonstration

**0-15 seconds   |   Frame the decision**  
“I wanted to help a card-risk team decide which groups deserve investigation when review capacity is limited. I used 30,000 clients in a historical Taiwan dataset and held out the next-month outcome from the grouping logic.”

**15-35 seconds   |   Compare the bars**  
“The overall rate is 22.12%. The 2+ month group has a 69.55% rate. Code 0 still contributes 1,888 defaults, so ranking groups solely by rate would hide a large part of the workload.”

**35-55 seconds   |   Change the scope**  
“I will select Under 100k and switch to History. The same 11,450 clients are in scope. The 2+ group represents 16.14% of them and accounts for 37.95% of their defaults. I remove only the status filter to calculate those shares.”

**55-75 seconds   |   Show the evidence**  
“I will right-click the 2+ row and drill through. The page retains both filters. The tooltip gives a count behind each rate. Back keeps my selection. Reset brings the full portfolio back.”

**75-90 seconds   |   Recommend a next step**  
“I would investigate the 2+ group first, then compare the incremental cost of including one-month delays. I would validate against recent cohorts and measure review outcomes before recommending an operational rule.”

## 09   Prepare for follow-up questions

**Why use a star schema for a single source?**  
It gives status and limit thresholds reusable labels and stable sort order. Keeping the outcome on one client row protects the numerator. A flat table could work at this scale. The model makes the filter path explicit.

**How did you avoid leakage and handle sensitive fields?**  
Groups depend only on credit limit and historical repayment codes. The outcome is used for evaluation. Demographic fields stay out of the report. Excluding fields alone does not establish fairness. A deployment would need separate governance and bias checks.

**What did you test, and what remains open?**  
Desktop refresh, reopening, slicer sync, drill-through from History, hover, Back, Reset and Portfolio navigation passed. The empty message appeared before data loading. A contradictory post-load filter was not tested. Labels, alt text, contrast and tab order were designed in. No screen-reader audit, external live DMV scan or service test was completed.

**Can you estimate savings or expected loss?**  
No. One 2005 cohort cannot show causal impact, recoveries or current risk. I would need exposure at default, severity, intervention costs and a credible comparison group. There is no trained score or measured business uplift.

**Resume bullets   |   Portfolio project**  
- Built a refreshable Power BI credit-risk report for 30,000 clients using DuckDB SQL, a three-table model, nine DAX measures, synced filtering and drill-through.
- Reconciled 30 SQL aggregates and validated three Desktop contexts, identifying a group representing 10.43% of clients and 32.81% of historical defaults.