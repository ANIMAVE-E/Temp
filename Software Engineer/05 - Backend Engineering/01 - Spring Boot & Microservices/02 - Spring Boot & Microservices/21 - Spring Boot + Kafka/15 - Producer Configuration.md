# Producer Configuration

*Spring Boot & Microservices › Spring Boot + Kafka*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-21-spring-boot-kafka/spring-boot-microservices-a-to-z-producer-configuration

*Producer configuration deliberately tunes the mechanics in the Kafka producer topic through settings like acks retries batching and compression each trading speed against durability.*

![Kafka producer mechanics with deliberate tuning knobs explored here where acks balances speed against durability](../images/spring-boot-microservices-a-to-z-producer-configuration/1788153916071-144957444.png)

---

## 1. What is Producer Configuration?

Producer configuration is the deliberate tuning counterpart to the send mechanics in the Kafka producer topic.

The acks setting controls exactly when a write is considered acknowledged ranging from zero fire and forget to all waiting for every in sync replica.

Retries and delivery timeout handle transient producer side failures at the sending layer distinct from the consumer side retry covered later in this module.

Batch size linger time and compression type tune throughput trading a small delay or extra CPU for meaningfully better network efficiency.

> 💡 **Definition**
> 
> Producer configuration deliberately tunes acknowledgment level retry behavior batching and compression each trading speed against durability or throughput.

---

## 2. Why Producer Configuration Matters

Different kinds of data tolerate different levels of risk around a rare lost write already flagged conceptually in the durability discussions earlier in this module.

Deliberately configuring these settings per use case avoids either unnecessary latency for low value data or genuine risk for critical data.

### What Producer Configuration Provides

- Explicit control over exactly how durable a given write needs to be
- Producer level retry protection against transient sending failures
- Throughput tuning through batching and compression
- A deliberate framework for choosing settings per use case rather than one size fits all

---

## 3. Analogy: Choosing A Confirmation Level Deliberately

Continuing the drop off clerk think of the acks setting like deliberately choosing a confirmation level where handing it over and walking away is the fastest option while waiting for every backup copy to confirm receipt is the safest.

> 💡 **Analogy**
> 
> Handing something to a clerk and walking away immediately is fast but offers no genuine confirmation anything happened. Waiting for every backup copy to confirm receipt takes longer but leaves nothing to chance. The acks setting plays that exact same deliberate trade off role.

![A drop off clerk with a confirmation level chosen deliberately either handing it over and walking away fastest or waiting for every backup copy confirmed safest](../images/spring-boot-microservices-a-to-z-producer-configuration/1788153916624-932248285.png)

---

## 4. Core Concepts

A few core settings define exactly how a producer can be tuned.

### 4.1 Acks Controls Durability Level

Acks determines whether a write is considered acknowledged after zero acknowledgment leader only acknowledgment or full in sync replica acknowledgment.

### 4.2 Retries And Delivery Timeout

Producer level retries and a delivery timeout handle transient sending failures distinct from the consumer side retry covered later this module.

### 4.3 Batching And Compression

Batch size linger time and compression type together tune throughput trading a small delay or extra CPU for network efficiency.

![Core producer configuration ideas including acks controlling durability level retries and delivery timeout handling transient failures and batching and compression tuning throughput](../images/spring-boot-microservices-a-to-z-producer-configuration/1788153917174-841930999.png)

---

## 5. How It Works

The configured acks value directly determines exactly when a producer considers a write complete.

1. A producer sends a record
2. The configured acks setting determines when it is considered acknowledged
3. A value of zero confirms immediately without waiting for any response
4. A value of all instead waits for every in sync replica to confirm

![A producer sending a record with the acks setting determining when it is acknowledged zero confirming immediately and all waiting for every in sync replica](../images/spring-boot-microservices-a-to-z-producer-configuration/1788153917741-702747529.png)

---

## 6. Architecture & Components

Producer configuration directly ties into replication and the leader follower mechanics earlier in this module.

- Leader and follower as what acks all waits on
- Min insync replicas from the follower topic as the durability floor acks all relies on
- The batching already introduced conceptually in the Kafka producer topic tuned here
- Retry covered later this module as the consumer side counterpart to producer level retries

| Acks Value | Behavior |
|---|---|
| 0 | Fire and forget fastest but least safe |
| 1 | Leader only acknowledged |
| all or -1 | Leader plus every in sync replica acknowledged strongest durability |

---

## 7. Setup & Configuration

Producer settings are configured directly through the producer configuration block.

**yaml**

```yaml
spring: kafka: producer: acks: all retries: 3 properties: delivery.timeout.ms: 30000 compression.type: snappy
```

This configures the strongest acks setting for durability alongside a bounded number of retries a delivery timeout and snappy compression for reasonable throughput.

---

## 8. Basic Implementation

Application code interacts with the producer exactly the same way regardless of the configured durability level underneath.

**java**

```java
kafkaTemplate.send("payment.events", orderId.toString(), paymentChargedMessage);
```

This call behaves identically in code whether acks is configured as zero or all with the actual durability guarantee entirely determined by the configuration above.

---

## 9. Advanced Concepts

The acks setting directly ties back to the in sync replica concept earlier in this module.

### 9.1 Acks Zero Fastest But Least Safe

Acks zero confirms immediately with no genuine confirmation meaning data could be lost silently if the write never completes.

### 9.2 Acks All Ties To Min Insync Replicas

Acks all waits for every in sync replica which directly ties to the min insync replicas setting in the follower topic.

![Acks zero being fastest but least safe with no confirmation compared to acks all being strongest durability tying directly to min insync replicas](../images/spring-boot-microservices-a-to-z-producer-configuration/1788153918324-90820962.png)

---

## 10. Practical / Real-World Usage

Payment related messages show exactly why choosing acks deliberately per use case matters.

- Payment related messages use acks all chosen deliberately for this critical data
- Analytics messages use acks one instead prioritizing speed over the strongest possible durability
- Each choice reflects the actual cost of a rare lost message for that specific data type
- Neither setting is universally correct across every use case

![Payment related messages using acks all chosen deliberately while analytics messages use acks one for speed instead](../images/spring-boot-microservices-a-to-z-producer-configuration/1788153918870-183201139.png)

---

## 11. Error Handling & Troubleshooting

Most producer configuration related problems come from a mismatched acks setting or unbounded retry behavior.

| Problem | Likely Cause | Fix |
|---|---|---|
| Data appears to be lost silently under load | Acks zero was used for critical data | Switch to acks all for data where loss is unacceptable |
| Write latency is higher than expected for low value data | Acks all was applied where speed matters more | Use acks one or zero for data where the strongest durability is not necessary |
| A producer keeps retrying indefinitely without failing cleanly | No delivery timeout was configured to bound retry attempts | Configure delivery timeout as shown in the setup section |
| Network bandwidth is consumed faster than expected | No compression type was configured | Enable compression as shown in the setup section |

> **Note**
> 
> Choose acks deliberately per use case rather than defaulting to one value everywhere. Acks all ties directly to min insync replicas from the follower topic for genuine durability.

---

## 12. Testing Performance & Security

### Testing

Test producer behavior under simulated broker failures to confirm the configured acks setting delivers the expected durability.

### Performance

Compression trades CPU cost for reduced network bandwidth which is often a favorable trade off under high volume.

### Security

Producer configuration itself carries no direct security implication though the same authentication considerations elsewhere in this module still apply.

---

## 13. Best Practices

- Choose acks deliberately based on how costly a lost write would be
- Configure a bounded delivery timeout rather than allowing indefinite retries
- Enable compression for high volume workloads
- Tune batching alongside acks for a balanced throughput and durability trade off
- Document why a specific acks setting was chosen for future maintainers

### Key Takeaway

1. Producer configuration deliberately tunes the mechanics in the Kafka producer topic
2. Acks directly controls durability ranging from fire and forget to full in sync replica acknowledgment
3. Retries and delivery timeout handle transient producer side failures
4. Batching and compression tune throughput trading a small cost for network efficiency

