# Why is Loki generally cheaper to run than Elasticsearch for logs

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-why-is-loki-generally-cheaper-to-run-than-elasticsearch-for-logs

#### **Interviewer:**

Why is Loki generally cheaper to run than Elasticsearch for logs?

#### **Himanshu:**

Loki avoids building a full text index so it stores compressed raw log chunks rather than an expensive searchable index.

That difference in storage approach is the main reason Loki's infrastructure cost tends to run lower at scale.

#### **Interviewer:**

What specifically drives Elasticsearch's higher cost beyond just the index itself?

#### **Himanshu:**

- Elasticsearch needs more memory to keep that index performant
- Index maintenance adds ongoing compute overhead as new data arrives
- Both memory and compute needs grow with log volume unlike Loki's simpler storage model

#### **Interviewer:**

Would that cost gap matter for a team with a small log volume?

#### **Himanshu:**

Not much. At low volume the cost difference is small enough that other factors like existing tooling matter more.

The gap becomes meaningful once log volume grows into the range where index maintenance starts to strain a cluster.

#### **Interviewer:**

Would you migrate an existing Elasticsearch based logging setup to Loki purely for cost reasons?

#### **Himanshu:**

Only if the cost savings were significant and the team's search patterns fit Loki's label based model well.

A migration purely for cost without checking search pattern fit risks trading one problem for another.

#### **Interviewer:**

Have you seen this cost difference play out in a real infrastructure budget?

#### **Himanshu:**

Yes our Elasticsearch cluster for logs was consistently one of our larger infrastructure line items.

Migrating to Loki cut that specific cost significantly once we confirmed our search patterns fit its label based model.

The savings freed up budget we redirected toward other monitoring investments that year.
