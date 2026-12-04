# Backpressure

*Spring Boot & Microservices › Spring WebFlux*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-37-spring-webflux/spring-boot-microservices-a-to-z-backpressure

*Backpressure lets a slow consumer control exactly how fast a fast producer sends it data instead of being overwhelmed.*

![A fast producer receiving a demand signal from a consumer sending only that much so the slow consumer is never overwhelmed](../images/spring-boot-microservices-a-to-z-backpressure/1788502623430-279561614.png)

---

## 1. What is Backpressure?

Backpressure is the flow control mechanism built into the Reactive Streams specification where a subscriber requests a bounded number of items at a time.

A publisher must never send more items than the subscriber has explicitly requested.

This keeps a fast producer from flooding a slow consumer's memory with items it cannot process quickly enough.

> 💡 **Definition**
> 
> Backpressure is the mechanism by which a Subscriber signals how many items it can handle through its Subscription and a Publisher honors that request rather than pushing data unconditionally. It is a core part of the Reactive Streams specification not an optional add on. Without it a fast source could overwhelm a slower consumer's memory.

---

## 2. Why Backpressure Matters

Without flow control a producer emitting faster than a consumer can process would force unbounded buffering somewhere in the pipeline.

That unbounded buffering eventually exhausts available memory and crashes the application under sustained load.

### What Backpressure Prevents

- Unbounded memory growth when a producer outpaces its consumer
- Application crashes caused by buffering far more data than can be processed
- A fast source silently dropping data with no explicit strategy for handling overflow
- Cascading slowdowns when one slow consumer backs up an entire pipeline

---

## 3. Analogy: The Water Tap

A person turns a water tap valve so the flow matches what is needed. The sink never overflows.

> 💡 **Analogy**
> 
> Nobody opens a water tap fully and lets the sink overflow uncontrollably. A person turns the valve to match the flow to what the sink can truly drain. Backpressure gives a reactive consumer that same control. It requests only as much data as it can handle keeping the whole pipeline from overflowing.

![A person turning a water tap valve so the flow matches what is needed and the sink never overflows](../images/spring-boot-microservices-a-to-z-backpressure/1788502624735-957785284.png)

---

## 4. Core Concepts

The presence or absence of real flow control leads to very different memory behavior under load.

### 4.1 No Flow Control

Requesting unbounded demand or buffering everything unconditionally leads to unbounded growth and eventual out of memory failures under sustained pressure.

### 4.2 Real Flow Control

Requesting bounded demand keeps memory usage stable and predictable regardless of how fast the underlying producer could theoretically emit.

![No flow control leading to an unbounded buffer and eventual out of memory compared against real flow control with bounded demand producing stable predictable memory](../images/spring-boot-microservices-a-to-z-backpressure/1788502625789-890059867.png)

---

## 5. How It Works

A subscriber drives the entire emission rate by repeatedly requesting bounded demand.

1. A subscriber ready to process more items calls request with a specific number
2. The publisher emits at most that many items through onNext
3. The subscriber processes each item as it arrives
4. The subscriber requests more once it is ready continuing the cycle

![A subscriber calling request with a number the publisher emitting at most that many items the subscriber processing them and requesting more when ready](../images/spring-boot-microservices-a-to-z-backpressure/1788502627028-447076964.png)

---

## 6. Architecture & Components

Reactor exposes several explicit strategies for what happens when a producer would otherwise exceed requested demand.

- The Subscription interface carrying the request method that signals demand
- onBackpressureDrop discarding items that exceed current demand
- onBackpressureBuffer holding excess items up to a configured limit
- onBackpressureError signaling an explicit error when demand is exceeded

| Strategy | Behavior On Overflow |
|---|---|
| onBackpressureDrop | Silently discards items beyond current demand |
| onBackpressureBuffer | Buffers excess items up to a configured limit |
| onBackpressureError | Signals an error when demand is exceeded |

---

## 7. Setup & Configuration

No special configuration is required since backpressure is built into Reactor's core types by default.

**xml**

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-webflux</artifactId>
</dependency>
```

Explicit overflow strategies are applied through operators only when the default behavior needs to be overridden.

---

## 8. Basic Implementation

Reactor's default subscribe requests unbounded demand which is fine for many everyday cases.

**java**

```java
Flux.range(1, 1000)
    .subscribe(item -> process(item));
```

A BaseSubscriber can request a small bounded amount instead for truly memory sensitive processing.

**java**

```java
Flux.range(1, 1_000_000)
    .subscribe(new BaseSubscriber<Integer>() {
        @Override
        protected void hookOnSubscribe(Subscription subscription) {
            request(10);
        }

        @Override
        protected void hookOnNext(Integer value) {
            process(value);
            request(1);
        }
    });
```

---

## 9. Advanced Concepts

Choosing the right overflow strategy depends entirely on whether losing data or slowing down is more acceptable.

### 9.1 Dropping Versus Buffering

Dropping is appropriate when losing occasional excess data is acceptable such as a live metrics feed while buffering suits cases where every item must eventually be processed.

### 9.2 Choosing A Buffer Limit

A bounded buffer with an explicit limit prevents the unbounded growth that a naive buffering strategy would otherwise risk under sustained overload.

![A producer exceeding requested demand choosing between dropping excess items buffering up to a limit or signaling an error all handling overflow explicitly](../images/spring-boot-microservices-a-to-z-backpressure/1788502628002-163893309.png)

---

## 10. Practical / Real-World Usage

A high frequency sensor feed writing to a slower database shows backpressure keeping the whole pipeline stable.

- A sensor emits thousands of readings per second as a hot Flux
- A database write consumer processes readings much more slowly than they arrive
- Backpressure is applied so the consumer only receives as much as it can write
- Writes proceed at a sustainable rate instead of overwhelming the database connection

![A high frequency sensor feed emitting faster than a slow database write consumer with backpressure applied letting writes proceed at a sustainable rate](../images/spring-boot-microservices-a-to-z-backpressure/1788502628984-790510603.png)

---

## 11. Error Handling & Troubleshooting

Backpressure related bugs usually come from accidentally disabling flow control or choosing the wrong overflow strategy.

| Problem | Likely Cause | Fix |
|---|---|---|
| Memory grows unbounded under sustained load | Unbounded demand or an unbounded buffer accumulates items faster than they are consumed | Apply bounded demand or a bounded buffer with an explicit limit |
| Data silently disappears from a stream | onBackpressureDrop is discarding items the application still needed | Switch to a buffering strategy if every item must be processed |
| A pipeline throws unexpectedly under load | onBackpressureError fires because demand was exceeded | Increase requested demand or switch to a buffering strategy appropriate for the workload |
| Throughput seems artificially capped | An overly small requested demand limits how many items are in flight at once | Increase the requested batch size to better match real processing capacity |

> **Note**
> 
> Backpressure is not optional in Reactive Streams. Every compliant Publisher must honor requested demand which is what makes reactive pipelines safe under unpredictable load by default.

---

## 12. Testing Performance & Security

### Testing

Use StepVerifier's thenRequest to simulate bounded demand explicitly and verify a pipeline behaves correctly under controlled flow.

### Performance

Well tuned backpressure keeps throughput high while memory usage stays flat which is the entire performance case for reactive pipelines under load.

### Security

An overflow strategy that silently drops items should never be used where dropped data represents a security relevant event such as an audit log entry.

---

## 13. Best Practices

- Rely on Reactor's default demand handling for most everyday pipelines
- Apply explicit bounded demand only when processing truly large or unbounded streams
- Choose an overflow strategy deliberately based on whether losing data is acceptable
- Never use a dropping strategy for data that must not be lost
- Load test pipelines under realistic producer and consumer speed mismatches

### Key Takeaway

1. Backpressure lets a subscriber control exactly how much data a publisher sends at once
2. It is a required part of the Reactive Streams specification not an optional feature
3. Explicit overflow strategies like drop buffer and error handle demand violations differently
4. Well applied backpressure keeps memory usage stable under unpredictable producer speed

