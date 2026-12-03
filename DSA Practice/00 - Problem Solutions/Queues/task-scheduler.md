# Task Scheduler

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Queue, Heap, Greedy, Counting · Category: Queues

> Schedule tasks with a cooldown between same-type executions, using a max-heap plus cooldown queue simulation reduced to a closed-form frequency formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/task-scheduler  
Code editor: https://algorithmxlr8.io/solve-dsa/task-scheduler

## 1. Problem Statement

Given a character array tasks and a non-negative integer n, a CPU processes one task per unit of time, but the same task type must be separated by at least n intervals (idle time allowed). Return the minimum number of time units needed to complete all tasks.

![](../images/task-scheduler/1785058507295-486468746.png)

*A max-heap picks the most-needed ready task each tick; a cooldown queue tracks when each task type becomes ready again.*

| Field | Details |
|---|---|
| Input | tasks[] (characters A-Z), n (cooldown between same-type executions) |
| Rule | The same task type cannot run again until at least n other time units have passed |
| Idle allowed | If no task is ready, the CPU can sit idle for one unit |
| Output | Minimum total time units to finish every task |

---

## 2. Pattern Detection

A cooldown before an item becomes usable again is a strong signal for a queue holding (item, time it becomes ready), paired with a way to pick the highest-priority ready item, which is what a max-heap provides. This "heap for priority, queue for cooldown" combination is a recurring scheduling pattern.

> 💡 **Connection**
> 
> The most frequent task should always be scheduled first whenever it is ready, since it has the most remaining copies to fit into the schedule and the least slack.

---

## 3. Understand the Problem

Picture a chef who can cook the same dish again only after it has cooled down for n minutes. Each minute, the chef should cook whichever ready dish is needed most (has the most remaining orders), to keep the kitchen as busy as possible. If nothing is ready, the chef must wait a minute idle.

![](../images/task-scheduler/1785058509043-656063361.png)

*The busiest dish is prioritized whenever it is off cooldown.*

- Only the FREQUENCY of each task type matters, not which specific task it is.
- The most frequent task type dictates the schedule's overall shape, since it needs the most gaps of size n between its own executions.
- If there are enough OTHER distinct task types to fill every gap left by the most frequent task, no idle time is needed at all.

---

## 4. Understand with Examples

tasks = [A,A,A,B,B,B], n = 2. Both A and B occur 3 times, the maximum frequency.

| Time slot | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| Task run | A | B | idle | A | B | idle | A | B |

> **Answer**
> 
> A must be separated by at least 2 slots from itself, creating 2 gaps of size 3 (A _ _ A _ _ A), for a "frame" of (3-1)*(2+1) = 6 slots before the last A, plus 1 for the last A itself = 7 slots, and B fits into every one of the 2 idle gaps alongside A, but since B ALSO has frequency 3, both A and B need their own final slot, giving countMax = 2, so the total is 6 + 2 = 8, matching the visible schedule above.

---

## 5. How Should We Think?

A direct simulation greedily picks the most-frequent ready task each time unit, using a max-heap for "which task is most needed right now" and a queue for "which tasks are currently cooling down and when do they become ready again." This is correct and intuitive but processes one time unit at a time.

The key mathematical insight: only the task type(s) with the MAXIMUM frequency determine the schedule's minimum length. Picture placing the most frequent task first, creating (maxFreq - 1) gaps of size n after each of its occurrences except the last, i.e. a "frame" of (maxFreq - 1) * (n + 1) slots. Any OTHER task type, including additional types tied for maxFreq, fills into these gaps; only if there are more total tasks than the frame can hold does the total length become simply the total task count instead (everything packs tightly with no idle time at all).

---

## 6. Brute Force Solution

Simulate time unit by unit: a max-heap holds remaining counts of ready task types, and a queue holds task types currently on cooldown along with the time they become ready again. Each tick, run the top of the heap if available (decrementing its count and queuing it for cooldown if any remain), then move any task whose cooldown just expired back into the heap.

**python**

```python
import heapq
from collections import Counter, deque


def least_interval(tasks, n):
    freq = Counter(tasks)
    heap = [-c for c in freq.values()]
    heapq.heapify(heap)
    cooldown = deque()
    time = 0

    while heap or cooldown:
        time += 1
        if heap:
            count = -heapq.heappop(heap) - 1
            if count > 0:
                cooldown.append((count, time + n))
        if cooldown and cooldown[0][1] == time:
            count, _ = cooldown.popleft()
            heapq.heappush(heap, -count)

    return time


if __name__ == "__main__":
    print(least_interval(["A", "A", "A", "B", "B", "B"], 2))
    print(least_interval(["A", "A", "A", "B", "B", "B"], 0))
```

**java**

```java
import java.util.*;

public class Main {
    static int leastInterval(char[] tasks, int n) {
        int[] freq = new int[26];
        for (char t : tasks) freq[t - 'A']++;
        PriorityQueue<Integer> heap = new PriorityQueue<>(Collections.reverseOrder());
        for (int f : freq) if (f > 0) heap.add(f);
        Queue<int[]> cooldown = new LinkedList<>();
        int time = 0;

        while (!heap.isEmpty() || !cooldown.isEmpty()) {
            time++;
            if (!heap.isEmpty()) {
                int count = heap.poll() - 1;
                if (count > 0) cooldown.add(new int[]{count, time + n});
            }
            if (!cooldown.isEmpty() && cooldown.peek()[1] == time) {
                heap.add(cooldown.poll()[0]);
            }
        }
        return time;
    }

    public static void main(String[] args) {
        System.out.println(leastInterval(new char[]{'A', 'A', 'A', 'B', 'B', 'B'}, 2));
        System.out.println(leastInterval(new char[]{'A', 'A', 'A', 'B', 'B', 'B'}, 0));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int leastInterval(vector<char>& tasks, int n) {
    int freq[26] = {0};
    for (char t : tasks) freq[t - 'A']++;
    priority_queue<int> heap;
    for (int f : freq) if (f > 0) heap.push(f);
    queue<pair<int,int>> cooldown;
    int time = 0;

    while (!heap.empty() || !cooldown.empty()) {
        time++;
        if (!heap.empty()) {
            int count = heap.top() - 1;
            heap.pop();
            if (count > 0) cooldown.push({count, time + n});
        }
        if (!cooldown.empty() && cooldown.front().second == time) {
            heap.push(cooldown.front().first);
            cooldown.pop();
        }
    }
    return time;
}

int main() {
    vector<char> t1 = {'A', 'A', 'A', 'B', 'B', 'B'};
    cout << leastInterval(t1, 2) << endl;
    vector<char> t2 = {'A', 'A', 'A', 'B', 'B', 'B'};
    cout << leastInterval(t2, 0) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(total_time * log 26) | One heap operation per time unit, and total_time can include idle slots |
| Space | O(26) | At most 26 distinct task types in the heap and cooldown queue combined |

> **Bottleneck**
> 
> Simulating every single time unit, including idle ones, is unnecessary work once it is recognized that the answer follows directly from just the frequency counts.

---

## 8. Optimize the Solution

Skip the simulation entirely. Count each task type's frequency, find the maximum frequency, and count how many task types share that maximum. The answer is the larger of two values: the "frame" size (maxFreq - 1) * (n + 1) + countMax, or simply the total number of tasks (which wins whenever there are enough distinct task types to pack the schedule with zero idle time).

- Count frequencies of all 26 possible task types, O(len(tasks)).
- Find maxFreq and countMax by scanning the 26 frequency buckets, O(26), effectively O(1).
- Return max((maxFreq - 1) * (n + 1) + countMax, len(tasks)).

---

## 9. Optimized Solution

**python**

```python
from collections import Counter


def least_interval(tasks, n):
    freq = Counter(tasks)
    max_freq = max(freq.values())
    count_max = sum(1 for c in freq.values() if c == max_freq)

    return max((max_freq - 1) * (n + 1) + count_max, len(tasks))


if __name__ == "__main__":
    print(least_interval(["A", "A", "A", "B", "B", "B"], 2))
    print(least_interval(["A", "A", "A", "B", "B", "B"], 0))
```

**java**

```java
import java.util.*;

public class Main {
    static int leastInterval(char[] tasks, int n) {
        int[] freq = new int[26];
        for (char t : tasks) freq[t - 'A']++;
        int maxFreq = 0;
        for (int f : freq) maxFreq = Math.max(maxFreq, f);
        int countMax = 0;
        for (int f : freq) if (f == maxFreq) countMax++;

        return Math.max((maxFreq - 1) * (n + 1) + countMax, tasks.length);
    }

    public static void main(String[] args) {
        System.out.println(leastInterval(new char[]{'A', 'A', 'A', 'B', 'B', 'B'}, 2));
        System.out.println(leastInterval(new char[]{'A', 'A', 'A', 'B', 'B', 'B'}, 0));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int leastInterval(vector<char>& tasks, int n) {
    int freq[26] = {0};
    for (char t : tasks) freq[t - 'A']++;
    int maxFreq = 0;
    for (int f : freq) maxFreq = max(maxFreq, f);
    int countMax = 0;
    for (int f : freq) if (f == maxFreq) countMax++;

    return max((maxFreq - 1) * (n + 1) + countMax, (int)tasks.size());
}

int main() {
    vector<char> t1 = {'A', 'A', 'A', 'B', 'B', 'B'};
    cout << leastInterval(t1, 2) << endl;
    vector<char> t2 = {'A', 'A', 'A', 'B', 'B', 'B'};
    cout << leastInterval(t2, 0) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, heap + cooldown queue simulation | O(total_time * log 26) | O(26) |
| Optimized, closed-form frequency formula | O(len(tasks)) | O(26) |

---

## 11. Key Takeaways

- A cooldown-before-reuse constraint is naturally modeled with a max-heap for priority plus a queue for tracking when items become ready again.
- When only counts (not identities or order) matter, look for a closed-form formula instead of simulating every step.
- The "frame built around the most frequent item" idea generalizes to any scheduling problem where one dominant item dictates the minimum achievable spacing.

---

## 12. Final Summary

Task Scheduler is solved by recognizing that the task type(s) with maximum frequency determine a minimum "frame" size around which every other task fits. Comparing this frame size against the raw total task count gives the answer directly in O(len(tasks)) time, replacing a tick-by-tick heap simulation with a simple frequency-counting formula.

---

# Practice in the code editor

## Problem

You are given an array of CPU tasks, each labeled with a letter from A to Z, and a number n. Each CPU interval can be idle or allow the completion of one task. Tasks can be completed in any order, but there's a constraint: there has to be a gap of at least n intervals between two tasks with the same label.

Return the minimum number of CPU intervals required to complete all tasks.

In other words, if a task with some label is done in interval i, the next task with the same label can be done in interval i + n + 1 at the earliest. Tasks with different labels can follow each other directly. When no task is allowed to run, the CPU has to stay idle, and idle intervals also count towards the answer. When n is 0 no waiting is ever needed and the answer is just the number of tasks.

Input format: A single line containing the tasks written together as one string of uppercase letters (one letter per task), then a space, then the integer n.

Output format: Print a single integer, the minimum number of CPU intervals.

## Examples

**Example 1**

```
Input:  tasks = ["A","A","A","B","B","B"], n = 2
Output: 8
```

A possible sequence is: A -> B -> idle -> A -> B -> idle -> A -> B. After completing task A, you must wait two intervals before doing A again. The same applies to task B. In the 3rd interval, neither A nor B can be done, so you idle. By the 4th interval, you can do A again as 2 intervals have passed.
**Example 2**

```
Input:  tasks = ["A","A","A","B","B","B"], n = 0
Output: 6
```

With no cooling time the six tasks can run back to back in any order, for example A -> A -> A -> B -> B -> B.
**Example 3**

```
Input:  tasks = ["A","A","A","A","A","A","B","C","D","E","F","G"], n = 2
Output: 16
```

One optimal order is A -> B -> C -> A -> D -> E -> A -> F -> G -> A -> idle -> idle -> A -> idle -> idle -> A. The six A tasks need at least 5 gaps of 2, which forces 16 intervals.

## Constraints

- `1 <= tasks.length <= 10^4`
- `tasks[i] is an uppercase English letter`
- `0 <= n <= 100`

## Hints

<details><summary>Hint 1</summary>

Only the frequency of each task letter matters, not the order tasks were given in.

</details>

<details><summary>Hint 2</summary>

The task letter(s) with the maximum frequency determine a minimum schedule 'frame' of (maxFreq - 1) * (n + 1) slots before the last occurrence, plus one slot per letter tied for that maximum frequency.

</details>

<details><summary>Hint 3</summary>

If there are enough total tasks to fill that frame with no idle time, the answer is simply the total task count instead; take the larger of the two values.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string tasks;
    int n;
    cin >> tasks >> n;

    // Write your solution here.
    // Count each task letter's frequency. Let maxFreq be the highest
    // count and countMax how many letters share it. Print
    // max((maxFreq - 1) * (n + 1) + countMax, tasks.length()).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String tasks = sc.next();
        int n = sc.nextInt();

        // Write your solution here.
        // Count each task letter's frequency. Let maxFreq be the highest
        // count and countMax how many letters share it. Print
        // Math.max((maxFreq - 1) * (n + 1) + countMax, tasks.length()).
    }
}

```

**python**

```python
def main():
    tasks, n = input().split()
    n = int(n)

    # Write your solution here.
    # Count each task letter's frequency. Let max_freq be the highest
    # count and count_max how many letters share it. Print
    # max((max_freq - 1) * (n + 1) + count_max, len(tasks)).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split(' ');
const tasks = data[0];
const n = parseInt(data[1]);

// Write your solution here.
// Count each task letter's frequency. Let maxFreq be the highest
// count and countMax how many letters share it. Print
// Math.max((maxFreq - 1) * (n + 1) + countMax, tasks.length).

```

## Sample test cases

**Test 1**

Input:

```
AAABBB 2
```

Expected output:

```
8
```
**Test 2**

Input:

```
AAABBB 0
```

Expected output:

```
6
```
**Test 3**

Input:

```
AAAAAABCDEFG 2
```

Expected output:

```
16
```

