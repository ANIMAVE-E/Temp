# Maximum Number of Events That Can Be Attended II

Difficulty: **Advanced** · Level 2 · 11 min read · Tags: intervals, dynamic-programming, binary-search, sorting · Category: Intervals

> Brute force to optimized: unmemoized recursion with a linear scan versus a memoized DP over (index, remaining picks) with binary search for the next valid event.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-number-of-events-that-can-be-attended-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-number-of-events-that-can-be-attended-ii

## 1. Problem Statement

**Problem Summary:** Given events where events[i] = [startDay, endDay, value], and an integer k, you may attend at most k events. You cannot attend two events with overlapping days (unless one ends exactly when the other starts, which is still considered non-overlapping here). Return the MAXIMUM total value achievable.

![](../images/maximum-number-of-events-that-can-be-attended-ii/1785421380954-122440001.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | events (each [start, end, value]), k (max events attendable) |
| Output | Maximum total value from at most k non-overlapping events |
| Goal | Combine sorting, dynamic programming, and binary search for an efficient solution |
| Constraints | 1 <= events.length <= 10^6 (typically up to 1000 for k-large cases), 1 <= k <= events.length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Select non-overlapping intervals maximizing value, limited to k selections" | A DP over (event index, remaining picks), similar to House Robber but with a "jump to next non-conflicting" step |
| "Find the next event starting after this one ends" | Binary search on sorted start times finds this jump target in O(log n) |

---

## 3. Understand the Problem

This combines two classic ideas: choosing a subset of non-overlapping intervals (like Non-overlapping Intervals), and limiting the choice to at most k selections (like a knapsack-style constraint). Sorting events by start day, then deciding for each whether to skip it or take it (jumping to the next valid event via binary search), with a remaining-picks counter, captures both constraints.

> **Analogy: Choosing the Best k Non-Overlapping Job Offers**
> 
> Picture being offered many jobs, each spanning specific days and paying a certain amount, wanting to choose at most k of them (since you only have that much attention to give) without any day overlaps, maximizing total pay. Considering jobs in start-day order, and for each deciding to skip it or take it (using up one of your k slots and jumping past its conflicting days), captures the full decision space.

![](../images/maximum-number-of-events-that-can-be-attended-ii/1785421383681-204117031.png)

*For each event in start-day order, decide to skip it or take it (using a pick, jumping to the next valid event)*

---

## 4. Understand with Examples

### Example: events = [[1,2,4],[3,4,3],[2,3,1]], k = 2

Result: 7. Attending event [1,2,4] and event [3,4,3] (non-overlapping, since one ends at 2 and the next starts at 3) gives 4+3=7.

---

## 5. How Should We Think?

Before trying every subset of up to k events, notice this decomposes into a DP over (current event index, remaining picks): for each event, either skip it (move to the next event, same picks remaining) or take it (add its value, use up one pick, and jump to the first event starting after this one ends, found via binary search).

> 💡 **Building the Intuition**
> 
> Observation 1: Sorting events by start day lets the events be processed in a fixed left-to-right order, a prerequisite for a clean DP formulation.  
>   
> Observation 2: For the current event (at index i, with picks remaining k), there are exactly two choices: skip it (recurse on i+1, k unchanged), or take it (add its value, recurse on the index of the first event starting after this one ends, with k-1 picks remaining).  
>   
> Observation 3: The best value at (i, k) is the maximum of these two choices; the base case is running out of events or picks, contributing 0.  
>   
> Observation 4: Finding "the first event starting after this one ends" is exactly a binary search on the sorted start times, since events are sorted by start day; memoizing on (i, k) avoids recomputing overlapping subproblems.

This leads to sorting events by start day, then a memoized DP over (event index, remaining picks): skip or take (using binary search to jump to the next valid event when taking), maximizing total value.

---

## 6. Brute Force Solution

Recursively try every subset of up to k non-overlapping events directly, without memoization or binary search, tracking the maximum total value.

### Step by step algorithm

- Sort events by start day.
- For each event, recursively try skipping it, or taking it and scanning forward for the next non-overlapping event (using a linear scan, not binary search).
- Track the maximum achievable total value across all valid combinations, capped at k picks.

**python**

```python
def max_value_brute(events, k):
    events = sorted(events)
    n = len(events)

    def next_index_linear(after_day, start_idx):
        j = start_idx
        while j < n and events[j][0] <= after_day:               # linear scan, not binary search
            j += 1
        return j

    def helper(i, remaining):
        if i >= n or remaining == 0:
            return 0
        skip = helper(i + 1, remaining)
        nxt = next_index_linear(events[i][1], i + 1)
        take = events[i][2] + helper(nxt, remaining - 1)
        return max(skip, take)

    return helper(0, k)
```

**java**

```java
// Conceptually: recursively try skip/take for every event, using a LINEAR
// scan (not binary search) to find the next non-overlapping event, and no
// memoization. Correct, but re-explores overlapping subproblems repeatedly,
// costing exponential time in the worst case.
```

### Why the code is written this way

- Directly implementing the skip/take recursion correctly explores every possible valid combination.
- Without memoization, the same (index, remaining) subproblems are recomputed repeatedly, and without binary search, finding the next valid event costs O(n) each time, together giving exponential-ish blowup.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential without memoization (each event branches into 2 choices, n levels deep).  
> **Space:** O(n) recursion depth.

**Limitation:** memoizing on (index, remaining picks) avoids recomputation, and binary searching for the next valid event (since events are sorted) replaces the O(n) linear scan with O(log n), together achieving O(n times k times log n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why unmemoized recursion is wasteful: the same (event index, remaining picks) state can be reached via multiple different skip/take sequences, and recomputing it every time wastes enormous effort.  
>   
> Adding memoization: caching the result of dp(i, remaining) the first time it is computed means each distinct state is only ever computed once, bounding the total states to O(n times k).  
>   
> Speeding up the "next valid event" lookup: since events are sorted by start day, binary searching for the first index with a start day strictly greater than the current event's end day replaces an O(n) linear scan with O(log n).  
>   
> The core idea: sort once, memoize the DP over (index, remaining picks), and binary search for the jump target when taking an event.

Sort events by start day. Define dp(i, remaining) as the best value using events from index i onward, with "remaining" picks left: max of skipping (dp(i+1, remaining)) or taking (event value plus dp(binary-searched next index, remaining-1)). Memoize by (i, remaining).

---

## 9. Optimized Solution

### Dry run for events = [[1,2,4],[3,4,3],[2,3,1]], k = 2 (sorted by start: same order here)

| State | Skip value | Take value | Best |
|---|---|---|---|
| dp(0,2): event [1,2,4] | dp(1,2) | 4 + dp(nextIndex after day 2, 1) | take wins: 4+3=7 |
| dp(1,2): event [2,3,1] | dp(2,2) | 1 + dp(nextIndex after day 3, 1) | compare both paths |

![](../images/maximum-number-of-events-that-can-be-attended-ii/1785421387165-727828207.png)

*Memoized DP over (index, remaining picks), using binary search to jump to the next non-overlapping event*

**python**

```python
from bisect import bisect_right

def max_value(events, k):
    events = sorted(events)
    n = len(events)
    starts = [e[0] for e in events]
    memo = {}

    def next_index(after_day):
        return bisect_right(starts, after_day)                  # binary search, O(log n)

    def dp(i, remaining):
        if i >= n or remaining == 0:
            return 0
        if (i, remaining) in memo:
            return memo[(i, remaining)]
        skip = dp(i + 1, remaining)
        nxt = next_index(events[i][1])
        take = events[i][2] + dp(nxt, remaining - 1)
        result = max(skip, take)
        memo[(i, remaining)] = result                              # memoize, O(1) lookup next time
        return result

    return dp(0, k)
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] events;
    static int[] starts;
    static int n;
    static Map<Long, Integer> memo = new HashMap<>();

    static int nextIndex(int afterDay) {
        int lo = 0, hi = n;
        while (lo < hi) {                                              // binary search, O(log n)
            int mid = (lo + hi) / 2;
            if (starts[mid] > afterDay) hi = mid; else lo = mid + 1;
        }
        return lo;
    }

    static int dp(int i, int remaining) {
        if (i >= n || remaining == 0) return 0;
        long key = (long) i * 100000 + remaining;
        if (memo.containsKey(key)) return memo.get(key);
        int skip = dp(i + 1, remaining);
        int nxt = nextIndex(events[i][1]);
        int take = events[i][2] + dp(nxt, remaining - 1);
        int result = Math.max(skip, take);
        memo.put(key, result);                                            // memoize, O(1) lookup next time
        return result;
    }

    static int maxValue(int[][] eventsIn, int k) {
        events = eventsIn.clone();
        Arrays.sort(events, (a, b) -> a[0] - b[0]);
        n = events.length;
        starts = new int[n];
        for (int i = 0; i < n; i++) starts[i] = events[i][0];
        memo.clear();
        return dp(0, k);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> events;
vector<int> starts;
int n;
map<pair<int,int>, int> memo;

int nextIndex(int afterDay) {
    int lo = 0, hi = n;
    while (lo < hi) {                                                  // binary search, O(log n)
        int mid = (lo + hi) / 2;
        if (starts[mid] > afterDay) hi = mid; else lo = mid + 1;
    }
    return lo;
}

int dp(int i, int remaining) {
    if (i >= n || remaining == 0) return 0;
    auto key = make_pair(i, remaining);
    if (memo.count(key)) return memo[key];
    int skip = dp(i + 1, remaining);
    int nxt = nextIndex(events[i][1]);
    int take = events[i][2] + dp(nxt, remaining - 1);
    return memo[key] = max(skip, take);                                  // memoize, O(1) lookup next time
}

int maxValue(vector<vector<int>>& eventsIn, int k) {
    events = eventsIn;
    sort(events.begin(), events.end());
    n = events.size();
    starts.resize(n);
    for (int i = 0; i < n; i++) starts[i] = events[i][0];
    memo.clear();
    return dp(0, k);
}
```

### Why This Works

Sorting events by start day makes the "skip or take, jump to the next valid event" decision well-defined and monotonic in index. Memoizing on (index, remaining picks) ensures each distinct subproblem is solved exactly once, since the same state can otherwise be reached via many different sequences of skip/take decisions. Binary searching for the next non-overlapping event exploits the sorted start times to replace an O(n) scan with O(log n), and combined with memoization, bounds the total work to O(n times k times log n).

> **Time and Space Complexity**
> 
> **Time:** O(n times k times log n), for the memoized states each requiring a binary search.  
> **Space:** O(n times k) for the memoization table.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Unmemoized recursion, linear scan for next event | Exponential | O(n) recursion depth | Correct, but infeasible beyond tiny inputs. |
| Memoized DP with binary search | O(n times k times log n) | O(n times k) | The expected, efficient solution. |

---

## 11. Key Takeaways

Maximum Number of Events That Can Be Attended II combines three techniques into one solution: sorting to enable ordered processing, dynamic programming with memoization over (index, remaining picks) to avoid recomputation, and binary search to quickly find the next non-conflicting event.

### Common Mistakes

- Forgetting to sort events by start day first, which the entire skip/take/binary-search structure depends on.
- Using a strict binary search comparison inconsistent with the problem's definition of "non-overlapping" (events touching at a single day boundary should be considered non-overlapping here).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals events.length with no overlaps at all | All events can be attended, and the sum of all values is returned. |
| k = 1 | Reduces to simply picking the single highest-value event. |

### Interview Tips

Explicitly naming the three combined techniques (sort, memoized DP over index and remaining picks, binary search for the jump) demonstrates a clear, structured understanding of why this harder problem needs more machinery than simpler interval problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"select at most k non-overlapping intervals maximizing value"**, think: sort by start, memoized DP over (index, remaining picks), binary search for the next valid event when taking one.

### Interview Follow-up Questions

- How would you adapt this to also report WHICH events were chosen, not just the total value?
- How would you solve the k=1 special case (Maximum Number of Events That Can Be Attended, a related but distinct problem) differently?

### Pattern Connections

- Non-overlapping Intervals and House Robber, both contributing structural pieces (interval selection, bounded picks) to this combined problem.
- Any "select up to k non-overlapping items maximizing value" problem, solvable via this same sort-DP-binary-search combination.

> **Complexity Summary**
> 
> Unmemoized recursion with linear scanning costs exponential time; the memoized DP with binary search costs O(n times k times log n) time and O(n times k) space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** sort by start day, memoized DP over (event index, remaining picks), binary search to jump to the next non-overlapping event.
- **Core Idea:** for each event, take the max of skipping it or taking it (adding its value and jumping past conflicting events, using up one pick).
- **Time:** exponential for the unmemoized brute force, O(n times k times log n) for the optimized approach.
- **Space:** O(n) recursion depth versus O(n times k) for the memo table.
- **Most Important Observation:** combining sorting, memoized DP, and binary search is necessary since each technique alone addresses only part of the problem's combined constraints.
- **Interview Difficulty:** a genuinely hard problem, testing the ability to combine multiple techniques into one cohesive solution.
- **One line memory trick:** sort, memoize dp(index, picks left), binary search the jump when taking an event.

---

# Practice in the code editor

## Problem

You are given an array of events where events[i] = [startDay_i, endDay_i, value_i]. The ith event starts at startDay_i and ends at endDay_i, and if you attend this event, you will receive a value of value_i. You are also given an integer k which represents the maximum number of events you can attend.

You can only attend one event at a time. If you choose to attend an event, you must attend the entire event. Note that the end day is inclusive: that is, you cannot attend two events where one of them starts and the other ends on the same day.

Return the maximum sum of values that you can receive by attending events.

Two events can both be attended only if one of them ends strictly before the other starts. You may attend fewer than k events, so the answer is at least the largest single value.

Input format: The first line contains two integers n and k, where n is the number of events. Each of the next n lines contains three integers startDay, endDay and value for one event.

Output format: Print a single integer, the maximum sum of values.

## Examples

**Example 1**

```
Input:  events = [[1,2,4],[3,4,3],[2,3,1]], k = 2
Output: 7
```

Choose the events [1,2,4] and [3,4,3] for a total value of 4 + 3 = 7. The event [2,3,1] overlaps both of them, since day 2 and day 3 are shared.
**Example 2**

```
Input:  events = [[1,1,1],[2,2,2],[3,3,3],[4,4,4]], k = 3
Output: 9
```

Although the events do not overlap, you can attend only 3 events. Pick the highest valued three: 2 + 3 + 4 = 9.

## Constraints

- `1 <= k <= events.length`
- `1 <= k * events.length <= 10^6`
- `1 <= startDay_i <= endDay_i <= 10^9`
- `1 <= value_i <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Sort events by start day.

</details>

<details><summary>Hint 2</summary>

Define dp(i, remaining): max of skipping event i, or taking it and jumping to the next valid index (binary search) with remaining-1 picks.

</details>

<details><summary>Hint 3</summary>

Memoize by (i, remaining) to avoid recomputation.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<vector<int>> events(n, vector<int>(3));
    for (int i = 0; i < n; i++) cin >> events[i][0] >> events[i][1] >> events[i][2];

    // Write your solution here.
    // Print the maximum total value.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        int[][] events = new int[n][3];
        for (int i = 0; i < n; i++) { events[i][0] = sc.nextInt(); events[i][1] = sc.nextInt(); events[i][2] = sc.nextInt(); }

        // Write your solution here.
        // Print the maximum total value.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    events = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the maximum total value.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const events = [];
for (let i = 0; i < n; i++) events.push(data[1 + i].split(/\s+/).map(Number));

// Write your solution here.
// Print the maximum total value.

```

## Sample test cases

**Test 1**

Input:

```
3 2
1 2 4
3 4 3
2 3 1
```

Expected output:

```
7
```

