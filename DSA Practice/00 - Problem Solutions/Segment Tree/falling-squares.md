# Falling Squares

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: segment-tree, intervals · Category: Segment Tree

> Brute force to optimized: a coordinate-range grid simulation versus direct interval overlap checks against the small number of previously-dropped squares.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/falling-squares  
Code editor: https://algorithmxlr8.io/solve-dsa/falling-squares

## 1. Problem Statement

**Problem Summary:** Squares are dropped one at a time onto the X-axis, each described by [left, sideLength]. A dropped square falls until it lands on the X-axis or on top of another square, stacking on whichever previously-dropped square (or the ground) is directly beneath any part of it, at the height of the tallest such support. Return, after each square is dropped, the height of the tallest stack so far.

![](../images/falling-squares/1785408810898-565334225.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | positions, a list of [left, sideLength] pairs, dropped in order |
| Output | The tallest stack height after each square is dropped |
| Goal | Compute each landing height without simulating individual unit positions on a huge coordinate range |
| Constraints | 1 <= positions.length <= 1000; 1 <= left, sideLength <= 10^8 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A new square lands on top of whichever earlier square it OVERLAPS with the greatest height | Check overlap directly against every previously-dropped square |
| Coordinates can be up to 10^8, far too large for a grid simulation | Work with intervals directly, not individual coordinate positions |

---

## 3. Understand the Problem

Simulate dropping squares one at a time: each new square's landing height is the tallest height among all previously-dropped squares (or the ground) that it horizontally overlaps, plus its own side length. After each drop, report the tallest stack seen so far.

> **Analogy: Stacking Boxes of Different Widths on an Uneven Floor**
> 
> Picture dropping boxes of varying widths onto a floor, one at a time, where each new box lands on top of whichever earlier boxes it overlaps horizontally, resting at the height of the tallest one beneath it, exactly like real stacking with gravity.

![](../images/falling-squares/1785408813239-903230013.png)

*A new square lands on top of the tallest previously-dropped square it overlaps*

---

## 4. Understand with Examples

### Example: positions = [[1,2],[2,3],[6,1]]

The first square [1,2] lands on the ground at height 2; the second [2,3] overlaps it and lands at height 2+3=5; the third [6,1] does not overlap either, landing at height 1 (but the tallest overall stays 5). Result: [2, 5, 5].

---

## 5. How Should We Think?

Before simulating individual unit positions along the x-axis, notice that with only up to 1000 squares (even though coordinates can be huge), checking each new square against every previous one directly is entirely feasible.

> 💡 **Building the Intuition**
> 
> Observation 1: A new square's landing height depends only on the tallest PREVIOUSLY DROPPED square it overlaps horizontally, not on every individual unit position beneath it.  
>   
> Observation 2: Two intervals [l1, r1) and [l2, r2) overlap exactly when l1 is less than r2 AND l2 is less than r1, a simple, direct check.  
>   
> Observation 3: Checking a new square against every one of the at most 1000 previously-dropped squares directly, taking the maximum height among overlapping ones, gives the correct landing height.  
>   
> Observation 4: Since squares.length is capped at 1000, this pairwise check costs at most about a million operations total, entirely practical, regardless of how large the coordinate values themselves are.

This leads to checking each new square's overlap directly against every previously-dropped square, computing its landing height from the tallest overlapping one, and tracking the running maximum height.

---

## 6. Brute Force Solution

Simulate the x-axis as a fine grid of individual unit positions, updating the height at every position covered by each dropped square.

### Step by step algorithm

- Maintain a height value for every unit position along the x-axis.
- For each dropped square, find the maximum height among the positions it covers, set every covered position to that height plus the side length, and record the new overall maximum.

**python**

```python
def falling_squares(positions):
    # Impractical for coordinates up to 10^8; shown to illustrate the brute-force IDEA
    # on a small coordinate range only.
    min_x = min(p[0] for p in positions)
    max_x = max(p[0] + p[1] for p in positions)
    heights = [0] * (max_x - min_x)
    result = []
    overall_max = 0
    for left, side in positions:
        base = max(heights[left - min_x: left - min_x + side], default=0)
        new_height = base + side
        for i in range(left - min_x, left - min_x + side):     # touch every unit position
            heights[i] = new_height
        overall_max = max(overall_max, new_height)
        result.append(overall_max)
    return result
```

**java**

```java
// Impractical for coordinates up to 10^8; shown only to illustrate the brute-force
// IDEA of updating every individual unit position a square covers.
public class Main {
    // See Python for the conceptual grid-simulation algorithm.
}
```

**cpp**

```cpp
// Impractical for coordinates up to 10^8; shown only to illustrate the brute-force
// IDEA of updating every individual unit position a square covers.
// See Python for the conceptual grid-simulation algorithm.
```

### Why the code is written this way

- Every unit position covered by a square is updated directly, exactly simulating physical stacking at the finest granularity.
- With coordinates up to 10^8, this grid would be far too large to allocate or update in practice.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(coordinate range times positions.length).  
> **Space:** O(coordinate range).

**Limitation:** with coordinates up to 10^8, allocating or scanning a grid over the whole range is completely impractical; since only up to 1000 squares exist, working directly with intervals (not individual positions) is both correct and efficient enough.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why grid simulation is unnecessary: a square's landing height only depends on the tallest of the (at most 1000) previously-dropped squares it overlaps, not on individual unit positions.  
>   
> How to check overlap directly: two intervals [l1, r1) and [l2, r2) overlap exactly when l1 is less than r2 and l2 is less than r1.  
>   
> The core idea: for each new square, check its overlap directly against every previous square, take the maximum height among overlapping ones as the base, add the new square's side length, and track the running overall maximum.

Maintain a list of previously-dropped squares as (left, right, height) intervals. For each new square, compute its base as the maximum height among all previous squares it horizontally overlaps (0 if none). Its landing height is that base plus its side length. Record it in the list, update the running overall maximum, and append it to the result.

---

## 9. Optimized Solution

![](../images/falling-squares/1785408816123-195546535.png)

*Optimized flow: check overlap directly against every previous square, no grid needed*

**python**

```python
def falling_squares(positions):
    dropped = []                              # list of (left, right, height)
    result = []
    overall_max = 0
    for left, side in positions:
        right = left + side
        base = 0
        for l, r, h in dropped:                 # check overlap against every previous square directly
            if l < right and left < r:
                base = max(base, h)
        new_height = base + side
        dropped.append((left, right, new_height))
        overall_max = max(overall_max, new_height)
        result.append(overall_max)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> fallingSquares(int[][] positions) {
        List<int[]> dropped = new ArrayList<>();        // list of {left, right, height}
        List<Integer> result = new ArrayList<>();
        int overallMax = 0;
        for (int[] p : positions) {
            int left = p[0], side = p[1], right = left + side;
            int base = 0;
            for (int[] sq : dropped) {                        // check overlap against every previous square
                if (sq[0] < right && left < sq[1]) base = Math.max(base, sq[2]);
            }
            int newHeight = base + side;
            dropped.add(new int[]{left, right, newHeight});
            overallMax = Math.max(overallMax, newHeight);
            result.add(overallMax);
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> fallingSquares(vector<vector<int>>& positions) {
    vector<array<int,3>> dropped;               // list of {left, right, height}
    vector<int> result;
    int overallMax = 0;
    for (auto& p : positions) {
        int left = p[0], side = p[1], right = left + side;
        int base = 0;
        for (auto& sq : dropped) {                     // check overlap against every previous square directly
            if (sq[0] < right && left < sq[1]) base = max(base, sq[2]);
        }
        int newHeight = base + side;
        dropped.push_back({left, right, newHeight});
        overallMax = max(overallMax, newHeight);
        result.push_back(overallMax);
    }
    return result;
}
```

### Why This Works

Checking overlap directly with the simple interval condition (one square's left edge before the other's right edge, and vice versa) correctly identifies every previously-dropped square that shares horizontal space with the new one; taking the maximum height among those exactly matches how a physical square would land in reality. Since only up to 1000 squares are ever dropped, this pairwise check remains efficient, entirely independent of how large the coordinate values are.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), checking every pair of squares.  
> **Space:** O(n) for the list of dropped squares.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (grid simulation) | O(coordinate range times n) | O(coordinate range) | Impractical given coordinates up to 10^8. |
| Optimized (direct interval overlap check) | O(n squared) | O(n) | The expected answer, efficient given n capped at 1000. |

---

## 11. Key Takeaways

Falling Squares shows that when a coordinate range is huge but the number of actual objects (squares) is small, working directly with intervals and pairwise overlap checks is both correct and efficient, entirely avoiding a coordinate-range-sized data structure.

### Common Mistakes

- Using a non-strict overlap check (allowing touching edges to count as overlapping), which would incorrectly stack adjacent, non-overlapping squares.
- Forgetting to track the running OVERALL maximum height, instead of just each individual square's own landing height.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No squares overlap at all | Each lands directly on the ground at its own side length. |
| Every square overlaps the same spot | They stack directly on top of each other, each adding its own height. |

### Interview Tips

Explicitly noting that the small bound on the NUMBER of squares (not the coordinate range) is what makes the O(n squared) pairwise approach both correct and efficient is the key constraint to call out.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"coordinates are huge, how do you avoid a grid"**, think: work with intervals directly, checking overlap pairwise against the small number of actual squares.

### Interview Follow-up Questions

- How would you use a segment tree over compressed coordinates to solve this in O(n log n) instead?
- How would this change if squares could also be removed after being dropped?

### Pattern Connections

- Any "large coordinate range, small number of actual objects" problem, solved by working with intervals or coordinate compression rather than a full grid.

> **Complexity Summary**
> 
> The brute force runs in O(coordinate range times n) time and O(coordinate range) space. The optimized direct interval overlap approach runs in O(n squared) time and O(n) space, both independent of the coordinate range.

---

## 12. Final Summary

- **Pattern:** direct interval overlap checks, avoiding a coordinate-range-sized grid.
- **Core Idea:** each new square's landing height is the tallest of every previously-dropped square it horizontally overlaps, plus its own side length, found via direct pairwise interval checks.
- **Time:** O(coordinate range times n) for the brute force, O(n squared) for the optimized approach.
- **Space:** O(coordinate range) for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** the small bound on the number of squares, not the coordinate range, is what the solution should scale with.
- **Interview Difficulty:** a good example of choosing the right data representation (intervals, not a grid) based on which quantity is actually small.
- **One line memory trick:** check overlap directly against every previous square; land on the tallest one.

---

# Practice in the code editor

## Problem

There are several squares being dropped onto the X-axis of a 2D plane.

You are given a 2D integer array positions where positions[i] = [left_i, sideLength_i] represents the i-th square with a side length of sideLength_i that is dropped with its left edge aligned with X-coordinate left_i.

Each square is dropped one at a time from a height above any landed squares. It then falls downward (negative Y direction) until it either lands on the top side of another square or on the X-axis. A square brushing the left/right side of another square does not count as landing on it. Once it lands, it freezes in place and cannot be moved.

After each square is dropped, you must record the height of the current tallest stack of squares.

Return an integer array ans where ans[i] represents the height described above after dropping the i-th square. The square i covers the X interval from left_i to left_i + sideLength_i, and two squares overlap horizontally only when these intervals share a part of positive length.

Input format: the first line is n, the number of squares. Each of the next n lines has two integers left and sideLength.

Output format: print n lines, line i is the tallest stack height after the i-th square has landed.

## Examples

**Example 1**

```
Input:  positions = [[1,2],[2,3],[6,1]]
Output: [2,5,5]
```

The first square covers x from 1 to 3 and lands on the ground, so the tallest height is 2. The second covers 2 to 5, overlaps the first and lands on top of it at height 2, reaching 2 + 3 = 5. The third covers 6 to 7, overlaps nothing and lands on the ground with height 1, so the tallest stack is still 5.
**Example 2**

```
Input:  positions = [[100,100],[200,100]]
Output: [100,100]
```

The first square covers 100 to 200 and the second 200 to 300. They only touch at x = 200, which does not count as landing, so the second square lands on the ground and the tallest height stays 100.

## Constraints

- `1 <= positions.length <= 1000`
- `1 <= left_i <= 10^8`
- `1 <= sideLength_i <= 10^6`

## Hints

<details><summary>Hint 1</summary>

A square's landing height is the tallest of every previous square it overlaps, plus its own side length.

</details>

<details><summary>Hint 2</summary>

Two intervals [l1,r1) and [l2,r2) overlap exactly when l1 < r2 and l2 < r1.

</details>

<details><summary>Hint 3</summary>

Since there are at most 1000 squares, checking each new one against every previous one directly is efficient enough.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<long long,long long>> positions(n);
    for (auto& p : positions) cin >> p.first >> p.second;

    // Write your solution here.
    // Print the tallest stack height after each drop, one per line.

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
        long[][] positions = new long[n][2];
        for (int i = 0; i < n; i++) { positions[i][0] = sc.nextLong(); positions[i][1] = sc.nextLong(); }

        // Write your solution here.
        // Print the tallest stack height after each drop, one per line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    positions = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the tallest stack height after each drop, one per line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const positions = [];
for (let i = 1; i <= n; i++) positions.push(data[i].split(/\s+/).map(Number));

// Write your solution here.
// Print the tallest stack height after each drop, one per line.

```

## Sample test cases

**Test 1**

Input:

```
3
1 2
2 3
6 1
```

Expected output:

```
2
5
5
```

