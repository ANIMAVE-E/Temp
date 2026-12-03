# What is a read replica in RDS and what is it used for

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-read-replica-in-rds-and-what-is-it-used-for

#### **Interviewer:**

What is a read replica in RDS and what is it used for?

#### **Himanshu:**

A read replica is an asynchronously replicated copy of a database used to offload read traffic from the primary instance.

It is used to scale read heavy workloads horizontally without adding load to the primary instance handling writes.

#### **Interviewer:**

Why does offloading reads to a replica help scale a database beyond what a single instance could handle alone?

#### **Himanshu:**

- A single instance eventually hits a ceiling on how much read and write traffic it can process together
- Separating read traffic onto replicas lets the primary focus purely on handling writes
- Multiple replicas can be added to scale read capacity further as demand grows

#### **Interviewer:**

What tradeoff comes with using a read replica given its asynchronous replication from the primary?

#### **Himanshu:**

Replicas can lag slightly behind the primary meaning reads from a replica might return slightly stale data.

Applications reading from a replica need to tolerate that eventual consistency rather than expecting a real time view.

#### **Interviewer:**

How would you decide which specific queries should route to a read replica versus the primary instance?

#### **Himanshu:**

Route queries that can tolerate slight staleness like reporting or dashboards while keeping critical reads on the primary.

That routing decision should reflect each query's actual tolerance for the replica's inherent replication lag.

#### **Interviewer:**

Have you used read replicas to solve a real read scaling problem for a production database?

#### **Himanshu:**

Yes a reporting dashboard was competing with core application traffic on the same primary database instance.

Moving that dashboard's queries to a dedicated read replica freed up primary capacity for the application's core write heavy workload.

That separation resolved a recurring performance contention issue between two very different kinds of database traffic.
