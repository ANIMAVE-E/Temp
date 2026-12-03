# Single-Threaded CPU

Difficulty: **Advanced** · Level 2 · 11 min read · Tags: heap, sorting, simulation · Category: Heaps

> Brute force to optimized: scanning every remaining task at each step versus sorting by enqueue time once and maintaining a min-heap of available tasks by processing time.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/single-threaded-cpu  
Code editor: https://algorithmxlr8.io/solve-dsa/single-threaded-cpu

## 1. Problem Statement

**Problem Summary:** Given tasks, each [enqueueTime, processingTime], a single-threaded CPU processes them one at a time. At any idle moment, the CPU picks the AVAILABLE task (enqueueTime at or before the current time) with the SHORTEST processing time, breaking ties by the smallest original index. Return the order in which tasks are processed (by original index).

![](../images/single-threaded-cpu/1785407982129-291198087.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | tasks, a list of [enqueueTime, processingTime] pairs |
| Output | The order (by original index) the CPU processes the tasks in |
| Goal | Simulate this efficiently, always finding the correct next task quickly |
| Constraints | 1 <= tasks.length <= 100000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only tasks already ENQUEUED are eligible to run at any moment | Sort tasks by enqueue time, adding them to an "available" pool as time advances |
| Among available tasks, the shortest processing time always runs next | A min-heap of available tasks, ordered by processing time (then original index) |

---

## 3. Understand the Problem

Simulate a single-threaded CPU processing tasks: at any idle moment, it picks whichever already-enqueued task has the shortest processing time (breaking ties by original order), runs it to completion, then repeats.

> **Analogy: A Single Barista Serving the Quickest Order Among Those Already Placed**
> 
> Picture a single barista who, whenever free, serves whichever currently placed order takes the least time to make, among orders already placed by that moment, only considering new orders once they have actually arrived.

![](../images/single-threaded-cpu/1785407984274-59674430.png)

*Only already-enqueued tasks are eligible; among those, the shortest processing time runs next*

---

## 4. Understand with Examples

### Example: tasks = [[1,2],[2,4],[3,2],[4,1]]

Processing in order of shortest available processing time at each idle moment gives the order [0, 2, 3, 1].

---

## 5. How Should We Think?

Before scanning every remaining task at each idle moment, notice that sorting by enqueue time upfront, and maintaining a min-heap of currently available tasks by processing time, answers "what runs next" directly.

> 💡 **Building the Intuition**
> 
> Observation 1: A task is only eligible to run once the current time reaches its enqueue time, so sorting tasks by enqueue time lets them be added to an "available" pool in the correct order as time advances.  
>   
> Observation 2: Among available tasks, the one with the shortest processing time (ties broken by original index) always runs next.  
>   
> Observation 3: A min-heap of available tasks, ordered by processing time then index, gives that choice directly in O(log n).  
>   
> Observation 4: If no task is currently available when the CPU goes idle, time must jump forward to the next task's enqueue time, rather than staying stuck.

This leads to sorting tasks by enqueue time, then simulating time forward, adding newly available tasks to a min-heap (ordered by processing time) and always running the heap's top.

---

## 6. Brute Force Solution

At each idle moment, scan every not-yet-run task directly to find the available one with the shortest processing time.

### Step by step algorithm

- Track the current time and which tasks have already run.
- At each idle moment, scan every remaining task, keeping only those with enqueue time at or before the current time.
- Among those, pick the one with the shortest processing time (breaking ties by index), run it, and advance time.

**python**

```python
def get_order(tasks):
    n = len(tasks)
    done = [False] * n
    time = 0
    result = []
    for _ in range(n):
        best = -1
        for i in range(n):                          # scan every remaining task
            if done[i] or tasks[i][0] > time:
                continue
            if best == -1 or tasks[i][1] < tasks[best][1] or (tasks[i][1] == tasks[best][1] and i < best):
                best = i
        if best == -1:
            time = min(tasks[i][0] for i in range(n) if not done[i])
            continue
        done[best] = True
        time += tasks[best][1]
        result.append(best)
    return result
```

**java**

```java
public class Main {
    static int[] getOrder(int[][] tasks) {
        int n = tasks.length;
        boolean[] done = new boolean[n];
        long time = 0;
        int[] result = new int[n];
        for (int step = 0; step < n; step++) {
            int best = -1;
            for (int i = 0; i < n; i++) {                   // scan every remaining task
                if (done[i] || tasks[i][0] > time) continue;
                if (best == -1 || tasks[i][1] < tasks[best][1] ||
                    (tasks[i][1] == tasks[best][1] && i < best)) best = i;
            }
            if (best == -1) {
                long next = Long.MAX_VALUE;
                for (int i = 0; i < n; i++) if (!done[i]) next = Math.min(next, tasks[i][0]);
                time = next;
                step--;
                continue;
            }
            done[best] = true;
            time += tasks[best][1];
            result[step] = best;
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> getOrder(vector<vector<int>>& tasks) {
    int n = tasks.size();
    vector<bool> done(n, false);
    long long time = 0;
    vector<int> result;
    while ((int)result.size() < n) {
        int best = -1;
        for (int i = 0; i < n; i++) {                       // scan every remaining task
            if (done[i] || tasks[i][0] > time) continue;
            if (best == -1 || tasks[i][1] < tasks[best][1] ||
                (tasks[i][1] == tasks[best][1] && i < best)) best = i;
        }
        if (best == -1) {
            long long next = LLONG_MAX;
            for (int i = 0; i < n; i++) if (!done[i]) next = min(next, (long long)tasks[i][0]);
            time = next;
            continue;
        }
        done[best] = true;
        time += tasks[best][1];
        result.push_back(best);
    }
    return result;
}
```

### Why the code is written this way

- Every remaining task is scanned directly at each step, to find the best eligible one.
- This repeats a full scan for every one of the n tasks processed, redoing much of the same eligibility checking.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), a full scan of remaining tasks at each of n steps.  
> **Space:** O(n).

**Limitation:** re-scanning every remaining task at each step is unnecessary; sorting by enqueue time once and maintaining a heap of currently available tasks avoids repeating that eligibility check.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-scanning every task is wasteful: once a task becomes available (its enqueue time has passed), it stays available until it runs; there is no need to re-check tasks that were already determined to be available or not yet enqueued.  
>   
> What replaces the scan: sort tasks by enqueue time once; as the simulated time advances, add newly available tasks (those whose enqueue time has now passed) into a min-heap ordered by processing time (then index).  
>   
> What happens when no task is available: jump the simulated time directly to the next task's enqueue time, rather than advancing one unit at a time.  
>   
> The core idea: sort by enqueue time once, maintain a min-heap of currently available tasks by processing time, and always run the heap's top.

Sort tasks by enqueue time. Simulate time forward: whenever tasks become available (enqueue time at or before the current time), push them onto a min-heap ordered by processing time, then index. If the heap is empty, jump time forward to the next task's enqueue time. Otherwise, pop the heap's top, run it (advancing time by its processing time), and record it in the result.

---

## 9. Optimized Solution

![](../images/single-threaded-cpu/1785407987332-948627143.png)

*Optimized flow: sort by enqueue time, min-heap of available tasks by processing time*

**python**

```python
import heapq

def get_order(tasks):
    n = len(tasks)
    indexed = sorted(range(n), key=lambda i: tasks[i][0])   # sort by enqueue time, once
    heap = []
    result = []
    time = 0
    ptr = 0
    while len(result) < n:
        while ptr < n and tasks[indexed[ptr]][0] <= time:
            i = indexed[ptr]
            heapq.heappush(heap, (tasks[i][1], i))              # newly available task
            ptr += 1
        if not heap:
            time = tasks[indexed[ptr]][0]                          # jump to the next enqueue time
            continue
        proc_time, i = heapq.heappop(heap)
        time += proc_time
        result.append(i)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int[] getOrder(int[][] tasks) {
        int n = tasks.length;
        Integer[] indexed = new Integer[n];
        for (int i = 0; i < n; i++) indexed[i] = i;
        Arrays.sort(indexed, (a, b) -> tasks[a][0] - tasks[b][0]);   // sort by enqueue time, once

        PriorityQueue<int[]> heap = new PriorityQueue<>((a, b) -> a[0] != b[0] ? a[0] - b[0] : a[1] - b[1]);
        int[] result = new int[n];
        long time = 0;
        int ptr = 0, filled = 0;
        while (filled < n) {
            while (ptr < n && tasks[indexed[ptr]][0] <= time) {
                int i = indexed[ptr];
                heap.offer(new int[]{tasks[i][1], i});                  // newly available task
                ptr++;
            }
            if (heap.isEmpty()) {
                time = tasks[indexed[ptr]][0];                            // jump to the next enqueue time
                continue;
            }
            int[] top = heap.poll();
            time += top[0];
            result[filled++] = top[1];
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> getOrder(vector<vector<int>>& tasks) {
    int n = tasks.size();
    vector<int> indexed(n);
    iota(indexed.begin(), indexed.end(), 0);
    sort(indexed.begin(), indexed.end(), [&](int a, int b) { return tasks[a][0] < tasks[b][0]; });  // sort once

    priority_queue<pair<int,int>, vector<pair<int,int>>, greater<>> heap;
    vector<int> result;
    long long time = 0;
    int ptr = 0;
    while ((int)result.size() < n) {
        while (ptr < n && tasks[indexed[ptr]][0] <= time) {
            int i = indexed[ptr];
            heap.push({tasks[i][1], i});                     // newly available task
            ptr++;
        }
        if (heap.empty()) {
            time = tasks[indexed[ptr]][0];                       // jump to the next enqueue time
            continue;
        }
        auto [procTime, i] = heap.top(); heap.pop();
        time += procTime;
        result.push_back(i);
    }
    return result;
}
```

### Why This Works

Sorting by enqueue time once guarantees tasks are added to the available pool in the correct order as simulated time advances; a min-heap ordered by processing time (then index) always exposes exactly the correct next task to run, matching the problem's own rule. Jumping time directly to the next enqueue time when nothing is available avoids wasted simulation steps.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), sorting once plus O(n) heap operations, each O(log n).  
> **Space:** O(n) for the heap and result.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (scan every remaining task each step) | O(n squared) | O(n) | Correct, but repeats eligibility checks unnecessarily. |
| Optimized (sort once, min-heap of available tasks) | O(n log n) | O(n) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

Single-Threaded CPU is a simulation problem where sorting by one dimension (enqueue time) and using a heap for the other (processing time) replaces repeated full scans with an efficient, direct lookup at every step.

### Common Mistakes

- Forgetting the tie-breaking rule (smaller original index) when two available tasks have equal processing time.
- Not correctly jumping time forward when no task is currently available, instead getting stuck or advancing incorrectly.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All tasks enqueued at time 0 | They are processed purely by shortest processing time first. |
| Large gaps between enqueue times with no tasks available | Time must jump directly to the next enqueue time. |

### Interview Tips

Describing the two-part strategy clearly, "sort by enqueue time to know what's available, then a heap by processing time to know what runs next," demonstrates the full simulation design before coding it.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do you know which tasks are currently available"**, think: sort by enqueue time once, and add tasks to a heap as simulated time passes their enqueue time.

### Interview Follow-up Questions

- How would this change with multiple CPUs processing tasks in parallel?
- How would you handle tasks that could be preempted partway through processing?

### Pattern Connections

- Any "simulate time, sort by one dimension, heap by another" scheduling simulation problem.
- Meeting Rooms II and similar interval-scheduling-with-a-heap problems.

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time; the optimized sort-plus-heap approach runs in O(n log n) time. Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** sort by one dimension (enqueue time), maintain a heap by another (processing time), simulating time forward.
- **Core Idea:** sort tasks by enqueue time; as simulated time advances, add newly available tasks to a min-heap by processing time, and always run the heap's top.
- **Time:** O(n squared) for the brute force, O(n log n) for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** sorting by enqueue time and using a heap for processing time avoids repeatedly re-scanning every remaining task.
- **Interview Difficulty:** a well-known simulation-plus-heap problem, quick once the two-part strategy is recognized.
- **One line memory trick:** sort by enqueue time, heap by processing time, simulate forward.

---

# Practice in the code editor

## Problem

You are given n tasks labeled from 0 to n - 1 represented by a 2D integer array tasks, where tasks[i] = [enqueueTime_i, processingTime_i] means that the i-th task will be available to process at enqueueTime_i and will take processingTime_i to finish processing.

You have a single-threaded CPU that can process at most one task at a time and will act in the following way:
- If the CPU is idle and there are no available tasks to process, the CPU remains idle.
- If the CPU is idle and there are available tasks, the CPU will choose the one with the shortest processing time. If multiple tasks have the same shortest processing time, it will choose the task with the smallest index.
- Once a task is started, the CPU will process the entire task without stopping.
- The CPU can finish a task then start a new one instantly.

Return the order in which the CPU will process the tasks.

A task is available at time t when enqueueTime <= t and it has not been processed yet. A task that becomes available exactly when the CPU finishes another task can be chosen at that moment. When the CPU is idle and nothing is available, it waits until the next enqueue time.

Input format: The first line contains an integer n. Each of the next n lines contains two integers enqueueTime and processingTime for tasks 0 to n - 1 in order.

Output format: Print the indices of the tasks (0-based, as given in the input) in the order the CPU processes them, separated by single spaces.

## Examples

**Example 1**

```
Input:  tasks = [[1,2],[2,4],[3,2],[4,1]]
Output: [0,2,3,1]
```

At time 1 task 0 is available and the idle CPU starts it. Task 1 arrives at time 2 and task 2 at time 3. At time 3 task 0 finishes and the CPU starts task 2, the shorter of tasks 1 and 2. Task 3 arrives at time 4. At time 5 task 2 finishes and the CPU starts task 3, the shortest available. At time 6 task 3 finishes and task 1 is started, finishing at time 10.

## Constraints

- `tasks.length == n`
- `1 <= n <= 10^5`
- `1 <= enqueueTime_i, processingTime_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Sort tasks by enqueue time once.

</details>

<details><summary>Hint 2</summary>

Maintain a min-heap of currently available tasks, ordered by processing time then original index.

</details>

<details><summary>Hint 3</summary>

If no task is available, jump simulated time directly to the next enqueue time.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<long long,long long>> tasks(n);
    for (auto& t : tasks) cin >> t.first >> t.second;

    // Write your solution here.
    // Print the processing order (original 0-indexed positions), space-separated.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        long[][] tasks = new long[n][2];
        for (int i = 0; i < n; i++) { tasks[i][0] = sc.nextLong(); tasks[i][1] = sc.nextLong(); }

        // Write your solution here.
        // Print the processing order (original 0-indexed positions), space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    tasks = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the processing order (original 0-indexed positions), space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const tasks = [];
for (let i = 1; i <= n; i++) tasks.push(data[i].split(/\s+/).map(Number));

// Write your solution here.
// Print the processing order (original 0-indexed positions), space-separated.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2
2 4
3 2
4 1
```

Expected output:

```
0 2 3 1
```

