# Bessie's Birthday Cake (Hard Version)

Difficulty: **Advanced** · Level 1 · 12 min read · Tags: geometry, greedy, math · Category: Geometry

> Maximize the number of triangular pieces from a polygon using chosen and additionally selected vertices, using gap based decomposition and a greedy bonus completion strategy.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1942c2-bessies-birthday-cake-hard-version  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1942c2-bessies-birthday-cake-hard-version

## Problem Statement

A regular polygon with a given number of sides has already had some of its vertices chosen as usable endpoints for non-crossing diagonals. Up to a given additional number of other vertices may also be chosen. Using diagonals connecting only chosen vertices, find the maximum possible number of triangular pieces the polygon can be divided into, where other non-triangular pieces are allowed to remain uncounted.

![Every triangular piece must have all 3 of its corners resting on vertices that were either originally chosen or additionally selected.](../images/cf-1942c2-bessies-birthday-cake-hard-version/1786316177599-870511726.png)

*Every triangular piece must have all 3 of its corners resting on vertices that were either originally chosen or additionally selected.*

| Field | Detail |
|---|---|
| Problem Summary | Maximize the number of triangular pieces obtainable from a polygon using diagonals between chosen vertices, allowing a limited number of extra vertices to also be chosen. |
| Input | The polygon's side count, the already chosen vertices, and the maximum number of additional vertices allowed. |
| Output | A single integer, the maximum achievable number of triangular pieces. |
| Constraints | Polygon size up to 1e9, up to 2e5 already chosen vertices per test case, with the additional vertex budget bounded by the remaining unchosen vertices. |
| Requirements | Only chosen or additionally selected vertices may serve as diagonal endpoints, and only fully triangular resulting pieces are counted toward the answer. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Gap based decomposition around the already chosen vertices, combined with a greedy budget allocation that prioritizes cheaply completing small even length gaps for a bonus triangle, while spending remaining budget uniformly across all gaps at a constant rate. |
| Difficulty | Advanced |
| Tags | Geometry, Greedy, Math |
| Interview Focus | Recognizing that connecting every pair of originally chosen vertices, treating them as their own smaller polygon, gives a fixed base triangle count, that the boundary arcs between consecutive chosen vertices offer additional free or purchasable triangles depending on their length, and that a length exactly 2 gap always yields 1 completely free triangle while longer gaps require a specific number of purchased vertices to fully unlock their maximum triangle potential, with even length gaps offering a small efficiency bonus over odd length gaps. |

---

## Understand the Problem

Sorting the originally chosen vertices around the polygon's boundary splits it into several arcs, or gaps, each bounded by 2 consecutive chosen vertices. Treating all chosen vertices as forming their own smaller convex polygon and fully triangulating it directly contributes a fixed base number of triangles. Separately, each individual gap, considered as its own small region bounded by its 2 endpoint vertices and the original polygon edges connecting them, can contribute additional triangles depending on how many of its interior vertices are also selected. A gap of length exactly 2, meaning exactly 1 interior vertex sits between its 2 endpoints, always yields exactly 1 completely free triangle, since that interior vertex naturally forms a triangle corner through the polygon's own physical edges, without needing to be separately selected at all. Longer gaps require a specific number of interior vertices to be purchased using the additional vertex budget in order to fully unlock their own maximum possible triangle contribution.

> **A Simple Way to Picture This**
> 
> Picture treating the chosen vertices as forming their own smaller polygon inside the larger cake, immediately giving some free slices. Then look at each leftover arc between neighboring chosen vertices individually, some arcs are already thin enough to give another free slice automatically, while wider arcs need a calculated number of extra chosen points to be carved into as many additional slices as possible.

---

## Understand with Examples

### Example: n equals 7, chosen vertices 3, 4, and 6, extra budget of 1

Sorting the chosen vertices gives arcs of length 1 between 3 and 4, length 2 between 4 and 6, and length 4 wrapping from 6 back around to 3. The base contribution from treating the 3 chosen vertices as their own triangle is 1. The length 2 arc yields 1 completely free triangle. The length 4 arc, being even, needs exactly 1 additional purchased vertex to fully unlock its maximum contribution of 3 triangles. Spending the entire budget of 1 there gives a total of 1 plus 1 plus 3, which equals 5, matching the expected answer.

![A length 2 gap always gives a free triangle, while a length 4 gap needs exactly 1 purchased vertex to unlock its full 3 triangle potential.](../images/cf-1942c2-bessies-birthday-cake-hard-version/1786316179634-668280318.png)

*A length 2 gap always gives a free triangle, while a length 4 gap needs exactly 1 purchased vertex to unlock its full 3 triangle potential.*

### Example: n equals 4, chosen vertices 1 and 3, extra budget of 2

Sorting the chosen vertices gives 2 arcs, each of length 2, between vertex 1 and vertex 3 going both ways around the small square. The base contribution from the 2 chosen vertices alone is 0, since only 2 points cannot form a triangle by themselves. Each length 2 arc yields 1 free triangle, contributing 2 total, without needing to spend any of the available budget at all, matching the expected answer of 2.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: fully triangulating the smaller polygon formed by just the originally chosen vertices always contributes exactly their count minus 2 triangles, regardless of how the additional budget is spent elsewhere.  
>   
> Observation 2: a gap of length exactly 2 always yields 1 free triangle immediately, since its single interior vertex naturally becomes a triangle corner through the polygon's own existing edges.  
>   
> Observation 3: a gap of length L greater than 2 needs a specific threshold number of purchased interior vertices to fully unlock its maximum possible contribution of exactly L minus 1 triangles, achieved by splitting the gap as evenly as possible into pieces of length 2.  
>   
> Observation 4: an odd length gap earns a uniform rate of exactly 2 triangles for every purchased vertex up to its own threshold, while an even length gap earns that same uniform rate for every purchased vertex except its very last one, which delivers a bonus of 3 instead of 2 when it completes the gap's full potential.  
>   
> Observation 5: since every purchased vertex is worth at least 2 triangles no matter where it is spent, and only fully completing an even length gap unlocks an extra bonus triangle, the optimal strategy prioritizes completing the cheapest, meaning smallest, even length gaps first to collect as many bonus triangles as the available budget allows, then spends any remaining budget uniformly across whatever capacity remains.

![Prioritizing the completion of the cheapest even length gaps first maximizes the number of bonus triangles collected before spending any remaining budget uniformly elsewhere.](../images/cf-1942c2-bessies-birthday-cake-hard-version/1786316181160-748917859.png)

*Prioritizing the completion of the cheapest even length gaps first maximizes the number of bonus triangles collected before spending any remaining budget uniformly elsewhere.*

This turns the problem into computing the base triangle count, tallying free triangles from length 2 gaps, then greedily completing the cheapest even length gaps for their bonus before spending whatever budget remains at a flat uniform rate.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of distributing the available extra vertex budget across every gap, computing the exact maximum triangle contribution for each specific distribution using a full search, and keeping track of the best total found.

### Step by step algorithm

- Identify every gap between consecutive chosen vertices and its length.
- For every possible way of splitting the total extra vertex budget among the gaps, compute each gap's exact maximum triangle contribution for its assigned share of the budget.
- Sum the base contribution and every gap's contribution for this particular distribution.
- Track the highest total found across every possible distribution.

![Trying every possible way of distributing the extra vertex budget across every gap works correctly but grows explosively slow as the number of gaps and the size of the budget increase.](../images/cf-1942c2-bessies-birthday-cake-hard-version/1786316182801-591107145.png)

*Trying every possible way of distributing the extra vertex budget across every gap works correctly but grows explosively slow as the number of gaps and the size of the budget increase.*

**python**

```python
def gap_contribution(L, j):
    # maximum triangles from a gap of length L using j purchased vertices
    if L <= 1:
        return 0
    parts = j + 1
    if parts > L:
        return None
    twos = min(parts, L // 2)
    if L - 2 * twos < parts - twos:
        twos -= 1
    return twos + j

def brute_force(gaps, y):
    from functools import lru_cache
    n_gaps = len(gaps)

    @lru_cache(maxsize=None)
    def solve(idx, budget):
        if idx == n_gaps:
            return 0
        best = 0
        L = gaps[idx]
        maxj = max(0, L - 1)
        for j in range(0, min(maxj, budget) + 1):
            c = gap_contribution(L, j)
            if c is not None:
                best = max(best, c + solve(idx + 1, budget - j))
        return best

    return solve(0, y)
```

**java**

```java
static int bruteForce(int[] gaps, int y) {
    // Try every possible way of distributing the budget across
    // every gap using recursive search, tracking the best total.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& gaps, int y) {
    // Try every possible way of distributing the budget across
    // every gap using recursive search, tracking the best total.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Every gap's contribution for a given number of purchased vertices is computed directly using the optimal splitting formula.
- Every possible way of distributing the total budget across the gaps is explored recursively.
- The best total found across every distribution is tracked and returned as the final answer.

---

## Analyze the Brute Force

This method is correct, but exploring every possible way of distributing the budget across many gaps leads to a running time that grows explosively with both the number of gaps and the size of the budget, becoming completely impractical given this problem's limits of up to 2e5 chosen vertices and a budget as large as the polygon itself.

> **Time and Space Complexity**
> 
> Time: exponential in the number of gaps and the budget size in the worst case.  
> Space: O(gap count times budget size) if memoized, still far too large for the given constraints.

Since every purchased vertex is worth a uniform baseline value regardless of where it is spent, with only a small bonus available from fully completing even length gaps, there is no need to explore every possible distribution explicitly.

---

## Optimize the Solution

Compute the fixed base triangle count from the chosen vertices, tally free triangles from every length 2 gap, then greedily complete the cheapest even length gaps first to collect their bonus, and finally spend any remaining budget uniformly across all remaining gap capacity.

- Sort the chosen vertices and compute the length of every gap between consecutive vertices around the polygon.
- Add the base contribution, the count of chosen vertices minus 2, and 1 free triangle for every gap of length exactly 2.
- For every remaining gap of length greater than 2, compute its purchase threshold, and separately collect the threshold values for even length gaps and odd length gaps.
- Sort the even length gap thresholds ascending, greedily complete as many as the budget allows starting from the cheapest, then spend any remaining budget uniformly at a rate of 2 triangles per purchased vertex across all remaining gap capacity.

---

## Optimized Solution

### Dry run for n equals 8, chosen vertices 1, 6, 2, 5, extra budget of 2

Sorting the chosen vertices gives 1, 2, 5, 6, with gaps of length 1, 3, 1, and 3. The base contribution is 4 minus 2, which equals 2. Neither gap has length exactly 2, so no free triangles are collected. Both length 3 gaps are odd, each needing 1 purchased vertex for their full 2 triangle contribution. Spending the entire budget of 2 across both gaps gives 2 plus 2, which equals 4 more triangles. Adding this to the base gives 2 plus 4, which equals 6, matching the expected answer exactly.

### Why This Works

Since every purchased vertex contributes exactly 2 triangles up to its own gap's threshold, regardless of which gap it is spent in, the total contribution from spending any given number of vertices is always at least twice that number. The only exception is the very last vertex needed to fully complete an even length gap, which contributes an extra bonus triangle by converting a leftover non triangular remainder into 2 fully triangular pieces at once. Since this bonus is a fixed size regardless of the gap's overall length, prioritizing the cheapest even length gaps first always maximizes the number of such bonuses collected within the available budget, and any leftover budget can then be spent freely at the uniform baseline rate wherever capacity remains.

![Every purchased vertex is worth a uniform baseline value, with only the specific vertex that fully completes an even length gap unlocking an additional bonus triangle.](../images/cf-1942c2-bessies-birthday-cake-hard-version/1786316184349-202272953.png)

*Every purchased vertex is worth a uniform baseline value, with only the specific vertex that fully completes an even length gap unlocking an additional bonus triangle.*

### Code walkthrough

**python**

```python
def solve(n, chosen, y):
    chosen = sorted(chosen)
    x = len(chosen)
    gaps = []
    for i in range(x):
        a, b = chosen[i], chosen[(i + 1) % x]
        gaps.append((b - a) if i < x - 1 else (n - a + b))

    total = x - 2
    even_thresholds, odd_thresholds = [], []
    for L in gaps:
        if L == 2:
            total += 1
        elif L > 2:
            if L % 2 == 0:
                even_thresholds.append((L - 2) // 2)
            else:
                odd_thresholds.append((L - 1) // 2)

    even_thresholds.sort()
    remaining_capacity = sum(odd_thresholds)
    budget = y
    used = 0
    for thr in even_thresholds:
        if budget >= thr:
            total += 2 * thr + 1
            budget -= thr
            used += 1
        else:
            break
    remaining_capacity += sum(even_thresholds[used:])
    total += 2 * min(budget, remaining_capacity)
    return total
```

**java**

```java
static long solve(long n, int[] chosen, long y) {
    Arrays.sort(chosen);
    int x = chosen.length;
    long[] gaps = new long[x];
    for (int i = 0; i < x; i++) {
        long a = chosen[i], b = chosen[(i + 1) % x];
        gaps[i] = (i < x - 1) ? (b - a) : (n - a + b);
    }

    long total = x - 2;
    List<Long> evenT = new ArrayList<>(), oddT = new ArrayList<>();
    for (long L : gaps) {
        if (L == 2) total++;
        else if (L > 2) {
            if (L % 2 == 0) evenT.add((L - 2) / 2);
            else oddT.add((L - 1) / 2);
        }
    }
    Collections.sort(evenT);
    long remaining = 0;
    for (long t : oddT) remaining += t;
    long budget = y;
    int used = 0;
    for (long thr : evenT) {
        if (budget >= thr) {
            total += 2 * thr + 1;
            budget -= thr;
            used++;
        } else break;
    }
    for (int i = used; i < evenT.size(); i++) remaining += evenT.get(i);
    total += 2 * Math.min(budget, remaining);
    return total;
}
```

**cpp**

```cpp
long long solve(long long n, vector<long long> chosen, long long y) {
    sort(chosen.begin(), chosen.end());
    int x = chosen.size();
    vector<long long> gaps(x);
    for (int i = 0; i < x; i++) {
        long long a = chosen[i], b = chosen[(i + 1) % x];
        gaps[i] = (i < x - 1) ? (b - a) : (n - a + b);
    }

    long long total = x - 2;
    vector<long long> evenT, oddT;
    for (long long L : gaps) {
        if (L == 2) total++;
        else if (L > 2) {
            if (L % 2 == 0) evenT.push_back((L - 2) / 2);
            else oddT.push_back((L - 1) / 2);
        }
    }
    sort(evenT.begin(), evenT.end());
    long long remaining = 0;
    for (long long t : oddT) remaining += t;
    long long budget = y;
    int used = 0;
    for (long long thr : evenT) {
        if (budget >= thr) {
            total += 2 * thr + 1;
            budget -= thr;
            used++;
        } else break;
    }
    for (int i = used; i < (int)evenT.size(); i++) remaining += evenT[i];
    total += 2 * min(budget, remaining);
    return total;
}
```

---

## Further Optimization (If Possible)

Since sorting the chosen vertices and the even length gap thresholds dominates the running time, and every remaining step performs only a single linear pass, this approach already runs in time proportional to the number of chosen vertices times its logarithm, matching the theoretical lower bound since the gaps must be sorted to enable the greedy completion order.

> **Why There Is Only One Real Rule Here**
> 
> Once every gap's threshold and parity are correctly classified, greedily completing the cheapest even length gaps before spending any leftover budget uniformly is already the simplest and fastest possible way to reach the exact optimal total.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every budget distribution across gaps) | Exponential in gap count and budget size | O(gap count times budget) | Correct but completely impractical given the problem's constraints. |
| Optimized (greedy cheapest even gap completion) | O(chosen vertex count log chosen vertex count) | O(chosen vertex count) | The expected answer, exploiting the uniform baseline value and small even gap bonus. |

---

## Key Takeaways

The core idea is that every purchased vertex contributes a uniform baseline number of triangles regardless of placement, with only the vertex that fully completes an even length gap unlocking an additional bonus, making it optimal to greedily complete the cheapest even length gaps first before spending any remaining budget uniformly.

### Common Mistakes

- Forgetting that a gap of length exactly 2 yields a completely free triangle without needing to spend any budget on it at all.
- Applying a uniform per point rate everywhere without recognizing the extra bonus available specifically from fully completing an even length gap.
- Prioritizing even length gaps in the wrong order, completing expensive ones before cheap ones and missing out on additional bonus triangles.
- Forgetting to account for leftover budget capacity from gaps that could not be fully completed when spending the remaining budget uniformly.

### Edge Cases

| Case | Detail |
|---|---|
| No additional budget available at all | Correctly handled by only counting the base contribution and any free triangles from length 2 gaps. |
| Every gap already has length exactly 1 | Correctly contributes nothing beyond the base, since no vertices are available to add or free triangles to collect. |
| A budget large enough to fully complete every gap | Correctly handled, since the greedy process naturally exhausts every gap's threshold and any leftover simply has no further capacity to spend. |
| Only 2 chosen vertices, giving a base contribution of 0 | Correctly handled, since the base formula naturally accounts for this without requiring any special case. |

### Interview Tips

This problem rewards recognizing that decomposing the polygon into a fixed base plus independent gap contributions turns a complex combinatorial optimization into a much simpler greedy budget allocation. Clearly explaining why every purchased vertex has a uniform baseline value, with only a small distinguishing bonus for fully completing even length gaps, demonstrates a rigorous understanding of the underlying structure rather than a guessed heuristic.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if non-triangular pieces also had partial value, think about how the clean greedy prioritization based purely on triangle count would need to be reformulated to account for the additional partial value.  
>   
> If they say can you prove the uniform baseline rate claim rigorously, think about how splitting any gap as evenly as possible into length 2 segments always achieves the maximum triangle count for a given number of purchased vertices.  
>   
> If they say what if the additional vertex budget were shared across multiple separate polygons, think about how the same greedy completion strategy would need to be applied independently within each polygon before comparing opportunities across all of them together.

### Interview Follow up Questions

- Can you rigorously prove why splitting a gap as evenly as possible into length 2 segments maximizes its triangle contribution?
- Why does only the very last vertex needed to complete an even length gap earn a bonus, rather than every vertex in that gap?
- How would this approach change if non-triangular pieces also contributed partial value toward the answer?
- What would you do if the additional vertex budget needed to be shared across several separate polygons at once?

### Pattern Connections

- Gap based decomposition around fixed anchor points, a recurring technique whenever a circular or linear structure is split into independent segments by pre-selected markers.
- Greedy completion of cheapest bonus generating units first, a broadly reusable strategy whenever a fixed per unit bonus makes completing more, smaller units preferable to completing fewer, larger ones.
- Uniform baseline rate with a special final unit bonus, a pattern that recurs whenever a resource's value only jumps at specific completion thresholds rather than scaling smoothly throughout.

> **Complexity Summary**
> 
> The optimized method runs in O(chosen vertex count log chosen vertex count) time from sorting, with O(chosen vertex count) additional space for the gap classifications.

---

## Final Summary

- Pattern: gap based decomposition combined with a greedy cheapest even gap completion strategy for bonus triangles.
- Core Idea: every purchased vertex earns a uniform baseline value, with an extra bonus only for the vertex that fully completes an even length gap.
- Time: O(chosen vertex count log chosen vertex count) for the optimized greedy method, compared to an exponential brute force budget distribution search.
- Space: O(chosen vertex count) for storing and classifying the gap thresholds.
- Most Important Observation: prioritizing the cheapest even length gaps for full completion always maximizes the number of bonus triangles collected within a limited budget.
- Interview Difficulty: advanced, combining a geometric decomposition insight with a nontrivial greedy budget allocation proof.
- One line memory trick: base triangles plus free length 2 gaps plus greedily completed cheap even gaps plus uniform spending on whatever budget remains.

---

# Practice in the code editor

## Problem

This is the hard version of the problem. The only difference from the easy version is that here y can be greater than 0.

Bessie received a birthday cake shaped like a regular polygon with n sides. The vertices of the cake are numbered from 1 to n clockwise. You and Bessie are going to choose some of these vertices and cut non-intersecting diagonals into the cake, where both endpoints of every diagonal must be chosen vertices.

Bessie only wants to give out pieces of cake that are triangles. The size of the pieces does not matter, and the cake does not have to be cut completely into triangles: pieces that are not triangles are allowed but are not counted.

Bessie has already chosen x of the vertices. You may choose at most y other vertices in addition. Then the diagonals are cut optimally. Find the maximum number of triangular pieces of cake Bessie can give out.

Input format: The first line contains an integer t, the number of test cases. The first line of each test case contains three integers n, x and y: the number of sides of the polygon, the number of vertices Bessie has chosen, and the maximum number of extra vertices you may choose. The second line contains x distinct integers from 1 to n, the vertices Bessie has chosen, in any order.

Output format: For each test case print one line with a single integer, the maximum number of triangular pieces.

## Examples

**Example 1**

```
Input:  t = 3
n = 8, x = 4, y = 2, chosen = [1, 6, 2, 5]
n = 7, x = 3, y = 1, chosen = [6, 4, 3]
n = 4, x = 2, y = 2, chosen = [1, 3]
Output: 6
5
2
```

Test 1: the chosen vertices are 1, 2, 5 and 6. Adding vertices 3 and 8 gives the chosen set {1, 2, 3, 5, 6, 8}. Cutting the hexagon 1, 2, 3, 5, 6, 8 into 4 triangles, plus the triangles 3, 4, 5 and 6, 7, 8 that are cut off by the diagonals 3-5 and 6-8, gives 6 triangular pieces.
Test 3: the diagonal between the chosen vertices 1 and 3 already cuts the square into 2 triangles, and a square can never give more than 2 triangular pieces, so the answer is 2.

## Constraints

- `1 <= t <= 10^4`
- `4 <= n <= 10^9`
- `2 <= x <= min(n, 2 * 10^5)`
- `0 <= y <= n - x`
- `The chosen vertices are distinct integers from 1 to n`
- `The sum of x over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Sort the chosen vertices and compute the gap length between each consecutive pair.

</details>

<details><summary>Hint 2</summary>

A gap of length 2 gives a free triangle; longer gaps need purchased vertices to reach their full potential.

</details>

<details><summary>Hint 3</summary>

Even length gaps give a bonus triangle only when fully completed; prioritize the cheapest ones first.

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
        long long n, x, y;
        cin >> n >> x >> y;
        vector<long long> chosen(x);
        for (auto &v : chosen) cin >> v;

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
            long n = sc.nextLong(), x = sc.nextLong(), y = sc.nextLong();
            int[] chosen = new int[(int) x];
            for (int i = 0; i < x; i++) chosen[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, x, y = map(int, input().split())
        chosen = list(map(int, input().split()))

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
  const [n, x, y] = lines[idx++].split(' ').map(Number);
  const chosen = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
3
8 4 2
1 6 2 5
7 3 1
6 4 3
4 2 2
1 3
```

Expected output:

```
6
5
2
```

