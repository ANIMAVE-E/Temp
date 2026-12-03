# Process Tasks Using Servers

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: arrays, heap, simulation · Category: Heaps

> Brute force to optimized: scanning every server for every task versus two heaps, one for free servers and one for busy servers keyed by finish time.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/process-tasks-using-servers  
Code editor: https://algorithmxlr8.io/solve-dsa/process-tasks-using-servers

## 1. Problem Statement

**Problem Summary:** Tasks enter a queue one per second. Each task, in order, goes to the free server with the smallest weight (then smallest index), waiting if no server is free. Report which server handles each task.

| Aspect | Detail |
|---|---|
| Input | Server weights servers and task durations tasks |
| Output | ans[j], the index of the server that runs task j |
| Key Insight | Free servers are picked by (weight, index) and busy servers come back by finish time, so both are heaps |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Smallest weight, then smallest index" among a changing set | Min heap of free servers |
| Servers become free again at known future times | Min heap of busy servers keyed by finish time |
| Up to 2 * 10^5 servers and tasks | Scanning all servers per task is too slow |

---

## 3. Understand the Problem

Task j cannot start before second j, and because the queue is first in, first out it also cannot start before task j - 1 started. So the start time of task j is the larger of j and the previous start time, pushed later if no server is free at that moment. When it starts, it takes the free server with the lowest weight, breaking ties by the lowest index, and that server is busy until start time plus tasks[j]. We only need to know, at each start time, which servers are free and which one is best.

> **Analogy: The Taxi Rank**
> 
> Customers line up one per second at a taxi rank. Taxis waiting at the rank are sorted by how cheap they are, and the first customer always takes the cheapest one. Taxis out on a trip have a known return time. When the rank is empty, the customer at the front simply waits until the next taxi returns. One sorted list for the rank and one sorted list of return times is all the dispatcher needs.

---

## 4. Understand with Examples

### Example: servers = [3,3,2], tasks = [1,2,3,2,1,2]

Server 2 is the lightest, so it takes task 0 and, after coming back at second 1 and second 3, also tasks 1 and 3. While it is busy, task 2 goes to server 0 and task 4 to server 1 (tie on weight 3, then smaller index). At second 5 everyone is free and task 5 goes to server 2. Answer [2,2,0,2,1,2].

### Example: servers = [5,1,4,3,2], tasks = [2,1,2,4,5,2,1]

Server 1 (weight 1) and server 4 (weight 2) take the early tasks. When they are busy, tasks 5 and 6 fall to server 3 and server 2. Answer [1,4,1,4,1,3,2].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Start times never decrease: task j starts at or after second j and at or after task j - 1 started.  
>   
> Observation 2: At a fixed start time the choice only depends on which servers are free, and among them the smallest (weight, index).  
>   
> Observation 3: If no server is free, the next useful moment is the earliest finish time of a busy server, so we can jump straight to it.

So we need a structure that returns the best free server fast, and another that returns the busy servers that have finished by a given time. Both are min heaps.

---

## 6. Brute Force Solution

Keep for every server the second it becomes free. For task j, set the time to the larger of j and the previous start time. If no server is free by then, move the time to the smallest free time over all servers. Then scan all servers and pick the free one with the smallest weight, breaking ties by index.

**python**

```python
def assign_tasks(servers, tasks):
    n = len(servers)
    free_at = [0] * n
    ans = []
    time = 0
    for j, duration in enumerate(tasks):
        time = max(time, j, min(free_at))
        best = -1
        for i in range(n):
            if free_at[i] <= time and (best == -1 or servers[i] < servers[best]):
                best = i
        ans.append(best)
        free_at[best] = time + duration
    return ans
```

**java**

```java
class Solution {
    public int[] assignTasks(int[] servers, int[] tasks) {
        int n = servers.length, m = tasks.length;
        long[] freeAt = new long[n];
        int[] ans = new int[m];
        long time = 0;
        for (int j = 0; j < m; j++) {
            long earliest = Long.MAX_VALUE;
            for (int i = 0; i < n; i++) earliest = Math.min(earliest, freeAt[i]);
            time = Math.max(time, Math.max(j, earliest));
            int best = -1;
            for (int i = 0; i < n; i++) {
                if (freeAt[i] <= time && (best == -1 || servers[i] < servers[best])) best = i;
            }
            ans[j] = best;
            freeAt[best] = time + tasks[j];
        }
        return ans;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> assignTasks(vector<int>& servers, vector<int>& tasks) {
        int n = servers.size(), m = tasks.size();
        vector<long long> freeAt(n, 0);
        vector<int> ans(m);
        long long time = 0;
        for (int j = 0; j < m; j++) {
            long long earliest = *min_element(freeAt.begin(), freeAt.end());
            time = max({time, (long long) j, earliest});
            int best = -1;
            for (int i = 0; i < n; i++) {
                if (freeAt[i] <= time && (best == -1 || servers[i] < servers[best])) best = i;
            }
            ans[j] = best;
            freeAt[best] = time + tasks[j];
        }
        return ans;
    }
};
```

### Why the code is written this way

- Taking the maximum with the smallest free time handles both cases at once: if a server is already free the time does not move, otherwise it jumps to the first moment a server frees up.
- Scanning indices in increasing order and replacing only on a strictly smaller weight gives the smallest index on ties.
- Finish times can reach about 4 * 10^10, so Java and C++ store them as 64 bit values.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n * m), every task scans all n servers.  
> **Space:** O(n) for the free times, plus the output.

**Limitation:** with n = m = 2 * 10^5 that is 4 * 10^10 server checks.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans every server to answer two questions: which servers are free now, and which free server is best. Both answers change only a little between tasks. A min heap of free servers keyed by (weight, index) answers "best free server" in O(log n). A min heap of busy servers keyed by finish time tells us, by peeking at the top, whether some server has finished by the current time; we pop all such servers into the free heap. When the free heap is empty, the top of the busy heap is exactly the moment we must wait for, so we set the time to it and release every server finishing at that moment. Each server moves between the heaps once per task it runs.

Two heaps: free servers by (weight, index) and busy servers by finish time; release finished servers, jump time when needed, pop the best free server.

---

## 9. Optimized Solution

### Dry run for servers = [3,3,2], tasks = [1,2,3,2,1,2]

| Task j (length) | Start time | Servers released | Free heap (weight, index) | Chosen server | Busy until |
|---|---|---|---|---|---|
| 0 (1) | 0 | none | (2,2) (3,0) (3,1) | 2 | 1 |
| 1 (2) | 1 | server 2 | (2,2) (3,0) (3,1) | 2 | 3 |
| 2 (3) | 2 | none | (3,0) (3,1) | 0 | 5 |
| 3 (2) | 3 | server 2 | (2,2) (3,1) | 2 | 5 |
| 4 (1) | 4 | none | (3,1) | 1 | 5 |
| 5 (2) | 5 | servers 0, 1 and 2 | (2,2) (3,0) (3,1) | 2 | 7 |

**python**

```python
import heapq


def assign_tasks(servers, tasks):
    free = [(w, i) for i, w in enumerate(servers)]
    heapq.heapify(free)
    busy = []
    ans = []
    time = 0
    for j, duration in enumerate(tasks):
        time = max(time, j)
        while busy and busy[0][0] <= time:
            _, w, i = heapq.heappop(busy)
            heapq.heappush(free, (w, i))
        if not free:
            time = busy[0][0]
            while busy and busy[0][0] <= time:
                _, w, i = heapq.heappop(busy)
                heapq.heappush(free, (w, i))
        w, i = heapq.heappop(free)
        ans.append(i)
        heapq.heappush(busy, (time + duration, w, i))
    return ans
```

**java**

```java
import java.util.*;

class Solution {
    public int[] assignTasks(int[] servers, int[] tasks) {
        int n = servers.length, m = tasks.length;
        PriorityQueue<Integer> free = new PriorityQueue<>((a, b) -> servers[a] != servers[b] ? Integer.compare(servers[a], servers[b]) : Integer.compare(a, b));
        PriorityQueue<long[]> busy = new PriorityQueue<>((a, b) -> Long.compare(a[0], b[0]));
        for (int i = 0; i < n; i++) free.offer(i);
        int[] ans = new int[m];
        long time = 0;
        for (int j = 0; j < m; j++) {
            time = Math.max(time, j);
            while (!busy.isEmpty() && busy.peek()[0] <= time) free.offer((int) busy.poll()[1]);
            if (free.isEmpty()) {
                time = busy.peek()[0];
                while (!busy.isEmpty() && busy.peek()[0] <= time) free.offer((int) busy.poll()[1]);
            }
            int s = free.poll();
            ans[j] = s;
            busy.offer(new long[]{time + tasks[j], s});
        }
        return ans;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> assignTasks(vector<int>& servers, vector<int>& tasks) {
        int n = servers.size(), m = tasks.size();
        priority_queue<pair<int, int>, vector<pair<int, int>>, greater<>> freeServers;
        priority_queue<pair<long long, int>, vector<pair<long long, int>>, greater<>> busy;
        for (int i = 0; i < n; i++) freeServers.push({servers[i], i});
        vector<int> ans(m);
        long long time = 0;
        for (int j = 0; j < m; j++) {
            time = max(time, (long long) j);
            while (!busy.empty() && busy.top().first <= time) {
                int s = busy.top().second;
                busy.pop();
                freeServers.push({servers[s], s});
            }
            if (freeServers.empty()) {
                time = busy.top().first;
                while (!busy.empty() && busy.top().first <= time) {
                    int s = busy.top().second;
                    busy.pop();
                    freeServers.push({servers[s], s});
                }
            }
            int s = freeServers.top().second;
            freeServers.pop();
            ans[j] = s;
            busy.push({time + tasks[j], s});
        }
        return ans;
    }
};
```

### Why This Works

At the moment task j is handled, time is its true start: it is at least j, at least the previous start (queue order), and if no server was free it is the earliest finish time, which is the first moment one becomes free. Releasing every busy server with finish time at most time makes the free heap hold exactly the servers free at that moment, and its top is the smallest (weight, index), which is the rule in the statement. Servers that finish at the same second are all released together, so later tasks in the queue see all of them.

> **Time and Space Complexity**
> 
> **Time:** O((n + m) log n), each task causes one pop and one push on each heap, plus releases that are paid for by earlier pushes.  
> **Space:** O(n) for the two heaps, plus O(m) for the answer.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Scan all servers per task | O(n * m) | O(n) | Easy to get right, too slow at 2 * 10^5. |
| Free heap plus busy heap | O((n + m) log n) | O(n) | Recommended: the standard event simulation. |
| Step the clock one second at a time | O(total time) | O(n) | Can run for about 4 * 10^10 seconds; avoid. |

---

## 11. Key Takeaways

Scheduling simulations with "pick the best available resource" and "resources come back at known times" are solved with two heaps: one ordered by priority for available resources, one ordered by release time for busy ones.

### Common Mistakes

- Advancing time by one second when no server is free instead of jumping to the earliest finish time.
- Storing finish times in a 32 bit int, which overflows when one server runs many long tasks.
- Forgetting that the start time cannot go below the previous start, so later tasks would be assigned before earlier waiting ones.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only one server | Every answer is 0; tasks just wait in line. |
| All weights equal | Ties go to the smallest index among free servers. |
| Many servers finish at the same second | Release all of them before picking, so the best one among them is chosen. |

### Interview Tips

Say out loud that the start time is max(previous start, j), and that you jump to the busy heap's top when nothing is free. That one line shows you understand the queue order and avoids the second by second simulation.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer asks **"why not order the busy heap by weight too?"**, think: the busy heap only decides who is released; once released, the free heap orders them by (weight, index), so the busy heap only needs the finish time.

### Interview Follow-up Questions

- How would you return the time each task starts instead of the server?
- What if tasks arrived at arbitrary given times instead of one per second?
- How would the solution change if each server could run two tasks at once?

### Pattern Connections

- Single-Threaded CPU (heap of available tasks plus a time pointer).
- Meeting Rooms III (free rooms heap plus busy rooms heap).
- Task Scheduler (greedy scheduling with cooldowns).

> **Complexity Summary**
> 
> Scanning every server for every task is O(n * m); two heaps give O((n + m) log n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** two heap event simulation.
- **Free heap:** (weight, index).
- **Busy heap:** finish time; release finished servers, jump time when nothing is free.
- **Time:** O((n + m) log n); **Space:** O(n).

---

# Practice in the code editor

## Problem

You are given two 0-indexed integer arrays servers and tasks of lengths n and m respectively. servers[i] is the weight of the ith server, and tasks[j] is the time needed to process the jth task in seconds.

Tasks are assigned to the servers using a task queue. Initially, all servers are free, and the queue is empty.

At second j, the jth task is inserted into the queue (starting with the 0th task being inserted at second 0). As long as there are free servers and the queue is not empty, the task in the front of the queue will be assigned to a free server with the smallest weight, and in case of a tie, it is assigned to a free server with the smallest index.

If there are no free servers and the queue is not empty, we wait until a server becomes free and immediately assign the next task. If multiple servers become free at the same time, then multiple tasks from the queue will be assigned in order of insertion following the weight and index priorities above.

A server that is assigned task j at second t will be free again at second t + tasks[j].

Build an array ans of length m, where ans[j] is the index of the server the jth task will be assigned to.

Return the array ans.

Input format: the first line is n. The second line has the n values of servers. The third line is m. The fourth line has the m values of tasks.

Output format: print the m values of ans on one line, separated by spaces.

## Examples

**Example 1**

```
Input:  servers = [3,3,2], tasks = [1,2,3,2,1,2]
Output: [2,2,0,2,1,2]
```

Events in chronological order go as follows:
- At second 0, task 0 is added and processed using server 2 until second 1.
- At second 1, server 2 becomes free. Task 1 is added and processed using server 2 until second 3.
- At second 2, task 2 is added and processed using server 0 until second 5.
- At second 3, server 2 becomes free. Task 3 is added and processed using server 2 until second 5.
- At second 4, task 4 is added and processed using server 1 until second 5.
- At second 5, all servers become free. Task 5 is added and processed using server 2 until second 7.
**Example 2**

```
Input:  servers = [5,1,4,3,2], tasks = [2,1,2,4,5,2,1]
Output: [1,4,1,4,1,3,2]
```

Events in chronological order go as follows:
- At second 0, task 0 is added and processed using server 1 until second 2.
- At second 1, task 1 is added and processed using server 4 until second 2.
- At second 2, servers 1 and 4 become free. Task 2 is added and processed using server 1 until second 4.
- At second 3, task 3 is added and processed using server 4 until second 7.
- At second 4, server 1 becomes free. Task 4 is added and processed using server 1 until second 9.
- At second 5, task 5 is added and processed using server 3 until second 7.
- At second 6, task 6 is added and processed using server 2 until second 7.

## Constraints

- `servers.length == n`
- `tasks.length == m`
- `1 <= n, m <= 2 * 10^5`
- `1 <= servers[i], tasks[j] <= 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

You need two collections: free servers ordered by (weight, index), and busy servers ordered by the second they become free.

</details>

<details><summary>Hint 2</summary>

Before assigning task j, move every busy server whose finish time is at most the current time into the free collection.

</details>

<details><summary>Hint 3</summary>

If nothing is free, jump the current time forward to the earliest finish time instead of stepping one second at a time. Tasks are assigned in queue order, so the time never goes backwards.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
3 3 2
6
1 2 3 2 1 2
```

Expected output:

```
2 2 0 2 1 2
```
**Test 2**

Input:

```
5
5 1 4 3 2
7
2 1 2 4 5 2 1
```

Expected output:

```
1 4 1 4 1 3 2
```

