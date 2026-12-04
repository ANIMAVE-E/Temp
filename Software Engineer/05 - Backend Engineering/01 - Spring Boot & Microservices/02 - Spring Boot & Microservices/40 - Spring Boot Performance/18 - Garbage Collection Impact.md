# Garbage Collection Impact

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-garbage-collection-impact

*Garbage collection reclaims unused memory automatically but every collection pause can briefly affect application responsiveness.*

![The heap filling up and triggering a GC pause that reclaims unused objects before the application resumes](../images/spring-boot-microservices-a-to-z-garbage-collection-impact/1788694685643-550265139.png)

---

## 1. What is Garbage Collection Impact?

Garbage collection impact refers to how collection pauses affect the responsiveness of a running application.

The previous topic in this module covered the memory regions garbage collection actually operates on.

Every collector eventually needs to pause application threads at least briefly to safely reclaim memory.

Modern collectors like G1 and ZGC are designed to keep those pauses as short as possible.

Understanding this trade off is essential for choosing and tuning a collector correctly.

> 💡 **Definition**
> 
> Garbage collection impact is the effect that collection pauses have on application latency and throughput while unused memory is being reclaimed.

---

## 2. Why Garbage Collection Impact Matters

A collection pause that stops every application thread directly shows up as latency in whatever request happens to be running at that moment.

A poorly tuned collector can turn an otherwise fast service into one with unpredictable latency spikes.

### What Understanding This Impact Provides

- The ability to choose a collector that matches real latency requirements
- Insight into why response times occasionally spike for no obvious reason
- A basis for tuning pause time targets and heap sizing together
- Confidence when reading GC logs during an actual investigation

---

## 3. Analogy: A Janitor Cleaning During Business Hours

Cleaning a busy office while people are still working requires much more care than cleaning it after everyone leaves.

> 💡 **Analogy**
> 
> A janitor who cleans an office overnight after everyone leaves can work without any regard for the people around them. A janitor forced to clean during business hours has to work carefully in short bursts around people still trying to get work done. Older garbage collectors behaved like the overnight janitor and paused everything to clean thoroughly all at once. Modern collectors behave more like the daytime janitor doing most of the cleanup work quietly alongside the running application while keeping any real pause extremely short.

![A busy office needing cleaning and having it done in careful short bursts so work continues smoothly](../images/spring-boot-microservices-a-to-z-garbage-collection-impact/1788694686265-32290597.png)

---

## 4. Core Concepts

A handful of ideas explain why different collectors behave so differently under load.

### 4.1 Stop The World Pauses

Many collection phases require pausing every application thread briefly so memory can be reclaimed safely.

### 4.2 G1GC

G1 is Spring Boot's typical default collector on modern JVMs and targets a configurable maximum pause time by collecting the heap in smaller regions.

### 4.3 ZGC

ZGC aims for extremely low pause times even on very large heaps by doing most of its work concurrently with the running application.

### 4.4 Pause Time Versus Throughput

A collector tuned for the shortest possible pauses often trades away some raw throughput compared to a collector tuned purely for maximum throughput.

---

## 5. How It Works

A typical G1GC collection cycle moves through the same general phases.

1. The heap is divided into many small fixed size regions instead of one large contiguous space
2. Most application threads run normally while G1 tracks object references concurrently
3. Once enough garbage accumulates G1 selects the regions with the most reclaimable garbage
4. A short pause reclaims those specific regions rather than the entire heap at once
5. Live objects are copied into fresh regions and the reclaimed regions become available again
6. The cycle repeats continuously as the application keeps allocating new objects

---

## 6. Architecture & Components

Choosing and tuning a collector involves a handful of concrete JVM level decisions.

- The collector implementation itself such as G1GC or ZGC
- A configured maximum pause time goal
- Heap size which directly affects how much work a given collection needs to do
- GC logging used to observe real pause behavior in production

| Collector | Typical Pause Time | Best Fit |
|---|---|---|
| G1GC | Tens of milliseconds | General purpose default for most services |
| ZGC | Sub millisecond even on large heaps | Latency sensitive services with large heaps |

---

## 7. Setup & Configuration

Collector choice and pause time targets are configured directly as JVM startup flags.

**bash**

```bash
java -XX:+UseG1GC -XX:MaxGCPauseMillis=150 -Xms1g -Xmx1g -jar orders-service.jar
```

MaxGCPauseMillis is a target G1 tries to honor rather than an absolute guarantee and the collector adapts its behavior to try to meet it.

---

## 8. Basic Implementation

Enabling detailed GC logging turns collector behavior from a mystery into something directly observable.

**bash**

```bash
java -Xlog:gc*:file=gc.log:time,uptime,level,tags -jar orders-service.jar
```

This produces a detailed log of every collection event including its duration which is exactly what a real tuning investigation starts from.

---

## 9. Advanced Concepts

Two practices separate real collector tuning from adjusting flags at random.

### 9.1 Reading GC Logs

A GC log reveals pause frequency pause duration and how much memory each collection actually reclaimed.

### 9.2 Correlating GC Pauses With Application Latency

Overlaying GC pause timestamps against request latency spikes confirms whether garbage collection is actually the real cause of an observed slowdown.

---

## 10. Practical / Real-World Usage

Picture a latency sensitive service that occasionally shows a brief but noticeable spike in response time.

- The team enables GC logging in production and captures a sample under real traffic
- The log shows a full collection pause lining up exactly with the observed latency spike
- The team lowers MaxGCPauseMillis and slightly increases heap size to reduce collection frequency
- Follow up monitoring shows shorter and less frequent pauses with fewer visible latency spikes

---

## 11. Error Handling & Troubleshooting

Garbage collection issues tend to present as latency spikes rather than outright failures.

| Problem | Likely Cause | Fix |
|---|---|---|
| Occasional latency spikes with no obvious code cause | A garbage collection pause overlaps with the affected requests | Enable GC logging and correlate pause timing with latency |
| Frequent full collections | Heap size is too small for the real working set | Increase heap size or reduce unnecessary object allocation |
| Pause times exceed the configured target consistently | The pause time goal is unrealistic for the current heap size | Adjust the pause time target or increase heap size to compensate |

> **Note**
> 
> GC logs turn a vague complaint about occasional slowness into concrete evidence that either confirms or rules out garbage collection as the cause.

---

## 12. Testing Performance & Security

### Testing

Run sustained load tests with GC logging enabled to observe collector behavior under conditions close to real production traffic.

### Performance

Choosing the right collector and pause time target is one of the most impactful JVM level tuning decisions available.

### Security

GC logs are generally safe to collect but should still be treated as operational data and stored securely like any other log.

---

## 13. Best Practices

- Enable GC logging in production rather than only during local testing
- Correlate GC pause timestamps directly with observed latency spikes
- Choose G1GC as a solid general default and consider ZGC for very latency sensitive services
- Avoid setting an unrealistic pause time target for the configured heap size
- Reduce unnecessary object allocation in hot code paths to lighten collector workload

### Key Takeaway

1. Garbage collection impact is the latency cost of pauses that reclaim unused memory
2. G1GC and ZGC represent two different points on the pause time versus throughput trade off
3. GC logs are the primary tool for confirming whether collection is actually causing observed latency
4. This topic builds directly on the JVM memory basics covered in the previous topic

