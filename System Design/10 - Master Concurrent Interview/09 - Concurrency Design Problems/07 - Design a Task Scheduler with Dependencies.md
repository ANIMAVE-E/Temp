# Design a Task Scheduler with Dependencies

*Master Concurrent Interview › Concurrency Design Problems*

Source: https://algorithmxlr8.io/concurrency/design-a-task-scheduler-with-dependencies

*A build system compiling dozens of interdependent modules or a data pipeline where each stage depends on the outputs of several earlier stages both need a scheduler that respects a dependency graph while still running every independent task in parallel wherever the graph actually allows it. This design problem asks you to build exactly that scheduler using the atomic counting and thread pool techniques covered across this course.*

---

## 1. Understanding The Dependency Graph

Every task declares which other tasks it depends on. A task can only begin executing once every one of its declared dependencies has finished successfully. Tasks with no remaining unfinished dependencies are considered ready to run immediately.

![Task A and task B having no dependencies and able to run immediately while task C depends on both A and B finishing first and task D depends on C finishing before it can begin](../images/design-a-task-scheduler-with-dependencies/1788727977756-795947087.png)

> 💡 **Definition**
> 
> This design problem asks for a scheduler that executes tasks concurrently while respecting dependency ordering between them. A task becomes eligible to run only once every task it depends on has actually finished.

---

## 2. Tracking Readiness With An Atomic Counter Per Task

Each task tracks its own remaining dependency count meaning the number of prerequisite tasks that have not yet finished. Every time a dependency finishes it atomically decrements the count on each task that depends on it and any task whose count reaches exactly zero becomes ready to run.

![A task finishing execution and decrementing the remaining dependency count of every task that depended on it. Any task whose count reaches zero gets added to the ready queue while tasks with a nonzero count keep waiting](../images/design-a-task-scheduler-with-dependencies/1788727978668-273013307.png)

**java**

```java
class TaskNode {
    final AtomicInteger remainingDeps;
    final List<TaskNode> dependents = new CopyOnWriteArrayList<>();
    final Runnable work;

    void onDependencyFinished(BlockingQueue<TaskNode> readyQueue) {
        if (remainingDeps.decrementAndGet() == 0) {
            readyQueue.add(this); // becomes ready exactly once, when the count hits zero
        }
    }
}
```

*An atomic counter per task tracking remaining unfinished dependencies. It adds a task to the ready queue exactly once at the precise moment that count reaches zero*

---

## 3. Why The Counter Must Be Atomic

Several dependencies of the exact same downstream task can finish on different worker threads at nearly the same instant. A plain non atomic decrement here would be exactly the same lost update race condition covered in the atomic operations topic earlier in this course. It could potentially trigger a task twice or never trigger it at all.

---

## 4. Running Ready Tasks In Parallel

Every task added to the ready queue gets picked up by a bounded worker pool exactly like the thread pool pattern covered earlier in this course. Two tasks with no dependency relationship between them run fully in parallel on separate worker threads without any additional coordination needed.

![A bounded thread pool with two workers picking up independent task A and task B simultaneously. Both of them finishing makes task C ready to run at once since it depended on both](../images/design-a-task-scheduler-with-dependencies/1788727979436-766877924.png)

---

## 5. Detecting An Invalid Cyclic Dependency Upfront

A dependency graph containing a cycle can never fully complete since every task in that cycle would perpetually wait on another task in the same cycle. Validating the graph for cycles before scheduling any work at all using a standard graph traversal catches this configuration error immediately rather than leaving the scheduler stuck silently.

> **Interview Tip**
> 
> Proactively mentioning cycle detection as a validation step before scheduling begins demonstrates you are thinking about the full correctness of the design rather than only the happy path execution flow.

---

## 6. Handling A Task That Fails During Execution

A failed task should typically prevent every task that depends on it from ever becoming ready since running a dependent task against a failed prerequisite would produce meaningless or incorrect results. Marking a failed task's dependents as permanently blocked rather than silently allowing them to proceed keeps the overall schedule correct.

---

## 7. Termination Detection Across The Whole Graph

The scheduler considers the entire graph finished once every single task has either completed successfully or been permanently blocked by a failed dependency. This requires tracking a running count of tasks in each of those terminal states rather than only watching the ready queue's emptiness.

---

## 8. Common Mistakes Engineers Make On This Problem

- Using a plain non atomic counter for remaining dependencies instead of an atomic decrement
- Forgetting to validate the dependency graph for cycles before scheduling any work
- Allowing a task to run after one of its dependencies has actually failed rather than blocking it
- Assuming an empty ready queue always means the entire schedule is finished without checking for still executing tasks

---

## 9. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can correctly combine atomic counting a bounded worker pool and graph based reasoning into one coherent scheduler while also considering failure handling and cycle validation.

---

## 10. How To Explain Your Design Cleanly In An Interview

1. Describe each task's atomic remaining dependency count as the core readiness tracking mechanism
2. Explain why that counter must be atomic given multiple dependencies can finish concurrently
3. Mention cycle detection as an upfront validation step before scheduling begins
4. Walk through how a failed task correctly blocks every task that depends on it

---

## 11. Common Misconceptions

- This problem is not solved by simply running tasks in dependency declaration order without actual parallelism
- A non atomic counter is not safe here even though it might appear to work correctly under light testing load
- This design does not need to detect cycles at runtime if it validates the graph correctly before scheduling begins
- An empty ready queue does not by itself prove the schedule is complete while tasks are still actively executing

---

## 12. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why must each task's remaining dependency counter be atomic rather than a plain integer
2. How does the scheduler decide exactly when a task becomes ready to run
3. Why should a failed task's dependents be blocked rather than allowed to proceed
4. Why must the dependency graph be validated for cycles before scheduling begins

> 💡 **Self Check**
> 
> If you can explain exactly why a plain non atomic counter would break under concurrent dependency completions you have genuinely internalized this design problem.

---

## 13. Key Takeaway

1. An atomic remaining dependency counter per task correctly tracks readiness under concurrent completions
2. A bounded worker pool executes every ready task in parallel exactly like the thread pool pattern covered earlier
3. Cycle detection and failure propagation are essential correctness requirements beyond the basic happy path
4. The next section moves into concurrent data structures which apply these same techniques to classic structures like maps and queues
