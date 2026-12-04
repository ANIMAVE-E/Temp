# Follower

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-follower

*A follower is a passive replica continuously copying data from the leader but only eligible for promotion when it is truly caught up in sync.*

![Non leader replicas for a partition passively copying data from the leader with in sync status determining promotion eligibility](../images/spring-boot-microservices-a-to-z-follower/1788153584872-919729833.png)

---

## 1. What is a Follower?

A follower is any replica for a partition that is not currently the leader.

It continuously copies data from the leader but never directly serves a producer or consumer's read or write requests during normal operation.

A follower's in sync status matters enormously since it is only eligible for automatic promotion to leader if it is truly caught up at the time of a failure.

This directly explains the in sync followers phrase already used twice in the leader and replication topics closing out this trio of related concepts.

> 💡 **Definition**
> 
> A follower is a passive replica continuously copying data from the leader eligible for promotion only when it is in sync.

---

## 2. Why Followers Matter

Followers are exactly what makes the durability already promised by replication possible in practice.

Understanding in sync status clarifies precisely why a lagging follower cannot safely take over as leader without genuine risk.

### What Followers Provide

- A continuously updated backup copy of every write the leader accepts
- A genuine candidate pool for automatic promotion should the leader ever fail
- The concrete mechanism behind the durability already promised by replication
- The precise meaning behind the in sync followers phrase already used earlier this module

---

## 3. Analogy: Backup Copy Clerks Transcribing Continuously

Continuing the official working record think of followers like backup copy clerks continuously transcribing every new entry where a caught up clerk could take over instantly if needed while a clerk who has fallen behind cannot safely take over yet.

> 💡 **Analogy**
> 
> A backup clerk who has faithfully transcribed every entry so far could step in seamlessly the moment the official record keeper is unavailable. A clerk who has fallen behind on transcribing recent entries cannot safely step in without risking missing information. A follower plays that exact same conditional readiness role.

![Backup copy clerks continuously transcribing entries with a caught up clerk able to take over instantly and a fallen behind clerk unable to safely take over](../images/spring-boot-microservices-a-to-z-follower/1788153585440-749992374.png)

---

## 4. Core Concepts

A few core ideas define exactly how a follower behaves.

### 4.1 Passively Replicates From The Leader

A follower continuously fetches and applies new data from the leader rather than accepting writes of its own.

### 4.2 Never Serves Requests Directly

A follower never directly serves a producer or consumer's request during normal operation.

### 4.3 In Sync Status Required For Promotion

Only a in sync follower is considered a safe candidate for the automatic promotion when a leader fails.

![Core follower ideas including passively replicates from the leader never serves requests directly and in sync status required before promotion is safe](../images/spring-boot-microservices-a-to-z-follower/1788153585986-122330582.png)

---

## 5. How It Works

Each follower's own catch up progress determines whether it is currently considered in sync.

1. The leader receives a new write
2. Every follower fetches that new data continuously
3. A follower that is caught up is marked in sync
4. A follower lagging too far behind is instead marked out of sync

![The leader receiving a new write with followers fetching it continuously a caught up follower marked in sync and a lagging one marked out of sync](../images/spring-boot-microservices-a-to-z-follower/1788153586558-294202080.png)

---

## 6. Architecture & Components

Followers complete the replication picture alongside leaders in this module.

- Leader as the counterpart role a follower is not currently holding
- Replication as the broader mechanism this leader follower relationship implements
- The coordination layer from Kafka architecture tracking each follower's in sync status
- Kafka producer and Kafka consumer covered as dedicated topics later this module building on this foundation

| Follower Status | Safe To Promote |
|---|---|
| In sync caught up | Yes |
| Out of sync lagging too far behind | No |

---

## 7. Setup & Configuration

The minimum number of in sync replicas required before a write is considered fully durable can be configured per topic.

**properties**

```properties
min.insync.replicas=2
```

This requires at least two in sync replicas including the leader before a write is considered fully durable adding extra protection beyond replication factor alone.

---

## 8. Basic Implementation

Application code never explicitly interacts with a follower since it is entirely an internal replication concern.

**java**

```java
kafkaTemplate.send("order.events", orderId.toString(), orderPlacedMessage);
```

This send call always reaches the leader directly with follower replication happening entirely transparently behind the scenes.

---

## 9. Advanced Concepts

In sync status is precisely what separates a safe promotion candidate from a risky one.

### 9.1 An In Sync Follower Is A Safe Candidate

A follower caught up with the leader can be promoted safely without losing any already acknowledged writes.

### 9.2 An Out Of Sync Follower Is Not Safe

A follower that has fallen too far behind is explicitly excluded from automatic promotion since doing so could silently lose recently acknowledged data.

![A leader failing with an in sync follower eligible for promotion while an out of sync follower is not a safe candidate since it could lose recent writes](../images/spring-boot-microservices-a-to-z-follower/1788153587136-451846737.png)

---

## 10. Practical / Real-World Usage

A three replica order events partition shows exactly how in sync followers deliver seamless failover in practice.

- The order events partition has three total replicas
- Two followers are in sync with the current leader
- The leader fails unexpectedly
- One of the two in sync followers is promoted instantly without any data loss

![A three replica order events partition with two followers in sync so when the leader fails one is promoted instantly without data loss](../images/spring-boot-microservices-a-to-z-follower/1788153587686-152340665.png)

---

## 11. Error Handling & Troubleshooting

Most follower related problems come from replication lag or an incomplete understanding of in sync requirements.

| Problem | Likely Cause | Fix |
|---|---|---|
| A leader failure causes noticeable data loss | No follower was in sync at the time of failure | Monitor and address replication lag before it becomes a genuine risk |
| Writes suddenly slow down noticeably | min insync replicas requires more followers to catch up before acknowledging | This is an expected durability trade off rather than a bug |
| A follower never seems to reach in sync status | It is too slow or has a persistent connectivity issue to the leader | Investigate the specific follower's health and network connectivity |
| A team assumes any follower can be promoted safely at any time | The in sync requirement was not understood | Remember only a in sync follower is a safe promotion candidate |

> **Note**
> 
> Only an in sync follower is a safe promotion candidate. A follower lagging too far behind the leader would lose recently acknowledged data if promoted.

---

## 12. Testing Performance & Security

### Testing

Simulate a leader failure with intentionally lagging followers to verify only in sync ones are ever considered for promotion.

### Performance

Requiring more in sync replicas before acknowledging a write directly trades off write latency for stronger durability.

### Security

Every broker capable of hosting a follower needs the same consistent authentication as one hosting a leader.

---

## 13. Best Practices

- Monitor follower lag proactively rather than discovering it during a genuine failure
- Configure min insync replicas appropriately for how critical a topic's data is
- Never assume any follower can be promoted safely without verifying in sync status
- Investigate a persistently lagging follower's health before it becomes a genuine risk
- Apply consistent security configuration across every broker regardless of role

### Key Takeaway

1. A follower is a passive replica continuously copying data from the leader
2. It never directly serves a producer or consumer's request
3. Only a in sync follower is a safe candidate for automatic promotion
4. This closes the leader follower replication trio explored across this module

