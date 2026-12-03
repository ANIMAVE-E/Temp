# What is a BigQuery external table and how does it differ from a native table

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-bigquery-external-table-and-how-does-it-differ-from-a-native-table

#### **Interviewer:**

What is a BigQuery external table and how does it differ from a native table?

#### **Himanshu:**

An external table queries data stored outside BigQuery like Cloud Storage without first loading it into BigQuery's own managed storage.

A native table stores data directly within BigQuery's managed storage which generally performs better for repeated querying.

#### **Interviewer:**

Why would a team choose an external table over loading data into BigQuery's native storage for better query performance?

#### **Himanshu:**

- Loading data into native storage takes time and adds a data duplication step
- An external table avoids that duplication letting queries run directly against data already sitting in Cloud Storage
- That tradeoff favors external tables for infrequently queried or rapidly changing data where duplication cost outweighs performance

#### **Interviewer:**

What performance tradeoff would a team accept by querying an external table repeatedly instead of loading that data into a native table?

#### **Himanshu:**

Slower query performance since external tables generally cannot take advantage of BigQuery's internal storage optimizations the way native tables do.

That tradeoff is worth accepting for infrequent queries but becomes costly for data queried repeatedly at high volume.

#### **Interviewer:**

Would you use an external table for a dataset queried heavily many times per day by several different teams?

#### **Himanshu:**

No loading that heavily queried data into a native table would perform far better than repeatedly querying it externally.

Matching the table type to actual query frequency avoids paying a real performance cost for data accessed that often.

#### **Interviewer:**

Have you chosen between an external and a native BigQuery table for a real dataset based on its actual query frequency?

#### **Himanshu:**

Yes a rarely queried archival dataset stayed as an external table pointing directly at Cloud Storage rather than being loaded natively.

A separate frequently queried operational dataset was loaded into a native table specifically for the better repeated query performance.

That distinction reflected matching each table's storage approach to its real access pattern rather than applying one choice universally.
