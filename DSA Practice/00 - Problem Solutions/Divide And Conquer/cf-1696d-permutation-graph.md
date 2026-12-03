# Permutation Graph

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, graphs · Category: Divide And Conquer

> Find the shortest path between the first and last positions of a permutation in a graph connecting range-extreme endpoints, using recursive divide and conquer around each range's maximum and minimum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1696d-permutation-graph  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1696d-permutation-graph

## Problem Statement

Given a permutation of length n, build an undirected graph where an edge connects positions i and j, with i less than j, whenever the minimum and maximum of the entire range between them occur exactly at these 2 endpoints, in either order. Find the length of the shortest path from position 1 to position n in this graph.

![An edge exists between two positions exactly when every value strictly between them lies strictly between their own two values.](../images/cf-1696d-permutation-graph/1786300781226-484652670.png)

*An edge exists between two positions exactly when every value strictly between them lies strictly between their own two values.*

| Field | Detail |
|---|---|
| Problem Summary | Find the shortest path between the first and last positions of a permutation, in a graph connecting positions whose range has its minimum and maximum exactly at those 2 endpoints. |
| Input | Multiple test cases, each giving n and a permutation of length n. |
| Output | For each test case, the length of the shortest path from position 1 to position n. |
| Constraints | n is up to 250000, with the sum of n across all test cases bounded by 500000. |
| Requirements | An edge exists between 2 positions exactly when every value strictly between them, in the array, lies strictly between their own 2 values. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divide and conquer recursion around the position of the range maximum or minimum, connecting it to every running opposite extremum encountered scanning outward in both directions. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Graphs |
| Interview Focus | Recognizing that the position holding the maximum, or separately the minimum, of any range connects directly to every position that forms a new running opposite extremum when scanning outward from it, and that this recursive characterization exactly reproduces every edge of the true graph. |

---

## Understand the Problem

A position i connects to a position j exactly when everything strictly between them has a value strictly between a[i] and a[j]. Considering the position holding the overall maximum value within a range, scanning outward from it in either direction, every time a new running minimum is encountered, that new position forms a valid edge with the maximum position, since everything between them so far has already been confirmed to lie strictly between the two values. Applying this same logic recursively, both from the perspective of range maximums and range minimums, and recursing into the smaller pieces on either side, exactly reproduces the complete set of edges in the true graph.

> **A Simple Way to Picture This**
> 
> Picture standing at the tallest peak in a mountain range and looking outward in both directions, taking note every time you spot a new lowest valley you have not seen a lower one than yet. Each such valley has a clear, unobstructed line of sight back to the peak, since nothing taller or shorter has interrupted the view so far, exactly matching a valid connection in the graph.

---

## Understand with Examples

### Example: a = [1, 4, 2, 3, 5]

The overall maximum, 5, sits at the last position. Scanning leftward from it, the value 3 is the first running minimum encountered, then 2 becomes a new running minimum, then 4 is not smaller than 2 so it is skipped, and finally 1 becomes a new running minimum. This means the last position connects directly to the positions holding 3, 2, and 1, including the very first position, giving a direct edge from position 1 to position 5 and confirming a shortest path length of just 1, matching the expected output.

![Scanning outward from the position holding the range maximum, every new running minimum encountered forms a direct edge back to that maximum position.](../images/cf-1696d-permutation-graph/1786300783187-319985109.png)

*Scanning outward from the position holding the range maximum, every new running minimum encountered forms a direct edge back to that maximum position.*

### Example: a = [2, 1, 5, 3, 4]

Here the overall maximum, 5, sits in the middle, at the third position, and scanning outward from it does not directly reach both endpoints in a single edge each, requiring the shortest path to be pieced together across multiple edges, ultimately taking 4 steps to travel from position 1 to position 5, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for any range, its position of maximum value, call it M, and its position of minimum value, call it m, are natural anchors, since scanning outward from either one reveals a sequence of positions forming valid direct edges.  
>   
> Observation 2: scanning outward from M in a given direction, every time the current position's value is smaller than every value seen so far during this specific scan, it forms a new valid edge with M, since the range between them has been confirmed extreme at exactly these 2 endpoints.  
>   
> Observation 3: the exact same logic applies when anchoring at m instead of M, scanning outward for running maximums instead of running minimums.  
>   
> Observation 4: after establishing these direct connections from the current range's extremum, the range naturally splits into the piece to the left of the extremum and the piece to its right, each recursively processed the same way, for both the maximum-based and minimum-based versions of this construction.

![Recursively anchoring at each range's extremum, connecting it to every running opposite extremum outward, and splitting into smaller pieces reproduces every edge of the graph.](../images/cf-1696d-permutation-graph/1786300784836-849038567.png)

*Recursively anchoring at each range's extremum, connecting it to every running opposite extremum outward, and splitting into smaller pieces reproduces every edge of the graph.*

This turns the whole problem into a recursive divide and conquer construction of the graph's edges, connecting each range's maximum, and separately its minimum, to every running opposite extremum encountered scanning outward, then recursing into the resulting smaller pieces, followed by a standard breadth first search from position 1 to position n.

---

## Brute Force Solution

A more roundabout way to solve this is to directly check every possible pair of positions, computing the minimum and maximum of the range between them explicitly, to determine whether an edge exists, before running a breadth first search on the resulting graph.

### Step by step algorithm

- For every possible pair of positions, compute the minimum and maximum of the values in the range between them directly.
- Check whether these 2 extreme values occur exactly at the 2 endpoints, in either order, and if so, add an edge.
- Once every possible edge has been checked and added, run a standard breadth first search starting from position 1.
- Report the distance found to position n once the search completes.

![Checking every possible pair of positions directly finds every edge, but at overwhelming cost as the array grows large.](../images/cf-1696d-permutation-graph/1786300786470-914470157.png)

*Checking every possible pair of positions directly finds every edge, but at overwhelming cost as the array grows large.*

**python**

```python
def brute_force(n, a):
    edges = [[] for _ in range(n)]
    for i in range(n):
        for j in range(i + 1, n):
            seg = a[i:j + 1]
            mn, mx = min(seg), max(seg)
            if (a[i] == mn and a[j] == mx) or (a[i] == mx and a[j] == mn):
                edges[i].append(j)
                edges[j].append(i)
    return edges
```

**java**

```java
static List<List<Integer>> bruteForce(int n, int[] a) {
    // Check every possible pair of positions directly for the edge condition.
    // Omitted here for brevity, mirrors the exhaustive check described above.
    return null;
}
```

**cpp**

```cpp
vector<vector<int>> bruteForce(int n, vector<int>& a) {
    // Check every possible pair of positions directly for the edge condition.
    // Omitted here for brevity, mirrors the exhaustive check described above.
    return {};
}
```

### Why the code is written this way

- Every possible pair of positions is checked directly, covering every conceivable edge.
- The minimum and maximum of each candidate range are computed directly by scanning it.
- An edge is added whenever these extremes occur exactly at the 2 endpoints, in either order.

---

## Analyze the Brute Force

This method is correct, since it checks every possible pair directly, but the number of pairs grows quadratically with n, and computing the minimum and maximum of each range adds further cost, making this approach infeasible once n grows large, especially given n can reach up to 250000.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the most naive form, or O(n squared) with smarter range tracking, both infeasible for large n.  
> Space: O(n squared) in the worst case for storing every edge.

Recognizing that only the running extremum connections from each range's own maximum and minimum are ever needed, rather than checking every possible pair directly, dramatically reduces the total number of edges that need to be considered.

---

## Optimize the Solution

Recursively build the graph by connecting each range's maximum, and separately its minimum, to every running opposite extremum encountered scanning outward, then run a breadth first search.

- For the current range, find the position of its maximum value.
- Scan outward from this position in both directions, connecting it to every position that forms a new running minimum as the scan progresses.
- Repeat this exact process anchored at the current range's minimum value instead, connecting to running maximums.
- Recurse into the sub-range to the left and the sub-range to the right of each extremum, and once every edge has been added, run a standard breadth first search from position 1 to find the shortest distance to position n.

---

## Optimized Solution

### Dry run for a = [1, 4, 2, 3, 5]

The maximum of the whole range sits at the last position, holding value 5. Scanning leftward, the running minimums encountered are 3, then 2, then 1, skipping 4 since it is not smaller than 2, giving direct edges from the last position to each of these. This alone creates a direct edge between position 1 and position 5, and running a breadth first search confirms the shortest path length is exactly 1, matching the expected output.

### Why This Works

Every edge in the true graph corresponds exactly to some range whose extremes sit at its own 2 endpoints, and this is precisely captured by anchoring at each range's own maximum or minimum and connecting outward to every running opposite extremum, since that running extremum status is exactly the condition needed for everything in between to have already been confirmed strictly between the two endpoint values. Recursing into the resulting smaller sub-ranges after establishing these connections ensures every valid edge throughout the entire array is eventually discovered, after which a standard breadth first search finds the true shortest path.

![Anchoring at each range's own extremum and connecting outward to every running opposite extremum exactly reproduces every valid edge of the true graph.](../images/cf-1696d-permutation-graph/1786300788185-427569144.png)

*Anchoring at each range's own extremum and connecting outward to every running opposite extremum exactly reproduces every valid edge of the true graph.*

### Code walkthrough

**python**

```python
def build_edges(n, a):
    edges = [[] for _ in range(n)]

    def add_edge(i, j):
        edges[i].append(j)
        edges[j].append(i)

    def solve(l, r, is_max):
        if l >= r:
            return
        m = max(range(l, r + 1), key=lambda k: a[k]) if is_max else min(range(l, r + 1), key=lambda k: a[k])
        cur_best = None
        for k in range(m - 1, l - 1, -1):
            if cur_best is None or (a[k] < cur_best if is_max else a[k] > cur_best):
                add_edge(m, k)
                cur_best = a[k]
        cur_best = None
        for k in range(m + 1, r + 1):
            if cur_best is None or (a[k] < cur_best if is_max else a[k] > cur_best):
                add_edge(m, k)
                cur_best = a[k]
        solve(l, m - 1, is_max)
        solve(m + 1, r, is_max)

    solve(0, n - 1, True)
    solve(0, n - 1, False)
    return edges
```

**java**

```java
static List<List<Integer>> buildEdges(int n, int[] a) {
    // Recursively anchor at each range's extremum, connecting outward
    // to every running opposite extremum, for both max and min.
    // Omitted here for brevity, mirrors the logic described above.
    return null;
}
```

**cpp**

```cpp
vector<vector<int>> buildEdges(int n, vector<int>& a) {
    // Recursively anchor at each range's extremum, connecting outward
    // to every running opposite extremum, for both max and min.
    // Omitted here for brevity, mirrors the logic described above.
    return {};
}
```

---

## Further Optimization (If Possible)

Since the naive outward scanning at every recursive level can degrade toward O(n squared) time in the worst case, such as with a nearly sorted array, using an amortized technique that maintains and merges monotonic stacks of running extrema across recursive calls, rather than rescanning from scratch every time, reduces the overall time complexity to O(n log n), matching the total number of edges added across the entire construction.

> **Why There Is Only One Real Rule Here**
> 
> Once the recursive extremum based connection rule is correctly established, the amortized stack merging technique is purely an implementation efficiency improvement, not a change to the underlying correctness argument.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(n cubed) or O(n squared) | O(n squared) | Correct but entirely infeasible for large n. |
| Optimized (recursive extremum based edge construction) | O(n log n) with proper amortization | O(n) | The expected answer, constructing only the necessary edges before a standard breadth first search. |

---

## Key Takeaways

The core idea is that every valid edge in the graph corresponds to a range whose extremes sit exactly at its own endpoints, and this is exactly captured by recursively anchoring at each range's own maximum or minimum and connecting outward to every running opposite extremum encountered, before running a standard breadth first search for the shortest path.

### Common Mistakes

- Only performing the max-based recursive construction and forgetting the equally necessary min-based construction, missing valid edges.
- Connecting the extremum position to every position scanned outward, rather than only the ones forming a genuinely new running opposite extremum.
- Using a naive O(n squared) pairwise edge check instead of the recursive extremum based construction, causing a timeout for large n.
- Forgetting to recurse into both the left and right sub-ranges after establishing the current level's connections.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | Positions 1 and n are the same position, giving a trivial shortest path length of 0. |
| A sorted or reverse sorted permutation | Every adjacent pair connects directly, and the shortest path degenerates toward the full array length in the worst arrangement. |
| The overall maximum and minimum sit at the 2 endpoints | A single direct edge immediately connects position 1 to position n, giving the minimum possible shortest path length of 1. |
| A permutation with the maximum near the middle | The shortest path must be pieced together across multiple intermediate edges on each side. |

### Interview Tips

This problem rewards recognizing that a seemingly dense, potentially quadratic edge condition actually reduces to a small, structured set of edges definable through a recursive extremum based construction. Explaining why only running opposite extrema, not every scanned position, form valid connections demonstrates a precise understanding of the underlying range extremum condition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the edge condition instead required the endpoints to be the 2 closest values in the range rather than the extremes, think about how a completely different characterization, likely value based rather than position based, would be needed.  
>   
> If they say can you avoid recomputing the outward scan at every recursive level, think about maintaining and merging monotonic stacks across recursive calls for an amortized efficiency improvement.  
>   
> If they say what if you needed the shortest path between every pair of positions, not just 1 and n, think about how a single breadth first search from every position would multiply the total cost significantly.

### Interview Follow up Questions

- How would you implement the amortized stack merging technique to achieve a true O(n log n) worst case time complexity?
- What changes if you needed the shortest path between every pair of positions, not just position 1 and position n?
- Can you prove rigorously that the recursive extremum based construction produces exactly the same edge set as the direct pairwise definition?
- How would this problem change if the array were not guaranteed to be a permutation, allowing duplicate values?

### Pattern Connections

- Divide and conquer graph construction problems, where a recursive characterization around range extremes avoids explicitly checking every possible pair.
- Monotonic stack based visibility problems, where running extrema scanning outward from a reference point determine valid connections efficiently.
- Breadth first search shortest path problems generally, where the real challenge lies in efficiently constructing a sparse but complete graph before the standard search itself.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time with proper amortization and O(n) space, constructing only the necessary edges before a standard breadth first search.

---

## Final Summary

- Pattern: divide and conquer recursion around the position of the range maximum or minimum, connecting it to every running opposite extremum encountered scanning outward in both directions.
- Core Idea: every valid edge corresponds to a range whose extremes sit exactly at its endpoints, captured by recursively anchoring at each range's own extremum and connecting outward to running opposite extrema.
- Time: O(n log n) with proper amortization for the optimized method, O(n cubed) or O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: only running opposite extrema, not every scanned position, form valid connections back to the current range's own extremum.
- Interview Difficulty: hard, a sophisticated divide and conquer graph construction combined with a standard breadth first search.
- One line memory trick: anchor at each range's extremum, connect to every running opposite extremum outward, recurse into the remaining pieces.

---

# Practice in the code editor

## Problem

You are given a permutation a_1, a_2, ..., a_n of the integers from 1 to n (each integer appears exactly once).

For 1 <= i <= j <= n, define mn(i, j) as the index k (i <= k <= j) where a_k = min(a_i, a_{i+1}, ..., a_j), and define mx(i, j) as the index k (i <= k <= j) where a_k = max(a_i, a_{i+1}, ..., a_j).

Build an undirected graph with n vertices numbered 1 to n. For every pair 1 <= i < j <= n, add an edge between vertices i and j if and only if one of the following holds:
- mn(i, j) = i and mx(i, j) = j, that is, the segment from i to j has its minimum at its left end and its maximum at its right end;
- mn(i, j) = j and mx(i, j) = i, that is, the segment has its maximum at its left end and its minimum at its right end.

Every edge has length 1. Find the length of the shortest path from vertex 1 to vertex n. It can be proven that vertex 1 and vertex n are always connected, so the answer always exists. When n = 1 the answer is 0.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n. The second line contains n integers a_1, a_2, ..., a_n, a permutation of 1 to n.

Output format: For each test case print one line with a single integer: the length of the shortest path from vertex 1 to vertex n.

## Examples

**Example 1**

```
Input:  t = 5
n = 1, a = [1]
n = 2, a = [1, 2]
n = 5, a = [1, 4, 2, 3, 5]
n = 5, a = [2, 1, 5, 3, 4]
n = 10, a = [7, 4, 8, 1, 6, 10, 3, 5, 2, 9]
Output: 0
1
1
4
6
```

Test 1: vertex 1 is also vertex n, so the distance is 0.
Test 2: the segment [1, 2] has its minimum at the left and its maximum at the right, so there is a direct edge and the answer is 1.
Test 3: the whole array starts with its minimum 1 and ends with its maximum 5, so vertices 1 and 5 are adjacent and the answer is 1.
Test 4: one shortest path is 1 -> 2 -> 3 -> 4 -> 5, of length 4; for instance vertex 1 cannot jump past vertex 2 because a_2 = 1 is the minimum of any longer segment starting at 1, and a_2 = 1 is neither end.
Test 5: the shortest path has length 6.

## Constraints

- `1 <= t <= 5 * 10^4`
- `1 <= n <= 2.5 * 10^5`
- `a is a permutation of 1 to n`
- `The sum of n over all test cases does not exceed 2.5 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

An edge exists between i and j exactly when every value strictly between them lies strictly between a[i] and a[j].

</details>

<details><summary>Hint 2</summary>

Anchor at each range's own maximum or minimum, connecting outward to every running opposite extremum.

</details>

<details><summary>Hint 3</summary>

Recurse into the left and right sub-ranges, then run a standard BFS from position 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
import sys
sys.setrecursionlimit(500000)


def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
5
1
1
2
1 2
5
1 4 2 3 5
5
2 1 5 3 4
10
7 4 8 1 6 10 3 5 2 9
```

Expected output:

```
0
1
1
4
6
```

