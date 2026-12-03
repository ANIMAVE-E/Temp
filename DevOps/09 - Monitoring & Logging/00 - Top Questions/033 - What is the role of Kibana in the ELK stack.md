# What is the role of Kibana in the ELK stack

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-role-of-kibana-in-the-elk-stack

#### **Interviewer:**

What is the actual role of Kibana in the ELK stack?

#### **Himanshu:**

Kibana provides the search and visualization interface sitting on top of data stored in Elasticsearch.

It lets engineers search filter and build dashboards from log data without querying Elasticsearch directly.

#### **Interviewer:**

Why would you need Kibana rather than querying Elasticsearch's own raw API directly for everything?

#### **Himanshu:**

- Kibana provides a friendly interface abstracting away Elasticsearch's raw query syntax
- Most engineers investigating an issue want to search quickly rather than write raw queries
- That accessibility makes log investigation practical for a much broader group of people

#### **Interviewer:**

Would you let every engineer freely query Kibana against production log data without any real guardrails?

#### **Himanshu:**

Generally yes for read only searching since that access speeds up investigations significantly.

I would still be careful about who can create or modify shared dashboards to avoid accidental disruption.

#### **Interviewer:**

What risk would you watch for with a heavily used Kibana instance during a real incident?

#### **Himanshu:**

A sudden surge of engineers running expensive searches simultaneously could strain the underlying Elasticsearch cluster.

That risk is worth monitoring especially during a major incident when many people search logs at once.

#### **Interviewer:**

Have you relied on Kibana during a real incident and did it speed up the investigation?

#### **Himanshu:**

Yes during a incident Kibana let us quickly filter logs by service and error type without writing any raw queries.

That speed meant the team identified the actual root cause within minutes rather than manually scanning raw log files.

It reinforced why a accessible search interface matters as much as the underlying storage engine itself.
