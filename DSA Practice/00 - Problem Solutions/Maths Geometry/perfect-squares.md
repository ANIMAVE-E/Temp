# Perfect Squares

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: dynamic-programming, math · Category: Maths Geometry

> Brute force to optimized: uncached recursion trying every square combination versus a bottom-up dp table reusing smaller-value answers.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/perfect-squares  
Code editor: https://algorithmxlr8.io/solve-dsa/perfect-squares

## 1. Problem Statement

**Problem Summary:** Given an integer n, return the fewest number of perfect square numbers (1, 4, 9, 16, and so on) that sum exactly to n.

![](../images/perfect-squares/1785406530113-190234727.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, a positive integer |
| Output | The minimum count of perfect squares summing to n |
| Goal | Find this without exploring every combination of squares independently |
| Constraints | 1 <= n <= 10000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The answer for n depends on the answer for smaller values (n minus some square) | Dynamic programming, building up answers from smaller subproblems |
| Many different square choices lead back to the same smaller remaining value | Overlapping subproblems, worth caching instead of recomputing |

---

## 3. Understand the Problem

Find the smallest number of perfect squares (each at least 1) that add up to exactly n.

> **Analogy: Making Change With the Fewest Coins, Where Coin Values Are Perfect Squares**
> 
> Picture making change for an amount n using coins whose values are exactly the perfect squares (1, 4, 9, 16, ...), and needing the fewest coins possible. Just like coin change, the fewest-coins answer for a given amount can be built from the fewest-coins answers of smaller amounts.

![](../images/perfect-squares/1785406532194-702115386.png)

*The answer for i is 1 plus the best answer for i minus some perfect square*

---

## 4. Understand with Examples

### Example: n = 12

12 = 4 + 4 + 4, three perfect squares, the fewest possible.

### Example: n = 13

13 = 4 + 9, just two perfect squares.

---

## 5. How Should We Think?

Before exploring every possible combination of squares recursively from scratch, notice that the answer for a given n only depends on the answers for smaller values, values that get recomputed over and over across different combinations.

> 💡 **Building the Intuition**
> 
> Observation 1: If the first square chosen is j squared, the remaining problem is exactly "fewest squares summing to n minus j squared," a smaller version of the same problem.  
>   
> Observation 2: Trying every valid j squared at most n, and taking the best result plus 1, gives the answer for n.  
>   
> Observation 3: Many different choices of the first square, across many different top-level values of n, end up asking about the SAME smaller remaining value, redundant work if not cached.  
>   
> Observation 4: Building a table of answers from 0 up to n, in order, ensures every smaller answer is already available (computed once) when it is needed for a larger one.

This leads to a bottom-up dynamic programming table, where dp[i] is built from previously computed dp values at i minus each valid perfect square.

---

## 6. Brute Force Solution

Recursively try every valid perfect square as the first pick, and recurse on the remainder, without caching any results.

### Step by step algorithm

- For a given remaining amount, try every perfect square j squared that is at most that amount.
- Recursively solve for the remainder after subtracting that square, and add 1 to the result.
- Take the minimum over every choice of square.

![](../images/perfect-squares/1785406534038-557542330.png)

*Brute force flow: recursively try every square, re-solving overlapping subproblems repeatedly*

**python**

```python
def num_squares(n):
    def helper(remaining):
        if remaining == 0:
            return 0
        best = float('inf')
        j = 1
        while j * j <= remaining:
            best = min(best, 1 + helper(remaining - j * j))   # no caching, recomputes shared subproblems
            j += 1
        return best
    return helper(n)
```

**java**

```java
public class Main {
    static int helper(int remaining) {
        if (remaining == 0) return 0;
        int best = Integer.MAX_VALUE;
        for (int j = 1; j * j <= remaining; j++) {
            best = Math.min(best, 1 + helper(remaining - j * j));   // no caching, recomputes shared subproblems
        }
        return best;
    }

    static int numSquares(int n) {
        return helper(n);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int helper(int remaining) {
    if (remaining == 0) return 0;
    int best = INT_MAX;
    for (int j = 1; j * j <= remaining; j++) {
        best = min(best, 1 + helper(remaining - j * j));      // no caching, recomputes shared subproblems
    }
    return best;
}

int numSquares(int n) {
    return helper(n);
}
```

### Why the code is written this way

- Every call re-explores every possible square choice from scratch, with no memory of previously solved remainders.
- The same remainder value can be reached through many different combinations of earlier square choices, each triggering a fresh, identical computation.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential, since overlapping subproblems are recomputed repeatedly without caching.  
> **Space:** O(square root of n) for the recursion depth.

**Limitation:** the same remaining amount is solved over and over across different branches of the recursion tree, wasting enormous effort that a simple lookup table would avoid entirely.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why recomputing is wasteful: many different sequences of square choices lead back to the exact same remaining amount, and each one re-derives the same answer independently.  
>   
> What to cache: the fewest-squares answer for every amount from 0 up to n, built once and reused whenever needed.  
>   
> How to build it in order: since dp[i] only depends on dp values at STRICTLY SMALLER indices (i minus a positive square), computing dp from 0 upward guarantees every value dp[i] needs is already finished.  
>   
> The core idea: build a table dp[0..n], where dp[i] is 1 plus the best dp value among i minus every perfect square at most i, computed once per value.

Build an array dp of size n plus 1, with dp[0] equal to 0. For each i from 1 to n, try every perfect square j squared at most i, and set dp[i] to the minimum of 1 plus dp[i minus j squared] over all such j. Return dp[n].

---

## 9. Optimized Solution

### Dry run for n = 12

| i | Candidates (i - j*j) | dp[i] |
|---|---|---|
| 1 | dp[0]+1 | 1 |
| 4 | dp[3]+1 or dp[0]+1 | 1 |
| 8 | dp[7]+1 or dp[4]+1 | 2 |
| 12 | dp[11]+1, dp[8]+1, dp[3]+1 | 3 |

![](../images/perfect-squares/1785406535806-473942908.png)

*Optimized flow: build the dp table once, from smaller values upward*

**python**

```python
def num_squares(n):
    dp = [float('inf')] * (n + 1)
    dp[0] = 0
    for i in range(1, n + 1):
        j = 1
        while j * j <= i:
            dp[i] = min(dp[i], dp[i - j * j] + 1)     # reuse the already-computed smaller answer
            j += 1
    return dp[n]
```

**java**

```java
public class Main {
    static int numSquares(int n) {
        int[] dp = new int[n + 1];
        Arrays.fill(dp, Integer.MAX_VALUE);
        dp[0] = 0;
        for (int i = 1; i <= n; i++) {
            for (int j = 1; j * j <= i; j++) {
                dp[i] = Math.min(dp[i], dp[i - j * j] + 1);   // reuse the already-computed smaller answer
            }
        }
        return dp[n];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numSquares(int n) {
    vector<int> dp(n + 1, INT_MAX);
    dp[0] = 0;
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j * j <= i; j++) {
            dp[i] = min(dp[i], dp[i - j * j] + 1);       // reuse the already-computed smaller answer
        }
    }
    return dp[n];
}
```

### Why This Works

Since dp[i] only depends on dp values at strictly smaller indices, building the table from 0 upward guarantees every value it needs is already finished. Each dp[i] is computed exactly once, by trying every perfect square that could have been the last one added, and reusing the already-solved answer for what remained before it.

> **Time and Space Complexity**
> 
> **Time:** O(n times square root of n), for every i, trying every square up to it.  
> **Space:** O(n) for the dp table.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (uncached recursion) | Exponential | O(square root of n) | Correct, but far too slow beyond small n. |
| Optimized (bottom-up dynamic programming) | O(n times square root of n) | O(n) | The expected answer, a dramatic complexity improvement. |

---

## 11. Key Takeaways

Perfect Squares is a direct application of the coin-change dynamic programming pattern, where the "coin values" happen to be perfect squares; the fewest-squares answer for any amount only depends on fewest-squares answers for smaller amounts.

### Common Mistakes

- Forgetting to initialize dp[0] to 0, the base case representing "zero squares needed for zero remaining."
- Recomputing the same subproblem repeatedly instead of building the table bottom-up.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n is itself a perfect square | The answer is 1. |
| n = 1 | The answer is 1 (1 squared). |

### Interview Tips

Framing this explicitly as "coin change, where the coins are perfect squares" is the fastest way to connect it to a well-known dynamic programming pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"this looks like a classic problem"**, think: it is Coin Change, with perfect squares as the coin denominations.

### Interview Follow-up Questions

- How would Lagrange's four-square theorem (every number is expressible as the sum of at most 4 squares) let you answer this in O(square root of n) time instead?
- How would this change if you also needed to know WHICH squares were used, not just the count?

### Pattern Connections

- Coin Change, the direct parent pattern this problem matches exactly, with perfect squares as denominations.
- Any "fewest items summing to a target" dynamic programming problem.

> **Complexity Summary**
> 
> The brute force runs in exponential time; the optimized dynamic programming approach runs in O(n times square root of n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** bottom-up dynamic programming, the same pattern as Coin Change, with perfect squares as denominations.
- **Core Idea:** dp[i] is 1 plus the best dp value among i minus every perfect square at most i, built once from smaller values upward.
- **Time:** exponential for the brute force, O(n times square root of n) for the optimized approach.
- **Space:** O(square root of n) for the brute force's recursion, O(n) for the optimized dp table.
- **Most Important Observation:** this is Coin Change with perfect squares as the coin values, and shares its overlapping-subproblem structure.
- **Interview Difficulty:** straightforward once recognized as a coin-change variant.
- **One line memory trick:** coin change, coins are perfect squares.

---

# Practice in the code editor

## Problem

Given an integer n, return the least number of perfect square numbers that sum to n.

A perfect square is an integer that is the square of an integer; in other words, it is the product of some integer with itself. For example, 1, 4, 9, and 16 are perfect squares while 3 and 11 are not.

The same perfect square may be used any number of times. Since 1 is a perfect square, every positive n can be written as such a sum, so an answer always exists. By Lagrange's four-square theorem the answer is never more than 4.

Input format: A single line containing the integer n.

Output format: Print a single integer, the least number of perfect squares that sum to n.

## Examples

**Example 1**

```
Input:  n = 12
Output: 3
```

12 = 4 + 4 + 4. No two perfect squares add up to 12.
**Example 2**

```
Input:  n = 13
Output: 2
```

13 = 4 + 9.
**Example 3**

```
Input:  n = 1
Output: 1
```

1 is itself a perfect square.

## Constraints

- `1 <= n <= 10^4`

## Hints

<details><summary>Hint 1</summary>

This is Coin Change, with perfect squares as the coin denominations.

</details>

<details><summary>Hint 2</summary>

Build a dp table where dp[i] is the fewest squares summing to i.

</details>

<details><summary>Hint 3</summary>

dp[i] is 1 plus the best dp value among i minus every perfect square at most i.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Print the fewest number of perfect squares summing to n.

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

        // Write your solution here.
        // Print the fewest number of perfect squares summing to n.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print the fewest number of perfect squares summing to n.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const n = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.
// Print the fewest number of perfect squares summing to n.

```

## Sample test cases

**Test 1**

Input:

```
12
```

Expected output:

```
3
```
**Test 2**

Input:

```
13
```

Expected output:

```
2
```

