# What if cloud provider region becomes unavailable?

*HLD › Reliability*

Difficulty: **Hard** · Read: 11 min · Tags: multi-region, rpo, rto

> Multi-region active-active, global load balancing, data replication RPO/RTO, and runbook for region failover.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-cloud-region-unavailable

#### **Interviewer:**

What if a cloud provider region becomes unavailable?

#### **Himanshu:**

If a cloud provider region becomes unavailable, then all services running in that region may stop working temporarily.

This can affect:

- APIs
- databases
- storage systems

If the application depends only on one region, users may experience a complete outage.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce platform fully deployed in one AWS region.

Now suppose that region suddenly faces a major outage.

Immediately:

- APIs stop responding
- databases become unreachable
- users cannot place orders

Even though the application code is correct, the infrastructure itself becomes unavailable.

#### **Interviewer:**

Why is this dangerous?

#### **Himanshu:**

Because modern applications serve users globally.

If one region failure affects the entire platform, millions of users may experience downtime together.

Recovery also becomes difficult if there is no backup region ready.

#### **Interviewer:**

So how do companies handle this problem?

#### **Himanshu:**

The main solution is multi-region deployment.

Instead of running everything in one region, systems are deployed across multiple regions.

If one region fails, traffic automatically shifts to another healthy region.

#### **Interviewer:**

Can databases survive regional outages too?

#### **Himanshu:**

Yes.

Critical databases often use cross-region replication so data remains available even during regional failures.

#### **Interviewer:**

How is traffic redirected during outages?

#### **Himanshu:**

Usually using:

- DNS failover
- global load balancers

These systems detect unhealthy regions and route traffic to healthy regions automatically.

#### **Interviewer:**

Are multi-region systems harder to manage?

#### **Himanshu:**

Yes.

Because replication, consistency, and failover handling become more complex.

So reliability improves, but architecture complexity also increases.

#### **Interviewer:**

Have you seen similar incidents in real life?

#### **Himanshu:**

Yes.

There have been real-world cloud outages where entire regions became unavailable and many applications were affected globally.

Systems with proper failover and redundancy recovered much faster.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

No cloud region is guaranteed to stay available forever.

So critical systems should always be designed with redundancy, replication, and failover planning instead of depending completely on a single region.
