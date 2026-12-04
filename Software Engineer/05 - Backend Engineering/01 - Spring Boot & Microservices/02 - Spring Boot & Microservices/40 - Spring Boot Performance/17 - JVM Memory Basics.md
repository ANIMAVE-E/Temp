# JVM Memory Basics

*Spring Boot & Microservices › Spring Boot Performance*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-40-spring-boot-performance/spring-boot-microservices-a-to-z-jvm-memory-basics

*JVM memory management decides where every object a Spring Boot application creates actually lives and how long it stays.*

![An object being created in heap memory and either surviving because it is still referenced or being reclaimed by garbage collection](../images/spring-boot-microservices-a-to-z-jvm-memory-basics/1788694684162-671616200.png)

---

## 1. What is JVM Memory Management?

JVM memory management is how the Java Virtual Machine allocates tracks and reclaims memory for every running application.

Nearly every object a Spring application creates lives inside a region of memory called the heap.

The previous several topics in this module covered thread level concurrency. This topic shifts focus to memory itself.

Understanding basic memory regions is a prerequisite for the garbage collection topic that follows immediately after this one.

Memory problems often show up as unpredictable latency spikes rather than a single obvious error.

> 💡 **Definition**
> 
> JVM memory management is the set of mechanisms the Java Virtual Machine uses to allocate track and reclaim memory for objects during an application's lifetime.

---

## 2. Why JVM Memory Matters

An application that runs out of usable memory eventually fails with an OutOfMemoryError regardless of how well its code is written.

Even before that point poor memory behavior causes frequent garbage collection pauses that hurt response time.

### What Understanding Memory Provides

- The ability to size heap memory correctly for real workloads
- Insight into why an application might slow down periodically
- A foundation for diagnosing memory leaks before they cause an outage
- Context needed to tune garbage collection covered in the next topic

---

## 3. Analogy: A Warehouse With A Loading Dock And Storage Racks

A warehouse needs both a fast loading area and long term storage racks to run efficiently.

> 💡 **Analogy**
> 
> A busy warehouse has a small fast moving loading dock near the entrance where new deliveries arrive and get picked up again almost immediately. Deeper inside sit long term storage racks holding items that stay for a much longer time. Occasionally staff walk through and clear out anything on the dock that never got picked up and free that space for new arrivals. The JVM heap works in almost the exact same layered way. Short lived objects live briefly near the fast young generation area while long lived objects eventually move into an older longer term region.

![A new delivery arriving at the loading dock and either being picked up quickly to free space or moved to longer term storage racks](../images/spring-boot-microservices-a-to-z-jvm-memory-basics/1788694684828-675113746.png)

---

## 4. Core Concepts

A few named memory regions account for almost everything the JVM tracks.

### 4.1 Heap Memory

The heap is where almost every object instance actually lives during the life of the application.

### 4.2 Young Generation And Old Generation

Most objects are created in the young generation and die quickly. Objects that survive multiple collections get promoted into the old generation.

### 4.3 Metaspace

Metaspace stores class metadata separately from the heap and grows or shrinks based on how many classes are loaded.

### 4.4 Stack Memory

Each thread gets its own stack holding local variables and method call frames rather than sharing the heap.

### 4.5 Xms And Xmx

These JVM flags set the initial and maximum heap size an application is allowed to use.

---

## 5. How It Works

A typical object's journey through memory follows a fairly predictable path.

1. A new object is allocated in the young generation as the application runs
2. The object is used briefly and then usually becomes unreachable quickly
3. A minor garbage collection reclaims the space used by unreachable young objects
4. An object that survives several minor collections gets promoted to the old generation
5. The old generation grows more slowly and is reclaimed less frequently
6. A major or full collection reclaims space in the old generation when it eventually fills up

---

## 6. Architecture & Components

Several distinct regions and settings combine to define an application's total memory footprint.

- The young generation holding most newly created objects
- The old generation holding long lived objects
- Metaspace holding class metadata
- Xms and Xmx flags bounding total heap size

| Region | Typical Content | Collection Frequency |
|---|---|---|
| Young generation | Short lived recently created objects | Frequent minor collections |
| Old generation | Long lived promoted objects | Less frequent major collections |
| Metaspace | Class metadata | Rarely collected |

---

## 7. Setup & Configuration

Heap size is usually set through JVM flags passed at application startup rather than a Spring configuration file.

**bash**

```bash
java -Xms512m -Xmx1024m -jar orders-service.jar
```

Setting Xms and Xmx to the same value in production avoids the overhead of the heap resizing itself while the application is already running.

---

## 8. Basic Implementation

Actuator exposes live memory metrics that make heap behavior directly observable from inside a running application.

**java**

```java
@RestController
public class MemoryController {

    @GetMapping("/memory-status")
    public Map<String, Long> memoryStatus() {
        Runtime runtime = Runtime.getRuntime();
        Map<String, Long> status = new HashMap<>();
        status.put("totalMemory", runtime.totalMemory());
        status.put("freeMemory", runtime.freeMemory());
        status.put("maxMemory", runtime.maxMemory());
        return status;
    }
}
```

Runtime exposes a live snapshot of total free and maximum memory that can be checked at any point during execution.

---

## 9. Advanced Concepts

Two ideas matter once basic heap sizing is not enough on its own.

### 9.1 Memory Leaks In A Garbage Collected Language

Objects that stay reachable through a forgotten reference such as a growing static collection never get collected even though nothing actually needs them.

### 9.2 Container Memory Limits

Modern JVMs are container aware and size default heap limits based on the container's memory limit rather than the host machine's total memory.

---

## 10. Practical / Real-World Usage

Picture a service running inside a container that periodically gets killed with an out of memory error.

- The team checks Actuator memory metrics and sees heap usage climbing steadily over many hours
- A heap dump reveals a cache that was never given a size limit or expiration policy
- The team applies proper cache bounds from the caching topic covered earlier in this module
- Heap usage now stabilizes instead of growing without bound over time

---

## 11. Error Handling & Troubleshooting

Memory related problems tend to fall into a small number of very recognizable patterns.

| Problem | Likely Cause | Fix |
|---|---|---|
| OutOfMemoryError under normal load | Heap size is too small for the actual working set | Increase Xmx based on measured real memory needs |
| Heap usage grows steadily and never drops | A memory leak from an unbounded collection or cache | Capture a heap dump and trace the growing object references |
| Application is killed unexpectedly inside a container | JVM heap limits exceed the container's actual memory limit | Align Xmx with the container memory limit with headroom to spare |

> **Note**
> 
> A heap dump analyzed with a profiler almost always reveals a memory leak far faster than guessing from logs alone.

---

## 12. Testing Performance & Security

### Testing

Run soak tests under sustained load to reveal memory growth that a short test would never expose.

### Performance

Correct heap sizing avoids both the risk of running out of memory and the cost of managing an unnecessarily oversized heap.

### Security

Avoid exposing raw heap dumps outside trusted networks since they can contain sensitive application data.

---

## 13. Best Practices

- Set Xms equal to Xmx in production to avoid heap resizing overhead
- Align heap limits with actual container memory limits
- Bound every cache and collection that could otherwise grow without limit
- Monitor heap usage trends continuously rather than only during an incident
- Capture and analyze a heap dump the moment a leak is suspected

### Key Takeaway

1. The JVM heap is divided into young and old generations plus a separate metaspace
2. Objects move from young to old generation as they survive multiple collections
3. Container aware sizing matters as much as raw heap flags in modern deployments
4. This foundation is exactly what the next topic on garbage collection builds upon

