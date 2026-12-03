# What is Looker and how does it fit into a GCP based analytics stack

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-looker-and-how-does-it-fit-into-a-gcp-based-analytics-stack

#### **Interviewer:**

What is Looker and how does it fit into a GCP based analytics stack?

#### **Himanshu:**

Looker is GCP's business intelligence platform for building dashboards and exploring data through a shared modeling layer.

It fits into a GCP based analytics stack by sitting on top of BigQuery giving business users a consistent way to explore data without writing SQL directly.

#### **Interviewer:**

Why does having a shared modeling layer between BigQuery and business users matter compared to letting each user write their own SQL directly?

#### **Himanshu:**

- Different users writing their own SQL independently often produce inconsistent definitions of the same business metric
- Looker's shared modeling layer defines those metrics once ensuring everyone works from the same consistent definition
- That consistency avoids the confusion of two dashboards disagreeing on what should be the same number

#### **Interviewer:**

What risk does letting each business user write independent SQL queries against BigQuery create that Looker's shared model avoids?

#### **Himanshu:**

Two different users could define a metric like active users slightly differently producing conflicting numbers for the same underlying question.

Looker's centralized modeling layer removes that inconsistency by defining the metric once for everyone to reuse consistently.

#### **Interviewer:**

Would you recommend Looker for a small team where only one or two people ever query the data directly?

#### **Himanshu:**

Its value grows with the number of business users needing consistent self service access rather than a small technical team.

A small team comfortable writing SQL directly gets less benefit from Looker's shared modeling layer than a broader business audience would.

#### **Interviewer:**

Have you deployed Looker on top of BigQuery and seen it resolve a real metric inconsistency problem across business teams?

#### **Himanshu:**

Yes two different teams had been calculating a key business metric slightly differently producing conflicting numbers in separate reports.

Defining that metric once in Looker's shared model and having both teams build from it eliminated the conflicting numbers entirely.

That resolution was a direct benefit of centralizing the metric definition rather than letting it drift across independent queries.
