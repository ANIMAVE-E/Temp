# Minimum Interval to Include Each Query

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: intervals, heap, sorting, binary-search · Category: Intervals

> Brute force to optimized: scanning every interval per query versus an offline sweep with a min-heap keyed by size, lazily discarding expired intervals.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-interval-to-include-each-query  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-interval-to-include-each-query

## 1. Problem Statement

**Problem Summary:** Given an array of intervals [left, right] and an array of query points, for each query, find the size (right - left + 1) of the SMALLEST interval that contains that query point. If no interval contains a query, the answer for it is -1.

![](../images/minimum-interval-to-include-each-query/1785421486641-893310893.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | intervals (each [left, right]), queries (an array of points) |
| Output | For each query, the size of the smallest containing interval, or -1 |
| Goal | Answer all queries efficiently by processing both intervals and queries in sorted order together |
| Constraints | 1 <= intervals.length, queries.length <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Smallest containing interval, for many query points" | Process queries in sorted order, adding qualifying intervals to a pool as we go, using a min-heap keyed by size |
| Intervals can "expire" (their end passes the current query) | A min-heap allows removing expired intervals lazily as they surface at the top |

---

## 3. Understand the Problem

For a query point q, only intervals whose left endpoint is at most q, and whose right endpoint is at least q, are candidates; among these, the smallest one (by size) is the answer. Processing queries in ascending order, and adding intervals to an active pool as their left endpoint becomes eligible, means the pool only ever grows in the "left-eligible" sense, and a min-heap by size can answer "which currently eligible interval is smallest" instantly, discarding any that have "expired" (right endpoint fallen below the current query).

> **Analogy: Finding the Smallest Available Parking Spot Near a Given Time**
> 
> Picture parking spots each available during a specific time window, sized differently, and for various arrival times, wanting the smallest available spot that covers that arrival time. Processing arrival times in order, adding spots to an "available" pool as their start time passes, and removing spots whose end time has already passed, lets a size-ordered structure (like a min-heap) instantly answer each query.

![](../images/minimum-interval-to-include-each-query/1785421488484-915174112.png)

*Sort queries ascending; sweep intervals into an active pool as their start qualifies; use a min-heap by size*

---

## 4. Understand with Examples

### Example: intervals = [[1,4],[2,4],[3,6],[4,4]], queries = [2, 3, 4, 5]

Result: [3, 3, 1, 4]. For query 4, interval [4,4] (size 1) is the smallest containing interval.

---

## 5. How Should We Think?

Before scanning all intervals for every single query, notice that sorting BOTH intervals (by left endpoint) and queries (ascending) lets a single sweep add each interval to an "eligible" pool exactly once (when its left endpoint qualifies), and a min-heap keyed by interval size lets each query be answered by peeking the smallest CURRENTLY VALID (not yet expired) interval.

> 💡 **Building the Intuition**
> 
> Observation 1: An interval is a valid candidate for query q only if its left endpoint is = q.  
>   
> Observation 2: Processing queries in ascending order means the "left endpoint = q" condition means some previously-added intervals may become invalid (expired) as q increases; a min-heap keyed by size, when peeked, may need to discard expired intervals (those with right endpoint < current query) before finding a valid one.  
>   
> Observation 4: Since each interval is added to the heap exactly once and removed (whether used or expired) at most once, the total heap operations across all queries are bounded, giving an efficient overall solution.

This leads to sorting both structures, sweeping intervals into a min-heap (keyed by size) as their left endpoint qualifies for the current query, discarding expired intervals from the heap's top, and reading the top (if any) as each query's answer.

---

## 6. Brute Force Solution

For each query, scan every interval directly, checking containment and tracking the smallest one found.

### Step by step algorithm

- For each query point q, scan every interval.
- If the interval contains q (left <= q <= right), track its size, keeping the minimum found.
- Record the minimum size found (or -1 if none contain q) as the answer for that query.

**python**

```python
def min_interval_brute(intervals, queries):
    result = []
    for q in queries:
        best = -1
        for l, r in intervals:                        # scan every interval, every query
            if l <= q <= r:
                size = r - l + 1
                if best == -1 or size < best:
                    best = size
        result.append(best)
    return result
```

**java**

```java
public class Main {
    static int[] minIntervalBrute(int[][] intervals, int[] queries) {
        int[] result = new int[queries.length];
        for (int i = 0; i < queries.length; i++) {
            int q = queries[i], best = -1;
            for (int[] iv : intervals) {                     // scan every interval, every query
                if (iv[0] <= q && q <= iv[1]) {
                    int size = iv[1] - iv[0] + 1;
                    if (best == -1 || size < best) best = size;
                }
            }
            result[i] = best;
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> minIntervalBrute(vector<vector<int>>& intervals, vector<int>& queries) {
    vector<int> result;
    for (int q : queries) {
        int best = -1;
        for (auto& iv : intervals) {                          // scan every interval, every query
            if (iv[0] <= q && q <= iv[1]) {
                int size = iv[1] - iv[0] + 1;
                if (best == -1 || size < best) best = size;
            }
        }
        result.push_back(best);
    }
    return result;
}
```

### Why the code is written this way

- Scanning every interval per query directly implements the definition, correct regardless of order.
- This costs O(intervals times queries), unnecessary once sorting both and sweeping with a min-heap avoids repeated scanning.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(intervals times queries).  
> **Space:** O(1) extra beyond the output.

**Limitation:** sorting both intervals and queries, then sweeping with a min-heap keyed by size, reduces the total time to O((intervals + queries) log intervals).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why scanning every interval per query is wasteful: as queries are processed in increasing order, the set of "left-eligible" intervals only grows, so each interval only ever needs to be considered for ELIGIBILITY once.  
>   
> The min-heap for size ordering: among all currently eligible intervals, a min-heap keyed by size lets the smallest one be found in O(log intervals), rather than scanning all of them again for every query.  
>   
> Handling expiration: an interval's right endpoint might fall below the current query even though it was once eligible; these "expired" entries are discarded LAZILY, only when they surface at the top of the heap and are found to no longer be valid.  
>   
> The core idea: sort both intervals and queries, sweep intervals into a min-heap as they become left-eligible, and lazily discard expired entries when answering each query.

Sort intervals by left endpoint; sort queries (keeping original indices) ascending. Sweep: for each query, add all newly-eligible intervals (left <= query) to a min-heap keyed by size; pop any expired intervals (right < query) from the heap's top; the top (if any) is the answer for that query.

---

## 9. Optimized Solution

### Dry run for intervals = [[1,4],[2,4],[3,6],[4,4]], queries = [2, 3, 4, 5] (already sorted)

| Query | Newly eligible intervals added | Heap top (after discarding expired) | Answer |
|---|---|---|---|
| 2 | [1,4](size4), [2,4](size3) | size 3 ([2,4]) | 3 |
| 3 | [3,6](size4) | size 3 ([2,4]) still valid (end 4>=3) | 3 |
| 4 | [4,4](size1) | size 1 ([4,4]) | 1 |
| 5 | none new | [2,4] expired (end 4<5), [4,4] expired (end 4<5); [3,6] remains, size 4 | 4 |

![](../images/minimum-interval-to-include-each-query/1785421491410-448177678.png)

*Sweep intervals into a min-heap by size as they qualify; lazily discard expired ones at the top*

**python**

```python
import heapq

def min_interval(intervals, queries):
    intervals = sorted(intervals)
    sorted_q = sorted(range(len(queries)), key=lambda i: queries[i])
    result = [-1] * len(queries)
    heap = []                                             # (size, right endpoint)
    i = 0
    for qi in sorted_q:
        q = queries[qi]
        while i < len(intervals) and intervals[i][0] <= q:      # sweep in newly eligible intervals
            l, r = intervals[i]
            heapq.heappush(heap, (r - l + 1, r))
            i += 1
        while heap and heap[0][1] < q:                              # lazily discard expired intervals
            heapq.heappop(heap)
        if heap:
            result[qi] = heap[0][0]
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int[] minInterval(int[][] intervals, int[] queries) {
        Arrays.sort(intervals, (a, b) -> a[0] - b[0]);
        int m = queries.length;
        Integer[] order = new Integer[m];
        for (int i = 0; i < m; i++) order[i] = i;
        Arrays.sort(order, (a, b) -> queries[a] - queries[b]);
        int[] result = new int[m];
        Arrays.fill(result, -1);
        PriorityQueue<int[]> heap = new PriorityQueue<>((a, b) -> a[0] - b[0]);   // (size, right)
        int i = 0, n = intervals.length;
        for (int qi : order) {
            int q = queries[qi];
            while (i < n && intervals[i][0] <= q) {                       // sweep in newly eligible
                int l = intervals[i][0], r = intervals[i][1];
                heap.offer(new int[]{r - l + 1, r});
                i++;
            }
            while (!heap.isEmpty() && heap.peek()[1] < q) heap.poll();        // discard expired
            if (!heap.isEmpty()) result[qi] = heap.peek()[0];
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> minInterval(vector<vector<int>>& intervals, vector<int>& queries) {
    sort(intervals.begin(), intervals.end());
    int m = queries.size();
    vector<int> order(m);
    iota(order.begin(), order.end(), 0);
    sort(order.begin(), order.end(), [&](int a, int b) { return queries[a] < queries[b]; });
    vector<int> result(m, -1);
    priority_queue<pair<int,int>, vector<pair<int,int>>, greater<>> heap;    // (size, right)
    int i = 0, n = intervals.size();
    for (int qi : order) {
        int q = queries[qi];
        while (i < n && intervals[i][0] <= q) {                          // sweep in newly eligible
            int l = intervals[i][0], r = intervals[i][1];
            heap.push({r - l + 1, r});
            i++;
        }
        while (!heap.empty() && heap.top().second < q) heap.pop();           // discard expired
        if (!heap.empty()) result[qi] = heap.top().first;
    }
    return result;
}
```

### Why This Works

Processing queries in ascending order means the pointer into the start-sorted intervals list only ever moves forward, adding each interval to the heap exactly once when it becomes left-eligible. The min-heap, keyed by size, always surfaces the smallest interval among those currently in it; discarding entries whose right endpoint has fallen below the current query correctly removes intervals that no longer contain it, since once expired, an interval can never become valid again for a LARGER future query. This guarantees the heap's top (after discarding expired entries) is always the correct, smallest, currently valid interval for each query.

> **Time and Space Complexity**
> 
> **Time:** O((intervals + queries) log intervals), each interval pushed and popped from the heap at most once, plus the two sorts.  
> **Space:** O(intervals) for the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Scan every interval per query | O(intervals times queries) | O(1) extra | Correct, but too slow for up to 10^5 of each. |
| Sort both, sweep with a min-heap by size | O((intervals + queries) log intervals) | O(intervals) | The expected, efficient solution. |

---

## 11. Key Takeaways

Minimum Interval to Include Each Query is a strong example of the "offline sweep with a min-heap" technique, processing queries in sorted order while lazily managing an eligible-and-not-yet-expired pool of candidates.

### Common Mistakes

- Forgetting to process queries in sorted order (via their original indices), losing track of which answer belongs to which original query position.
- Discarding expired heap entries eagerly for every possible query rather than lazily only when they surface at the top, which would be less efficient but not incorrect; the key mistake is forgetting to discard them at all.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A query not contained in any interval | Correctly returns -1 for that query. |
| Multiple intervals of the exact same smallest size containing a query | Any of them can be reported, since only the SIZE is asked for, not which specific interval. |

### Interview Tips

Explicitly stating "sort queries, sweep intervals in by start, min-heap by size, lazily discard expired" captures the full technique cleanly and shows command of the offline-sweep-with-heap pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"smallest/best candidate containing a point, across many query points"**, think: sort queries, sweep eligible candidates into a min/max-heap, lazily discard expired ones.

### Interview Follow-up Questions

- How would you also report WHICH interval was the smallest, not just its size?
- How would you handle intervals or queries arriving online, without knowing all queries upfront?

### Pattern Connections

- Meeting Rooms II, using a similar min-heap-based sweep technique for a different purpose (counting overlapping meetings).
- Any "offline sweep with sorted queries and a heap for the currently valid candidates" problem.

> **Complexity Summary**
> 
> Scanning every interval per query costs O(intervals times queries) time; the sort-and-sweep-with-heap approach costs O((intervals + queries) log intervals) time and O(intervals) space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** offline sweep, sorting queries ascending and sweeping eligible intervals into a min-heap keyed by size, lazily discarding expired entries.
- **Core Idea:** as each query is processed, add newly left-eligible intervals to the heap, discard those whose right endpoint has expired, and read the heap's top as the answer.
- **Time:** O(intervals times queries) for the brute force, O((intervals + queries) log intervals) for the optimized sweep.
- **Space:** O(1) extra versus O(intervals) for the heap.
- **Most Important Observation:** processing queries in sorted order lets each interval be added to the eligible pool exactly once, with a min-heap answering "smallest currently valid" instantly.
- **Interview Difficulty:** a hard, well-known combination of sorting, sweeping, and heap-based lazy deletion.
- **One line memory trick:** sort queries, sweep intervals into a min-heap by size, lazily pop expired ones.

---

# Practice in the code editor

## Problem

You are given a 2D integer array intervals, where intervals[i] = [left_i, right_i] describes the ith interval starting at left_i and ending at right_i (inclusive). The size of an interval is defined as the number of integers it contains, or more formally right_i - left_i + 1.

You are also given an integer array queries. The answer to the jth query is the size of the smallest interval i such that left_i <= queries[j] <= right_i. If no such interval exists, the answer is -1.

Return an array containing the answers to the queries.

Queries are answered independently, and the same interval can be used for several queries. The answers must be reported in the original order of the queries.

Input format: the first line contains two integers n and m, the number of intervals and the number of queries. Each of the next n lines contains two integers left_i and right_i. The last line contains the m queries separated by spaces.

Output format: print the m answers on one line, separated by single spaces, in the original query order.

## Examples

**Example 1**

```
Input:  intervals = [[1,4],[2,4],[3,6],[4,4]], queries = [2,3,4,5]
Output: [3,3,1,4]
```

The queries are processed as follows:
- Query = 2: The interval [2,4] is the smallest interval containing 2. The answer is 4 - 2 + 1 = 3.
- Query = 3: The interval [2,4] is the smallest interval containing 3. The answer is 4 - 2 + 1 = 3.
- Query = 4: The interval [4,4] is the smallest interval containing 4. The answer is 4 - 4 + 1 = 1.
- Query = 5: The interval [3,6] is the smallest interval containing 5. The answer is 6 - 3 + 1 = 4.
**Example 2**

```
Input:  intervals = [[2,3],[2,5],[1,8],[20,25]], queries = [2,19,5,22]
Output: [2,-1,4,6]
```

The queries are processed as follows:
- Query = 2: The interval [2,3] is the smallest interval containing 2. The answer is 3 - 2 + 1 = 2.
- Query = 19: None of the intervals contain 19. The answer is -1.
- Query = 5: The interval [2,5] is the smallest interval containing 5. The answer is 5 - 2 + 1 = 4.
- Query = 22: The interval [20,25] is the smallest interval containing 22. The answer is 25 - 20 + 1 = 6.

## Constraints

- `1 <= intervals.length <= 10^5`
- `1 <= queries.length <= 10^5`
- `intervals[i].length == 2`
- `1 <= left_i <= right_i <= 10^7`
- `1 <= queries[j] <= 10^7`

## Hints

<details><summary>Hint 1</summary>

Sort intervals by left endpoint; sort queries ascending (keeping original indices).

</details>

<details><summary>Hint 2</summary>

Sweep: add intervals to a min-heap (keyed by size) as their left endpoint qualifies.

</details>

<details><summary>Hint 3</summary>

Lazily pop expired intervals (right < current query) from the heap's top before reading the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<int>> intervals(n, vector<int>(2));
    for (int i = 0; i < n; i++) cin >> intervals[i][0] >> intervals[i][1];
    vector<int> queries(m);
    for (int i = 0; i < m; i++) cin >> queries[i];

    // Write your solution here.
    // Print the answers, space-separated, in original query order.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        int[][] intervals = new int[n][2];
        for (int i = 0; i < n; i++) { intervals[i][0] = sc.nextInt(); intervals[i][1] = sc.nextInt(); }
        int[] queries = new int[m];
        for (int i = 0; i < m; i++) queries[i] = sc.nextInt();

        // Write your solution here.
        // Print the answers, space-separated, in original query order.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    intervals = [list(map(int, input().split())) for _ in range(n)]
    queries = list(map(int, input().split()))

    # Write your solution here.
    # Print the answers, space-separated, in original query order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = data[0].split(' ').map(Number);
const intervals = [];
for (let i = 0; i < n; i++) intervals.push(data[1 + i].split(/\s+/).map(Number));
const queries = data[1 + n].split(/\s+/).map(Number);

// Write your solution here.
// Print the answers, space-separated, in original query order.

```

## Sample test cases

**Test 1**

Input:

```
4 4
1 4
2 4
3 6
4 4
2 3 4 5
```

Expected output:

```
3 3 1 4
```

