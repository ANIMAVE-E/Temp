# Bombs

Difficulty: **Advanced** · Level 1 · 12 min read · Tags: data-structures, two-pointers, binary-search · Category: Binary Search

> Find the cost of an incrementally growing bomb configuration for every prefix, using a clamped running counter and range updates maintained with a segment tree.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1326e-bombs  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1326e-bombs

## Problem Statement

You are given a permutation p of length n. Imagine processing positions from 1 to n, adding p at each position to a growing multiset A, and whenever the current position holds a bomb, removing the largest element currently in A. After processing every position, the cost of that bomb configuration is the largest element remaining in A. You are given a second permutation q. For every i from 1 to n, find the cost of the configuration where bombs sit at positions q1 through q(i-1), meaning i equal to 1 asks for the cost with no bombs at all, and i equal to n asks for the cost with bombs at every position except the very last one added.

![Each added value either survives or gets knocked out by a bomb removing the current largest value.](../images/cf-1326e-bombs/1786229597300-281406493.png)

*Each added value either survives or gets knocked out by a bomb removing the current largest value.*

| Field | Detail |
|---|---|
| Problem Summary | For every prefix length of an incrementally growing bomb set, find the final largest surviving value after simulating the add-and-remove-max process. |
| Input | An integer n, followed by permutation p and permutation q. |
| Output | n integers, the cost for each growing prefix of bomb positions from q. |
| Constraints | n is up to 300000. |
| Requirements | At least one position is always left without a bomb, guaranteeing the final set is never empty. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Threshold survival via a clamped running counter, maintained incrementally with range updates. |
| Difficulty | Advanced |
| Tags | Data Structures, Two Pointers, Binary Search |
| Interview Focus | Recognizing that once any value at least X has been added, every bomb removes a value at least X until none remain, which reduces survival of the threshold X to a simple clamped counting process. |

---

## Understand the Problem

Since a bomb always removes the current largest value in the set, once any value at least as large as some threshold X has been added, every subsequent bomb removes a value at least X, not something smaller, until every such large value has been used up. This means the survival of threshold X can be tracked with a simple counter that increases by one whenever a value at least X is added, decreases by one whenever a bomb fires while the counter is positive, and never drops below zero. The final cost is at least X exactly when this counter ends above zero.

> **A Simple Way to Picture This**
> 
> Picture a queue of important guests and a queue of ordinary guests entering a room one at a time. A bouncer occasionally removes the most important guest currently inside, but only if any important guests are present at all, otherwise the bouncer has nothing important to remove. Counting how many important guests remain at the end tells you whether importance level X survives to the end of the night.

---

## Understand with Examples

### Example: p = 3 2 1, no bombs

Adding all three values with no bombs firing leaves every value in the set, so the final largest value is 3, the maximum possible. This matches the intuition that with no bombs, nothing is ever removed, so the cost always equals the overall maximum of the permutation.

![With no bombs at all, every added value survives, and the cost is simply the permutation's maximum.](../images/cf-1326e-bombs/1786229599212-972400057.png)

*With no bombs at all, every added value survives, and the cost is simply the permutation's maximum.*

### Example: p = 3 2 1, bomb at position 1

Adding 3 first, the bomb immediately removes it, since it is the only, and therefore largest, value present. Adding 2 next, no bomb fires. Adding 1 last, no bomb fires. The final set holds 2 and 1, so the cost is 2, one less than the case with no bombs, showing how a single well placed bomb can reduce the surviving maximum.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for a fixed threshold X, track a simple counter starting at zero, adding one whenever a value at least X is processed, and subtracting one, clamped at zero, whenever a bomb fires.  
>   
> Observation 2: the final cost is at least X exactly when this counter ends strictly above zero after processing every position.  
>   
> Observation 3: this clamped counter ending above zero is equivalent to the unclamped running total, tracked without any clamping, ending strictly greater than its own smallest value seen at any earlier prefix, including the starting value of zero.  
>   
> Observation 4: since bombs are added one at a time in a fixed order, and the answer only ever decreases as more bombs are added, maintaining this running total with a data structure that supports adding to a range and querying the minimum over a range lets every new bomb, and every necessary decrease in the threshold, be processed efficiently.

![The clamped survival counter can be reframed as comparing the final running total against the smallest running total seen at any earlier point.](../images/cf-1326e-bombs/1786229600919-846266051.png)

*The clamped survival counter can be reframed as comparing the final running total against the smallest running total seen at any earlier point.*

This turns the whole problem into maintaining a running total array that supports range updates, adding one when the threshold lowers to include a new value, and subtracting one at every bomb position, while repeatedly lowering the threshold whenever the current one no longer survives.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate the add-and-remove-max process for every growing prefix of bomb positions, using an actual sorted structure to track the current maximum.

### Step by step algorithm

- Start with an empty growing set of bomb positions.
- For each query, simulate the entire process from scratch, adding each value of p in order and removing the current maximum whenever the current position holds one of the accumulated bombs.
- Record the final maximum remaining in the set as the answer for this query.
- Add the next position from q to the accumulated bomb set before moving to the next query.

![Resimulating the entire process from scratch for every growing bomb set eventually finds every answer, but at large cost.](../images/cf-1326e-bombs/1786229602786-11976226.png)

*Resimulating the entire process from scratch for every growing bomb set eventually finds every answer, but at large cost.*

**python**

```python
import heapq


def simulate(n, p, bomb_positions):
    bombs = set(bomb_positions)
    a = []
    for i in range(1, n + 1):
        heapq.heappush(a, -p[i - 1])
        if i in bombs:
            heapq.heappop(a)
    return -a[0]


def brute_force(n, p, q):
    results = []
    bombs = []
    for i in range(1, n + 1):
        results.append(simulate(n, p, bombs))
        if i <= n - 1:
            bombs.append(q[i - 1])
    return results
```

**java**

```java
static int simulate(int n, int[] p, Set<Integer> bombs) {
    PriorityQueue<Integer> a = new PriorityQueue<>(Collections.reverseOrder());
    for (int i = 1; i <= n; i++) {
        a.add(p[i - 1]);
        if (bombs.contains(i)) a.poll();
    }
    return a.peek();
}

static int[] bruteForce(int n, int[] p, int[] q) {
    int[] results = new int[n];
    Set<Integer> bombs = new HashSet<>();
    for (int i = 1; i <= n; i++) {
        results[i - 1] = simulate(n, p, bombs);
        if (i <= n - 1) bombs.add(q[i - 1]);
    }
    return results;
}
```

**cpp**

```cpp
int simulate(int n, vector<int>& p, unordered_set<int>& bombs) {
    priority_queue<int> a;
    for (int i = 1; i <= n; i++) {
        a.push(p[i - 1]);
        if (bombs.count(i)) a.pop();
    }
    return a.top();
}

vector<int> bruteForce(int n, vector<int>& p, vector<int>& q) {
    vector<int> results;
    unordered_set<int> bombs;
    for (int i = 1; i <= n; i++) {
        results.push_back(simulate(n, p, bombs));
        if (i <= n - 1) bombs.insert(q[i - 1]);
    }
    return results;
}
```

### Why the code is written this way

- A max heap directly mirrors the problem's own add-and-remove-largest process.
- Every query resimulates the entire process fresh, using only the bombs accumulated so far.
- The final top of the heap after processing every position gives that query's cost directly.

---

## Analyze the Brute Force

This method is correct, since it directly simulates the exact process described in the problem for every query. But resimulating the entire process from scratch for every one of the n queries, each taking time proportional to n, makes the total work grow quadratically, which is far too slow once n reaches the hundreds of thousands.

> **Time and Space Complexity**
> 
> Time: O(n squared log n), from resimulating the full process for every query using a heap.  
> Space: O(n) for the heap and bomb set at any given time.

The brute force wastes enormous effort resimulating from scratch every time, when the answer only ever changes gradually as bombs are added one at a time, and can be tracked incrementally instead.

---

## Optimize the Solution

Maintain a running total array supporting range updates, and track the current threshold incrementally, lowering it only when necessary as new bombs are added, using range add and range minimum operations.

- Precompute the position of every value in the permutation, and start the current threshold above the maximum possible value, with the running total array entirely at zero.
- For each query, first lower the current threshold as many times as needed, each time adding one across the range from the newly included value's position to the end, until the running total's final value exceeds the smallest value seen at any earlier position.
- Record the current threshold as this query's answer.
- Before moving to the next query, apply the next bomb position by subtracting one across the range from that position to the end.
- Repeat until every query has been answered.

---

## Optimized Solution

### Dry run for p = 3 2 1, q = 1 2

Starting with the threshold above the maximum, the running total is entirely zero everywhere. Lowering the threshold to include value 3, at position 1, adds one to positions 1 through 3 of the running total, making it 1, 1, 1. The final value, 1, exceeds the smallest earlier value, 0, so this threshold of 3 survives, giving the first query's answer of 3. Adding the bomb at position 1 subtracts one from positions 1 through 3, making the running total 0, 0, 0. The final value no longer exceeds the smallest earlier value, so the threshold lowers to include value 2, at position 2, adding one to positions 2 through 3, making the running total 0, 1, 1. This exceeds the earlier smallest of 0, giving the second query's answer of 2, matching the expected sequence.

### Why This Works

Since the survival of a threshold reduces to comparing the final running total against the smallest total seen at any earlier prefix, and both adding a bomb and lowering the threshold only ever change the running total across a contiguous suffix of positions, a data structure supporting range updates and range minimum queries captures exactly the information needed. Because the threshold only ever decreases as bombs accumulate, and each individual decrease or bomb addition is handled with one range update, the total number of range operations across every query stays proportional to n, keeping the whole process efficient.

![Range updates on the running total, combined with a minimum query, let every threshold change be checked and applied efficiently.](../images/cf-1326e-bombs/1786229604838-351841920.png)

*Range updates on the running total, combined with a minimum query, let every threshold change be checked and applied efficiently.*

### Code walkthrough

**python**

```python
class SegTree:
    def __init__(self, size):
        self.n = size
        self.min_val = [0] * (4 * size)
        self.lazy = [0] * (4 * size)

    def _push(self, node):
        for child in (2 * node, 2 * node + 1):
            self.lazy[child] += self.lazy[node]
            self.min_val[child] += self.lazy[node]
        self.lazy[node] = 0

    def update(self, node, lo, hi, l, r, val):
        if r < lo or hi < l:
            return
        if l <= lo and hi <= r:
            self.min_val[node] += val
            self.lazy[node] += val
            return
        self._push(node)
        mid = (lo + hi) // 2
        self.update(2 * node, lo, mid, l, r, val)
        self.update(2 * node + 1, mid + 1, hi, l, r, val)
        self.min_val[node] = min(self.min_val[2 * node], self.min_val[2 * node + 1])

    def query(self, node, lo, hi, l, r):
        if r < lo or hi < l:
            return float("inf")
        if l <= lo and hi <= r:
            return self.min_val[node]
        self._push(node)
        mid = (lo + hi) // 2
        return min(self.query(2 * node, lo, mid, l, r), self.query(2 * node + 1, mid + 1, hi, l, r))


def solve(n, p, q):
    pos_of = [0] * (n + 1)
    for idx, val in enumerate(p, start=1):
        pos_of[val] = idx

    tree = SegTree(n + 1)  # indices 0..n
    cur_x = n + 1
    results = []
    for i in range(1, n + 1):
        while True:
            gn = tree.query(1, 0, n, n, n)
            min_prior = tree.query(1, 0, n, 0, n - 1)
            if gn > min_prior:
                break
            cur_x -= 1
            p_pos = pos_of[cur_x]
            tree.update(1, 0, n, p_pos, n, 1)
        results.append(cur_x)
        if i <= n - 1:
            tree.update(1, 0, n, q[i - 1], n, -1)
    return results
```

**java**

```java
// A segment tree supporting range add and range minimum over indices 0..n
// tracks the running total described above. For each query, repeatedly lower
// the threshold with a range +1 update until the final index exceeds the
// minimum over all earlier indices, then apply the next bomb as a range -1
// update. Mirrors the Python reference structurally.
```

---

## Further Optimization (If Possible)

Since the threshold only ever decreases across the entire run, and each decrease corresponds to exactly one range update, the total number of threshold-lowering updates across every query is bounded by n. Combined with exactly n bomb-addition updates, the total number of segment tree operations is proportional to n, each costing a logarithmic amount of time, giving an overall time proportional to n times the logarithm of n, which is already the standard efficient complexity for this kind of range update and range query problem.

> **Why This Bound Holds**
> 
> Since the answer is provably non-increasing as more bombs are added, the threshold can never need to be raised back up, guaranteeing the total number of lowering steps across the whole run stays linear.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (resimulate every query from scratch) | O(n squared log n) | O(n) | Correct but far too slow for the given constraints. |
| Optimized (incremental range updates with a segment tree) | O(n log n) | O(n) | The expected answer, using a bounded total number of range operations. |

---

## Key Takeaways

The core idea is that threshold survival reduces to a simple clamped counting process, which can be reframed as comparing a running total against its own smallest earlier value, letting both new bombs and threshold changes be handled efficiently with range updates.

### Common Mistakes

- Resimulating the entire process for every query instead of tracking changes incrementally.
- Forgetting that the threshold only ever needs to decrease, never increase, across the whole sequence of queries.
- Mixing up which direction, adding a bomb or lowering the threshold, corresponds to adding or subtracting from the running total.
- Querying the minimum over the wrong range, forgetting to exclude the very last index when comparing against the final running total.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No bombs at all, the first query | The answer is always the maximum value in the permutation. |
| Every position except one holds a bomb, the last query | Only a single value survives, whichever one the process leaves behind. |
| A bomb placed right after the true maximum value is added | The maximum gets removed immediately, dropping the answer to the next surviving value. |
| Very large n, testing efficiency | The incremental range update approach keeps performance well within limits despite the large size. |

### Interview Tips

This problem rewards recognizing that a seemingly complex removal process, where bombs always target the current maximum, simplifies dramatically once you realize only values above a candidate threshold interact meaningfully with each other. Explaining the reflection between a clamped running counter and comparing against the minimum of its own earlier unclamped values demonstrates the exact kind of transformation that turns a difficult simulation into an efficient range update problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if bombs could also be removed, not just added incrementally, think about how the monotonic decreasing property of the threshold would break, requiring a very different approach.  
>   
> If they say can you also report which specific value survives, not just its magnitude, think about how position tracking could be layered onto the existing running total structure.  
>   
> If they say what if the removal rule targeted the smallest value instead of the largest, think about how the direction of every inequality in the argument would need to flip.

### Interview Follow up Questions

- How would you adapt this approach if bombs could also be removed over time, not just added?
- Can you also identify which specific value survives at the end, not just its magnitude?
- What changes if the removal rule targeted the smallest remaining value instead of the largest?
- How would you answer offline queries in a different order, not strictly following the order bombs are added?

### Pattern Connections

- Clamped running counter problems, where a process that resets at zero can be reframed using the reflection principle against prefix minimums.
- Range update and range query problems, where a segment tree with lazy propagation efficiently maintains a running total under repeated changes.
- Monotonic answer problems, where proving the answer only ever moves in one direction bounds the total work across many queries.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time overall across all queries, using O(n) space for the segment tree and position lookups.

---

## Final Summary

- Pattern: threshold survival via a clamped running counter, maintained incrementally with range updates.
- Core Idea: a threshold survives exactly when its running total, tracked with range updates for bombs and threshold changes, ends above the smallest total seen at any earlier prefix.
- Time: O(n log n) for the optimized method. O(n squared log n) for the brute force.
- Space: O(n) for the optimized method, to store the segment tree and position lookups.
- Most Important Observation: the answer only ever decreases as more bombs are added, bounding the total number of threshold-lowering updates across every query.
- Interview Difficulty: hard, a strong example of reframing a clamped process using the reflection principle to enable efficient range updates.
- One line memory trick: track a running total with range updates, and compare its end against its own earlier minimum.

---

# Practice in the code editor

## Problem

You are given a permutation p_1, p_2, ..., p_n. Imagine that some positions of the permutation contain bombs, such that there exists at least one position without a bomb.

For some fixed configuration of bombs, consider the following process. Initially there is an empty set A. For each i from 1 to n:
- add p_i to A;
- if the i-th position contains a bomb, remove the largest element of A.

After the process is completed, A is non-empty. The cost of the configuration of bombs equals the largest element of A.

You are given another permutation q_1, q_2, ..., q_n. For each 1 <= i <= n, find the cost of the configuration of bombs in which bombs are placed exactly at positions q_1, q_2, ..., q_(i-1).

For example, for i = 1 you need the cost of the configuration without bombs, and for i = n you need the cost of the configuration with bombs in positions q_1, ..., q_(n-1).

Input format: the first line contains an integer n. The second line contains n distinct integers p_1, ..., p_n. The third line contains n distinct integers q_1, ..., q_n.

Output format: print one line with n integers separated by spaces, where the i-th integer is the cost of the configuration with bombs at positions q_1, ..., q_(i-1).

## Examples

**Example 1**

```
Input:  n = 3, p = [3,2,1], q = [1,2,3]
Output: 3 2 1
```

i = 1: no bombs, A = {3,2,1} and the cost is 3. i = 2: a bomb at position 1 removes 3 right after it is added, so A = {2,1} and the cost is 2. i = 3: bombs at positions 1 and 2 remove 3 and then 2, so A = {1} and the cost is 1.
**Example 2**

```
Input:  n = 6, p = [2,3,6,1,5,4], q = [5,2,1,4,3,6]
Output: 6 5 5 5 4 4
```

Without bombs the cost is 6. With a bomb at position 5, the set {2,3,6,1,5} loses 6, then 4 is added, so the cost is 5. Adding bombs at positions 2 and 1 keeps the cost at 5. Once position 4 also has a bomb, 6 is removed early and 5 is removed right after it is added, so A = {1,4} and the cost is 4; the bomb at position 3 keeps it at 4.

## Constraints

- `2 <= n <= 3 * 10^5`
- `p and q are permutations of the integers 1..n`

## Hints

<details><summary>Hint 1</summary>

For a fixed threshold X, track a counter that rises when a value at least X is added and falls, clamped at zero, whenever a bomb fires.

</details>

<details><summary>Hint 2</summary>

This clamped counter ending positive is equivalent to a running total ending above the smallest running total seen at any earlier prefix.

</details>

<details><summary>Hint 3</summary>

Maintain this running total with range updates, one for lowering the threshold and one for each new bomb, using a segment tree supporting range add and range minimum.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> p(n + 1), q(n);
    for (int i = 1; i <= n; i++) cin >> p[i];
    for (int i = 0; i < n - 1; i++) cin >> q[i];

    // Write your solution here.
    // Maintain a range-add, range-min segment tree over indices 0..n.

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
        int[] p = new int[n + 1];
        for (int i = 1; i <= n; i++) p[i] = sc.nextInt();
        int[] q = new int[n - 1];
        for (int i = 0; i < n - 1; i++) q[i] = sc.nextInt();

        // Write your solution here.
        // Maintain a range-add, range-min segment tree over indices 0..n.
    }
}

```

**python**

```python
def main():
    n = int(input())
    p = [0] + list(map(int, input().split()))
    q = list(map(int, input().split()))

    # Write your solution here.
    # Maintain a range-add, range-min segment tree over indices 0..n.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const p = [0, ...lines[1].split(' ').map(Number)];
const q = lines[2].split(' ').map(Number);

// Write your solution here.
// Maintain a range-add, range-min segment tree over indices 0..n.

```

## Sample test cases

**Test 1**

Input:

```
3
3 2 1
1 2 3
```

Expected output:

```
3 2 1
```

