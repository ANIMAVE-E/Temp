# Phoenix and Balance

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: math, number-theory, powers-of-two · Category: Math And Number Theory

> Split n coins with weights 2 to the power 1 through n into 2 equal sized piles, minimizing the absolute difference between pile totals, using a direct construction pairing the largest coin with the smallest ones.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1348a-phoenix-and-balance  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1348a-phoenix-and-balance

## Problem Statement

There are n coins, where n is even, with weights 2 to the power 1, 2 to the power 2, and so on up to 2 to the power n. Split these coins into 2 piles, each containing exactly half of the coins, and find the minimum possible absolute difference between the total weight of the 2 piles.

![Splitting coins whose weights are consecutive powers of 2 into 2 equally sized piles, aiming to make their totals as close as possible.](../images/cf-1348a-phoenix-and-balance/1786378825741-382938848.png)

*Splitting coins whose weights are consecutive powers of 2 into 2 equally sized piles, aiming to make their totals as close as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Split n coins with weights 2 to the power 1 through n into 2 piles of n over 2 coins each, minimizing the absolute difference between pile totals. |
| Input | The even number of coins n. |
| Output | The minimum possible absolute difference between the 2 pile totals. |
| Constraints | n stays small enough that a direct closed form answer is expected rather than heavy computation. |
| Requirements | Both piles must contain exactly half of the n coins, with every coin placed in exactly 1 of the 2 piles. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Dominant term balancing, recognizing that the single largest coin outweighs every smaller coin combined, so the best strategy pairs it with only the smallest coins while giving the opposing pile every coin from the middle range. |
| Difficulty | Beginner |
| Tags | Math, Number Theory, Powers of Two |
| Interview Focus | Recognizing that a power of 2 always exceeds the sum of every smaller power of 2 combined, and using that fact to construct the most balanced possible fixed size split. |

---

## Understand the Problem

Since each coin's weight doubles the previous one, the largest coin alone weighs more than every other coin combined, because the sum of 2 to the power 1 through 2 to the power n minus 1 equals 2 to the power n minus 2, just short of the largest coin's own weight. This means whichever pile does not contain the largest coin needs to be made as heavy as possible using its own limited coin count, which is best achieved by giving that pile every coin from the middle range of sizes, while the pile containing the largest coin is padded out using only the very smallest coins available.

> **A Simple Way to Picture This**
> 
> Picture the biggest coin as an unstoppable heavyweight, so instead of fighting it directly, load the opposing pile with a whole cluster of solid middleweight coins, and let the heavyweight's own pile fill its remaining slots with only the lightest coins available.

---

## Understand with Examples

### Example: n equals 4

The coins weigh 2, 4, 8, and 16. Placing the smallest coin, 2, together with the largest coin, 16, into 1 pile, and placing the 2 middle coins, 4 and 8, into the other pile, gives totals of 18 and 12, an absolute difference of 6. Checking every other possible balanced split confirms none can do better than this.

![Pairing the smallest coin with the largest, against the 2 middle coins together, achieves the smallest possible difference of 6 for 4 coins.](../images/cf-1348a-phoenix-and-balance/1786378827929-810664518.png)

*Pairing the smallest coin with the largest, against the 2 middle coins together, achieves the smallest possible difference of 6 for 4 coins.*

### Example: n equals 6

The coins weigh 2, 4, 8, 16, 32, and 64. Placing the 2 smallest coins, 2 and 4, together with the largest coin, 64, into 1 pile, and placing the 3 middle coins, 8, 16, and 32, into the other pile, gives totals of 70 and 56, an absolute difference of 14, which turns out to be the smallest achievable difference for 6 coins.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the largest coin's weight exceeds the combined weight of every other coin, since consecutive powers of 2 always sum to just under the next power.  
>   
> Observation 2: since the largest coin cannot be balanced by anything smaller than itself alone, the pile without it should be made as heavy as its coin count allows, using the biggest coins available to it.  
>   
> Observation 3: giving the non largest coin pile every coin from the middle range of sizes maximizes its total under the fixed coin count constraint.  
>   
> Observation 4: the pile with the largest coin then fills its remaining slots using only the very smallest coins, since those coins barely add anything to its already dominant total.  
>   
> Observation 5: working out the totals for this specific construction produces a clean, simplifiable closed form expression.

![Balancing the unbeatable largest coin means maximizing the opposing pile's total using the biggest coins it is still allowed to use.](../images/cf-1348a-phoenix-and-balance/1786378829651-129949279.png)

*Balancing the unbeatable largest coin means maximizing the opposing pile's total using the biggest coins it is still allowed to use.*

This turns the problem into constructing 1 specific, provably optimal split and simplifying its resulting difference directly.

---

## Brute Force Solution

A brute force approach might try every possible way of choosing exactly half of the coins for 1 pile, computing the resulting difference for each choice and tracking the smallest difference found.

### Step by step algorithm

- List every coin weight from 2 to the power 1 up to 2 to the power n.
- Generate every possible way to choose exactly half of these coins for the first pile.
- For each choice, compute the total weight of the first pile and the second pile.
- Compute the absolute difference between these 2 totals.
- Track and report the smallest difference found across every possible choice.

![Trying every possible balanced split directly repeats an enormous amount of work that a direct construction avoids.](../images/cf-1348a-phoenix-and-balance/1786378831462-548478652.png)

*Trying every possible balanced split directly repeats an enormous amount of work that a direct construction avoids.*

**python**

```python
from itertools import combinations

def brute_force(n):
    weights = [2 ** i for i in range(1, n + 1)]
    total = sum(weights)
    best = None

    for combo in combinations(range(n), n // 2):
        pile_sum = sum(weights[i] for i in combo)
        diff = abs(pile_sum - (total - pile_sum))
        if best is None or diff < best:
            best = diff

    return best
```

**java**

```java
static long bruteForce(int n) {
    // Try every possible way to choose half the coins for 1 pile
    // directly, tracking the smallest difference found.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n) {
    // Try every possible way to choose half the coins for 1 pile
    // directly, tracking the smallest difference found.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible balanced split is generated directly, guaranteeing correctness by exhaustive search.
- The difference is computed fresh for each split, matching the problem's requirement exactly.
- This approach works correctly on small numbers of coins, but the number of possible splits grows combinatorially, far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Generating every possible way to choose half of the coins means the number of splits to check grows combinatorially with the number of coins, which becomes impractical well before reaching the actual problem's guaranteed scale, even though that scale itself is fairly small.

> **Time and Space Complexity**
> 
> Time: grows combinatorially with the number of coins, from generating every possible balanced split.  
> Space: proportional to the number of coins for each generated split.

This motivates constructing the optimal split directly, using the observation that the largest coin dominates every smaller coin combined.

---

## Optimize the Solution

Construct 1 pile from the largest coin together with the smallest handful of coins needed to fill its remaining slots, and construct the other pile from every coin in the middle range of sizes, then compute and simplify the resulting difference directly.

![Constructing the specific optimal split directly, rather than searching, replaces the combinatorial search entirely.](../images/cf-1348a-phoenix-and-balance/1786378833189-743632996.png)

*Constructing the specific optimal split directly, rather than searching, replaces the combinatorial search entirely.*

- Place the largest coin, 2 to the power n, into the first pile.
- Fill the remaining slots of the first pile using the smallest available coins, 2 to the power 1 up through 2 to the power n over 2 minus 1.
- Place every remaining coin, from 2 to the power n over 2 up through 2 to the power n minus 1, into the second pile.
- Compute the total weight of each pile using the formula for a sum of consecutive powers of 2.
- Compute the absolute difference between the 2 totals directly from these formulas.

---

## Optimized Solution

### Dry run for n equals 6

The first pile contains 2 to the power 6, plus the 2 smallest coins, 2 to the power 1 and 2 to the power 2, giving a total of 64 plus 2 plus 4, which is 70. The second pile contains 2 to the power 3, 2 to the power 4, and 2 to the power 5, giving a total of 8 plus 16 plus 32, which is 56. The absolute difference is 70 minus 56, which is 14, matching the earlier worked example.

### Why This Works

Since the sum of every coin smaller than the largest one falls just short of the largest coin's own weight, no split can ever come close to balancing the largest coin using only a handful of the smallest coins, so those smallest coins should instead be spent as cheaply as possible, padding out the largest coin's own pile without adding much extra weight. Meanwhile, giving the opposing pile every coin from the middle range of sizes maximizes what that pile can achieve under its fixed coin count, since those coins are the next biggest available once the true largest coin and the smallest padding coins are already accounted for. Working out both totals using the standard formula for summing consecutive powers of 2 shows their difference simplifies cleanly to 2 to the power n over 2 plus 1, minus 2.

![The optimal construction's difference simplifies down to a clean power of 2 expression once both pile totals are worked out.](../images/cf-1348a-phoenix-and-balance/1786378834953-989647500.png)

*The optimal construction's difference simplifies down to a clean power of 2 expression once both pile totals are worked out.*

### Code walkthrough

**python**

```python
def solve(n):
    return (1 << (n // 2 + 1)) - 2
```

**java**

```java
static long solve(int n) {
    return (1L << (n / 2 + 1)) - 2;
}
```

**cpp**

```cpp
long long solve(int n) {
    return (1LL << (n / 2 + 1)) - 2;
}
```

---

## Further Optimization (If Possible)

Since the answer is computed directly from a single closed form expression involving only n, with no iteration or search of any kind, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> The answer depends only on n itself through a fixed formula, computed in constant time, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every balanced split) | Combinatorial in the number of coins | Proportional to the number of coins per split | Correct on tiny values only, unnecessary given the direct formula available. |
| Direct construction and closed form | O(1) | O(1) | The expected and correct approach, built from a provably optimal construction. |

---

## Key Takeaways

The core idea is that the single largest coin always outweighs every smaller coin combined, so the best split pairs the largest coin with only the smallest coins, while the opposing pile takes every coin from the middle range of sizes, producing a clean closed form answer.

### Common Mistakes

- Trying to balance the largest coin directly against a mix of coins instead of isolating it with only the smallest padding coins.
- Miscounting how many coins belong in each pile, especially off by 1 errors around the midpoint of the size range.
- Forgetting that the formula depends on integer division of n by 2, requiring n to be even as guaranteed by the problem.
- Attempting to search for the answer instead of recognizing the direct closed form construction.

### Edge Cases

| Case | Detail |
|---|---|
| n equal to 2, the smallest allowed value | Correctly reduces to a single coin per pile, giving a difference of 2. |
| A moderately sized n where the middle range pile is large | Correctly handled by the same formula, regardless of how many coins fall in the middle range. |
| The largest allowed value of n | Correctly computed using the same closed form, staying well within standard integer ranges. |
| Verifying the construction directly for a small n by hand | Confirms the formula matches an exhaustive search of every possible split. |

### Interview Tips

This problem rewards recognizing the specific numerical fact that powers of 2 always dominate the sum of every smaller power, and using that fact to construct a specific split rather than searching blindly. Clearly explaining why the smallest coins are best spent as cheap padding, not as genuine balancing weight, demonstrates strong quantitative reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the coin weights were not powers of 2 but some other rapidly growing sequence, think about whether the same dominant term argument still applies.  
>   
> If they say what if the piles did not need to be exactly equal in size, think about how removing that constraint would let the smallest coins balance the largest one far more effectively.  
>   
> If they say can you prove no other split does better, think about how the largest coin's dominance forces any competing pile to maximize its own total using the biggest coins still available to it.

### Interview Follow up Questions

- How would this approach change if the piles were allowed to have different sizes instead of being exactly equal?
- Can you prove why no other balanced split can beat the construction using the middle range of coins?
- What would change if the coin weights grew according to a different formula instead of consecutive powers of 2?
- How would you adapt this reasoning if 3 piles were required instead of 2?

### Pattern Connections

- Dominant term balancing, a pattern that recurs whenever 1 element in a rapidly growing sequence outweighs every other element combined.
- Constructive proof through direct construction, a valuable technique for confirming optimality without exhaustive search.
- Summing consecutive powers of 2, a foundational identity used across many number theory problems.

> **Complexity Summary**
> 
> The direct construction and closed form approach runs in O(1) time and O(1) space, computing the answer directly from n.

---

## Final Summary

- Pattern: dominant term balancing using a direct construction.
- Core Idea: the largest coin outweighs every smaller coin combined, so pairing it with only the smallest coins, against a pile of every middle sized coin, is provably optimal.
- Time: O(1), from a single closed form formula.
- Space: O(1), no additional data structures needed.
- Most Important Observation: a power of 2 always exceeds the sum of every smaller power of 2 combined.
- Interview Difficulty: beginner, once the dominant term observation is made, the rest follows directly.
- One line memory trick: pair the biggest coin with the smallest ones, and let the middle sized coins form the other pile.

---

# Practice in the code editor

## Problem

Phoenix has n coins with weights 2^1, 2^2, ..., 2^n. He knows that n is even.

He wants to split the coins into two piles such that each pile has exactly n/2 coins and the difference of weights between the two piles is minimized. Formally, let a be the sum of weights in the first pile and b the sum of weights in the second pile. Help Phoenix minimize |a - b|, the absolute value of a - b.

Every coin must be put into exactly one of the two piles.

The original Codeforces problem has several test cases per input; this version reads a single value of n.

Input format: a single line with one even integer n.

Output format: print a single integer, the minimum possible value of |a - b|.

## Examples

**Example 1**

```
Input:  n = 4
Output: 6
```

The coins weigh 2, 4, 8 and 16. Putting 2 and 16 in one pile and 4 and 8 in the other gives 18 and 12, so the difference is 6, which is the minimum.
**Example 2**

```
Input:  n = 2
Output: 2
```

There are two coins, 2 and 4, one in each pile, so the difference is 2.
**Example 3**

```
Input:  n = 6
Output: 14
```

The best split is {2, 4, 64} and {8, 16, 32}, giving 70 and 56, a difference of 14.

## Constraints

- `2 <= n <= 30`
- `n is even`

## Hints

<details><summary>Hint 1</summary>

The largest coin's weight exceeds the sum of every smaller coin combined.

</details>

<details><summary>Hint 2</summary>

Pair the largest coin with only the smallest coins to fill out its pile.

</details>

<details><summary>Hint 3</summary>

Give the other pile every coin from the middle range of sizes.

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
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const n = Number(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
```

Expected output:

```
6
```

