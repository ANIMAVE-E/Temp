# Design Concurrent Priority Queue

*Master Concurrent Interview › Concurrent Data Structures*

Source: https://algorithmxlr8.io/concurrency/design-concurrent-priority-queue

*A priority queue backed by the classic binary heap array is wonderfully efficient in a single threaded world but resists fine grained concurrency almost more than any other structure covered in this course since a single insert or removal can touch nodes scattered across the entire underlying array rather than a small local neighborhood. This design problem asks you to confront that resistance directly and choose a genuinely workable concurrent design.*

---

## 1. Why The Classic Array Backed Heap Resists Fine Grained Locking

Sifting a newly inserted element up toward the root or sifting the last element down after removing the root can touch a path of nodes spanning from one edge of the array to the other. Locking only a small region the way the concurrent hash map design could earlier in this course does not map cleanly onto this access pattern at all.

![A binary heap backed by a single shared array where every insert or removal can touch nodes scattered across that entire array. This makes fine grained locking genuinely difficult to apply cleanly to this particular structure](../images/design-concurrent-priority-queue/1788729143539-372531397.png)

> 💡 **Definition**
> 
> This design problem asks for a priority queue that allows multiple threads to safely insert and remove the highest priority element concurrently. The classic array backed heap resists fine grained locking which pushes most practical designs toward either a single coarse lock or an entirely different underlying structure.

---

## 2. The Pragmatic Single Lock Approach

Given how difficult fine grained locking is on a classic heap wrapping the entire structure in one single lock follows the coarse grained locking approach covered earlier in this course. This is often the pragmatic and genuinely correct choice rather than a compromise worth apologizing over.

![One single lock guarding the entire heap where insert sifts a new element up while holding the lock and remove extracts the root and sifts the last element down while also holding that same lock](../images/design-concurrent-priority-queue/1788729144422-812361978.png)

**java**

```java
class ConcurrentPriorityQueue<T> {
    private final PriorityQueue<T> heap;
    private final ReentrantLock lock = new ReentrantLock();

    void insert(T item) {
        lock.lock();
        try {
            heap.add(item);
        } finally {
            lock.unlock();
        }
    }

    T extractMin() {
        lock.lock();
        try {
            return heap.poll();
        } finally {
            lock.unlock();
        }
    }
}
```

*A single lock guarding the entire heap. This is a pragmatic and genuinely correct choice given how difficult fine grained locking is to apply cleanly to this particular structure*

---

## 3. Why This Coarse Approach Is Often Perfectly Adequate

A priority queue used for something like a task scheduler or an event simulation typically sees far lower throughput demands than a general purpose hash map. This means the throughput cost of one coarse lock rarely becomes the actual bottleneck in the surrounding system.

> **Interview Tip**
> 
> Explicitly justifying why a single lock is the right choice here specifically rather than assuming fine grained locking is always superior demonstrates mature engineering judgment rather than reflexively applying the most sophisticated technique available.

---

## 4. An Alternative Structure A Concurrent Skip List

A skip list ordered by priority naturally supports much finer grained concurrency since an insertion or removal typically only needs to touch a small local neighborhood of nodes rather than potentially the entire structure. This makes it far more amenable to the same fine grained or lock free techniques covered earlier in this course.

![A concurrent skip list ordered by priority where insertions and removals only touch a small local neighborhood of nodes. This makes it far more amenable to fine grained or lock free techniques than the classic array backed heap](../images/design-concurrent-priority-queue/1788729145070-658468034.png)

| Aspect | Array Backed Heap With One Lock | Concurrent Skip List |
|---|---|---|
| Implementation complexity | Simple | More complex |
| Concurrency granularity | Coarse with one lock for everything | Fine and mostly local neighborhoods |
| Best fit | Moderate throughput needs | Very high throughput needs |

---

## 5. Why Java's Own PriorityBlockingQueue Chooses The Coarse Approach

Java's standard library PriorityBlockingQueue itself uses a single lock internally around its array backed heap rather than attempting fine grained locking. This is a strong real world validation that the coarse approach is the sensible default rather than a shortcut.

---

## 6. When The Skip List Alternative Genuinely Earns Its Complexity

A system genuinely bottlenecked on priority queue throughput under very heavy concurrent load verified through actual measurement rather than assumption is exactly the scenario where migrating to a concurrent skip list based design would be justified over the simpler coarse locked heap.

---

## 7. Common Mistakes Engineers Make On This Problem

- Attempting fine grained locking directly on a classic array backed heap without recognizing how difficult that actually is
- Assuming a single coarse lock is always the wrong choice regardless of the actual measured throughput requirement
- Reaching for a concurrent skip list by default without verifying the simpler coarse locked heap is actually insufficient
- Forgetting that Java's own PriorityBlockingQueue validates the single lock approach as a legitimate production choice

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can recognize when a structure genuinely resists fine grained concurrency and make a deliberate justified tradeoff rather than reflexively reaching for the most sophisticated technique regardless of fit.

---

## 9. How To Explain Your Design Cleanly In An Interview

1. Explain why a classic array backed heap resists fine grained locking due to its scattered access pattern
2. Propose the single coarse lock as a pragmatic and genuinely correct default choice
3. Mention Java's own PriorityBlockingQueue as real world validation of that choice
4. Introduce a concurrent skip list as the alternative for genuinely measured high throughput needs

---

## 10. Common Misconceptions

- A single coarse lock is not automatically an inferior design just because fine grained locking exists as a general technique
- This structure is not equally amenable to fine grained locking the way a hash map or a bounded buffer are
- A concurrent skip list is not strictly better in every scenario since it adds real implementation complexity
- Java's PriorityBlockingQueue using one lock internally is not a limitation to work around but a deliberate validated design

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does a classic array backed heap resist fine grained locking more than a hash map does
2. Why is a single coarse lock often the pragmatic and correct choice for this specific structure
3. What does Java's PriorityBlockingQueue's internal design tell you about this design decision
4. Under what specific condition would migrating to a concurrent skip list actually be justified

> 💡 **Self Check**
> 
> If you can explain exactly why a heap's scattered access pattern resists fine grained locking you have genuinely internalized this design problem.

---

## 12. Key Takeaway

1. A classic array backed heap resists fine grained locking due to its scattered rather than local access pattern
2. A single coarse lock is often the pragmatic and genuinely correct default choice for this specific structure
3. Java's own PriorityBlockingQueue validates that coarse locking is a legitimate production design here
4. The next topic covers a thread safe trie which applies fine grained locking to a structure with a genuinely local access pattern
