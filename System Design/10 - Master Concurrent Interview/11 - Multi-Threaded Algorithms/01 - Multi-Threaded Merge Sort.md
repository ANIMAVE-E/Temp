# Multi-Threaded Merge Sort

*Master Concurrent Interview › Multi-Threaded Algorithms*

Source: https://algorithmxlr8.io/concurrency/multi-threaded-merge-sort

*Merge sort already splits a problem into two completely independent halves before doing any real comparison work. This makes it one of the most natural algorithms in this entire course to parallelize using the fork join pattern covered earlier. Sorting the left half and the right half on two separate threads simultaneously and then merging the results is the direct multi-threaded extension of the exact same algorithm most engineers already know sequentially.*

---

## 1. The Core Parallelization Idea

Merge sort recursively splits an array in half sorts each half independently and merges the two sorted halves back together. Since the two halves share no data at all until the merge step they can be sorted on two completely separate threads running fully in parallel.

![A full array being split into a left half sorted on one thread and a right half sorted on another thread simultaneously with a merge step afterward combining both sorted halves back together](../images/multi-threaded-merge-sort/1788729705986-335409965.png)

> 💡 **Definition**
> 
> Merge sort can be parallelized by sorting independent subarrays on separate threads and merging the results. Since the two halves never touch shared data during their own sort they run fully in parallel until the merge step needs both.

---

## 2. Implementing This With The Fork Join Pattern

This maps directly onto the fork join pattern covered earlier in this course. Forking the left half and computing the right half directly on the current thread before joining the left half's result mirrors the exact recursive split shown in that earlier topic.

**java**

```java
class MergeSortTask extends RecursiveAction {
    private final int[] array, temp;
    private final int lo, hi;

    protected void compute() {
        if (hi - lo <= THRESHOLD) {
            sequentialSort(array, lo, hi);
            return;
        }
        int mid = (lo + hi) / 2;
        MergeSortTask left = new MergeSortTask(array, temp, lo, mid);
        MergeSortTask right = new MergeSortTask(array, temp, mid, hi);
        invokeAll(left, right); // forks both and waits for both to finish
        merge(array, temp, lo, mid, hi);
    }
}
```

*A fork join task recursively splitting the array in half invoking both halves in parallel through invokeAll and merging the two sorted halves once both have genuinely finished*

---

## 3. Why A Size Threshold Still Matters Here Too

Exactly like the fork join pattern topic covered earlier forking all the way down to single element subarrays would let splitting overhead dominate the actual sorting work. A subarray below a reasonable size threshold sorts sequentially on the current thread rather than forking any further.

![A subarray still above the size threshold forking two new threads for its two halves while a subarray already below that threshold sorts sequentially on the current thread with no further forking at all](../images/multi-threaded-merge-sort/1788729706859-409429932.png)

---

## 4. Why The Merge Step Itself Stays Sequential

The actual merge step reads elements from both sorted halves in order and writes them into the combined result. This is an inherently sequential process on a single thread since each output position genuinely depends on comparing the current head of both halves.

![Two independently sorted halves ready to combine where the merge step itself reads both halves in order on a single thread. This means parallelizing the split buys nothing if every merge still serializes on one thread](../images/multi-threaded-merge-sort/1788729707490-645279240.png)

> **Interview Tip**
> 
> Proactively pointing out that the merge step itself remains sequential and that overall speedup depends on how the total time splits between the parallel sort phase and the sequential merge phase shows a more complete understanding than only describing the fork join split.

---

## 5. Why A Shared Temporary Array Needs Careful Handling

A typical merge sort implementation uses one shared temporary array for merging to avoid repeated allocation. Since each recursive task only ever writes to its own specific index range within that shared array two sibling tasks never actually write to overlapping positions even though they touch the exact same underlying array object.

---

## 6. Amdahl's Law And The Limits Of This Speedup

Since the merge phase remains sequential the overall speedup this parallelization achieves is bounded by roughly the classic Amdahl's law tradeoff between the parallel and sequential portions of the total work. Adding more threads eventually yields diminishing returns rather than unlimited speedup.

---

## 7. Common Mistakes Engineers Make On This Problem

- Forking all the way down to individual elements without a reasonable size threshold cutoff
- Attempting to parallelize the merge step itself despite its inherently sequential dependency between the two halves
- Allocating a brand new temporary array on every single recursive call instead of reusing one shared array
- Forgetting to actually wait for both forked subtasks to finish before attempting to merge their results

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can directly apply the fork join pattern to a genuinely familiar sequential algorithm and whether they understand that the merge step's sequential nature limits the achievable overall speedup.

---

## 9. How To Explain Your Solution Cleanly In An Interview

1. Describe forking the left and right halves as independent fork join tasks and joining their results
2. Explain why a size threshold still matters here exactly as it did in the original fork join topic
3. Point out that the merge step itself remains inherently sequential
4. Mention Amdahl's law as the reason overall speedup is bounded rather than unlimited

---

## 10. Common Misconceptions

- This algorithm is not fully parallel since the merge step at every level remains a sequential operation
- Adding more threads does not produce unlimited speedup due to the sequential merge phase bounding the achievable gain
- Sibling recursive tasks are not actually racing on the shared temporary array since each only touches its own index range
- A size threshold is not optional polish here since skipping it lets forking overhead dominate small subarrays

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why can the left and right halves of a merge sort be sorted fully in parallel
2. Why does the merge step itself remain an inherently sequential operation
3. How does a size threshold prevent excessive forking overhead in this specific algorithm
4. Why does Amdahl's law bound the achievable speedup for this particular parallelization

> 💡 **Self Check**
> 
> If you can explain exactly why the merge step cannot itself be trivially parallelized you have genuinely internalized this topic.

---

## 12. Key Takeaway

1. Merge sort's independent halves map directly onto the fork join pattern covered earlier in this course
2. A size threshold remains essential to avoid excessive forking overhead on small subarrays
3. The merge step itself stays inherently sequential which bounds the achievable overall speedup
4. The next topic applies this same fork join parallelization idea to a word frequency counting problem
