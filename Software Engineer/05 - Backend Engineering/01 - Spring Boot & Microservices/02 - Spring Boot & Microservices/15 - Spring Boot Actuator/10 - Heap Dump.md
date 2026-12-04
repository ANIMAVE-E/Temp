# Heap Dump

*Spring Boot & Microservices › Spring Boot Actuator*

Source: https://algorithmxlr8.io/software-engineer/spring/spring-boot-microservices-a-to-z/module-15-spring-boot-actuator/spring-boot-microservices-a-to-z-heap-dump

*A heap dump captures a complete binary snapshot of every live object in the JVM heap downloadable as an hprof file for external memory analysis.*

![Every live object in the heap captured and downloaded as a binary hprof file through the heap dump endpoint](../images/spring-boot-microservices-a-to-z-heap-dump/1788100637276-186828905.png)

---

## 1. What is Heap Dump?

A heap dump captures every live object currently sitting in the JVM heap at the moment it was requested.

It is written out in the standard binary hprof format rather than any human readable text.

This file is meant to be analyzed with dedicated external tooling like Eclipse MAT VisualVM or JProfiler rather than read directly.

It is the primary tool for diagnosing a genuine memory leak that grows steadily over time.

> 💡 **Definition**
> 
> A heap dump is a binary hprof snapshot of every live object in the JVM heap downloaded for analysis with external memory profiling tools.

---

## 2. Why Heap Dump Matters

A steadily growing memory usage pattern is a genuine warning sign that eventually leads to an out of memory failure if left unaddressed.

A heap dump is the only way to see exactly which objects are accumulating and why they are never being garbage collected.

### What Heap Dump Provides

- A complete picture of every live object retained in memory at one instant
- The exact reference chain keeping a leaking object alive
- The primary evidence needed to diagnose a genuine memory leak
- Support from mature external tooling built specifically for this kind of analysis

---

## 3. Analogy: A Complete Physical Inventory Snapshot Boxed For Off Site Analysis

Think of a heap dump like taking a complete physical inventory snapshot of everything currently stored in a warehouse and boxing it all up for detailed analysis off site.

> 💡 **Analogy**
> 
> Nobody sorts through an entire warehouse inventory by eye on the spot. The full inventory gets boxed and shipped to a specialist team with the right tools to analyze it thoroughly. A heap dump gets that exact same treatment captured on the spot but analyzed later with dedicated external tooling.

![A complete physical warehouse inventory taken and boxed up for detailed off site analysis](../images/spring-boot-microservices-a-to-z-heap-dump/1788100637844-265654290.png)

---

## 4. Core Concepts

A few properties describe exactly what a heap dump is and how it gets used.

### 4.1 The Binary hprof Format

This standard Java heap dump format is not human readable and exists specifically to be parsed by dedicated analysis tools.

### 4.2 A Downloadable File Snapshot

Requesting this endpoint produces a downloadable file rather than a JSON response like most other Actuator endpoints.

### 4.3 External Analysis Tooling

Tools like Eclipse MAT VisualVM and JProfiler open this file and provide dominator trees and reference chains revealing exactly what is holding memory.

![Heap dump properties including the binary hprof format a downloadable snapshot and required external analysis tooling](../images/spring-boot-microservices-a-to-z-heap-dump/1788100638400-714638575.png)

---

## 5. How It Works

Capturing a heap dump involves the JVM briefly pausing to write out its entire live object graph.

1. A client requests the heap dump endpoint
2. The JVM briefly pauses to capture a consistent snapshot of its heap
3. Every live object is written out into the binary hprof format
4. The resulting file is downloaded by the caller
5. That file is then analyzed with dedicated external tooling

![The JVM briefly pausing to write every live object into an hprof file downloaded and later analyzed externally](../images/spring-boot-microservices-a-to-z-heap-dump/1788100638995-649176041.png)

---

## 6. Architecture & Components

A heap dump relies directly on the JVM's own heap introspection capabilities.

- The JVM's own heap dumping mechanism producing the hprof file
- The heap dump endpoint exposing this capability through HTTP
- External analysis tools like Eclipse MAT interpreting the resulting file
- Dominator tree and reference chain analysis revealing what retains memory

| Tool | Typical Use |
|---|---|
| Eclipse MAT | Deep memory leak analysis with dominator trees |
| VisualVM | General purpose JVM profiling including heap analysis |
| JProfiler | Commercial profiling tool with rich heap analysis features |

---

## 7. Setup & Configuration

The heap dump endpoint is available once the Actuator starter is added as covered earlier in this module though it may need explicit exposure.

**bash**

```bash
curl http://localhost:8080/actuator/heapdump -o heap.hprof
```

This downloads the current heap dump directly to a local file ready for analysis.

---

## 8. Basic Implementation

Opening the downloaded file in Eclipse MAT reveals the dominator tree of retained objects.

**bash**

```bash
# Open heap.hprof in Eclipse Memory Analyzer
# Navigate to the Dominator Tree view to see the largest retained objects
```

The dominator tree immediately highlights which objects are retaining the most memory and why they cannot be garbage collected.

---

## 9. Advanced Concepts

Comparing dumps over time and understanding the real performance cost of capturing one both matter for using this tool well.

### 9.1 Comparing Two Dumps To Spot A Growing Leak

Taking a heap dump capturing the same type of object growing steadily larger between two dumps separated by time strongly confirms a genuine memory leak rather than normal fluctuation.

### 9.2 The Real Performance Impact

Capturing a heap dump briefly pauses the JVM and can produce a very large file on an application with a large heap so it should be done deliberately rather than routinely.

![Two heap dumps compared over time with a growing retained object count revealing a memory leak](../images/spring-boot-microservices-a-to-z-heap-dump/1788100639561-750081517.png)

---

## 10. Practical / Real-World Usage

Diagnosing a suspected memory leak shows the heap dump delivering real diagnostic value.

- Gradual memory growth is observed over several hours in production monitoring
- An engineer captures a heap dump during that growth period
- The file is analyzed in Eclipse MAT revealing the dominator tree
- The exact object reference chain causing the leak is identified and fixed

![An engineer capturing a heap dump analyzing it in Eclipse MAT and finding the leaking reference chain](../images/spring-boot-microservices-a-to-z-heap-dump/1788100640126-692103248.png)

---

## 11. Error Handling & Troubleshooting

Most heap dump problems come from it not being exposed or the resulting file being difficult to work with.

| Problem | Likely Cause | Fix |
|---|---|---|
| The heap dump endpoint returns 404 | It was never explicitly exposed since it is not exposed by default | Explicitly expose the heap dump endpoint as covered in the endpoint exposure topic |
| The downloaded file is extremely large | The application heap itself is large which directly determines dump size | Ensure sufficient disk space and analysis tool memory before capturing |
| Capturing the dump causes a noticeable production pause | Heap dump capture inherently pauses the JVM briefly to ensure consistency | Schedule dump capture deliberately during a lower traffic window when possible |
| The analysis tool cannot open the file | The download was truncated or corrupted during transfer | Re-download the file and verify its size matches what the server reported |

> **Note**
> 
> Capturing a heap dump pauses the JVM briefly and produces a potentially very large file. Use this endpoint deliberately rather than as a routine monitoring check.

---

## 12. Testing Performance & Security

### Testing

Practice capturing and analyzing a heap dump in a non production environment before relying on this technique during a real incident.

### Performance

Heap dump capture briefly pauses the entire JVM and should be used deliberately rather than routinely given this real cost.

### Security

A heap dump can contain sensitive data held in memory such as unencrypted credentials and must be handled and stored with the same care as any other sensitive artifact.

---

## 13. Best Practices

- Capture heap dumps deliberately rather than as a routine automated check
- Handle downloaded heap dump files with the same care as any sensitive data artifact
- Compare dumps over time to confirm a genuine growing leak rather than normal fluctuation
- Use dedicated tooling like Eclipse MAT rather than attempting manual inspection
- Restrict this endpoint tightly in production given both its performance cost and sensitivity

### Key Takeaway

1. A heap dump captures every live object in the JVM heap as a binary hprof file
2. It requires dedicated external tooling like Eclipse MAT for genuine analysis
3. Comparing two dumps over time is the standard way to confirm a growing memory leak
4. Capturing a dump pauses the JVM briefly and should be done deliberately

