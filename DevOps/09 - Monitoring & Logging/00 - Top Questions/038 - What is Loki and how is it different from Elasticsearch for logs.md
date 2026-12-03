# What is Loki and how is it different from Elasticsearch for logs

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-loki-and-how-is-it-different-from-elasticsearch-for-logs

#### **Interviewer:**

What is Loki and how is it different from Elasticsearch for logs?

#### **Himanshu:**

Loki stores logs efficiently by indexing only labels rather than the full text content of every log line.

Elasticsearch indexes full log content enabling richer search but at a significantly higher storage cost.

#### **Interviewer:**

Why would that label only indexing approach matter for cost at scale?

#### **Himanshu:**

- Indexing full text content requires meaningfully more storage than indexing just labels
- Loki trades some search flexibility for dramatically lower storage overhead
- At scale that cost difference becomes significant for teams generating large log volumes

#### **Interviewer:**

What search capability would you lose choosing Loki over Elasticsearch?

#### **Himanshu:**

Full text search across arbitrary log content becomes slower since Loki relies on scanning rather than a pre built index.

For most operational log searching filtering by label first then scanning works fine in practice though.

#### **Interviewer:**

Would you recommend Loki for every team or does the choice depend on their specific needs?

#### **Himanshu:**

It depends. Teams already using Grafana and Prometheus often find Loki fits naturally into that existing ecosystem.

A team needing heavy full text search across log content might still prefer Elasticsearch despite the added cost.

#### **Interviewer:**

Have you adopted Loki for a real system and did the cost savings matter in practice?

#### **Himanshu:**

Yes we migrated from Elasticsearch to Loki for logs specifically to reduce our growing storage costs.

That migration cut our logging infrastructure cost significantly while still meeting our practical search needs.

The tradeoff of slightly less flexible search was well worth the meaningful cost savings for our use case.
