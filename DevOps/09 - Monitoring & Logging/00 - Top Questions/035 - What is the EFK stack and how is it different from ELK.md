# What is the EFK stack and how is it different from ELK

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-efk-stack-and-how-is-it-different-from-elk

#### **Interviewer:**

What is the EFK stack and how is it different from ELK?

#### **Himanshu:**

EFK swaps Logstash for Fluentd as the log collection and forwarding layer while keeping Elasticsearch and Kibana.

Fluentd is a lighter more plugin driven alternative that many teams prefer especially in Kubernetes environments.

#### **Interviewer:**

Why would Fluentd be preferred over Logstash specifically within a Kubernetes environment?

#### **Himanshu:**

- Fluentd has a lighter resource footprint fitting well as a sidecar or daemonset
- It integrates naturally with Kubernetes native logging patterns
- Many Kubernetes distributions ship with Fluentd support built in by default

#### **Interviewer:**

Would you consider EFK strictly better than ELK or just a different tradeoff?

#### **Himanshu:**

Just a different tradeoff rather than strictly better. Each fits certain environments and team preferences differently.

The right choice depends on your specific infrastructure and what the team already has experience with.

#### **Interviewer:**

Would you mix Fluentd and Logstash together within the same overall pipeline?

#### **Himanshu:**

Yes some teams use Fluentd for lightweight collection and still route through Logstash for heavier actual transformation.

That hybrid combines Fluentd's efficiency with Logstash's richer processing capability where it is needed.

#### **Interviewer:**

Have you run EFK for a real Kubernetes based system and did it fit better than ELK would have?

#### **Himanshu:**

Yes we ran Fluentd as a daemonset across our Kubernetes cluster collecting logs from every node efficiently.

That setup fit naturally with Kubernetes patterns and required far less resource overhead than Logstash would have.

It reinforced why EFK made more sense for our specific Kubernetes native environment.
