# Credit card repayment and default risk

**How concentrated were next-month defaults?** Clients delayed by at least two months in September represented 10.43% of the portfolio and accounted for 32.81% of observed defaults. This report compares review workload with the share of historical defaults each group contains.

![Default rates were 69.55% for delays of two months or more, 33.95% for one month and 22.12% overall.](docs/results.png)

[Detailed walkthrough](Walkthrough.md) · [Nine DAX measures](Measures.dax) · [Reconciliation](reconciliation.csv) · [Interactive mind map](Banking-Mind-Map.html)

## Open the dashboard

Download **Code → Download ZIP** and extract the entire repository. Keep the report, semantic model and data files together. Use Power BI Desktop on Windows with project support enabled. The download excludes the local cache.

1. Open **Banking.pbip** and select **Transform data → Edit parameters**.
2. Set **DataRoot** to the full folder path containing **Clients.csv** without a trailing slash. Apply changes and refresh.
3. Open **Portfolio** and clear the limit filter. Expect 30,000 clients, 6,636 defaults and a 22.12% default rate.

## Project mind map

![Six phases from the business question to a practical next step](docs/mind-map.png)

Open **Banking-Mind-Map.html** in a browser after extraction to explore the interactive version. GitHub displays its source code.

## Follow the analysis

### Phase 1 · Define the review question

For a fixed review capacity, how many clients would each delay threshold include? Track client share, default share and the default rate within each group. Each uses a different denominator.

### Phase 2 · Inspect repayment codes

The [source archive](source.zip) covers 30,000 clients in Taiwan. September status is PAY_0. April through August use PAY_6 through PAY_2. Preserve codes −2, −1 and 0 separately because their meanings are incompletely documented.

### Phase 3 · Build the client table

[Transformation SQL](transform.sql) groups September codes 2 through 8, counts positive codes in the five prior months and assigns credit limit bands. The outcome stays separate from these groups. To rebuild the CSVs with Python 3.12, run the following from the project folder.

```powershell
python -m pip install xlrd==2.0.2 duckdb==2.0.1
python rebuild.py
```

### Phase 4 · Trace the filter context

Status and Limits each filter Clients through a one-to-many relationship. For the 2+ month group, divide 2,177 by 3,130 to get the **69.55% within-group rate**. Divide the same 2,177 by all 6,636 defaults to get **32.81% coverage**. The coverage denominator retains the selected credit band.

### Phase 5 · Check totals and drill-through

The rebuild checks 30 SQL totals against the exports. In **Portfolio**, choose **Under 100k**. Expect 11,450 clients and 3,412 defaults. Open **History**, right-click the **2+ months** group and drill through to **Cohort detail**. Expect 1,295 defaults among 1,848 clients, or **70.08%**.

### Phase 6 · Compare the workload

Including one-month delays expands the review group to 6,818 clients and covers 3,429 historical defaults. That more than doubles the workload for an extra 1,252 observed cases. Test on a later period and assess fairness before operational use. The report cannot estimate preventable losses or individual creditworthiness.

## Data and attribution

[I-Cheng Yeh, Default of Credit Card Clients, UCI Machine Learning Repository (2009)](https://doi.org/10.24432/C55S3H), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The archive is unchanged. Derived tables group delay codes and credit limits and summarize repayment history.
