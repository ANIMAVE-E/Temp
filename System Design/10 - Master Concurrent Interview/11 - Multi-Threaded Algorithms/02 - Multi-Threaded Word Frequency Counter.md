# Multi-Threaded Word Frequency Counter

*Master Concurrent Interview › Multi-Threaded Algorithms*

Source: https://algorithmxlr8.io/concurrency/multi-threaded-word-frequency-counter

*Counting how many times each word appears across a huge body of text is an easy algorithm on its own but becomes a genuine concurrency exercise the moment you try to speed it up by splitting the text across multiple threads since every thread ultimately wants to update the exact same shared word count map at the exact same time. This topic applies the producer consumer and atomic techniques covered earlier in this course to that exact scenario.*

---

## 1. The Core Parallelization Idea

A large body of text splits naturally into several independent chunks one per available thread with each thread counting word occurrences only within its own assigned chunk. A final merge step combines every thread's individual counts into the single overall result.

![A large body of text split into three separate chunks each counted independently on its own thread with a merge step afterward combining all three local word counts into the single final result](../images/multi-threaded-word-frequency-counter/1788729888647-737187028.png)

> 💡 **Definition**
> 
> A word frequency counter can be parallelized by having multiple threads count words in separate chunks of text and merging the counts. The core challenge is avoiding contention on a shared count structure while each thread does its own counting work.

---

## 2. Why Sharing One Map Directly Is A Mistake

Having every thread increment counts directly inside one single shared map creates exactly the same lost update race condition covered in the atomic operations topic earlier in this course since two threads incrementing the exact same word's count at the same moment can silently lose one of those two increments.

![Thread one and thread two both incrementing the count for the same word inside a shared map at the same time. This causes one of those two increments to be silently lost due to the classic lost update race condition](../images/multi-threaded-word-frequency-counter/1788729889543-937168868.png)

**java**

```java
// broken, a shared map with no synchronization races on every shared word
Map<String, Integer> counts = new HashMap<>();
for (String word : chunk) {
    counts.merge(word, 1, Integer::sum); // plain HashMap is not thread safe at all
}
```

*A plain HashMap shared across threads with no synchronization at all racing whenever two threads happen to update the same word's count at nearly the same moment*

---

## 3. The Correct Approach Local Counting Then Merge

Each thread builds its own completely private word count map while processing its assigned chunk touching no shared state at all during that phase. Only after every thread finishes does a single merge step run on one thread and combine all of those private maps into the final result.

![Each thread building its own private word count map with zero shared state touched during counting followed by a single merge step that adds every threads local map into one combined final result](../images/multi-threaded-word-frequency-counter/1788729890124-320360184.png)

**java**

```java
List<Future<Map<String, Integer>>> futures = new ArrayList<>();
for (String chunk : chunks) {
    futures.add(pool.submit(() -> countWordsLocally(chunk)));
}
Map<String, Integer> total = new HashMap<>();
for (Future<Map<String, Integer>> f : futures) {
    f.get().forEach((word, count) -> total.merge(word, count, Integer::sum));
}
```

*Each thread returning its own private word count map through a future with the final merge happening entirely on one thread after every future has genuinely completed. This avoids any concurrent access to a shared map*

---

## 4. Why This Design Needs No Locking At All During The Hot Path

Since each thread's counting phase touches nothing but its own private map there is genuinely zero contention during the actual counting work. That work is where the vast majority of the total computation time is actually spent. The merge step touches shared state but runs on a single thread with no concurrency at all.

> **Interview Tip**
> 
> Explicitly stating that the design achieves zero synchronization overhead during the actual counting phase by deferring all combination work to a single sequential merge step is exactly the kind of insight that distinguishes a strong answer here.

---

## 5. Connecting This Back To The Future Promise Pattern

Using a future per chunk follows the future promise pattern covered earlier in this course. It lets the main thread submit all chunks and only block collecting results once every future has actually completed rather than manually managing raw threads and join calls.

---

## 6. An Alternative Using A Concurrent Map With Atomic Merging

A ConcurrentHashMap's own atomic merge method could technically let every thread update one shared map directly without any explicit locking since that specific method handles its own internal atomicity. This trades away the completely lock free counting phase for a simpler single map design which can still perform reasonably well depending on how many distinct words actually collide across threads.

---

## 7. Common Mistakes Engineers Make On This Problem

- Sharing one plain HashMap across threads with no synchronization at all
- Using a shared ConcurrentHashMap without recognizing the local counting then merge approach avoids contention entirely
- Splitting the text into chunks that break a word in half at a chunk boundary which corrupts the count for that word
- Forgetting to actually wait for every thread to finish before starting the final merge step

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can recognize when avoiding shared state entirely rather than synchronizing access to it is the superior design. It also tests basic familiarity with futures for collecting results from multiple worker threads.

---

## 9. How To Explain Your Solution Cleanly In An Interview

1. Describe splitting the text into chunks and counting each chunk independently on its own thread
2. Explain why sharing one map directly races and why local counting then merging avoids that entirely
3. Mention using a future per chunk to collect each thread's local result cleanly
4. State that the counting phase itself needs zero synchronization since it touches no shared state

---

## 10. Common Misconceptions

- This problem is not solved simply by swapping a plain HashMap for a ConcurrentHashMap without reconsidering the design
- Local counting per thread is not wasted duplicate work since the merge step efficiently combines everything at the end
- Splitting text into chunks does require care at chunk boundaries to avoid corrupting a word that spans two chunks
- The merge step is not a performance bottleneck in typical cases since it runs once and touches far less data than the full text

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does sharing one plain map directly across threads race under concurrent counting
2. How does local counting followed by a single merge step avoid that race entirely
3. Why does the counting phase in this design need zero synchronization
4. What real risk exists if a chunk boundary splits a word in the middle

> 💡 **Self Check**
> 
> If you can explain exactly why local counting then merging achieves zero contention during the hot path you have genuinely internalized this topic.

---

## 12. Key Takeaway

1. Splitting text into chunks with fully private per thread counting avoids shared state during the hot path entirely
2. A single sequential merge step combines every thread's private result with no concurrency concerns at all
3. Futures cleanly collect each thread's local result without manual thread management
4. The next topic applies similar parallel decomposition ideas to concurrent graph traversal using BFS and DFS
