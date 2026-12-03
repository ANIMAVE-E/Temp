# Minimum Score Triangulation of Polygon

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: dynamic programming, interval dp, geometry · Category: Dynamic Programming

> Brute force to optimized: plain recursion over the triangle that holds the edge (i, j) versus interval dynamic programming that solves each sub polygon once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-score-triangulation-of-polygon  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-score-triangulation-of-polygon

## 1. Problem Statement

**Problem Summary:** A convex polygon has a value at each vertex. Split it into n - 2 triangles that use only its own vertices, where each triangle costs the product of its three vertex values. Return the smallest possible total cost.

| Aspect | Detail |
|---|---|
| Input | The vertex values of a convex polygon in clockwise order, 3 <= n <= 50 |
| Output | The minimum total score over all triangulations |
| Key Insight | The edge (i, j) belongs to exactly one triangle (i, k, j), which splits the polygon into two independent smaller polygons |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Split a polygon or a range into pieces and minimise the total" | Interval dynamic programming |
| The cost of a piece depends only on its two endpoints and one middle point | dp[i][j] = min over k of dp[i][k] + dp[k][j] + cost(i, k, j) |
| n up to 50 | O(n^3) is tiny |

---

## 3. Understand the Problem

Number the vertices 0 to n - 1. In any triangulation, the edge between vertex 0 and vertex n - 1 is a side of the polygon, so exactly one triangle uses it. That triangle has a third vertex k somewhere between them. Drawing it cuts the rest of the polygon into the polygon 0..k on one side and the polygon k..n - 1 on the other, and these two are triangulated independently. So the best total is the best choice of k, plus the best answers for the two smaller polygons, which are exactly the same kind of problem.

> **Analogy: Cutting a Cake into Triangles**
> 
> Imagine a flat cake shaped like the polygon that must be cut into triangles, only along straight lines between its corners. Decide first which triangle sits on the bottom edge. Once that piece is out, you are left with at most two smaller cakes on its left and right, and you plan each of them the same way. Remembering the best plan for every smaller cake means no cake is ever planned twice.

---

## 4. Understand with Examples

### Example: values = [3,7,4,5]

There are two triangulations. Using the diagonal between 7 and 5 gives 3*7*5 + 4*5*7 = 245. Using the diagonal between 3 and 4 gives 3*4*5 + 3*4*7 = 144. The answer is 144.

### Example: values = [1,3,1,4,1,5]

The best plan joins the three vertices with value 1 into a middle triangle and cuts off one triangle at each of 3, 4 and 5: 1*1*3 + 1*1*4 + 1*1*5 + 1*1*1 = 13. Triangles that contain small values are cheap, so the optimal triangulation uses them as often as possible.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every triangulation of the sub polygon i..j contains exactly one triangle that uses its side (i, j).  
>   
> Observation 2: Choosing the third vertex k of that triangle splits what is left into the sub polygons i..k and k..j, which never interact.  
>   
> Observation 3: The same sub polygon i..j is reached through many different choices higher up, so its best score should be computed once and reused.

That is exactly interval dynamic programming: the state is a pair of endpoints, and the answer for a range is built from the answers for shorter ranges.

---

## 6. Brute Force Solution

Write the recurrence directly as recursion. solve(i, j) returns the minimum score of the polygon made of vertices i..j. If fewer than three vertices remain (j - i < 2), there is nothing to triangulate and the score is 0. Otherwise try every k between i and j as the third vertex of the triangle on edge (i, j), and take the minimum of solve(i, k) + solve(k, j) + values[i] * values[k] * values[j].

**python**

```python
def min_score_triangulation(values):
    def solve(i, j):
        if j - i < 2:
            return 0
        best = float("inf")
        for k in range(i + 1, j):
            best = min(best, solve(i, k) + solve(k, j) + values[i] * values[k] * values[j])
        return best

    return solve(0, len(values) - 1)
```

**java**

```java
class Solution {
    private int solve(int[] values, int i, int j) {
        if (j - i < 2) return 0;
        int best = Integer.MAX_VALUE;
        for (int k = i + 1; k < j; k++) {
            best = Math.min(best, solve(values, i, k) + solve(values, k, j) + values[i] * values[k] * values[j]);
        }
        return best;
    }

    public int minScoreTriangulation(int[] values) {
        return solve(values, 0, values.length - 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int solve(vector<int>& values, int i, int j) {
        if (j - i < 2) return 0;
        int best = INT_MAX;
        for (int k = i + 1; k < j; k++) {
            best = min(best, solve(values, i, k) + solve(values, k, j) + values[i] * values[k] * values[j]);
        }
        return best;
    }
public:
    int minScoreTriangulation(vector<int>& values) {
        return solve(values, 0, values.size() - 1);
    }
};
```

### Why the code is written this way

- The base case j - i < 2 is a single edge, which needs no triangles.
- Every triangulation of i..j contains exactly one triangle on edge (i, j), so trying every k covers all of them.
- The two recursive calls handle the two independent sub polygons on either side of that triangle.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** Exponential, about O(3^n), because the same sub polygons are solved again and again.  
> **Space:** O(n) for the recursion stack.

**Limitation:** the number of calls roughly triples with every extra vertex, so n = 50 is hopeless. Yet there are only about n^2 / 2 different pairs (i, j), so almost all of that work is repeated.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Store the answer for each pair (i, j) in a table dp[i][j]. A sub polygon only depends on strictly shorter ones, so fill the table by increasing length: first every range with j - i = 2 (a single triangle), then j - i = 3, and so on up to the whole polygon. For each range try every k in between, exactly like the recursion, but now every lookup costs O(1). The answer is dp[0][n - 1].

Remembering the O(n^2) sub polygons, or filling them bottom up by length, turns the exponential recursion into an O(n^3) interval DP.

---

## 9. Optimized Solution

### Dry run for values = [3,7,4,5]

| Range [i, j] | Choices of k | dp[i][j] |
|---|---|---|
| [0, 2] | k = 1: 0 + 0 + 3*7*4 = 84 | 84 |
| [1, 3] | k = 2: 0 + 0 + 7*4*5 = 140 | 140 |
| [0, 3] | k = 1: 0 + 140 + 3*7*5 = 245; k = 2: 84 + 0 + 3*4*5 = 144 | 144 |

**python**

```python
def min_score_triangulation(values):
    n = len(values)
    dp = [[0] * n for _ in range(n)]
    for gap in range(2, n):
        for i in range(n - gap):
            j = i + gap
            dp[i][j] = min(
                dp[i][k] + dp[k][j] + values[i] * values[k] * values[j]
                for k in range(i + 1, j)
            )
    return dp[0][n - 1]
```

**java**

```java
class Solution {
    public int minScoreTriangulation(int[] values) {
        int n = values.length;
        int[][] dp = new int[n][n];
        for (int gap = 2; gap < n; gap++) {
            for (int i = 0; i + gap < n; i++) {
                int j = i + gap;
                dp[i][j] = Integer.MAX_VALUE;
                for (int k = i + 1; k < j; k++) {
                    dp[i][j] = Math.min(dp[i][j], dp[i][k] + dp[k][j] + values[i] * values[k] * values[j]);
                }
            }
        }
        return dp[0][n - 1];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minScoreTriangulation(vector<int>& values) {
        int n = values.size();
        vector<vector<int>> dp(n, vector<int>(n, 0));
        for (int gap = 2; gap < n; gap++) {
            for (int i = 0; i + gap < n; i++) {
                int j = i + gap;
                dp[i][j] = INT_MAX;
                for (int k = i + 1; k < j; k++) {
                    dp[i][j] = min(dp[i][j], dp[i][k] + dp[k][j] + values[i] * values[k] * values[j]);
                }
            }
        }
        return dp[0][n - 1];
    }
};
```

### Why This Works

dp[i][j] is the best score of the polygon formed by vertices i, i + 1, ..., j, which is convex because it is part of a convex polygon. Any triangulation of it has exactly one triangle on the edge (i, j), with some third vertex k, and the rest splits into a triangulation of i..k and a triangulation of k..j. Taking the minimum over k of the best of each part therefore gives the true optimum, and filling by increasing length guarantees both parts are already final when they are read.

> **Time and Space Complexity**
> 
> **Time:** O(n^3): about n^2 / 2 ranges, each trying up to n values of k.  
> **Space:** O(n^2) for the table.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Plain recursion | O(3^n) | O(n) | Explain it to derive the recurrence. |
| Memoised recursion | O(n^3) | O(n^2) | Good and quick to write. |
| Bottom up interval DP | O(n^3) | O(n^2) | Recommended: no recursion depth concerns. |

---

## 11. Key Takeaways

Polygon triangulation is the textbook interval DP: pick the piece that touches the boundary of the range, and the rest falls apart into two smaller independent ranges. The same pattern solves matrix chain multiplication, burst balloons and cutting a stick.

### Common Mistakes

- Using a greedy rule such as always connecting to the smallest vertex, which is not always optimal.
- Filling the table row by row in plain index order, so dp[i][k] or dp[k][j] is read before it is computed.
- Starting ranges with only two vertices at infinity instead of 0.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 3 | One triangle: the product of the three values. |
| All values equal to v | Every triangulation costs (n - 2) * v^3. |
| Maximum input | 50 vertices with value 100 give at most 48 * 10^6, which fits in a 32 bit integer. |

### Interview Tips

Draw a hexagon and highlight its bottom edge. Showing that exactly one triangle sits on it, and that this triangle splits the rest into two smaller polygons, convinces the interviewer that the recurrence covers every triangulation before you write any code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"why not memoise over the set of remaining vertices?"**, think: every sub polygon that appears is a contiguous range i..j, so two indices are enough and the state space is only O(n^2).

### Interview Follow-up Questions

- How would you reconstruct the triangles of an optimal triangulation?
- How many different triangulations does an n sided convex polygon have? (The Catalan number C(n - 2).)
- How would you maximise the score instead of minimising it?

### Pattern Connections

- Minimum Cost to Cut a Stick (interval DP over sorted cut points).
- Burst Balloons (choose the last element inside a range).
- Matrix Chain Multiplication (the classic interval DP with the same O(n^3) recurrence).

> **Complexity Summary**
> 
> Plain recursion is exponential; interval DP over the O(n^2) ranges with O(n) choices each runs in O(n^3) time and O(n^2) space.

---

## 12. Final Summary

- **Pattern:** interval dynamic programming.
- **State:** dp[i][j] = best score of the polygon i..j.
- **Transition:** min over k of dp[i][k] + dp[k][j] + v[i] * v[k] * v[j].
- **Time:** O(n^3); **Space:** O(n^2).

---

# Practice in the code editor

## Problem

You have a convex n-sided polygon where each vertex has an integer value. You are given an integer array values where values[i] is the value of the ith vertex in clockwise order.

Polygon triangulation is a process where you divide a polygon into a set of triangles and the vertices of each triangle must also be vertices of the original polygon. Note that no other shapes other than triangles are allowed in the division. This process will result in n - 2 triangles.

You will triangulate the polygon. For each triangle, the weight of that triangle is the product of the values at its vertices. The total score of the triangulation is the sum of these weights over all n - 2 triangles.

Return the minimum possible score that you can achieve with some triangulation of the polygon.

Input format: the first line is n. The second line has the n vertex values in clockwise order.

Output format: a single integer, the minimum total score of a triangulation.

## Examples

**Example 1**

```
Input:  values = [1,2,3]
Output: 6
```

The polygon is already triangulated, and the score of the only triangle is 6.
**Example 2**

```
Input:  values = [3,7,4,5]
Output: 144
```

There are two triangulations, with possible scores: 3*7*5 + 4*5*7 = 245, or 3*4*5 + 3*4*7 = 144. The minimum score is 144.
**Example 3**

```
Input:  values = [1,3,1,4,1,5]
Output: 13
```

The minimum score triangulation is 1*1*3 + 1*1*4 + 1*1*5 + 1*1*1 = 13.

## Constraints

- `n == values.length`
- `3 <= n <= 50`
- `1 <= values[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Look at the edge between the first and the last vertex. In every triangulation it belongs to exactly one triangle.

</details>

<details><summary>Hint 2</summary>

If that triangle uses vertex k as its third corner, the polygon splits into two smaller polygons: vertices 0..k and vertices k..n - 1.

</details>

<details><summary>Hint 3</summary>

Let dp[i][j] be the minimum score for the polygon formed by vertices i..j. Then dp[i][j] = min over i < k < j of dp[i][k] + dp[k][j] + values[i] * values[k] * values[j], filled by increasing j - i.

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
1 2 3
```

Expected output:

```
6
```
**Test 2**

Input:

```
4
3 7 4 5
```

Expected output:

```
144
```
**Test 3**

Input:

```
6
1 3 1 4 1 5
```

Expected output:

```
13
```

