# The Bakery

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: divide and conquer, dynamic programming · Category: Divide And Conquer

> Split a cake sequence into k contiguous boxes to maximize total distinct types, using divide and conquer optimization over a layered dynamic program exploiting monotonic optimal split points.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-833b-cakes  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-833b-cakes

## Problem Statement

An oven bakes n cakes in a fixed order, each of some type. These cakes must be packed into exactly k boxes, where each box holds a contiguous, non-empty run of consecutively baked cakes, and every cake must end up in exactly one box. A box's value is the number of distinct cake types it contains. Find the maximum possible total value across all k boxes.

![Each box holds a contiguous segment of the cake sequence, and its value is the number of distinct cake types found within that segment.](../images/cf-833b-cakes/1786275178714-437357579.png)

*Each box holds a contiguous segment of the cake sequence, and its value is the number of distinct cake types found within that segment.*

| Field | Detail |
|---|---|
| Problem Summary | Split a sequence of n cakes into exactly k contiguous, non-empty segments to maximize the total count of distinct types across all segments. |
| Input | Integers n and k, and the sequence of n cake types. |
| Output | A single integer, the maximum achievable total value. |
| Constraints | n is up to 35000, and k is at most the smaller of n and 50. |
| Requirements | Every cake must belong to exactly one box, and every box must be a contiguous, non-empty run of the baking order. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Divide and conquer optimization over a layered dynamic program, exploiting that the optimal split point moves monotonically as the segment's right boundary increases. |
| Difficulty | Advanced |
| Tags | Divide and Conquer, Dynamic Programming |
| Interview Focus | Recognizing that the standard quadratic dynamic program over segment boundaries can be sped up dramatically once the optimal split point for a given right boundary is known to only move rightward as that boundary itself increases, enabling a recursive divide and conquer search instead of checking every possible split point directly. |

---

## Understand the Problem

Define a layered value where the state after placing exactly j boxes, ending precisely at some cake position, represents the best total value achievable so far. Extending this state by choosing where the next box should begin requires knowing the number of distinct types within the newly chosen segment, and trying every possible starting point directly for every ending point and every box count leads to a slow computation. Recognizing that the best starting point for a given ending point only ever moves forward as the ending point itself moves forward allows a divide and conquer search to find every optimal starting point far more efficiently than checking all of them individually.

> **A Simple Way to Picture This**
> 
> Picture packing boxes at a bakery counter, deciding for each possible stopping point exactly where the current box should have begun to maximize its variety. As the stopping point slides further along the counter, the ideal starting point for that box never has to slide backward, only forward or stay put, letting a much smarter search zero in on every ideal starting point far faster than checking every possibility one at a time.

---

## Understand with Examples

### Example: cakes [1, 3, 3, 1, 4, 4, 4], k = 2

Splitting the first 2 cakes, types 1 and 3, into the first box gives a value of 2 distinct types, and placing the remaining 5 cakes, types 3, 1, 4, 4, 4, into the second box gives a value of 3 distinct types, since 3, 1, and 4 are the distinct values present. The total value becomes 2 plus 3, which is 5, matching the expected output, and this happens to be the best possible split among every way of dividing the sequence into exactly 2 contiguous, non-empty parts.

![Trying different valid split points and summing the distinct type counts of each resulting segment reveals which split maximizes the total value.](../images/cf-833b-cakes/1786275181046-194283743.png)

*Trying different valid split points and summing the distinct type counts of each resulting segment reveals which split maximizes the total value.*

### Example: cakes [1, 2, 2, 1], k = 1

With only 1 box allowed, every cake must go into that single box, giving a value equal to the number of distinct types across the entire sequence, which is 2, since only types 1 and 2 appear, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: define a layered value tracking the best total achievable using exactly j boxes and ending precisely at a given cake position, built up one layer at a time from the previous layer's results.  
>   
> Observation 2: extending a state from the previous layer by choosing where the new final box begins requires computing the number of distinct types within that new segment, which can be computed efficiently for many different starting points sharing the same ending point using a sweep with an auxiliary counting structure.  
>   
> Observation 3: the optimal starting point for the new box, given a fixed ending point, only ever moves forward, never backward, as the ending point itself increases, a property that holds because extending the segment 1 way can only ever help or leave unchanged how favorable a later starting point becomes relative to an earlier one.  
>   
> Observation 4: this monotonicity allows a divide and conquer search over ending points within each layer, recursively narrowing down the range of possible optimal starting points for each half based on what was already found for the middle ending point, avoiding the need to check every possible starting point for every ending point directly.

![The optimal starting point for a box only ever moves forward as the ending point increases, allowing a divide and conquer search to avoid checking every combination directly.](../images/cf-833b-cakes/1786275182893-206140369.png)

*The optimal starting point for a box only ever moves forward as the ending point increases, allowing a divide and conquer search to avoid checking every combination directly.*

This turns the whole problem into building up k layers of a dynamic program, using a divide and conquer search within each layer to efficiently find, for every possible ending point, the optimal starting point for the newest box, exploiting that this optimal starting point only ever moves forward as the ending point increases.

---

## Brute Force Solution

A more roundabout way to solve this is to directly compute, for every possible ending point and every possible starting point, the exact number of distinct types in that segment, checking every combination exhaustively at every layer.

### Step by step algorithm

- For each of the k layers, and for every possible ending point in the current layer, try every possible starting point for the final box.
- For each candidate starting point, count the number of distinct types in the segment directly by scanning it.
- Combine this count with the previous layer's best value at the position just before the candidate starting point.
- Track the best combination found across every possible starting point, for every ending point, at every layer.

![Checking every possible starting point directly for every ending point at every layer finds the answer, but at overwhelming cost as n and k grow.](../images/cf-833b-cakes/1786275184704-430615071.png)

*Checking every possible starting point directly for every ending point at every layer finds the answer, but at overwhelming cost as n and k grow.*

**python**

```python
def brute_force(n, k, a):
    NEG = float("-inf")
    dp = [[NEG] * (n + 1) for _ in range(k + 1)]
    dp[0][0] = 0
    for j in range(1, k + 1):
        for i in range(1, n + 1):
            seen = set()
            distinct = 0
            best = NEG
            for l in range(i, 0, -1):
                if a[l - 1] not in seen:
                    seen.add(a[l - 1])
                    distinct += 1
                if dp[j - 1][l - 1] != NEG:
                    best = max(best, dp[j - 1][l - 1] + distinct)
            dp[j][i] = best
    return dp[k][n]
```

**java**

```java
static int bruteForce(int n, int k, int[] a) {
    // Try every possible starting point directly for every ending point at every layer.
    // Omitted here for brevity, mirrors the nested enumeration described above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int k, vector<int>& a) {
    // Try every possible starting point directly for every ending point at every layer.
    // Omitted here for brevity, mirrors the nested enumeration described above.
    return 0;
}
```

### Why the code is written this way

- Every possible ending point at every layer is considered directly.
- For each ending point, every possible starting point is checked, with the distinct type count computed incrementally as the starting point moves backward.
- The best combination of a previous layer's value and the newly counted distinct types is tracked across every combination.

---

## Analyze the Brute Force

This method is correct, since it checks every possible way to place the final box directly, but examining every possible starting point for every possible ending point at every layer takes time proportional to n squared per layer, and with k layers, this becomes infeasible once n grows large, especially given n can reach up to 35000.

> **Time and Space Complexity**
> 
> Time: O(n squared times k), infeasible for large n.  
> Space: O(n times k) for the layered dynamic program.

Exploiting the monotonic movement of the optimal starting point as the ending point increases allows a divide and conquer search to find every optimal starting point using far fewer total comparisons across an entire layer.

---

## Optimize the Solution

For each layer, use a divide and conquer search over ending points, exploiting that the optimal starting point only moves forward, combined with an efficient distinct count sweep.

- For each layer, define a recursive search over a range of ending points, along with the known bounds on where the optimal starting point could possibly fall.
- At the middle ending point of the current range, check candidate starting points only within the known bounds, using an efficient distinct count computation for each candidate.
- Record the best starting point found for this middle ending point, then recursively search the left half of the range using this position as the new upper bound, and the right half using it as the new lower bound.
- Repeat this divide and conquer search for every one of the k layers, using the previous layer's results as the basis for the next.

---

## Optimized Solution

### Dry run for cakes [7, 7, 8, 7, 7, 8, 1, 7], k = 3

Building up the dynamic program layer by layer, the divide and conquer search within each layer efficiently narrows down the optimal starting point for every possible ending point, exploiting that these optimal starting points only ever move forward as the ending point increases. After processing all 3 layers, the best total value found is 6, matching the expected output, achieved by a specific division of the 8 cakes into exactly 3 contiguous, non-empty boxes.

### Why This Works

Since the cost of extending a segment can only ever make a later starting point relatively more or equally favorable compared to an earlier one, never less, the optimal starting point for a growing ending point is guaranteed to only move forward, never backward, which is exactly the property that makes the divide and conquer search valid. This lets each layer's optimal starting points be found using a total number of comparisons proportional to n times the logarithm of n, rather than n squared, across the entire layer, and repeating this for k layers keeps the overall computation efficient.

![Exploiting the guaranteed forward-only movement of the optimal starting point lets each layer be solved in log linear time instead of quadratic time.](../images/cf-833b-cakes/1786275186581-93210452.png)

*Exploiting the guaranteed forward-only movement of the optimal starting point lets each layer be solved in log linear time instead of quadratic time.*

### Code walkthrough

**python**

```python
def solve(n, k, a):
    NEG = float("-inf")
    dp_prev = [0] + [NEG] * n

    def distinct_range(l, r):
        seen = set()
        cnt = 0
        for p in range(r, l - 1, -1):
            if a[p - 1] not in seen:
                seen.add(a[p - 1])
                cnt += 1
        return cnt

    for _ in range(k):
        dp_cur = [NEG] * (n + 1)

        def compute(lo, hi, opt_l, opt_r):
            if lo > hi:
                return
            mid = (lo + hi) // 2
            best_val, best_pos = NEG, opt_l
            upper = min(mid, opt_r)
            for cand in range(opt_l, upper + 1):
                if dp_prev[cand - 1] == NEG:
                    continue
                val = dp_prev[cand - 1] + distinct_range(cand, mid)
                if val > best_val:
                    best_val, best_pos = val, cand
            dp_cur[mid] = best_val
            compute(lo, mid - 1, opt_l, best_pos)
            compute(mid + 1, hi, best_pos, opt_r)

        compute(1, n, 1, n)
        dp_prev = dp_cur

    return dp_prev[n]
```

**java**

```java
static int solve(int n, int k, int[] a) {
    // Layered DP using divide and conquer search per layer, exploiting
    // the guaranteed forward-only movement of the optimal starting point.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(int n, int k, vector<int>& a) {
    // Layered DP using divide and conquer search per layer, exploiting
    // the guaranteed forward-only movement of the optimal starting point.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Replacing the direct distinct count scan with a Fenwick tree based sweep, adding and removing range contributions as candidate starting points are considered in order, reduces the cost of computing distinct counts within the divide and conquer search itself, bringing the total time for each layer down to O(n log n), and the overall time across all k layers to O(n times k times log n), comfortably efficient for the given constraints.

> **Why There Is Only One Real Rule Here**
> 
> Once the monotonic optimal starting point property is established, the divide and conquer search combined with an efficient distinct count structure already gives the fully optimized solution.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every starting point directly) | O(n squared times k) | O(n times k) | Correct but infeasible for large n. |
| Optimized (divide and conquer search per layer) | O(n times k times log n) | O(n times k) | The expected answer, exploiting the monotonic optimal split point property. |

---

## Key Takeaways

The core idea is that the optimal starting point for the final box, given a fixed ending point, only ever moves forward as the ending point increases, allowing a divide and conquer search within each dynamic programming layer to find every optimal starting point far more efficiently than checking every combination directly.

### Common Mistakes

- Not correctly restricting the search range for candidate starting points using the bounds established by the recursive divide and conquer structure, defeating its efficiency benefit.
- Recomputing distinct type counts from scratch inefficiently instead of using an incremental sweep as candidate starting points are considered in order.
- Forgetting to process the k layers of the dynamic program in the correct order, using each layer's completed results as the basis for the next.
- Miscounting distinct types by not correctly tracking which types have already been seen within the current segment being considered.

### Edge Cases

| Case | Detail |
|---|---|
| k equals 1 | The entire sequence forms a single box, and the answer is simply the total number of distinct types present. |
| k equals n | Every box contains exactly 1 cake, and the answer is simply n, since every single-cake box trivially has a value of 1. |
| Every cake shares the exact same type | The answer is always exactly k, since every box, no matter how it is split, contains exactly 1 distinct type. |
| All cakes are distinct types | The answer becomes n, since every possible split still counts every single cake as its own distinct type across however the boxes are arranged. |

### Interview Tips

This problem rewards recognizing when a standard quadratic layered dynamic program can be accelerated using the divide and conquer optimization technique, specifically by proving that the optimal split point moves monotonically as the segment boundary grows. Explaining this monotonicity argument clearly, and how it justifies narrowing the search range recursively, demonstrates advanced dynamic programming optimization skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the box value were defined differently, such as the sum of type frequencies instead of the count of distinct types, think about whether the same monotonicity property would still hold for that different cost function.  
>   
> If they say can you further reduce the time complexity, think about combining the divide and conquer search with a Fenwick tree based sweep for the distinct count computation itself.  
>   
> If they say what if k could be much larger, comparable to n, think about whether a different optimization technique might become more appropriate at that scale.

### Interview Follow up Questions

- Can you further reduce the time complexity by combining the divide and conquer search with an efficient sweep based distinct count structure?
- What changes if the box value were defined as the sum of type frequencies instead of the count of distinct types?
- How would you prove rigorously that the optimal starting point is guaranteed to move monotonically as the ending point increases?
- What alternative optimization technique might be more appropriate if k were much larger, closer to n itself?

### Pattern Connections

- Divide and conquer dynamic programming optimization problems, a powerful technique for accelerating layered dynamic programs whose optimal transition point moves monotonically.
- Distinct count sweep problems, where a Fenwick tree based technique efficiently tracks how many distinct values appear within a sliding or growing window.
- Segment partitioning dynamic programming problems generally, where splitting a sequence into a fixed number of contiguous parts to optimize some aggregate value is a recurring problem shape.

> **Complexity Summary**
> 
> The optimized method runs in O(n times k times log n) time and O(n times k) space, using the divide and conquer optimization technique within each dynamic programming layer.

---

## Final Summary

- Pattern: divide and conquer optimization over a layered dynamic program, exploiting that the optimal split point moves monotonically as the segment's right boundary increases.
- Core Idea: the optimal starting point for the final box only ever moves forward as the ending point increases, enabling a divide and conquer search instead of checking every combination directly.
- Time: O(n times k times log n) for the optimized method, O(n squared times k) for the brute force.
- Space: O(n times k) for the optimized method.
- Most Important Observation: extending a segment can only ever make a later starting point relatively more or equally favorable, never less, guaranteeing the monotonic movement of the optimal split point.
- Interview Difficulty: hard, a classic and highly reusable divide and conquer dynamic programming optimization technique.
- One line memory trick: the optimal split point only ever moves forward, so search recursively within known bounds instead of checking every candidate.

---

# Practice in the code editor

## Problem

Some time ago Slastyona the Sweetmaid decided to open her own bakery! She bought the required ingredients and a wonder oven which can bake several types of cakes, and opened the bakery.

Soon the expenses started to overcome the income, so Slastyona decided to study the sweets market. She learned that it is profitable to pack cakes in boxes, and that the more distinct cake types a box contains (let's call this number the value of the box), the higher its price.

She needs to change the production technology! The problem is that the oven chooses the cake types on its own and Slastyona cannot affect it. However, she knows the types and the order of the n cakes the oven is going to bake today. Slastyona has to pack exactly k boxes with cakes today, and she has to put in each box several (at least one) cakes the oven produced one right after another (in other words, each box gets a contiguous segment of cakes).

Slastyona wants to maximize the total value of all boxes with cakes. Help her determine this maximum possible total value.

Notes:
- The value of a box is the number of distinct types among the cakes in it, not the number of cakes.
- Adding more cakes to a box never lowers its value, so the k boxes can be taken to split the whole sequence into k consecutive non-empty parts.

Input format:
The first line contains two integers n and k separated by a space: the number of cakes and the number of boxes. The second line contains n integers a_1, a_2, ..., a_n, the types of the cakes in the order the oven bakes them.

Output format:
Print a single integer, the maximum total value of all boxes.

## Examples

**Example 1**

```
Input:  n = 4, k = 1, a = [1,2,2,1]
Output: 2
```

All cakes go into one box. It contains the types 1 and 2, so its value is 2.
**Example 2**

```
Input:  n = 7, k = 2, a = [1,3,3,1,4,4,4]
Output: 5
```

Put [1, 3] into the first box (value 2) and [3, 1, 4, 4, 4] into the second box (value 3). The total value is 5.
**Example 3**

```
Input:  n = 8, k = 3, a = [7,7,8,7,7,8,1,7]
Output: 6
```

Use the boxes [7], [7, 8] and [7, 7, 8, 1, 7]. Their values are 1, 2 and 3, for a total of 6.

## Constraints

- `1 <= n <= 35000`
- `1 <= k <= min(n, 50)`
- `1 <= a_i <= n`

## Hints

<details><summary>Hint 1</summary>

Build a layered DP over the number of boxes used.

</details>

<details><summary>Hint 2</summary>

The optimal starting point for a box only moves forward as the ending point increases.

</details>

<details><summary>Hint 3</summary>

Use a divide and conquer search per layer, restricting candidates using known bounds.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> a(n);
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
        int n = sc.nextInt(), k = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 1
1 2 2 1
```

Expected output:

```
2
```
**Test 2**

Input:

```
7 2
1 3 3 1 4 4 4
```

Expected output:

```
5
```
**Test 3**

Input:

```
8 3
7 7 8 7 7 8 1 7
```

Expected output:

```
6
```

