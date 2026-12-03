# Minimum Cost to Cut a Stick

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: dynamic programming, interval dp, sorting · Category: Dynamic Programming

> Brute force to optimized: recursion that tries every first cut in every piece versus interval dynamic programming over the sorted cut positions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-cost-to-cut-a-stick  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-cost-to-cut-a-stick

## 1. Problem Statement

**Problem Summary:** A stick of length n must be cut at every position listed in cuts. Each cut costs the length of the piece being cut. Choose the order of the cuts so that the total cost is as small as possible.

| Aspect | Detail |
|---|---|
| Input | The stick length n and up to 100 distinct cut positions |
| Output | The minimum total cost of making every cut |
| Key Insight | With 0 and n added to the sorted cuts, a piece is a pair of indices (i, j), and its first cut costs c[j] - c[i] whichever cut it is |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Choose the order of operations to minimise the total" | Interval DP over which operation splits the range first |
| A cut splits a piece into two independent pieces | dp[i][j] built from dp[i][k] and dp[k][j] |
| n up to 10^6 but at most 100 cuts | Index the DP by cuts, not by stick positions |

---

## 3. Understand the Problem

Every piece that ever exists runs from one cut position (or an end of the stick) to another. If we sort the cuts and add 0 and n, a piece is just a pair of indices (i, j) in that list, and the cuts it still needs are the ones strictly between them. Whatever cut we make first in that piece costs its full length c[j] - c[i]. That cut, at index k, leaves two pieces (i, k) and (k, j), and the order of the cuts in one of them has no effect on the other. So the best cost of a piece is its length plus the best choice of k for the sum of the two smaller best costs.

> **Analogy: Paying the Sawmill**
> 
> A sawmill charges by the length of the log it puts on the saw. If you ask for a cut near the end of a long log first, you pay for the whole log and are still left with a long piece that you will pay for again. Deciding which cut goes first inside every piece, so that long pieces are split well early, is the whole game.

---

## 4. Understand with Examples

### Example: n = 7, cuts = [1,3,4,5]

Cutting in the given order costs 7 + 6 + 4 + 3 = 20. Cutting at 3 first (cost 7), then at 5 on [3, 7] (cost 4), then at 1 on [0, 3] (cost 3) and finally at 4 on [3, 5] (cost 2) costs 16, which is the minimum.

### Example: n = 9, cuts = [5,6,1,4,2]

The given order costs 9 + 4 + 5 + 4 + 3 = 25. The order [4,6,5,2,1] costs 9 + 5 + 2 + 4 + 2 = 22, and no order is cheaper.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The first cut inside a piece always costs the full length of that piece, no matter which position it is at.  
>   
> Observation 2: After the first cut at position k, the left piece and the right piece are solved independently.  
>   
> Observation 3: Only cut positions matter, so with the sorted list c = [0, sorted cuts, n] a piece is a pair of indices and there are O(m^2) pieces for m cuts.

So the question becomes: for each pair (i, j), which cut k should go first? That is interval dynamic programming over the cut list, and the possibly huge n only appears through the lengths c[j] - c[i].

---

## 6. Brute Force Solution

Sort the cuts and put 0 and n at the two ends, giving the list c. solve(i, j) is the minimum cost to make every cut strictly between c[i] and c[j]. If there is no such cut (j - i < 2), the cost is 0. Otherwise try every k between i and j as the first cut: it costs c[j] - c[i], plus solve(i, k) and solve(k, j).

**python**

```python
def min_cost(n, cuts):
    c = [0] + sorted(cuts) + [n]

    def solve(i, j):
        if j - i < 2:
            return 0
        best = float("inf")
        for k in range(i + 1, j):
            best = min(best, solve(i, k) + solve(k, j))
        return best + c[j] - c[i]

    return solve(0, len(c) - 1)
```

**java**

```java
import java.util.*;

class Solution {
    private int solve(int[] c, int i, int j) {
        if (j - i < 2) return 0;
        int best = Integer.MAX_VALUE;
        for (int k = i + 1; k < j; k++) {
            best = Math.min(best, solve(c, i, k) + solve(c, k, j));
        }
        return best + c[j] - c[i];
    }

    public int minCost(int n, int[] cuts) {
        int m = cuts.length;
        Arrays.sort(cuts);
        int[] c = new int[m + 2];
        for (int i = 0; i < m; i++) c[i + 1] = cuts[i];
        c[m + 1] = n;
        return solve(c, 0, m + 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int solve(vector<int>& c, int i, int j) {
        if (j - i < 2) return 0;
        int best = INT_MAX;
        for (int k = i + 1; k < j; k++) {
            best = min(best, solve(c, i, k) + solve(c, k, j));
        }
        return best + c[j] - c[i];
    }
public:
    int minCost(int n, vector<int>& cuts) {
        vector<int> c = cuts;
        sort(c.begin(), c.end());
        c.insert(c.begin(), 0);
        c.push_back(n);
        return solve(c, 0, c.size() - 1);
    }
};
```

### Why the code is written this way

- Adding 0 and n turns every piece, including the whole stick, into a pair of entries of c.
- The cost c[j] - c[i] is added once per piece, because the first cut inside it is the one that pays for its whole length.
- Trying every k as the first cut covers every possible order of the cuts inside the piece.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** Exponential, about O(3^m) for m cuts, since the same pieces are solved many times.  
> **Space:** O(m) for the recursion stack.

**Limitation:** with 100 cuts the recursion explodes, yet there are only about m^2 / 2 different pieces (i, j). Each of them is recomputed over and over.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Cache solve(i, j) in a table dp of size (m + 2) by (m + 2). A piece only depends on strictly smaller pieces, so fill the table by increasing gap j - i: pieces with gap 1 contain no cut and cost 0, pieces with gap 2 contain exactly one cut, and so on up to dp[0][m + 1], the whole stick. Each entry tries every k between i and j, exactly like the recursion, but every lookup is now O(1).

Interval DP over the sorted cut positions evaluates each of the O(m^2) pieces once with O(m) choices, giving O(m^3) time that does not depend on n.

---

## 9. Optimized Solution

### Dry run for n = 7, cuts = [1,3,4,5], so c = [0,1,3,4,5,7]

| Piece (i, j) | Stick part | Best first cut | dp[i][j] |
|---|---|---|---|
| (0, 2) | 0 to 3 | at 1: 3 + 0 + 0 | 3 |
| (1, 3) | 1 to 4 | at 3: 3 + 0 + 0 | 3 |
| (2, 4) | 3 to 5 | at 4: 2 + 0 + 0 | 2 |
| (3, 5) | 4 to 7 | at 5: 3 + 0 + 0 | 3 |
| (0, 3) | 0 to 4 | at 1: 4 + 0 + 3 (at 3 ties) | 7 |
| (1, 4) | 1 to 5 | at 3: 4 + 0 + 2 | 6 |
| (2, 5) | 3 to 7 | at 5: 4 + 2 + 0 | 6 |
| (0, 4) | 0 to 5 | at 3: 5 + 3 + 2 | 10 |
| (1, 5) | 1 to 7 | at 3: 6 + 0 + 6 (at 4 and at 5 tie) | 12 |
| (0, 5) | 0 to 7 | at 3: 7 + 3 + 6 | 16 |

**python**

```python
def min_cost(n, cuts):
    c = [0] + sorted(cuts) + [n]
    size = len(c)
    dp = [[0] * size for _ in range(size)]
    for gap in range(2, size):
        for i in range(size - gap):
            j = i + gap
            dp[i][j] = c[j] - c[i] + min(dp[i][k] + dp[k][j] for k in range(i + 1, j))
    return dp[0][size - 1]
```

**java**

```java
import java.util.*;

class Solution {
    public int minCost(int n, int[] cuts) {
        int m = cuts.length;
        Arrays.sort(cuts);
        int[] c = new int[m + 2];
        for (int i = 0; i < m; i++) c[i + 1] = cuts[i];
        c[m + 1] = n;
        int[][] dp = new int[m + 2][m + 2];
        for (int gap = 2; gap <= m + 1; gap++) {
            for (int i = 0; i + gap <= m + 1; i++) {
                int j = i + gap;
                int best = Integer.MAX_VALUE;
                for (int k = i + 1; k < j; k++) best = Math.min(best, dp[i][k] + dp[k][j]);
                dp[i][j] = best + c[j] - c[i];
            }
        }
        return dp[0][m + 1];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minCost(int n, vector<int>& cuts) {
        vector<int> c = cuts;
        sort(c.begin(), c.end());
        c.insert(c.begin(), 0);
        c.push_back(n);
        int size = c.size();
        vector<vector<int>> dp(size, vector<int>(size, 0));
        for (int gap = 2; gap < size; gap++) {
            for (int i = 0; i + gap < size; i++) {
                int j = i + gap;
                int best = INT_MAX;
                for (int k = i + 1; k < j; k++) best = min(best, dp[i][k] + dp[k][j]);
                dp[i][j] = best + c[j] - c[i];
            }
        }
        return dp[0][size - 1];
    }
};
```

### Why This Works

Fix a piece (i, j). In any order of its inner cuts, exactly one cut k is made first, and it costs c[j] - c[i]. Every later cut lies entirely inside (i, k) or inside (k, j), and its cost depends only on the piece it falls in, so the two sides are independent and each should be cut optimally. Taking the minimum over the first cut k therefore gives the true optimum, and filling by increasing gap ensures dp[i][k] and dp[k][j] are ready when they are read.

> **Time and Space Complexity**
> 
> **Time:** O(m^3 + m log m) for m cuts: O(m^2) pieces with O(m) choices each, plus sorting. The stick length n does not matter.  
> **Space:** O(m^2) for the table.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every order of the cuts | O(m! * m) | O(m) | Only to show the size of the search space. |
| Recursion over the first cut | O(3^m) | O(m) | Use it to derive the recurrence. |
| Interval DP over sorted cuts | O(m^3) | O(m^2) | Recommended. |

---

## 11. Key Takeaways

When the cost of an operation depends on the size of the piece it acts on, look at the piece as a range and ask which operation happens first (or last) inside it. Sorting the split points and adding the two ends turns the problem into a clean interval DP whose size depends on the number of cuts, not on the length of the stick.

### Common Mistakes

- Building the DP over every unit position 0..n, which needs up to 10^12 states.
- Forgetting to sort the cuts before using them as interval endpoints.
- Forgetting to add 0 and n, which loses the cost of the first cut on the whole stick.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One cut | The answer is n, the cost of the only cut. |
| Cuts given in any order | Sorting first makes the input order irrelevant. |
| Large n with few cuts | The DP size depends only on the number of cuts, so n = 10^6 is fine. |

### Interview Tips

Say early that the DP is over cut indices, not over stick positions, and justify adding 0 and n as sentinels. Then use n = 7, cuts = [1,3,4,5] to show that the first cut in a piece always costs the full length of that piece.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"this looks like Burst Balloons"**, think: both are interval DP on a list padded with sentinels at both ends; here you choose the first cut in a range and pay its length, there you choose the last balloon in a range and pay the product with the boundaries.

### Interview Follow-up Questions

- How would you return an order of cuts that achieves the minimum?
- Can Knuth's optimisation reduce this DP to O(m^2), and why does it apply here?
- What if every cut also had its own fixed extra cost?

### Pattern Connections

- Minimum Score Triangulation of Polygon (interval DP with a middle split point).
- Burst Balloons (interval DP with sentinels at both ends).
- Minimum Cost to Merge Stones (the reverse view: merging pieces instead of cutting them).

> **Complexity Summary**
> 
> Trying every order or plain recursion is exponential in the number of cuts; interval DP over the sorted cut list runs in O(m^3) time and O(m^2) space, independent of the stick length.

---

## 12. Final Summary

- **Pattern:** interval dynamic programming.
- **Setup:** sort the cuts, add 0 and n.
- **Transition:** dp[i][j] = c[j] - c[i] + min over k of dp[i][k] + dp[k][j].
- **Time:** O(m^3); **Space:** O(m^2).

---

# Practice in the code editor

## Problem

Given a wooden stick of length n units. The stick is labelled from 0 to n. For example, a stick of length 6 is labelled with the positions 0, 1, 2, 3, 4, 5 and 6.

Given an integer array cuts where cuts[i] denotes a position you should perform a cut at.

You should perform the cuts in order, you can change the order of the cuts as you wish.

The cost of one cut is the length of the stick to be cut, the total cost is the sum of costs of all cuts. When you cut a stick, it will be split into two smaller sticks (i.e. the sum of their lengths is the length of the stick before the cut). Please refer to the first example for a better explanation.

Return the minimum total cost of the cuts.

Input format: the first line is n, the length of the stick. The second line is m, the number of cuts. The third line has the m values of cuts.

Output format: a single integer, the minimum total cost of the cuts.

## Examples

**Example 1**

```
Input:  n = 7, cuts = [1,3,4,5]
Output: 16
```

Using cuts order = [1, 3, 4, 5] as in the input, the first cut is done to a rod of length 7 so the cost is 7. The second cut is done to a rod of length 6 (i.e. the second part of the first cut), the third is done to a rod of length 4 and the last cut is to a rod of length 3. The total cost is 7 + 6 + 4 + 3 = 20. Rearranging the cuts to be [3, 5, 1, 4] for example will lead to a scenario with total cost = 16 (7 + 4 + 3 + 2 = 16).
**Example 2**

```
Input:  n = 9, cuts = [5,6,1,4,2]
Output: 22
```

If you try the given cuts ordering the cost will be 25. There are many orderings with total cost <= 25, for example, the order [4, 6, 5, 2, 1] has total cost = 22 which is the minimum possible.

## Constraints

- `2 <= n <= 10^6`
- `1 <= cuts.length <= min(n - 1, 100)`
- `1 <= cuts[i] <= n - 1`
- `All the integers in cuts array are distinct.`

## Hints

<details><summary>Hint 1</summary>

Sort the cuts and add the two ends 0 and n, so every piece of stick that ever exists lies between two positions of that list.

</details>

<details><summary>Hint 2</summary>

Whichever cut you make first inside a piece, it costs the full length of that piece, and it splits the piece into two independent smaller pieces.

</details>

<details><summary>Hint 3</summary>

Let dp[i][j] be the minimum cost to make all cuts strictly between positions c[i] and c[j]. Then dp[i][j] = (c[j] - c[i]) + min over i < k < j of dp[i][k] + dp[k][j].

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
7
4
1 3 4 5
```

Expected output:

```
16
```
**Test 2**

Input:

```
9
5
5 6 1 4 2
```

Expected output:

```
22
```

