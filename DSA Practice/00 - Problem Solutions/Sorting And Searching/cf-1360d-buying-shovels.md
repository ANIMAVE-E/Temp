# Buying Shovels

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: sorting, number-theory, divisors · Category: Sorting And Searching

> Find the minimum number of same sized packages, with size at most k, needed to total exactly n shovels, using a square root bounded divisor search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1360d-buying-shovels  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1360d-buying-shovels

## Problem Statement

Given a target number of shovels n and an allowed range of package sizes from 1 up to k, choose 1 package size within that range, buy some whole number of packages of exactly that size, and reach exactly n shovels total. Find the minimum possible number of packages needed.

![Choosing 1 package size from 1 up to k, and buying enough of that size to reach exactly n shovels, while minimizing the number of packages bought.](../images/cf-1360d-buying-shovels/1786389185330-535670420.png)

*Choosing 1 package size from 1 up to k, and buying enough of that size to reach exactly n shovels, while minimizing the number of packages bought.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of same sized packages, with size at most k, needed to total exactly n shovels. |
| Input | The target shovel count n and the largest allowed package size k. |
| Output | The minimum number of packages needed. |
| Constraints | Both n and k can be large enough that trying every possible package size directly is far too slow. |
| Requirements | Only 1 package size may be chosen, and it must evenly divide n, since every package bought is exactly that same size. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Largest bounded divisor search, recognizing that only divisors of n are usable package sizes at all, and that the largest such divisor within the allowed range minimizes the number of packages needed. |
| Difficulty | Beginner |
| Tags | Sorting, Number Theory, Divisors |
| Interview Focus | Recognizing that a package size only works if it evenly divides n, and that finding the largest such divisor within a range can be done efficiently by searching divisors only up to the square root of n. |

---

## Understand the Problem

Since every package bought must be exactly the same chosen size, and the total must equal n exactly, the chosen package size must evenly divide n. Among every divisor of n that does not exceed the allowed limit k, choosing the largest 1 always requires the fewest packages, since the number of packages needed is n divided by the chosen size, which shrinks as the size grows.

> **A Simple Way to Picture This**
> 
> Picture every way of splitting n shovels into equal sized groups, and picking the biggest group size that still fits within what the shop allows, since bigger groups always mean fewer trips.

---

## Understand with Examples

### Example: n equals 8, k equals 7

The divisors of 8 are 1, 2, 4, and 8, but 8 itself exceeds the allowed limit of 7, leaving 1, 2, and 4 as usable package sizes. The largest usable size is 4, requiring 8 divided by 4, which is 2 packages, the minimum possible.

![Among the usable divisors of 8 within the allowed limit of 7, choosing the largest, 4, needs only 2 packages.](../images/cf-1360d-buying-shovels/1786389187512-982474641.png)

*Among the usable divisors of 8 within the allowed limit of 7, choosing the largest, 4, needs only 2 packages.*

### Example: n equals 8, k equals 1

With the allowed limit restricted to just 1, the only usable package size is 1 itself, requiring all 8 packages to reach the target, since no larger divisor of 8 is available within this limit.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a package size only works if it evenly divides n, since otherwise no whole number of packages of that size could ever total exactly n.  
>   
> Observation 2: among every usable divisor, the largest 1 within the allowed limit always minimizes the number of packages needed.  
>   
> Observation 3: divisors of n always come in matching pairs that multiply together to give n, so searching only up to the square root of n finds every divisor.  
>   
> Observation 4: for each divisor found this way, both it and its matching partner should be checked against the allowed limit, since either 1 might be the larger usable divisor depending on the limit.  
>   
> Observation 5: tracking the smallest number of packages seen across every valid divisor found gives the final answer directly.

![Searching only up to the square root of n, and checking both members of each divisor pair, finds the largest usable divisor efficiently.](../images/cf-1360d-buying-shovels/1786389189252-726686528.png)

*Searching only up to the square root of n, and checking both members of each divisor pair, finds the largest usable divisor efficiently.*

This turns the problem into a square root bounded divisor search, checking each divisor pair against the allowed package size limit.

---

## Brute Force Solution

A brute force approach might try every possible package size from 1 up to the allowed limit directly, checking whether each one evenly divides n and tracking the size that requires the fewest packages.

### Step by step algorithm

- Start with the smallest package size, 1, as the current best choice.
- Try every package size from 1 up to the allowed limit.
- For each size, check whether it evenly divides n.
- If it does, compute the number of packages needed and compare it against the best found so far.
- Report the fewest number of packages found across every size tried.

![Trying every possible package size up to the allowed limit directly repeats far more work than searching divisors up to the square root of n.](../images/cf-1360d-buying-shovels/1786389191203-800968934.png)

*Trying every possible package size up to the allowed limit directly repeats far more work than searching divisors up to the square root of n.*

**python**

```python
def brute_force(n, k):
    best = n

    for size in range(1, k + 1):
        if n % size == 0:
            best = min(best, n // size)

    return best
```

**java**

```java
static long bruteForce(long n, long k) {
    // Try every possible package size up to the allowed limit directly,
    // checking divisibility and tracking the fewest packages needed.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return n;
}
```

**cpp**

```cpp
long long bruteForce(long long n, long long k) {
    // Try every possible package size up to the allowed limit directly,
    // checking divisibility and tracking the fewest packages needed.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return n;
}
```

### Why the code is written this way

- Every possible package size up to the allowed limit is checked directly, guaranteeing correctness by exhaustive search.
- The divisibility check ensures only genuinely usable package sizes are considered.
- This approach works correctly on small limits, but trying every size up to a potentially huge allowed limit grows far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Trying every possible package size up to the allowed limit means the work grows directly with that limit, which becomes completely impractical once it approaches the actual problem's guaranteed scale of up to 1 billion.

> **Time and Space Complexity**
> 
> Time: O(the allowed limit), from checking every possible package size up to it.  
> Space: O(1) additional space beyond the running best count.

This motivates searching only for actual divisors of n, bounded by its square root, instead of checking every possible size up to the allowed limit.

---

## Optimize the Solution

Search for divisors of n only up to its square root, and for each divisor found, check both it and its matching partner against the allowed limit, tracking the fewest packages needed across every valid candidate found this way.

![Checking only real divisor pairs of n, found through a square root bounded search, replaces scanning every possible size up to the allowed limit.](../images/cf-1360d-buying-shovels/1786389193279-630213283.png)

*Checking only real divisor pairs of n, found through a square root bounded search, replaces scanning every possible size up to the allowed limit.*

- Start with the fallback candidate of using package size 1, needing n packages.
- Search for divisors of n by checking every candidate value up to the square root of n.
- For each divisor found, compute its matching partner by dividing n by that divisor.
- Check both the divisor and its partner against the allowed limit, updating the best package count whenever either one fits within it.
- Report the fewest number of packages found once every divisor pair has been checked.

---

## Optimized Solution

### Dry run for n equals 8, k equals 7

Searching divisors up to the square root of 8, which is about 2.8, checking 1 and 2 as candidates. 1 divides 8, pairing with 8 itself, and since 1 is within the limit, it gives 8 packages, while 8 exceeds the limit and is skipped. 2 divides 8, pairing with 4, and both fit within the limit, giving 4 packages for size 2 and 2 packages for size 4. The best found across all of these is 2 packages, matching the earlier worked example.

### Why This Works

Since every divisor of n has a matching partner such that the 2 multiply together to give n, checking candidates only up to the square root of n is guaranteed to discover every divisor, either directly or through its partner. Checking both members of each pair against the allowed limit ensures no valid usable divisor is ever missed, and tracking the fewest packages needed across every valid candidate correctly identifies the largest usable divisor's result, since a larger divisor always requires proportionally fewer packages.

### Code walkthrough

**python**

```python
def solve(n, k):
    best = n
    i = 1
    while i * i <= n:
        if n % i == 0:
            d1, d2 = i, n // i
            if d1 <= k:
                best = min(best, n // d1)
            if d2 <= k:
                best = min(best, n // d2)
        i += 1
    return best
```

**java**

```java
static long solve(long n, long k) {
    long best = n;
    for (long i = 1; i * i <= n; i++) {
        if (n % i == 0) {
            long d1 = i, d2 = n / i;
            if (d1 <= k) best = Math.min(best, n / d1);
            if (d2 <= k) best = Math.min(best, n / d2);
        }
    }
    return best;
}
```

**cpp**

```cpp
long long solve(long long n, long long k) {
    long long best = n;
    for (long long i = 1; i * i <= n; i++) {
        if (n % i == 0) {
            long long d1 = i, d2 = n / i;
            if (d1 <= k) best = min(best, n / d1);
            if (d2 <= k) best = min(best, n / d2);
        }
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since every divisor of n can only be discovered by checking candidates up to its square root, and this search already achieves that bound directly, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Finding every divisor of n inherently requires checking candidates up to its square root in the worst case, which is already achieved directly, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every size up to the limit) | O(the allowed limit) | O(1) additional space | Correct but far too slow when the allowed limit is large. |
| Square root bounded divisor search | O(square root of n) | O(1) additional space | The expected and correct approach, directly exploiting how divisors pair up. |

---

## Key Takeaways

The core idea is that only divisors of n are usable package sizes, and searching for them up to the square root of n, checking both members of each matching pair against the allowed limit, efficiently finds the largest usable size and therefore the fewest packages needed.

### Common Mistakes

- Forgetting to check both members of a divisor pair, missing the larger 1 that might actually fit within the allowed limit.
- Searching for package sizes up to the allowed limit directly instead of searching for actual divisors of n.
- Forgetting the fallback candidate of package size 1, which is always valid regardless of the allowed limit.
- Using a loop bound that stops too early or too late relative to the true square root of n.

### Edge Cases

| Case | Detail |
|---|---|
| The allowed limit is at least as large as n itself | Correctly results in a single package of size n, needing just 1 package. |
| The allowed limit is exactly 1 | Correctly falls back to needing exactly n packages, 1 shovel each. |
| n is itself a prime number | Correctly handled, since its only divisors are 1 and itself. |
| n is a perfect square | Correctly handled, since its square root divisor pairs with itself. |

### Interview Tips

This problem rewards recognizing that only divisors of a target number are ever usable in problems requiring an exact equal split, and that searching for divisors efficiently only requires checking up to the square root, since they always pair up. Clearly explaining why checking both members of each pair matters demonstrates careful, complete reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the maximum number of packages instead of the minimum, think about how the smallest usable divisor, rather than the largest, would then be the target.  
>   
> If they say what if multiple different package sizes could be mixed together, think about how this would turn into a very different coin change style problem instead of a pure divisor search.  
>   
> If they say can you prove searching only up to the square root finds every divisor, think about why any divisor larger than the square root must pair with a divisor smaller than it.

### Interview Follow up Questions

- How would this approach change if the goal were to maximize the number of packages instead of minimizing it?
- What would change if multiple different package sizes could be mixed together in a single purchase?
- Can you prove that checking divisor candidates only up to the square root of n is sufficient to find every divisor?
- How would you adapt this approach if n could be extremely large, beyond what fits in a standard integer type?

### Pattern Connections

- Square root bounded divisor search, a foundational number theory technique used across many factor finding problems.
- Largest bounded value search, a pattern that recurs whenever the best answer is the largest value satisfying some constraint.
- Exploiting the pairing structure of divisors, a widely useful idea for efficiently enumerating factors of a number.

> **Complexity Summary**
> 
> The square root bounded divisor search approach runs in O(square root of n) time, using O(1) additional space.

---

## Final Summary

- Pattern: largest bounded divisor search using the square root pairing structure.
- Core Idea: only divisors of n are usable package sizes, and the largest 1 within the allowed limit minimizes the number of packages needed.
- Time: O(square root of n), from searching divisor candidates up to that bound.
- Space: O(1) additional space beyond the running best count.
- Most Important Observation: divisors of n always pair up to multiply back to n, so searching only up to the square root finds every 1.
- Interview Difficulty: beginner, once the divisor requirement and pairing structure are recognized.
- One line memory trick: search divisors up to the square root, and take the largest 1 that still fits the allowed limit.

---

# Practice in the code editor

## Problem

Polycarp wants to buy exactly n shovels. The shop sells packages with shovels. The store has k types of packages: the package of the i-th type consists of exactly i shovels (1 <= i <= k). The store has an infinite number of packages of each type.

Polycarp wants to choose one type of package and then buy several (one or more) packages of this type. He may not mix package types, and the total number of shovels must be exactly n.

What is the smallest number of packages Polycarp will have to buy to get exactly n shovels? In other words, find the largest divisor of n that does not exceed k, and print n divided by it.

The original Codeforces problem has several test cases per input; this version reads a single pair n, k.

Input format: a single line with two integers n and k.

Output format: print a single integer, the minimum number of packages.

## Examples

**Example 1**

```
Input:  n = 8, k = 7
Output: 2
```

Package size 4 is the largest divisor of 8 that is at most 7, so Polycarp buys 8 / 4 = 2 packages.
**Example 2**

```
Input:  n = 8, k = 1
Output: 8
```

Only packages of 1 shovel exist, so 8 packages are needed.
**Example 3**

```
Input:  n = 6, k = 10
Output: 1
```

A package of 6 shovels is available, so 1 package is enough.

## Constraints

- `1 <= n, k <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A package size only works if it evenly divides n.

</details>

<details><summary>Hint 2</summary>

Search for divisors of n only up to its square root.

</details>

<details><summary>Hint 3</summary>

Check both members of each divisor pair against the allowed limit k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, k;
    cin >> n >> k;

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
        long n = sc.nextLong();
        long k = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, k] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
8 7
```

Expected output:

```
2
```

