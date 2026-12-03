# Yet Another Subarray Problem

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: dynamic-programming · Category: Dynamic Programming

> Find the maximum subarray cost, sum minus a penalty based on the ceiling of length divided by m, using a rolling dynamic programming sweep tracking progress within the current penalty block.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1197d-array-splitting  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1197d-array-splitting

## Problem Statement

Given an array along with 2 integers m and k, the cost of a chosen subarray is its sum of elements minus k multiplied by the ceiling of its length divided by m. The cost of an empty subarray is exactly 0. Find the maximum possible cost achievable by any subarray, including the option of choosing an empty one.

![The penalty for a subarray only ever increases at specific length milestones, exactly every m elements, rather than smoothly with every single additional element.](../images/cf-1197d-array-splitting/1786308143339-705781861.png)

*The penalty for a subarray only ever increases at specific length milestones, exactly every m elements, rather than smoothly with every single additional element.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum value of a subarray's element sum minus a penalty based on the ceiling of its length divided by m. |
| Input | The array length, along with m and k, followed by the array elements. |
| Output | A single integer, the maximum achievable cost, which is at least 0 due to the empty subarray option. |
| Constraints | n up to 300000, m up to 10, k up to 1000000000, and array elements ranging widely in both directions. |
| Requirements | The penalty only increases in discrete steps, exactly once for every additional full block of m elements a subarray's length passes through. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Dynamic programming tracking a subarray's current position within its active penalty block, since the penalty only increases once every m elements rather than continuously. |
| Difficulty | Advanced |
| Tags | Dynamic Programming |
| Interview Focus | Recognizing that the penalty increases in discrete jumps exactly every m elements of length, and that tracking a small state representing how far into the current block a subarray has progressed allows the entire problem to be solved with an efficient rolling dynamic programming update. |

---

## Understand the Problem

Since the penalty only increases by k exactly when a subarray's length crosses a multiple of m, extending a subarray by 1 more element usually costs nothing extra in terms of penalty, except at the specific moment a brand new block of length m begins, when a fresh k penalty is charged immediately. Tracking, for every position in the array, the best possible value of a currently open subarray at every possible progress point within its current block, and updating this tracked state as each new element is considered, correctly captures every way a subarray's cost can accumulate as it grows.

> **A Simple Way to Picture This**
> 
> Picture paying a toll every time you start a brand new lap around a fixed length track, but never paying anything extra for simply continuing partway through a lap you already started. Tracking exactly how far along the current lap a journey has progressed, and immediately paying a fresh toll only when starting the very next lap, correctly captures the entire cost structure as the journey continues to grow.

---

## Understand with Examples

### Example: m equals 3, k equals 10, array 2, negative 4, 15, negative 3, 4, 8, 3

Starting a subarray at the element 15 alone gives a cost of 15 minus 10, which is 5, since its length of 1 already falls within the first penalty block. Extending this subarray through negative 3 and 4 grows its length to 3, still within that same first block, giving a cost of 16 minus 10, which is 6, with no additional penalty charged. Extending further through 8 and 3 crosses into a second penalty block, incurring an additional charge, but the growing sum still outweighs this cost, eventually reaching a maximum cost of exactly 7 when the subarray spans from 15 all the way through to the final 3, matching the expected output.

![A subarray's cost grows freely within its current penalty block, but crossing into a new block immediately incurs an additional fixed charge.](../images/cf-1197d-array-splitting/1786308145520-332815551.png)

*A subarray's cost grows freely within its current penalty block, but crossing into a new block immediately incurs an additional fixed charge.*

### Example: array of entirely negative values

Since every single element in this array is negative, any nonempty subarray would only ever accumulate a negative sum, made even worse by any penalty charged on top. Choosing the empty subarray instead, which always has a guaranteed cost of exactly 0, is clearly the best possible choice here, matching the expected output of 0.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the penalty for a subarray only increases in discrete jumps, exactly once every time its length crosses a multiple of m, never smoothly with every single additional element.  
>   
> Observation 2: tracking a subarray's current position within its active penalty block, a small state ranging from 1 up to m, captures everything needed to know whether extending it by 1 more element will trigger a fresh penalty charge or not.  
>   
> Observation 3: processing the array from left to right, and updating the best possible value for every one of these m tracked states as each new element is considered, correctly builds up every possible subarray's cost as it grows.  
>   
> Observation 4: the final answer is the largest value ever achieved across every tracked state at every position throughout the entire sweep, compared against the guaranteed 0 from choosing an empty subarray.

![Tracking a subarray's progress within its current penalty block, updated as each new element is considered, directly builds up every possible subarray's true cost.](../images/cf-1197d-array-splitting/1786308148488-996575806.png)

*Tracking a subarray's progress within its current penalty block, updated as each new element is considered, directly builds up every possible subarray's true cost.*

This turns the whole problem into a rolling dynamic programming sweep with exactly m tracked states, updated once per array element.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every possible starting and ending position for a subarray, computing its exact cost from scratch for every single combination and tracking the largest value found.

### Step by step algorithm

- For every possible starting position of a subarray, begin accumulating its running sum.
- For every possible ending position from that starting point onward, extend the running sum and compute the current subarray's exact length.
- Compute this specific subarray's cost directly using its running sum and its length's penalty based on m and k.
- Track the largest cost found across every possible starting and ending position combination, also comparing against the guaranteed 0 from an empty subarray.

![Directly computing every possible subarray's cost from scratch works correctly but repeats an enormous amount of overlapping summation work.](../images/cf-1197d-array-splitting/1786308150340-392675306.png)

*Directly computing every possible subarray's cost from scratch works correctly but repeats an enormous amount of overlapping summation work.*

**python**

```python
import math

def brute_force(n, m, k, a):
    best = 0
    for l in range(n):
        running_sum = 0
        for r in range(l, n):
            running_sum += a[r]
            length = r - l + 1
            cost = running_sum - k * math.ceil(length / m)
            best = max(best, cost)
    return best
```

**java**

```java
static long bruteForce(int n, int m, long k, long[] a) {
    // Directly compute every possible subarray's cost from scratch.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, int m, long long k, vector<long long>& a) {
    // Directly compute every possible subarray's cost from scratch.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible starting position independently begins a fresh running sum, exploring every possible ending position from there.
- Each specific subarray's cost is computed directly from its running sum and its exact length's resulting penalty.
- The largest cost found across every explored combination becomes the final answer.

---

## Analyze the Brute Force

This method is correct but slow, since exploring every possible starting and ending position combination costs time proportional to the square of the array length, which becomes far too slow for arrays approaching this problem's largest allowed size of 300000 elements.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case.  
> Space: O(1) beyond the running sum tracking.

The repeated recomputation across every possible starting position is the clear bottleneck, and recognizing that the penalty only changes in discrete steps, tied to a small, fixed number of within-block progress states, allows a single efficient sweep to replace this quadratic exploration entirely.

---

## Optimize the Solution

Track, for every possible progress state within the current penalty block, the best achievable value of an open subarray at that exact state, updating all of these tracked states together as each new array element is processed.

- Initialize every tracked progress state as currently unreachable, since no subarray has started yet.
- For every array element, compute a fresh starting state by adding this element's value and immediately charging a new block penalty, taking the better of starting completely fresh or continuing from a subarray that had just finished a full block.
- For every other progress state, update it by extending the previous position's slightly earlier progress state with the current element, without any additional penalty charge.
- Track the largest value ever seen across every progress state throughout the entire sweep, comparing it against the guaranteed 0 from choosing an empty subarray.

---

## Optimized Solution

### Dry run for m equals 3, k equals 10, processing the element 15

At this point, no subarray extends from earlier positions that would benefit from continuing, so a fresh subarray starting exactly at 15 becomes the best choice for the very first progress state, giving 15 minus 10, which is exactly 5. Extending this fresh subarray in later steps through the remaining elements continues to update the appropriate progress states, eventually reaching the final maximum cost of 7, matching the expected output through the earlier detailed dry run of the entire sweep.

### Why This Works

Since the penalty for a subarray only ever increases at the exact moment its length crosses into a new block of size m, correctly tracking a subarray's current position within its active block captures everything needed to determine whether extending it by 1 more element triggers a fresh charge. Updating every tracked progress state together as each new element is processed correctly captures every possible way a subarray could have grown up to that point, guaranteeing the true maximum cost is found among the tracked states by the time the sweep finishes.

![Correctly tracking a subarray's progress within its current penalty block guarantees every possible subarray's true cost is captured by the end of the sweep.](../images/cf-1197d-array-splitting/1786308152014-877234019.png)

*Correctly tracking a subarray's progress within its current penalty block guarantees every possible subarray's true cost is captured by the end of the sweep.*

### Code walkthrough

**python**

```python
def solve(n, m, k, a):
    NEG = float('-inf')
    best = [NEG] * (m + 1)  # best[1..m], progress within the current block
    ans = 0

    for x in a:
        new_best = [NEG] * (m + 1)
        new_best[1] = x - k + max(0, best[m])
        for j in range(2, m + 1):
            if best[j - 1] != NEG:
                new_best[j] = best[j - 1] + x
        best = new_best
        ans = max(ans, max(best))

    return ans
```

**java**

```java
static long solve(int n, int m, long k, long[] a) {
    // Track the best value for every within-block progress state,
    // updating all states together as each element is processed.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(int n, int m, long long k, vector<long long>& a) {
    // Track the best value for every within-block progress state,
    // updating all states together as each element is processed.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since m is guaranteed to be at most 10, updating every tracked progress state at each array position only ever requires a small, constant amount of work, giving this approach a total running time directly proportional to the array length, matching the theoretical lower bound since every array element must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every within-block progress state is correctly updated at every position, tracking the largest value ever seen across the entire sweep is already the simplest possible way to determine the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (compute every subarray's cost directly) | O(n squared) | O(1) | Correct but far too slow for large arrays. |
| Optimized (rolling dynamic programming with m tracked states) | O(n times m) | O(m) | The expected answer, cleanly demonstrating a small bounded state space dynamic programming reduction. |

---

## Key Takeaways

The core idea is that the penalty for a subarray only increases in discrete jumps exactly every m elements of length, and tracking a subarray's progress within its currently active penalty block allows the entire maximum cost problem to be solved efficiently with a small, rolling dynamic programming update.

### Common Mistakes

- Assuming the penalty increases smoothly with every additional element, rather than only at specific block boundary milestones.
- Forgetting to compare the final answer against 0, since the empty subarray option is always explicitly allowed.
- Not correctly charging a fresh penalty exactly when a subarray transitions from completing 1 block into starting the next one.
- Mixing up which progress state should extend from which previous state, leading to incorrect transitions between block positions.

### Edge Cases

| Case | Detail |
|---|---|
| An array containing only negative values | The empty subarray becomes optimal, correctly giving an answer of exactly 0. |
| m equal to 1, meaning every single element forms its own penalty block | Every element extension immediately incurs a fresh charge, heavily discouraging longer subarrays unless their values are large enough. |
| A very large value of k relative to typical array element sizes | Strongly discourages longer subarrays, often making shorter or even empty subarrays optimal. |
| An array where 1 single element vastly outweighs everything else | The optimal subarray likely consists of just that single strongly positive element alone. |

### Interview Tips

This problem rewards recognizing that a seemingly continuous penalty function actually behaves in discrete steps tied to a small, fixed modulus, transforming what might look like a complex optimization into a small, efficient rolling dynamic programming update. Clearly explaining why tracking within-block progress, rather than the exact subarray length itself, is sufficient demonstrates a solid grasp of state space reduction in dynamic programming.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the penalty function were based on the floor instead of the ceiling of length divided by m, think about how the exact charging moment for each new block would need to shift accordingly.  
>   
> If they say can you also report the actual optimal subarray's boundaries, not just its cost, think about tracking, alongside each progress state's value, the starting position that achieved it.  
>   
> If they say what if m could be much larger, close to n itself, think about whether the small state space assumption still holds, and whether the same technique remains efficient at that scale.

### Interview Follow up Questions

- How would you also report the actual starting and ending positions of the optimal subarray, not just its cost?
- What if the penalty were based on the floor instead of the ceiling of length divided by m, how would the charging logic change?
- Can you explain precisely why tracking within-block progress captures everything needed, without needing the exact subarray length itself?
- How would this approach's efficiency change if m were allowed to be much larger, closer to the array length itself?

### Pattern Connections

- Dynamic programming with a small, bounded rolling state space, a recurring technique whenever a cost function changes in discrete, periodic steps rather than continuously.
- Maximum subarray sum problems generally, where this problem extends the classic technique with an additional periodic penalty term.
- Modular state tracking, a common pattern whenever a problem's behavior depends on progress relative to a fixed, small cycle length.

> **Complexity Summary**
> 
> The optimized method runs in O(n times m) time, using O(m) space for the rolling progress state array.

---

## Final Summary

- Pattern: rolling dynamic programming tracking a subarray's progress within its currently active penalty block.
- Core Idea: the penalty only increases in discrete jumps exactly every m elements of length, never smoothly.
- Time: O(n times m) for the optimized method, compared to O(n squared) for the brute force.
- Space: O(m) for the optimized method.
- Most Important Observation: a fresh penalty is charged only at the exact moment a new block of length m begins.
- Interview Difficulty: advanced, requiring the key insight of tracking within-block progress as a small dynamic programming state.
- One line memory trick: track m rolling states of block progress, charge a fresh penalty only when starting a new block.

---

# Practice in the code editor

## Problem

You are given an array a_1, a_2, ..., a_n and two integers m and k.

You can choose some subarray a_l, a_{l+1}, ..., a_r (1 <= l <= r <= n). The cost of this subarray is

a_l + a_{l+1} + ... + a_r - k * ceil((r - l + 1) / m),

where ceil(x) is the least integer greater than or equal to x. In other words, you pay k for every started block of m elements. The cost of the empty subarray is 0.

For example, if m = 3, k = 10 and a = [2, -4, 15, -3, 4, 8, 3], then: the subarray a_3..a_3 costs 15 - 10 = 5; a_3..a_4 costs 12 - 10 = 2; a_3..a_5 costs 16 - 10 = 6; a_3..a_6 costs 24 - 20 = 4; a_3..a_7 costs 27 - 20 = 7.

Find the maximum cost of some subarray of a (possibly empty).

Input format: The first line contains three integers n, m and k. The second line contains n integers a_1, a_2, ..., a_n.

Output format: Print a single integer, the maximum cost.

## Examples

**Example 1**

```
Input:  n = 7, m = 3, k = 10, a = [2,-4,15,-3,4,8,3]
Output: 7
```

The subarray a_3..a_7 = [15,-3,4,8,3] has sum 27 and length 5, which is ceil(5/3) = 2 blocks, so its cost is 27 - 2 * 10 = 7. No other subarray costs more.
**Example 2**

```
Input:  n = 5, m = 2, k = 1000, a = [-13,-4,-9,-20,-11]
Output: 0
```

Every element is negative, so every non-empty subarray has a negative cost. The best choice is the empty subarray with cost 0.

## Constraints

- `1 <= n <= 3 * 10^5`
- `1 <= m <= 10`
- `1 <= k <= 10^9`
- `-10^9 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

The penalty only increases in discrete jumps every m elements of length.

</details>

<details><summary>Hint 2</summary>

Track a subarray's progress within its current block as a small state (1 to m).

</details>

<details><summary>Hint 3</summary>

A fresh penalty is charged only when starting a new block, not for continuing within one.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    long long k;
    cin >> n >> m >> k;
    vector<long long> a(n);
    for (auto &x : a) cin >> x;

    // Write your solution here.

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
        long k = sc.nextLong();
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m, k = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m, k] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
7 3 10
2 -4 15 -3 4 8 3
```

Expected output:

```
7
```
**Test 2**

Input:

```
5 2 1000
-13 -4 -9 -20 -11
```

Expected output:

```
0
```

