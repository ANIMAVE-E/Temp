# What is the role of Logstash in the ELK stack

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-role-of-logstash-in-the-elk-stack

#### **Interviewer:**

What is the actual role of Logstash in the ELK stack?

#### **Himanshu:**

Logstash ingests raw log data parses it into structured fields and forwards it into Elasticsearch for actual storage.

It acts as the transformation layer turning messy raw logs into something consistently structured.

#### **Interviewer:**

Why would you need that transformation step rather than sending raw log lines directly into Elasticsearch?

#### **Himanshu:**

- Raw unstructured log lines are far harder to search and filter precisely
- Logstash parses fields like timestamp and severity into their own actual structured attributes
- That structure makes filtering and aggregating log data far more accurate later

#### **Interviewer:**

What performance tradeoff does Logstash's parsing step introduce into the pipeline?

#### **Himanshu:**

Parsing adds processing overhead and can become a bottleneck under a high volume log stream.

Teams sometimes offload lighter parsing to Filebeat and reserve Logstash for heavier actual transformation work.

#### **Interviewer:**

Would you run a single Logstash instance for a large scale logging pipeline?

#### **Himanshu:**

No a large scale pipeline typically needs multiple Logstash instances to handle the parsing throughput required.

A single instance would likely become a bottleneck long before Elasticsearch itself struggled.

#### **Interviewer:**

Have you configured Logstash parsing rules for a real system and did they improve log usability?

#### **Himanshu:**

Yes we built Logstash parsing rules extracting structured fields from previously unstructured application log lines.

That structuring made filtering by specific fields in Kibana dramatically faster and more precise.

Before that parsing investment searching logs meant relying on much slower full text matching alone.
