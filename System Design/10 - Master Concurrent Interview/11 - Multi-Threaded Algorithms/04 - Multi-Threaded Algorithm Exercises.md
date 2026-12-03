# Multi-Threaded Algorithm Exercises

*Master Concurrent Interview › Multi-Threaded Algorithms*

Source: https://algorithmxlr8.io/concurrency/multi-threaded-algorithm-exercises

*A craftsman who has built enough different pieces stops asking how to build each new one from first principles and instead asks which of their known joints cuts and finishes actually fits the wood in front of them. This final topic in the multi threaded algorithms section and in the entire concurrency course hands you new algorithmic problems and asks you to apply the exact decomposition instincts built across every topic that came before it.*

---

## 1. The Core Decomposition Question

Every algorithm parallelized in this section reduced to the same question. Does the problem split into pieces that can be computed independently and if so does it split recursively like a divide and conquer problem or into a fixed number of independent chunks that get merged once at the end.

![A new algorithmic problem being evaluated for whether it splits into independent pieces routing to the fork join pattern for a divide and conquer shape a chunk split with local work and a final merge for independent chunks or toward limited parallelization for a sequential dependency chain](../images/multi-threaded-algorithm-exercises/1788738264708-97690014.png)

---

## 2. Exercise One Parallel Matrix Multiplication

Multiplying two matrices to produce a result matrix splits naturally by assigning independent blocks of output rows to separate threads since computing one output row never depends on any other output row being computed first.

![A result matrix split into row blocks with one thread computing an independent set of rows while another thread computes a completely separate set of rows at the same time. This needs no coordination between them at all](../images/multi-threaded-algorithm-exercises/1788738265652-300858362.png)

**java**

```java
int rowsPerThread = n / numThreads;
for (int t = 0; t < numThreads; t++) {
    int startRow = t * rowsPerThread;
    int endRow = (t == numThreads - 1) ? n : startRow + rowsPerThread;
    pool.submit(() -> {
        for (int i = startRow; i < endRow; i++) {
            for (int j = 0; j < n; j++) {
                for (int k = 0; k < n; k++) {
                    result[i][j] += a[i][k] * b[k][j];
                }
            }
        }
    });
}
```

*Each thread owning a completely independent block of output rows with zero shared state between threads during the actual computation following the same chunk split idea used for the word frequency counter*

---

## 3. Exercise Two Parallel Prefix Sum

Computing a running total across an array where each position depends on every position before it looks inherently sequential at first glance. A classic two pass parallel algorithm computes local partial sums per chunk in parallel then adds each chunk's total offset to every element in the chunks after it also in parallel.

This is a genuinely different decomposition shape than the previous exercises since it requires two separate parallel phases with a small sequential step in between to compute the chunk offsets rather than one single split and merge.

---

## 4. Exercise Three Parallel Quicksort

Quicksort partitions an array around a pivot and recursively sorts the two resulting partitions. This maps directly onto the exact same fork join pattern used for merge sort earlier in this section forking one partition while the current thread continues with the other.

**java**

```java
class QuicksortTask extends RecursiveAction {
    protected void compute() {
        if (hi - lo <= THRESHOLD) {
            sequentialSort(array, lo, hi);
            return;
        }
        int pivotIndex = partition(array, lo, hi);
        invokeAll(
            new QuicksortTask(array, lo, pivotIndex - 1),
            new QuicksortTask(array, pivotIndex + 1, hi)
        );
    }
}
```

*Quicksort forking its two partitions as separate fork join tasks while reusing the exact same threshold based cutoff to sequential sorting covered in the merge sort topic earlier in this section*

---

## 5. Why Quicksort's Parallelism Is Less Predictable Than Merge Sort's

Merge sort always splits exactly in half regardless of the data giving predictable balanced parallelism. Quicksort's partition point depends entirely on the chosen pivot and the actual data. A poorly chosen pivot on already sorted data can produce wildly unbalanced partitions that limit the real world speedup this parallelization achieves.

---

## 6. Exercise Four A Parallel Graph Coloring Check

Verifying whether a graph coloring is valid meaning no two adjacent nodes share the same color splits naturally by having each thread check an independent subset of edges. It needs the exact same atomic visited style reasoning only if threads need to report a shared found-a-violation flag rather than each returning its own independent result.

---

## 7. A General Process For Any New Algorithmic Problem

- Identify whether the problem has a genuine sequential dependency chain or genuinely independent subproblems
- For a divide and conquer shape reach for the fork join pattern with an appropriate size threshold
- For independent chunks needing a final combination step reach for the chunk split then merge shape
- Watch for a problem that needs two separate parallel phases with a small sequential step in between such as parallel prefix sum

---

## 8. Why This Entire Course Emphasized Recognition Over Memorization

No algorithm or data structure covered across this course is valuable in isolation. The actual skill this course built is recognizing which technique fits a new problem's actual shape. This is exactly what distinguishes an engineer who can apply concurrency correctly from one who has only memorized a handful of textbook examples.

---

## 9. Common Mistakes When Working Through These Exercises

- Assuming every algorithm parallelizes as cleanly as merge sort without checking for genuine sequential dependencies first
- Ignoring pivot quality in parallel quicksort and being surprised by poor real world speedup on already sorted data
- Missing that some problems such as prefix sum need two coordinated parallel phases rather than one simple split and merge
- Forgetting the same threshold and shared state lessons from every earlier topic when applying them to a new algorithm

---

## 10. How To Present Your Reasoning Cleanly In An Interview

1. State explicitly whether the problem has independent subproblems or a genuine sequential dependency chain
2. Name the specific decomposition shape such as divide and conquer or chunk split that fits the problem
3. Flag any subtlety such as an uneven partition risk or a need for two coordinated phases
4. Connect your proposed technique explicitly back to the specific earlier topic it reuses

---

## 11. Quick Practice Questions

Try identifying the fitting decomposition for each of these before checking your reasoning against the exercises above.

1. Computing the dot product of two very large vectors. What decomposition shape fits best
2. Finding the maximum value across a huge array. What decomposition shape fits best
3. Building a suffix array for a very large string. What decomposition shape fits best
4. Running a cellular automaton simulation where each cell depends on its neighbors from the previous step. What decomposition shape fits best

> 💡 **Self Check**
> 
> If you can classify a brand new algorithmic problem as divide and conquer chunk split or genuinely sequential within a few seconds you have genuinely internalized this entire course.

---

## 12. Exercise Five A Detailed Look At Parallel Prefix Sum

The two phase structure deserves a closer look since it genuinely differs from every other decomposition covered earlier in this section.

![Phase one computing a local sum independently per chunk in parallel then a small sequential step computing each chunks correct starting offset then phase two adding each chunks offset to every element in that chunk also in parallel](../images/multi-threaded-algorithm-exercises/1788759233862-857077281.png)

**java**

```java
int[] localSums = new int[numChunks];
// phase one, fully parallel
for (int c = 0; c < numChunks; c++) {
    final int chunk = c;
    pool.submit(() -> localSums[chunk] = sumChunk(chunk));
}
awaitAll();
// small sequential step
int[] offsets = new int[numChunks];
for (int c = 1; c < numChunks; c++) {
    offsets[c] = offsets[c - 1] + localSums[c - 1];
}
// phase two, fully parallel again
for (int c = 0; c < numChunks; c++) {
    final int chunk = c;
    pool.submit(() -> addOffsetToChunk(chunk, offsets[chunk]));
}
awaitAll();
```

*The complete two phase parallel prefix sum with a small sequential offset computation sitting between two fully parallel phases*

---

## 13. Why The Sequential Step In The Middle Cannot Be Avoided

Computing each chunks starting offset genuinely depends on every earlier chunks local sum in sequence.

This small sequential portion is exactly what Amdahl's law accounts for when bounding the maximum achievable speedup for this specific algorithm.

---

## 14. Exercise Six A Detailed Look At Parallel Graph Coloring Verification

Splitting the edge list across several threads lets each thread independently check its own subset for a color conflict without needing to coordinate on every single check.

![Edges split across multiple threads with each thread checking its own edge subset for a color conflict and reporting through a shared atomic flag whether any thread found a violation anywhere](../images/multi-threaded-algorithm-exercises/1788759234756-111703340.png)

**java**

```java
AtomicBoolean foundViolation = new AtomicBoolean(false);
for (List<Edge> subset : edgeChunks) {
    pool.submit(() -> {
        for (Edge e : subset) {
            if (color[e.u] == color[e.v]) {
                foundViolation.set(true);
                return;
            }
        }
    });
}
```

*Each thread checking its own independent subset of edges and reporting through one shared atomic flag rather than needing any coordination between threads during the actual checking work*

---

## 15. Why A Shared Flag Here Needs No Compare And Swap Loop

Since every thread only ever sets the flag to true and never reads it back to decide its own next action a plain atomic set is sufficient here.

This differs from the earlier atomic counter examples where a thread genuinely needed to read the current value before deciding what to write next.

---

## 16. Exercise Seven Parallel Binary Search On Multiple Queries

Searching for many different target values against the same sorted array in parallel is a trivially independent decomposition since each individual search touches only the shared read only array and writes to its own separate result slot.

- The array itself never changes during the search so no locking is needed for reads at all
- Each query writes only to its own dedicated result slot with zero overlap between threads
- This is a textbook read heavy zero contention scenario much like the read write lock discussion earlier in this course

---

## 17. Exercise Eight Parallel Reduction Beyond Simple Sum

The same chunked local computation followed by a final combine step used for the word frequency counter generalizes to any associative operation not just addition including finding a maximum computing a logical AND across many flags or concatenating strings.

| Operation | Local Phase | Combine Phase |
|---|---|---|
| Sum | Add values within each chunk | Add every chunks partial sum together |
| Maximum | Track the largest value within each chunk | Take the largest value among all chunk maximums |
| Logical AND | Combine flags within each chunk | Combine every chunks result together |

---

## 18. Why Associativity Is The Key Requirement For This Generalization

An operation qualifies for this exact chunked local then combine decomposition only if grouping the inputs differently never changes the final result.

Sum maximum and logical AND all satisfy this property while an operation like subtraction genuinely does not. This is why subtraction cannot be parallelized this same way.

---

## 19. Common Mistakes Across These Final Exercises

- Assuming every reduction style problem is safe to parallelize without first checking the operation is truly associative
- Forgetting the small sequential offset step in parallel prefix sum and producing an incorrect running total
- Using a compare and swap loop for a shared flag that only ever gets set once and never read back mid computation
- Splitting binary search queries unevenly across threads and creating an avoidable load imbalance

---

## 20. Final Practice Questions For This Course

1. Why does parallel prefix sum require two phases rather than one simple split and merge
2. Why does the shared violation flag in parallel graph coloring not need a compare and swap loop
3. What property must an operation satisfy for the chunked reduction technique to apply correctly
4. Why is parallel binary search across many queries considered a zero contention scenario

---

## 21. A Genuinely Final Note

> **Interview Tip**
> 
> Across this entire course the recurring theme has been recognizing shape before reaching for a technique and that single habit will carry you through concurrency problems this course never explicitly covered.

---

## 22. Exercise Nine Parallel String Matching Across Many Documents

Searching for a pattern across a large collection of independent documents splits trivially since each document is searched entirely on its own thread.

This is essentially the same chunk based decomposition used for the word frequency counter with each document acting as its own natural chunk boundary.

---

## 23. Exercise Ten A Parallel Convex Hull Computation

Computing the convex hull of a large point set can split the points into left and right halves computed independently then merge the two partial hulls together.

**java**

```java
// classic divide and conquer convex hull, mirroring merge sort's shape
Hull left = computeHull(leftHalf);
Hull right = computeHull(rightHalf);
Hull combined = mergeHulls(left, right);
```

*A convex hull computation following the exact same divide compute merge shape as merge sort with its own specialized merge step joining two partial hulls together*

---

## 24. Why The Merge Step Complexity Varies By Problem

Merge sort's merge step is a simple linear scan while a convex hull merge step is considerably more involved geometrically.

Both still share the identical high level divide compute merge shape even though the actual merge logic differs significantly in complexity between the two problems.

---

## 25. A Final Summary Table Across This Entire Course

1. Turn based coordination for a small fixed number of roles taking strict turns
2. Bounded capacity coordination for producers and consumers sharing limited space
3. Atomic check and update for preventing lost updates on shared counters
4. Fork join decomposition for problems that split recursively in half
5. Chunk split then merge for problems that split into a fixed number of independent pieces

---

## 26. The Single Most Important Habit This Course Tried To Build

Naming the exact race condition or coordination requirement in plain language before writing any code at all is the one habit that separates confident concurrent code from code that merely happens to work under light testing.

---

## 27. Key Takeaway

1. Every algorithm in this section reduced to recognizing independent subproblems versus genuine sequential dependencies
2. The fork join pattern and the chunk split then merge shape cover the overwhelming majority of parallelizable algorithms
3. Some problems such as parallel prefix sum need two coordinated parallel phases rather than one simple decomposition
4. This concludes the concurrency course and the recognition skill built across every section here is what carries forward into any new concurrent system you encounter
