# Fork-Join Pattern

*Master Concurrent Interview › Concurrency Patterns*

Source: https://algorithmxlr8.io/concurrency/fork-join-pattern

*Picture a massive jigsaw puzzle handed to a single person to assemble alone compared against splitting that same puzzle into four separate corner sections handed to four different people working simultaneously and then having someone combine those four finished corners into the complete picture at the end. The fork join pattern applies this exact divide and combine strategy to computation. It splits one large task into smaller independent subtasks that run in parallel and then merges their individual results back into a single final answer.*

---

## 1. The Core Structure Of This Pattern

Fork join splits a large task into smaller subtasks that can run independently and potentially in parallel across multiple threads. Once every subtask finishes the join step combines their individual results back into the single final answer the original task needed.

![One large task being forked into three independent subtasks running in parallel while a join step combines every subtask result back together into the single final combined answer](../images/fork-join-pattern/1788724673772-838866700.png)

> 💡 **Definition**
> 
> The fork join pattern splits a task into smaller subtasks that run in parallel and then combines their results. Fork creates the parallel subtasks while join waits for and merges their individual outcomes.

---

## 2. Why This Pattern Is Naturally Recursive

A genuinely large task rarely splits cleanly into just a couple of pieces the first time. Fork join implementations typically apply the same split recursively dividing each subtask further until every piece falls below some threshold small enough to compute directly without any additional splitting.

![A task above the size threshold splitting into two halves that each recurse the exact same way. This continues until every resulting piece becomes small enough to compute directly without further splitting](../images/fork-join-pattern/1788724674905-565322826.png)

**java**

```java
class SumTask extends RecursiveTask<Long> {
    private final int[] array;
    private final int start, end;
    protected Long compute() {
        if (end - start <= THRESHOLD) {
            return sumDirectly(array, start, end);
        }
        int mid = (start + end) / 2;
        SumTask left = new SumTask(array, start, mid);
        SumTask right = new SumTask(array, mid, end);
        left.fork();
        long rightResult = right.compute();
        long leftResult = left.join();
        return leftResult + rightResult;
    }
}
```

*A classic fork join implementation recursively splitting an array summation task in half until each piece falls below a threshold small enough to sum directly without further splitting*

---

## 3. Why Choosing The Right Threshold Matters

A threshold set too small causes the overhead of splitting and coordinating subtasks to dominate the actual useful work being done. A threshold set too large leaves available processor cores underused since the work never actually gets split enough to spread across them.

![A threshold set too small causing splitting overhead to dominate the real work. A threshold set too large leaves available cores underused while a well chosen threshold keeps splitting cost small relative to the actual work performed](../images/fork-join-pattern/1788724677102-829501491.png)

> **Interview Tip**
> 
> A strong answer mentions that the right threshold depends on the actual cost of the base case work itself rather than being some fixed universal number that applies to every fork join task equally.

---

## 4. Work Stealing The Scheduling Trick Underneath

Java's ForkJoinPool uses a work stealing scheduler where an idle worker thread with an empty queue can steal a pending subtask from a busy worker thread's own queue rather than sitting idle. This naturally balances load across all available worker threads without any central coordinator deciding assignments upfront.

![A busy worker thread with a full queue of pending subtasks and an idle worker thread with an empty queue where the idle worker steals a subtask from the busy one so work naturally balances across all available workers](../images/fork-join-pattern/1788724675938-577653269.png)

---

## 5. Fork Join Versus The Thread Pool Pattern

The ordinary thread pool pattern covered earlier in this section assumes independent unrelated tasks arriving from outside the pool. Fork join specifically handles one task recursively splitting itself into related subtasks that must eventually be combined back together. This is exactly why it needs its own specialized pool implementation.

| Aspect | Ordinary Thread Pool | Fork Join Pool |
|---|---|---|
| Task relationship | Independent unrelated tasks | Recursively related subtasks of one task |
| Scheduling approach | A shared queue all workers pull from | Per worker queues with work stealing |
| Typical use case | General purpose task execution | Divide and conquer computation |

---

## 6. Fork Join Across The Languages Covered In This Course

Java's java.util.concurrent.ForkJoinPool along with RecursiveTask and RecursiveAction implement this pattern directly. C plus plus developers commonly reach for a library like Intel Threading Building Blocks for the same divide and conquer style parallelism. C sharp's Parallel class and the Task Parallel Library provide similar recursive parallel constructs. Go typically expresses this pattern manually through recursive goroutines coordinated with a WaitGroup.

---

## 7. Fork Join Style Recursion In Go

**go**

```go
func parallelSum(arr []int) int {
    if len(arr) <= threshold {
        return sumDirectly(arr)
    }
    mid := len(arr) / 2
    var leftResult, rightResult int
    var wg sync.WaitGroup
    wg.Add(2)
    go func() { defer wg.Done(); leftResult = parallelSum(arr[:mid]) }()
    go func() { defer wg.Done(); rightResult = parallelSum(arr[mid:]) }()
    wg.Wait()
    return leftResult + rightResult
}
```

*A manually written recursive fork join style summation in Go using goroutines and a WaitGroup to fork each half and join their results back together*

---

## 8. Real World Example Parallel Sorting

A merge sort implementation naturally maps onto fork join since it already splits an array recursively in half and merges the sorted halves back together. Running each recursive half on a separate thread once the array size exceeds a reasonable threshold turns an ordinary merge sort into a genuinely parallel one.

---

## 9. Real World Example Parallel Image Processing

Applying a filter across a large image can fork the image into independent regions processed in parallel and then join those processed regions back into the completed output image since each region's filter computation has no dependency on any other region.

---

## 10. Common Mistakes Engineers Make

- Choosing a threshold far too small so splitting overhead dominates the actual computation
- Forking work whose subtasks are not genuinely independent of each other
- Blocking directly on join without calling fork first which loses all potential parallelism entirely
- Using an ordinary thread pool for a genuinely recursive divide and conquer workload instead of a dedicated fork join pool

---

## 11. Why Interviewers Test This

This topic checks whether a candidate can recognize when a problem structure naturally fits divide and conquer parallelism. It also reveals whether a candidate understands why fork join needs its own specialized scheduler rather than an ordinary thread pool.

---

## 12. How To Explain This Cleanly In An Interview

1. Define fork join as recursively splitting a task into subtasks and combining their results back together
2. Explain why a well chosen threshold balances splitting overhead against actual parallel benefit
3. Describe work stealing as the scheduling mechanism that naturally balances load across worker threads
4. Contrast fork join against an ordinary thread pool built for independent unrelated tasks

---

## 13. Common Misconceptions

- Fork join is not simply another name for a generic thread pool since it specifically handles recursively related subtasks
- Calling fork does not block the calling thread the way calling join eventually does
- A smaller threshold is not automatically better since it can introduce overhead that outweighs the parallel benefit
- Work stealing is not a form of central coordination since idle workers steal independently without a central scheduler assigning work

---

## 14. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. What role does fork play compared against what role join plays in this pattern
2. Why does choosing the right threshold matter so much for fork join performance
3. How does work stealing balance load across worker threads without central coordination
4. Why does fork join need its own specialized pool rather than reusing an ordinary thread pool

> 💡 **Self Check**
> 
> If you can explain why an overly small threshold hurts performance despite creating more apparent parallelism you have genuinely internalized this topic.

---

## 15. Key Terminology Recap

- Fork join splits a task into subtasks that run in parallel and combines their results afterward
- A well chosen threshold balances splitting overhead against genuine parallel benefit
- Work stealing lets idle worker threads take pending subtasks from busy workers automatically
- Fork join specifically fits recursively related subtasks rather than independent unrelated tasks

---

## 16. Key Takeaway

1. Fork join applies a recursive divide and combine strategy to genuinely parallelizable computation
2. Threshold choice directly determines whether the pattern actually improves performance in practice
3. Work stealing is what lets a fork join pool balance load automatically across all its worker threads
4. The next topic covers double checked locking which optimizes a repeated check like lazy initialization
