# Integer Break

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: dynamic-programming, math · Category: Maths Geometry

> Brute force to optimized: uncached recursion over every possible split versus the mathematical shortcut of repeatedly breaking off pieces of size 3.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/integer-break  
Code editor: https://algorithmxlr8.io/solve-dsa/integer-break

## 1. Problem Statement

**Problem Summary:** Given an integer n, break it into the sum of at least two positive integers, and maximize the product of those integers. Return the maximum product achievable.

![](../images/integer-break/1785406614637-246428588.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, an integer at least 2 |
| Output | The maximum product of some way of writing n as a sum of at least two positive integers |
| Goal | Find the optimal split without checking every possible partition of n |
| Constraints | 2 <= n <= 58 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The best product for n depends on the best product for smaller remainders | Dynamic programming, building up the answer from smaller values |
| A well-known mathematical fact: breaking into parts of size 3 maximizes the product | A direct greedy/mathematical shortcut, once the pattern is recognized |

---

## 3. Understand the Problem

Split n into two or more positive integers that add up to n, choosing the split that makes their product as large as possible.

> **Analogy: Cutting a Rope Into Pieces to Maximize the Product of Their Lengths**
> 
> Picture a rope of length n that must be cut into at least two pieces, and needing to choose the cut points so that multiplying together the lengths of all the pieces gives the largest possible result.

![](../images/integer-break/1785406616386-947020735.png)

*The best product for n builds on the best products (or raw values) of smaller pieces*

---

## 4. Understand with Examples

### Example: n = 2

The only valid split is 1 + 1, giving a product of 1.

### Example: n = 10

Splitting into 3 + 3 + 4 gives the maximum product, 3 times 3 times 4 = 36.

---

## 5. How Should We Think?

Before checking every possible way to partition n, notice the best product for n can be built from the best products (or raw values) of smaller pieces.

> 💡 **Building the Intuition**
> 
> Observation 1: If the first piece cut off has size j, the rest of the rope, of length n minus j, can either be left as one piece OR split further, whichever gives a larger contribution.  
>   
> Observation 2: This means the best product for n minus j is the LARGER of just leaving it as (n minus j) itself, or the best product from further splitting it, dp[n minus j].  
>   
> Observation 3: Trying every possible first piece j, and taking the best result, builds dp[n] directly from smaller, already-solved values.  
>   
> Observation 4: A well-known mathematical fact accelerates this further, breaking a number into pieces of size 3 (with a final piece of 2 or 4 to handle the remainder) always maximizes the product, since 3 is the integer closest to e, the mathematically optimal piece size for this kind of problem.

This leads to two valid strategies: build a dynamic programming table from smaller values upward, or directly apply the "break into 3s" mathematical shortcut once it is recognized.

---

## 6. Brute Force Solution

Recursively try every possible size for the first piece, and recurse on the rest, without caching any results.

### Step by step algorithm

- For a given remaining length, try every possible first piece size from 1 up to that length minus 1.
- Recursively find the best product for the remainder, comparing leaving it whole versus splitting it further.
- Multiply the first piece by the better of those two options, and take the best result across every choice of first piece.

![](../images/integer-break/1785406617857-146875132.png)

*Brute force flow: recursively try every first piece, recomputing shared subproblems*

**python**

```python
def integer_break(n):
    def helper(remaining):
        if remaining == 1:
            return 1
        best = 0
        for j in range(1, remaining):
            rest = max(remaining - j, helper(remaining - j))    # leave whole, or split further
            best = max(best, j * rest)                              # no caching, recomputes shared work
        return best
    return helper(n)
```

**java**

```java
public class Main {
    static int helper(int remaining) {
        if (remaining == 1) return 1;
        int best = 0;
        for (int j = 1; j < remaining; j++) {
            int rest = Math.max(remaining - j, helper(remaining - j));   // leave whole, or split further
            best = Math.max(best, j * rest);                                  // no caching
        }
        return best;
    }

    static int integerBreak(int n) {
        return helper(n);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int helper(int remaining) {
    if (remaining == 1) return 1;
    int best = 0;
    for (int j = 1; j < remaining; j++) {
        int rest = max(remaining - j, helper(remaining - j));    // leave whole, or split further
        best = max(best, j * rest);                                  // no caching
    }
    return best;
}

int integerBreak(int n) {
    return helper(n);
}
```

### Why the code is written this way

- Every possible first piece is tried, and the remainder is recursively solved from scratch each time.
- The same remainder value gets fully re-solved across many different branches of the recursion tree.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential, due to repeated recomputation of overlapping subproblems.  
> **Space:** O(n) for the recursion depth.

**Limitation:** the same remaining length is solved over and over across different branches; caching those results (or recognizing the mathematical shortcut) removes almost all of that repeated work.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why recomputing subproblems is wasteful: the best product for a given remaining length never changes no matter how it was reached, so solving it once and reusing that answer is sufficient.  
>   
> What a bottom-up dp table looks like: dp[i] holds the best product achievable for length i, built from dp values (or raw lengths) at smaller indices.  
>   
> What the mathematical shortcut reveals: repeatedly breaking off pieces of size 3 (using a final piece of 2 or 4 to cleanly use up the remainder, since breaking further would only hurt) always gives the optimal product, a fact that can replace the dp table entirely once trusted.  
>   
> The core idea: either build a dp table bottom-up, reusing smaller answers, or directly apply the break-into-3s rule for an O(1) formula-based solution.

Special-case n equal to 2 (answer 1) and n equal to 3 (answer 2), since breaking either further only hurts. For any larger n, repeatedly multiply the running product by 3 and subtract 3 from n, until n is 4 or less, then multiply by whatever remains (which will be 2, 3, or 4).

---

## 9. Optimized Solution

### Dry run for n = 10

| Step | Running product | n remaining |
|---|---|---|
| Start | 1 | 10 |
| Break off a 3 | 3 | 7 |
| Break off another 3 | 9 | 4 |
| n is now 4 or less, multiply by the remainder | 9 times 4 = 36 | done |

![](../images/integer-break/1785406619442-220730774.png)

*Optimized flow: repeatedly break off pieces of size 3, the mathematically optimal piece size*

**python**

```python
def integer_break(n):
    if n == 2:
        return 1
    if n == 3:
        return 2
    product = 1
    while n > 4:
        product *= 3                # 3 is the optimal piece size to repeatedly break off
        n -= 3
    return product * n              # multiply in whatever remains (2, 3, or 4)
```

**java**

```java
public class Main {
    static int integerBreak(int n) {
        if (n == 2) return 1;
        if (n == 3) return 2;
        int product = 1;
        while (n > 4) {
            product *= 3;                // 3 is the optimal piece size to repeatedly break off
            n -= 3;
        }
        return product * n;              // multiply in whatever remains (2, 3, or 4)
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int integerBreak(int n) {
    if (n == 2) return 1;
    if (n == 3) return 2;
    int product = 1;
    while (n > 4) {
        product *= 3;                    // 3 is the optimal piece size to repeatedly break off
        n -= 3;
    }
    return product * n;                  // multiply in whatever remains (2, 3, or 4)
}
```

### Why This Works

Breaking a number into equal pieces close to the mathematical constant e (approximately 2.718) maximizes the product of the pieces, and among integers, 3 is the closest to e, making it the optimal repeated piece size. Special-casing n of 2 and 3 avoids ever breaking down to a piece of size 1, which always hurts the product (multiplying by 1 never helps), and stopping once 4 or less remains, then using that remainder directly (2, 3, or 4, never further split), completes the optimal breakdown.

> **Time and Space Complexity**
> 
> **Time:** O(n), one loop breaking off pieces of size 3.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (uncached recursion) | Exponential | O(n) | Correct, but far too slow beyond tiny n. |
| Optimized (break into 3s) | O(n) | O(1) | The expected answer, using the known mathematical optimum. |

---

## 11. Key Takeaways

Integer Break is a case where a dynamic programming solution works, but a direct mathematical insight, breaking into pieces of size 3 (mirroring the constant e) is provably optimal, replaces it entirely with a simple, fast loop.

### Common Mistakes

- Breaking all the way down to pieces of size 1, which always lowers the product rather than helping it.
- Not special-casing n equal to 2 or 3, where the "break into 3s" rule would otherwise force an invalid or suboptimal split.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 2 | Only 1 + 1 is possible, giving a product of 1. |
| n = 8 | Best split is 2 + 3 + 3 or equivalently other size-3-heavy splits, giving 18. |

### Interview Tips

Mentioning the connection to the mathematical constant e, and why breaking into 3s (over 2s or larger pieces) is provably optimal, demonstrates a deeper understanding than just presenting the dp table.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid a full dp table"**, think: repeatedly breaking off pieces of size 3 is provably optimal.

### Interview Follow-up Questions

- Can you prove why size-3 pieces beat size-2 pieces for maximizing the product?
- How would you solve this with a bottom-up dp table instead, and how does its result compare to the direct formula?

### Pattern Connections

- Any "optimal partition size" problem connected to the mathematical constant e.
- Dynamic programming problems that can be replaced by a direct greedy/mathematical shortcut once the optimal structure is proven.

> **Complexity Summary**
> 
> The brute force runs in exponential time. The optimized break-into-3s approach runs in O(n) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** a mathematical optimum (breaking into pieces of size 3) replacing a full dynamic programming table.
- **Core Idea:** repeatedly break off pieces of size 3, since 3 is the integer closest to e, the mathematically optimal piece size for maximizing a product; handle the final remainder (2, 3, or 4) directly.
- **Time:** exponential for the brute force, O(n) for the optimized approach.
- **Space:** O(n) for the brute force's recursion, O(1) for the optimized approach.
- **Most Important Observation:** breaking into pieces of size 1 always hurts the product; size 3 is provably the best repeated piece size.
- **Interview Difficulty:** the dp version is standard; knowing (or deriving) the size-3 mathematical shortcut is the higher-value insight.
- **One line memory trick:** break into pieces of 3; 3 is closest to e, the optimal piece size.

---

# Practice in the code editor

## Problem

Given an integer n, break it into the sum of k positive integers, where k >= 2, and maximize the product of those integers.

Return the maximum product you can get.

Notes:
- You must use at least two parts, so n itself is not a valid split (for n = 2 the only split is 1 + 1).
- The parts do not have to be different and their order does not matter.
- For every n in the allowed range the answer fits in a 32-bit signed integer.

Input format: a single integer n.

Output format: print a single integer, the maximum product.

## Examples

**Example 1**

```
Input:  n = 2
Output: 1
```

2 = 1 + 1, 1 x 1 = 1.
**Example 2**

```
Input:  n = 10
Output: 36
```

10 = 3 + 3 + 4, 3 x 3 x 4 = 36.
**Example 3**

```
Input:  n = 8
Output: 18
```

8 = 3 + 3 + 2, 3 x 3 x 2 = 18. Splitting into 4 + 4 gives only 16.

## Constraints

- `2 <= n <= 58`

## Hints

<details><summary>Hint 1</summary>

Breaking into pieces of size 3 is mathematically optimal (3 is closest to the constant e).

</details>

<details><summary>Hint 2</summary>

Special-case n = 2 and n = 3, where breaking into 3s does not directly apply.

</details>

<details><summary>Hint 3</summary>

For larger n, repeatedly break off 3s, then multiply in whatever remains (2, 3, or 4).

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
    // Print the maximum product of a split of n into >= 2 positive integers.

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
        // Print the maximum product of a split of n into >= 2 positive integers.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print the maximum product of a split of n into >= 2 positive integers.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const n = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.
// Print the maximum product of a split of n into >= 2 positive integers.

```

## Sample test cases

**Test 1**

Input:

```
2
```

Expected output:

```
1
```
**Test 2**

Input:

```
10
```

Expected output:

```
36
```

