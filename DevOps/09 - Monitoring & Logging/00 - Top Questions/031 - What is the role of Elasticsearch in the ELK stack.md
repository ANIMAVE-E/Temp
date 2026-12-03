# What is the role of Elasticsearch in the ELK stack

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-role-of-elasticsearch-in-the-elk-stack

#### **Interviewer:**

What is the actual role of Elasticsearch in the ELK stack?

#### **Himanshu:**

Elasticsearch stores and indexes log data so it can be searched quickly across a large volume.

It acts as the backend both Logstash writes into and Kibana queries for visualization.

#### **Interviewer:**

Why would Elasticsearch be able to search that volume of logs so much faster than a plain database?

#### **Himanshu:**

- Elasticsearch builds an inverted index specifically optimized for actual full text search
- That indexing structure makes searching by keyword extremely fast even across huge datasets
- A plain relational database is not purpose built for this specific kind of text search workload

#### **Interviewer:**

What would you need to plan for as log volume grows within Elasticsearch?

#### **Himanshu:**

Sharding and scaling the cluster horizontally as both data volume and search load increase over time.

Without that planning a single node setup would eventually struggle under a growing real workload.

#### **Interviewer:**

Would you store every piece of log data indefinitely within Elasticsearch?

#### **Himanshu:**

No storage cost grows significantly with retained volume so a defined retention policy matters.

Older data typically gets archived or deleted according to whatever the team's actual retention needs require.

#### **Interviewer:**

Have you operated a real Elasticsearch cluster and what challenge did scaling it present?

#### **Himanshu:**

Yes we ran an Elasticsearch cluster that needed resharding as our overall log volume grew significantly.

That resharding effort took real planning to avoid disrupting search availability during the actual migration.

It reinforced why capacity planning for Elasticsearch matters well before hitting a real scaling wall.
