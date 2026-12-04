# Replication

*DBMS & SQL › Database Scaling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/dbms-sql/replication

The previous module covered indexing, making queries fast on a single database. This module moves into database scaling, how a database grows to handle far more data and traffic than a single server can comfortably manage alone.

This first topic covers replication, the foundational technique of keeping copies of your data on more than one server, which almost every other scaling technique in this module builds on in some way.

![A primary database with its changes copied over to a replica database](../images/replication/1786040686985-29822282.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A growing company ran its entire application off a single database server. One day, that server hardware failed unexpectedly, and the entire application went down completely, with no working copy of the data available anywhere else. After that incident, the team set up replication, keeping a continuously updated copy of the data on a second server, so if the primary server ever failed again, the replica could take over quickly, and the application would stay available.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Running an entire application off a single database server creates a single point of failure, if that one server goes down, the entire application goes down with it, with no working backup ready to take over.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Replication keeps a continuously updated copy of your data on one or more additional servers, protecting against a single server failure, and setting up the foundation for read scaling, covered in the next topic.

---

## 2. Core Concepts

### 2.1 What replication is

Replication is the process of continuously copying data changes from one database server, the primary, to one or more additional servers, called replicas.

### 2.2 Primary and replica

The primary is the server that accepts writes, and the replica is a server that receives a continuous stream of those changes, keeping its own copy of the data up to date.

### 2.3 Synchronous replication

Synchronous replication waits for the replica to confirm it has received a change before considering the write complete, which is safer but adds some latency to every write.

### 2.4 Asynchronous replication

Asynchronous replication does not wait for the replica to confirm, the write completes faster, but the replica could briefly lag slightly behind the primary.

### 2.5 Failover

Failover is the process of promoting a replica to become the new primary, if the original primary fails, keeping the application available with minimal disruption.

| Replication Type | Tradeoff |
|---|---|
| Synchronous | Safer, guaranteed replica confirmation, but slower writes |
| Asynchronous | Faster writes, but a small risk of replica lag |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, replication in action**
> 
> - An application writes data to the primary database.
> - The primary records this change and streams it to every configured replica.
> - Each replica applies the change, keeping its own copy up to date.
> - If the primary fails, a replica can be promoted to become the new primary, through failover.

![An application writing to the primary, which streams changes out to two replicas](../images/replication/1786040688981-635177791.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

Synchronous replication trades some write speed for a stronger safety guarantee, while asynchronous replication trades a small risk of lag for faster writes, a deliberate choice based on your actual correctness needs.

![Synchronous replication waiting for confirmation, safer but slower, asynchronous replication not waiting, faster but with a small lag risk](../images/replication/1786040690906-972510858.png)

When a primary fails, failover promotes a replica to become the new primary, letting the application continue operating with minimal disruption.

![A primary failing, a replica being promoted, and the application continuing against the new primary](../images/replication/1786040692589-174288209.png)

---

## 5. Examples

### 5.1 A simple example

A small application running one primary database with a single asynchronous replica, purely for backup and failover protection.

### 5.2 A slightly bigger example

A growing platform running one primary with two replicas, one synchronous for safety, one asynchronous purely for read scaling, covered in the next topic.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> Nearly every serious production database setup includes replication as a baseline, non negotiable practice, specifically to avoid the single point of failure risk of running on just one server. Companies handling real, critical data almost always run at least one replica, often in a different physical location entirely, protecting against not just a server failure but a broader, regional issue too.

---

## 6. Code Implementation

Setting up basic replication in PostgreSQL, at a conceptual, configuration level.

```sql
-- On the primary, enable write ahead log streaming for replication.
-- postgresql.conf
wal_level = replica
max_wal_senders = 5

-- On the replica, connect to the primary as a streaming replica.
-- recovery.conf (or postgresql.auto.conf, depending on version)
primary_conninfo = 'host=primary_host port=5432 user=replicator'

-- Once running, the replica continuously applies changes streamed
-- from the primary's write ahead log, covered in an earlier module.
```

---

## 7. Libraries & Ecosystem

- PostgreSQL streaming replication, built directly on the write ahead log covered in an earlier module.
- MySQL replication, supporting both traditional and modern GTID based replication setups.
- Managed database services, like Amazon RDS, offering replication configuration through a simple, managed interface.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Replication protects against a single server failure, avoiding a single point of failure.
- It enables failover, keeping an application available even if the primary goes down.
- It sets up the foundation for read scaling, covered in the next topic.

### 8.2 Limitations

- Asynchronous replication carries a small risk of replica lag, briefly out of date data.
- Synchronous replication adds latency to every write, since it waits for confirmation.
- Running replicas adds real infrastructure cost and operational complexity.

### 8.3 Alternatives to consider

For a genuinely small, non critical application, running without replication and relying purely on regular backups can be an acceptable, deliberate tradeoff, though it leaves a real availability gap.

---

## 9. Best Practices

- Run at least one replica for any production database handling real, important data.
- Choose synchronous or asynchronous replication deliberately, based on your actual correctness and performance needs.
- Test failover regularly, do not assume it will work correctly the first time it is genuinely needed.

---

## 10. Real Company Usage

Nearly every serious production database runs at least one replica as a baseline reliability practice.

Companies handling critical data often run replicas across different physical locations, protecting against regional issues too.

Managed database platforms make setting up replication straightforward, encouraging its use as a default, not an afterthought.

---

## 11. Hands-on Project

Practice understanding replication concepts hands-on where possible.

1. Set up a primary and a single replica database, using your database of choice.
2. Write data to the primary and confirm it appears on the replica shortly after.
3. Simulate a primary failure and practice promoting the replica to primary.
4. Note any brief lag or inconsistency observed during this process.

---

## 12. Production Tips & Debugging

- Monitor replication lag actively, a growing lag can signal a real, underlying problem.
- Test your failover process regularly, in a safe environment, not only when a real failure actually happens.
- Choose synchronous replication specifically for data where a small amount of lost data during failover is genuinely unacceptable.

> **Common mistake**
> 
> Setting up replication once and never actually testing failover, only discovering during a real, live incident that the failover process does not work as expected.

---

## 13. Summary

Replication keeps a continuously updated copy of your data on additional servers, protecting against a single point of failure and enabling failover.

- Synchronous replication favors safety, asynchronous replication favors speed, a deliberate tradeoff to choose per use case.
- Replication is the foundation almost every other database scaling technique in this module builds on.
- The next topic covers read replicas specifically, using replication to scale read traffic, not just for failover.

