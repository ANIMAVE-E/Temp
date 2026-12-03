# Producer-Consumer Pattern

*Master Concurrent Interview › Concurrency Patterns*

Source: https://algorithmxlr8.io/concurrency/producer-consumer-pattern

*Picture a busy bakery where the bakers keep pulling fresh loaves out of the oven all morning long while customers keep arriving at completely unpredictable times to buy bread. Neither side needs to know exactly what the other is doing moment to moment because a shelf sits between them holding the finished loaves. Bakers restock the shelf whenever it runs low and customers grab bread whenever they arrive while the shelf itself absorbs any mismatch in their two different paces. The producer consumer pattern brings this exact same shelf based decoupling to concurrent programming.*

---

## 1. The Core Structure Of This Pattern

The producer consumer pattern connects one or more producer threads that generate items to one or more consumer threads that process those items through a shared bounded buffer sitting in between them. Producers never talk to consumers directly at all.

![Producer threads generating items into a shared bounded buffer while consumer threads independently pull items out of that same buffer to process them. There is no direct connection between producers and consumers at all](../images/producer-consumer-pattern/1788724207553-676605710.png)

> 💡 **Definition**
> 
> The producer consumer pattern uses a shared buffer so producer threads can generate data while consumer threads process it independently. The buffer decouples the two sides so neither needs direct knowledge of the other.

---

## 2. Why The Buffer Must Be Bounded

An unbounded buffer lets a producer that runs faster than its consumers pile up an unlimited amount of unprocessed work in memory which can eventually exhaust available memory entirely. A bounded buffer forces a fast producer to pause once it fills up which provides natural backpressure against the entire system.

![A completely full buffer causing producer threads to block until space opens up while a completely empty buffer causes consumer threads to block until a new item actually arrives](../images/producer-consumer-pattern/1788724208405-420786551.png)

**java**

```java
BlockingQueue<Task> buffer = new ArrayBlockingQueue<>(100);

// producer
buffer.put(newTask); // blocks automatically once the buffer is full

// consumer
Task task = buffer.take(); // blocks automatically once the buffer is empty
```

*A bounded blocking queue automatically handling both the full buffer and empty buffer cases without any manual wait or notify code required from the caller*

---

## 3. Why This Pattern Decouples Producer Speed From Consumer Speed

A producer that temporarily runs faster than its consumers simply fills the buffer partway rather than forcing consumers to somehow keep pace instantly. The buffer smooths out short term speed mismatches between the two sides without either one needing to know anything about the other's actual rate.

![A fast producer continuously generating items while the buffer absorbs the speed difference between production and consumption. This lets a slower consumer process items at its own comfortable pace](../images/producer-consumer-pattern/1788724209178-230790376.png)

---

## 4. Scaling With Multiple Consumers

Adding more consumer threads pulling from the exact same shared buffer is a natural way to increase processing throughput without changing anything about how producers work at all. Each consumer simply competes for the next available item independently.

![A single shared buffer feeding three independent consumer threads where each one competes to pull the next available item and process it without any coordination required between the consumers themselves](../images/producer-consumer-pattern/1788724209806-316763402.png)

> **Interview Tip**
> 
> Mentioning that this pattern scales naturally on the consumer side by simply adding more worker threads pulling from the same buffer is a strong way to connect it directly to the thread pool pattern covered in the previous topic.

---

## 5. Building This Pattern Manually With Wait And Notify

Before a language provides a ready made blocking queue this pattern can be built directly from the signaling pattern covered two topics ago. A producer waits while the buffer is full and notifies once it adds an item. A consumer waits while the buffer is empty and notifies once it removes an item.

**java**

```java
synchronized (lock) {
    while (buffer.isFull()) {
        lock.wait();
    }
    buffer.add(item);
    lock.notifyAll();
}
```

*A manually implemented producer side using the exact same wait and notify signaling mechanics covered earlier. It blocks while full and notifies any waiting consumers once a new item is added*

---

## 6. Producer Consumer Across The Languages Covered In This Course

Java provides BlockingQueue implementations like ArrayBlockingQueue and LinkedBlockingQueue directly in java.util.concurrent. C plus plus typically builds this pattern manually from a std queue guarded by a mutex and a condition_variable. C sharp offers BlockingCollection built specifically for this pattern. Go implements it naturally through a buffered channel since sending on a full channel and receiving from an empty channel both block automatically already.

---

## 7. Producer Consumer Through A Go Channel

**go**

```go
buffer := make(chan Task, 100)

// producer
buffer <- newTask // blocks automatically once the buffer is full

// consumer
task := <-buffer // blocks automatically once the buffer is empty
```

*A buffered Go channel naturally implementing the entire producer consumer pattern since sending and receiving both block automatically exactly when the buffer is full or empty*

---

## 8. Real World Example A Logging Pipeline

An application that generates log entries from many request handling threads while a small number of dedicated background threads write those entries to disk is a textbook producer consumer scenario. The buffer absorbs sudden bursts of logging activity without forcing every request thread to wait on a slow disk write directly.

---

## 9. Real World Example A Video Processing Pipeline

A video processing system where one stage decodes frames while a separate stage applies filters and a third stage encodes the output commonly chains several producer consumer buffers together. Each stage acts as both a consumer of the previous buffer and a producer for the next one.

---

## 10. Common Mistakes Engineers Make

- Using an unbounded buffer that can grow without limit under a sustained fast producer
- Forgetting that a manually built version still needs the exact same while loop and wait notify discipline covered earlier
- Adding consumers without checking whether the actual bottleneck is really on the consumer side at all
- Ignoring backpressure entirely and letting a slow consumer silently fall further and further behind

---

## 11. Why Interviewers Test This

This topic checks whether a candidate can design a real system around decoupled components communicating through a bounded buffer rather than direct calls. It also reveals whether a candidate understands why the buffer must be bounded rather than unlimited.

---

## 12. How To Explain This Cleanly In An Interview

1. Define the producer consumer pattern as producers and consumers communicating only through a shared bounded buffer
2. Explain why the buffer must be bounded to provide real backpressure against a fast producer
3. Mention that this pattern scales naturally by adding more consumers on the same shared buffer
4. State that many languages provide a ready made blocking queue or channel that implements this pattern directly

---

## 13. Common Misconceptions

- An unbounded buffer is not a safe default even though it avoids ever blocking a producer
- Producers and consumers are not required to run in equal numbers for this pattern to work correctly
- This pattern is not limited to Java's BlockingQueue since it applies equally to Go channels and manually built queues
- Adding more consumers does not help if the actual bottleneck sits somewhere else in the pipeline entirely

---

## 14. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why must the shared buffer in this pattern be bounded rather than unbounded
2. How does this pattern decouple producer speed from consumer speed
3. How would you scale this pattern to increase processing throughput
4. How does Go's buffered channel naturally implement this entire pattern without extra code

> 💡 **Self Check**
> 
> If you can explain exactly why an unbounded buffer defeats the purpose of backpressure you have genuinely internalized this topic.

---

## 15. Key Terminology Recap

- The producer consumer pattern connects producers and consumers only through a shared bounded buffer
- A bounded buffer provides backpressure by forcing a fast producer to pause once it fills up
- This pattern scales naturally by adding more consumer threads pulling from the same buffer
- Blocking queues and buffered channels are common ready made implementations of this exact pattern

---

## 16. Key Takeaway

1. The producer consumer pattern decouples producers from consumers through a shared bounded buffer
2. Bounding that buffer is essential for providing real backpressure against a runaway producer
3. This pattern scales naturally on the consumer side and pairs directly with the thread pool pattern
4. The next topic covers the reader writer pattern which optimizes for workloads dominated by reads rather than writes
