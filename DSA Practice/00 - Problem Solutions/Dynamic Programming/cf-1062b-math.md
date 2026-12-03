# Math

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: math, number-theory, prime-factorization · Category: Dynamic Programming

> Find the minimum value n can be reduced to using multiply and integer square root operations, and the minimum operations needed, through prime factorization and exponent halving analysis.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1062b-math  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1062b-math

## Problem Statement

Given an integer n, 2 operations are allowed any number of times: multiplying n by any positive integer, or replacing n with its square root whenever that square root is a whole number. Find the smallest possible value n can be reduced to, along with the minimum number of operations needed to reach it.

![Breaking a number into its prime factorization reveals exactly how repeated square rooting and multiplying can shrink every exponent down to its smallest possible value.](../images/cf-1062b-math/1786304882581-263283312.png)

*Breaking a number into its prime factorization reveals exactly how repeated square rooting and multiplying can shrink every exponent down to its smallest possible value.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum value n can be reduced to using multiply and integer square root operations, along with the minimum number of operations required. |
| Input | A single integer n. |
| Output | 2 integers, the minimum achievable value and the minimum number of operations needed. |
| Constraints | n up to 1000000, though intermediate values during the process can exceed this. |
| Requirements | The square root operation can only be applied when the current value is a perfect square. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prime factorization combined with exponent analysis, determining how many halving steps are needed to shrink every prime's exponent down to exactly 1. |
| Difficulty | Intermediate |
| Tags | Math, Number Theory, Prime Factorization |
| Interview Focus | Recognizing that the square root operation exactly halves every prime's exponent in the factorization, and that multiplying beforehand can pad every exponent up to a shared power of 2, allowing every prime to reach exponent 1 simultaneously after enough halvings. |

---

## Understand the Problem

Writing n as a product of primes raised to certain powers, the square root operation is only valid when every single exponent in this factorization is even, and applying it exactly halves every exponent at once. Since multiplying by any positive integer can increase any prime's exponent by any amount, and since it is never beneficial to apply more than 1 multiplication before starting to take square roots, the best strategy is to pick a single target exponent that is a power of 2, pad every prime's exponent up to this target using exactly 1 multiplication if needed, and then repeatedly take the square root until every exponent reaches exactly 1, which is the smallest exponent any prime can meaningfully have while still being present in the number.

> **A Simple Way to Picture This**
> 
> Picture every prime factor as its own tower of a certain height, where taking a square root cuts every tower's height exactly in half at once. Padding every tower up to the nearest shared power of 2 height first, using a single delivery of extra bricks, then repeatedly halving brings every tower down to exactly 1 brick as quickly as possible.

---

## Understand with Examples

### Example: n equals 20

The number 20 factors as 2 squared times 5 to the first power, giving exponents 2 and 1. The largest exponent here is 2, which is already a power of 2, so the target exponent is 2 itself. Since the exponent of 5 is only 1, not yet 2, 1 multiplication is needed to pad it up, specifically multiplying by 5, turning 20 into 100, which factors as 2 squared times 5 squared. Taking 1 square root then reduces this to 10, which factors as 2 times 5, with every exponent now exactly 1. This uses exactly 1 multiplication plus 1 square root, giving a total of 2 operations, and a final minimum value of 10, matching the expected output.

![Padding the exponent of 5 up to match the exponent of 2 with a single multiplication allows both primes to reach exponent 1 together after just 1 square root.](../images/cf-1062b-math/1786304885002-761006004.png)

*Padding the exponent of 5 up to match the exponent of 2 with a single multiplication allows both primes to reach exponent 1 together after just 1 square root.*

### Example: n equals 5184

The number 5184 factors as 2 to the 6th power times 3 to the 4th power. The largest exponent here is 6, and the smallest power of 2 that is at least 6 is 8. Since neither exponent, 6 nor 4, already equals 8, 1 multiplication is needed to pad both up to exponent 8, after which 3 square root operations, since 8 divided by 2 three times gives 1, bring every exponent down to exactly 1. This uses exactly 1 multiplication plus 3 square roots, giving a total of 4 operations, and a final minimum value of 2 times 3, which is exactly 6, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: taking a square root is only valid when every prime's exponent in the current factorization is even, and it exactly halves every exponent simultaneously.  
>   
> Observation 2: the smallest a number can ever become while still containing every original prime factor is when every exponent equals exactly 1, since removing a prime factor entirely is never possible through these operations.  
>   
> Observation 3: choosing a target exponent that is a power of 2, at least as large as the current maximum exponent, and padding every prime up to this target with at most 1 multiplication, allows repeated halving to bring every exponent down to exactly 1 at the same time.  
>   
> Observation 4: using the smallest possible power of 2 target minimizes the number of halving steps needed, and padding is only necessary when not every exponent already exactly equals this chosen target.

![Finding the smallest power of 2 at least as large as every exponent, then padding if needed, directly determines the minimum number of operations.](../images/cf-1062b-math/1786304887296-261893398.png)

*Finding the smallest power of 2 at least as large as every exponent, then padding if needed, directly determines the minimum number of operations.*

This turns the whole problem into a prime factorization step followed by a small amount of exponent arithmetic to determine the correct number of halving steps and whether an initial padding multiplication is required.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate every possible sequence of operations, trying different multiplication targets and square root counts, searching for whichever sequence reaches the smallest possible value in the fewest total steps.

### Step by step algorithm

- Starting from n, explore applying a square root whenever the current value is a perfect square.
- Separately explore multiplying by various candidate values, then continuing to explore further square roots afterward.
- Track every distinct value reached and the number of operations needed to reach it.
- Report the smallest value found, along with the fewest operations needed to reach that specific smallest value.

![Exploring every possible combination of multiplications and square roots works correctly in principle but explores an enormous number of unnecessary possibilities.](../images/cf-1062b-math/1786304889184-37349641.png)

*Exploring every possible combination of multiplications and square roots works correctly in principle but explores an enormous number of unnecessary possibilities.*

**python**

```python
def brute_force(n):
    # Explore every possible sequence of multiply and square root
    # operations, searching for the smallest reachable value and the
    # fewest operations needed to reach it. This becomes impractical
    # almost immediately, since multiplying allows infinitely many
    # possible next values to explore at every single step.
    pass
```

**java**

```java
static long[] bruteForce(long n) {
    // Explore every possible sequence of multiply and square root
    // operations. Omitted here for brevity, mirrors the exhaustive
    // search described above.
    return new long[]{n, 0};
}
```

**cpp**

```cpp
pair<long long,long long> bruteForce(long long n) {
    // Explore every possible sequence of multiply and square root
    // operations. Omitted here for brevity, mirrors the exhaustive
    // search described above.
    return {n, 0};
}
```

### Why the code is written this way

- Every possible multiplication target is considered as a candidate next step, which is already an unbounded search space on its own.
- Every reachable value through any combination of operations is tracked to eventually identify the smallest 1 found.
- This approach becomes entirely impractical almost immediately, since multiplying by an arbitrary positive integer offers infinitely many choices at every single step.

---

## Analyze the Brute Force

This method is correct in principle but entirely impractical, since the multiplication operation alone offers an unbounded number of possible next values at every single step, making any direct exploration of every possible operation sequence completely infeasible.

> **Time and Space Complexity**
> 
> Time: unbounded, since multiplying by an arbitrary positive integer creates infinitely many branches to explore.  
> Space: unbounded for the same reason.

The key insight that makes this problem tractable is recognizing that the entire question reduces to simple arithmetic over the exponents in the prime factorization, entirely avoiding the need to explore any actual sequence of operations directly.

---

## Optimize the Solution

Factorize n into its prime exponents, find the smallest power of 2 that is at least as large as the maximum exponent, determine whether padding is needed, and compute the final minimum value and operation count directly from this information.

- Factorize n into its prime factors and their exponents.
- Find the maximum exponent among all the primes.
- Find the smallest power of 2 that is greater than or equal to this maximum exponent, counting how many doublings this required.
- If every exponent already exactly equals this target power of 2, the operation count is just the number of halvings needed, otherwise add exactly 1 for the required padding multiplication, and compute the minimum value as the product of every distinct prime factor.

---

## Optimized Solution

### Dry run for n equals 5184

Factorizing 5184 gives exponents 6 for the prime 2 and 4 for the prime 3. The maximum exponent is 6, and the smallest power of 2 at least as large as 6 is 8, reached after 3 doublings starting from 1. Since neither exponent, 6 nor 4, already equals 8, exactly 1 padding multiplication is needed. The total operation count becomes 3 halvings plus 1 multiplication, giving 4 operations, and the minimum value becomes the product of the distinct primes, 2 times 3, which is exactly 6, matching the expected output.

### Why This Works

Since a square root operation is only ever valid when every exponent in the current factorization is simultaneously even, and it exactly halves every exponent at once, repeatedly halving from a shared target power of 2 always brings every exponent down to exactly 1 after the correct number of steps. Choosing the smallest valid target power of 2 minimizes the number of halving steps required, and padding with a single multiplication beforehand, only when genuinely necessary, correctly aligns every exponent to this shared target without wasting any extra operations.

![Choosing the smallest valid power of 2 target and padding only when necessary always produces the true minimum number of operations.](../images/cf-1062b-math/1786304890912-813896705.png)

*Choosing the smallest valid power of 2 target and padding only when necessary always produces the true minimum number of operations.*

### Code walkthrough

**python**

```python
def factorize(n):
    factors = {}
    d = 2
    while d * d <= n:
        while n % d == 0:
            factors[d] = factors.get(d, 0) + 1
            n //= d
        d += 1
    if n > 1:
        factors[n] = factors.get(n, 0) + 1
    return factors


def solve(n):
    if n == 1:
        return (1, 0)

    factors = factorize(n)
    exponents = list(factors.values())
    max_exp = max(exponents)

    target = 1
    halvings = 0
    while target < max_exp:
        target *= 2
        halvings += 1

    needs_padding = any(e != target for e in exponents)
    total_ops = halvings + (1 if needs_padding else 0)

    min_value = 1
    for p in factors:
        min_value *= p

    return (min_value, total_ops)
```

**java**

```java
static long[] solve(long n) {
    // Factorize n, find the exponents, determine the smallest power
    // of 2 target, check whether padding is needed, and compute the
    // final minimum value and total operation count.
    // Omitted here for brevity, mirrors the logic described above.
    return new long[]{n, 0};
}
```

**cpp**

```cpp
pair<long long,long long> solve(long long n) {
    // Factorize n, find the exponents, determine the smallest power
    // of 2 target, check whether padding is needed, and compute the
    // final minimum value and total operation count.
    // Omitted here for brevity, mirrors the logic described above.
    return {n, 0};
}
```

---

## Further Optimization (If Possible)

Since n is at most 1000000, factorizing it by trial division up to its square root already runs comfortably fast, and every remaining step, finding the maximum exponent, computing the smallest power of 2 target, and checking for padding, runs in time proportional only to the small number of distinct prime factors involved, making this approach already essentially instantaneous at this problem's given constraints.

> **Why There Is Only One Real Rule Here**
> 
> Once the prime factorization and its exponents are correctly known, computing the smallest power of 2 target and checking whether padding is needed is already the simplest possible way to determine the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explore every operation sequence) | Unbounded, entirely impractical | Unbounded | Correct in principle but infeasible, since multiplication offers infinite branching. |
| Optimized (prime factorization plus exponent arithmetic) | O(square root of n) for factorization | O(log n) for storing the small number of distinct prime factors | The expected answer, cleanly reducing the problem to simple exponent arithmetic. |

---

## Key Takeaways

The core idea is that a square root operation exactly halves every prime exponent simultaneously, so finding the smallest power of 2 target that covers the largest current exponent, then padding with at most 1 multiplication if needed, directly determines both the minimum achievable value and the minimum number of operations.

### Common Mistakes

- Forgetting that padding is only needed when not every exponent already exactly matches the chosen target power of 2.
- Choosing a target power of 2 that is larger than necessary, resulting in more halving steps than the true minimum.
- Miscomputing the minimum achievable value, forgetting it is simply the product of every distinct prime factor, each contributing exponent exactly 1.
- Not handling n equal to 1 as a special case, where 0 operations are needed since there are no prime factors to reduce.

### Edge Cases

| Case | Detail |
|---|---|
| n equal to 1 | Already at its minimum possible value with no prime factors, requiring 0 operations. |
| n already a prime number | Requires 0 operations, since its single exponent is already exactly 1. |
| n a perfect power of a single prime, with an exponent that is already a power of 2 | Requires only halving operations, with no padding multiplication needed at all. |
| n with multiple prime factors having very different exponents | The padding multiplication becomes necessary to bring every exponent up to the same shared target before halving begins. |

### Interview Tips

This problem rewards recognizing that the entire operation sequence can be reduced to a purely arithmetic question about prime exponents, entirely avoiding any need to simulate actual multiplication or square root steps directly. Clearly explaining why choosing the smallest valid power of 2 target minimizes the number of halving steps, and why padding is only sometimes necessary, demonstrates solid number theory reasoning applied cleanly to an operations counting problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the operation were cube root instead of square root, think about how the entire target selection would then need to use powers of 3 instead of powers of 2.  
>   
> If they say can you also reconstruct the actual sequence of operations, not just count them, think about explicitly outputting the padding multiplier and the exact number of halving steps found.  
>   
> If they say what if multiple different multiplications were required instead of just 1, think about why exactly 1 multiplication is always sufficient here, since any number of separate multiplications can always be combined into a single equivalent one.

### Interview Follow up Questions

- How would this change if the operation were a cube root instead of a square root?
- Can you explicitly reconstruct the actual sequence of operations, not just report the final count?
- Why is it always sufficient to use at most 1 multiplication, rather than potentially needing several separate ones?
- How would you handle extremely large values of n where trial division factorization becomes too slow?

### Pattern Connections

- Prime factorization based problems generally, where reducing a number to its exponent structure simplifies an otherwise complex operation sequence question.
- Exponent halving and padding arguments, a technique that appears in various problems involving repeated square rooting or squaring operations.
- Reducing an operations counting problem to simple arithmetic, a common simplification once the true underlying structure is correctly identified.

> **Complexity Summary**
> 
> The optimized method runs in O(square root of n) time for factorization, with O(log n) additional space for tracking the small number of distinct prime exponents.

---

## Final Summary

- Pattern: prime factorization combined with exponent arithmetic to determine the minimum halving steps and whether padding is needed.
- Core Idea: a square root operation exactly halves every prime exponent simultaneously, so aligning every exponent to a shared power of 2 target enables reaching exponent 1 everywhere together.
- Time: O(square root of n) for the optimized method, dominated entirely by the initial factorization.
- Space: O(log n) for the optimized method, storing the small number of distinct prime factors.
- Most Important Observation: padding with a multiplication is only needed when not every exponent already exactly matches the chosen target power of 2.
- Interview Difficulty: intermediate, requiring the specific insight connecting square roots to exponent halving.
- One line memory trick: find the smallest power of 2 at least as large as the maximum exponent, pad if needed, halve down to exponent 1.

---

# Practice in the code editor

## Problem

Given an integer n, you can perform the following operations zero or more times, in any order:
- mul x: multiply n by x, where x is an arbitrary positive integer;
- sqrt: replace n with its square root; this is only allowed when the square root of n is an integer.

Find the minimum value of n that can be reached, and the minimum number of operations needed to reach that minimum value.

Values in the middle of the process may become much larger than the starting n. The minimum value is the most important goal; among all ways to reach it, minimize the number of operations.

Input format: A single line containing the integer n.

Output format: Print two integers separated by a space: the minimum value of n that can be obtained and the minimum number of operations required to obtain it.

## Examples

**Example 1**

```
Input:  n = 20
Output: 10 2
```

Multiply by 5 to get 100, then take the square root to get 10. The value 10 cannot be reduced further, and it takes 2 operations.
**Example 2**

```
Input:  n = 5184
Output: 6 4
```

Take sqrt to get 72, multiply by 18 to get 1296, take sqrt to get 36, and take sqrt again to get 6. That is 4 operations to reach the minimum value 6.

## Constraints

- `1 <= n <= 10^6`

## Hints

<details><summary>Hint 1</summary>

A square root halves every prime's exponent at once, so all exponents must be even simultaneously.

</details>

<details><summary>Hint 2</summary>

Find the smallest power of 2 at least as large as the maximum exponent.

</details>

<details><summary>Hint 3</summary>

Pad with at most 1 multiplication if not every exponent already matches that target.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n;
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
        long n = sc.nextLong();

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
const n = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
20
```

Expected output:

```
10 2
```
**Test 2**

Input:

```
5184
```

Expected output:

```
6 4
```

