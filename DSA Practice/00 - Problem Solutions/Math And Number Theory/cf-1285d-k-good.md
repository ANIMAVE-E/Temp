# K-good

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: math, number-theory, modular-arithmetic · Category: Math And Number Theory

> Find any k of 2 or more for which n splits into k positive integers with all distinct remainders modulo k, or report impossibility, using n's odd part and a power of 2 fallback derived from its factor of 2 structure.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1285d-k-good  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1285d-k-good

## Problem Statement

A positive integer n is called k good for some integer k of 2 or more if n can be written as a sum of k positive integers whose remainders, when divided by k, are all different from each other. Given n, find any valid value of k for which n is k good, or determine that no such k exists.

![A value n is k good when it can be broken into k positive pieces whose remainders modulo k cover every possible remainder exactly once.](../images/cf-1285d-k-good/1786379431929-101616639.png)

*A value n is k good when it can be broken into k positive pieces whose remainders modulo k cover every possible remainder exactly once.*

| Field | Detail |
|---|---|
| Problem Summary | Find any k of 2 or more for which n splits into k positive integers with all distinct remainders modulo k, or report that none exists. |
| Input | The target value n. |
| Output | Any valid k, or negative 1 if no valid k exists. |
| Constraints | n can be extremely large, ruling out checking every possible k directly. |
| Requirements | The k chosen pieces must all be positive integers, and their remainders modulo k must be exactly the k distinct values 0 through k minus 1, each appearing once. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Residue completeness with a minimum sum, recognizing that needing k distinct remainders modulo k forces every remainder from 0 through k minus 1 to appear exactly once, which pins down both a minimum achievable total and exactly which totals beyond that minimum remain reachable. |
| Difficulty | Advanced |
| Tags | Math, Number Theory, Modular Arithmetic |
| Interview Focus | Recognizing that k distinct remainders modulo k must be every remainder exactly once, deriving the minimum possible total for a given k, and understanding exactly which larger totals remain reachable from that minimum. |

---

## Understand the Problem

Since there are only k possible remainders when dividing by k, needing k pieces with all distinct remainders forces those remainders to be exactly 0, 1, 2, and so on up to k minus 1, each appearing exactly once. The cheapest positive integer achieving remainder r is r itself for any r from 1 up to k minus 1, and k itself for remainder 0, since 0 cannot be used as a positive integer directly. This gives a minimum possible total of 1 plus 2 plus up through k, which is k times k plus 1 divided by 2. Beyond this minimum, any of the chosen pieces can be increased by any multiple of k without changing its remainder, so every total reachable for a given k is exactly this minimum plus some non negative multiple of k.

> **A Simple Way to Picture This**
> 
> Picture starting with the cheapest possible set of k pieces, 1 through k minus 1 together with k itself standing in for a true remainder of 0, then freely inflating any of those pieces by whole multiples of k to reach a larger target total.

---

## Understand with Examples

### Example: n equals 20

Using k equal to 5, the numbers 2, 3, 4, 5, and 6 sum to 20, and their remainders modulo 5 are 2, 3, 4, 0, and 1, covering every remainder from 0 through 4 exactly once. This confirms 20 is 5 good.

![The numbers 2 through 6 sum to 20 and cover every remainder modulo 5 exactly once, confirming 20 is 5 good.](../images/cf-1285d-k-good/1786379434161-654872541.png)

*The numbers 2 through 6 sum to 20 and cover every remainder modulo 5 exactly once, confirming 20 is 5 good.*

### Example: n equals 8

8 is a power of 2. Trying every possible small k directly, no combination of k positive integers with all distinct remainders modulo k ever sums to exactly 8, since the minimum achievable total for each candidate k either exceeds 8 or does not align with a reachable multiple of k beyond that minimum. This makes 8 an example where no valid k exists.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: k distinct remainders modulo k must be every remainder from 0 through k minus 1, with no exceptions.  
>   
> Observation 2: the cheapest way to realize this set of remainders gives a minimum total of k times k plus 1 divided by 2.  
>   
> Observation 3: since each piece's remainder is fixed once chosen, but its value can grow by any multiple of k, every total reachable for a given k is this minimum plus a non negative multiple of k.  
>   
> Observation 4: for odd n, using k equal to 2 always works, since the minimum total for k equal to 2 is just 3, and every odd number at least 3 differs from 3 by an even multiple of 2.  
>   
> Observation 5: for even n, stripping out every factor of 2 to find the remaining odd part, and trying that odd part as k, works except in a few structured cases, where a specific power of 2 instead becomes the right choice, and n being purely a power of 2 with no odd part beyond 1 is exactly when no valid k can ever exist.

![Once the minimum total and its reachable multiples of k are understood, only a small number of candidate k values ever need to be checked.](../images/cf-1285d-k-good/1786379436030-849764519.png)

*Once the minimum total and its reachable multiples of k are understood, only a small number of candidate k values ever need to be checked.*

This turns the problem into identifying just 1 or 2 promising candidate values of k directly from n's structure, rather than searching broadly.

---

## Brute Force Solution

A brute force approach might try every possible value of k starting from 2 upward, checking for each one whether its minimum required total does not exceed n and whether n aligns correctly with that k's reachable multiples beyond the minimum.

### Step by step algorithm

- Start with k equal to 2.
- For the current k, compute its minimum required total, k times k plus 1 divided by 2.
- If that minimum exceeds n, stop trying larger k values entirely, since the minimum only grows from here.
- Otherwise, check whether n minus that minimum is evenly divisible by k, confirming n is reachable for this k.
- If so, report this k as a valid answer, otherwise move to the next k and repeat, reporting negative 1 if every candidate up to the point the minimum exceeds n has failed.

![Checking every possible k one at a time, up to where the minimum required total exceeds n, repeats far more work than identifying the right candidate directly.](../images/cf-1285d-k-good/1786379437902-571018645.png)

*Checking every possible k one at a time, up to where the minimum required total exceeds n, repeats far more work than identifying the right candidate directly.*

**python**

```python
def brute_force(n):
    k = 2
    while k * (k + 1) // 2 <= n:
        min_total = k * (k + 1) // 2
        if (n - min_total) % k == 0:
            return k
        k += 1
    return -1
```

**java**

```java
static long bruteForce(long n) {
    // Try every possible k starting from 2, checking the minimum
    // required total and whether n aligns with its reachable multiples.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return -1;
}
```

**cpp**

```cpp
long long bruteForce(long long n) {
    // Try every possible k starting from 2, checking the minimum
    // required total and whether n aligns with its reachable multiples.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return -1;
}
```

### Why the code is written this way

- Every candidate k is checked directly using the derived minimum total and divisibility condition, guaranteeing correctness.
- The search stops naturally once the minimum required total for the current k exceeds n, since no larger k could ever work either.
- This approach works correctly, but the number of candidate k values checked grows with the square root of n, far too slow when repeated across many large queries.

---

## Analyze the Brute Force

Checking every candidate k up to where its minimum required total exceeds n means the number of candidates tried grows with the square root of n, which becomes far too slow once n approaches the actual problem's guaranteed scale of up to a quintillion, especially when this needs to be repeated for a great many separate queries.

> **Time and Space Complexity**
> 
> Time: O(square root of n) per query, from checking every candidate k up to that bound.  
> Space: O(1) additional space beyond the current candidate.

This motivates identifying a small, fixed number of promising candidate k values directly from n's own structure, rather than scanning through every possibility.

---

## Optimize the Solution

Handle odd n immediately using k equal to 2. For even n, strip out every factor of 2 to find n's remaining odd part, try that odd part directly as k, and if its minimum required total exceeds n, fall back to a specific power of 2 derived from how many factors of 2 were stripped, reporting negative 1 only when n turns out to be a pure power of 2 with no odd part beyond 1.

![Only 1 or 2 candidates, derived directly from how many factors of 2 divide n, ever need to be checked.](../images/cf-1285d-k-good/1786379439915-18976731.png)

*Only 1 or 2 candidates, derived directly from how many factors of 2 divide n, ever need to be checked.*

- If n is odd, report k equal to 2 immediately, since it always works for odd n.
- Otherwise, repeatedly divide n by 2, counting how many times this is done, until an odd value remains.
- If that remaining odd value is exactly 1, n is a pure power of 2, so report negative 1.
- Otherwise, try using that remaining odd value directly as k, reporting it if its minimum required total does not exceed n and the divisibility condition holds.
- If that candidate fails, instead try 2 raised to 1 more than the count of factors of 2 removed, reporting it as the answer.

---

## Optimized Solution

### Dry run for n equals 10

10 is even, and dividing out factors of 2 once leaves an odd value of 5, with 1 factor of 2 removed. Trying k equal to 5 directly requires a minimum total of 15, which already exceeds 10, so this candidate fails. Falling back to 2 raised to 1 more than 1, which is 4, the minimum required total for k equal to 4 is 10, exactly matching n, and 10 minus 10 is 0, evenly divisible by 4, confirming k equal to 4 works.

### Why This Works

For odd n, the minimum total for k equal to 2 is only 3, and every larger odd number differs from 3 by an even amount, which is always a valid multiple of 2, so k equal to 2 is always reachable. For even n, trying the remaining odd part directly as k succeeds whenever n is large enough relative to that odd part's own minimum requirement, and when it is not large enough, the specific power of 2 fallback is constructed so that n's own factor of 2 structure lines up exactly with that power of 2's required remainder pattern, guaranteeing the divisibility condition holds, with only the case of n itself being a pure power of 2 leaving no odd part large enough for either construction to succeed.

![Between the odd part candidate and its power of 2 fallback, a valid k is always found for every n that is not itself a pure power of 2.](../images/cf-1285d-k-good/1786379442146-802228439.png)

*Between the odd part candidate and its power of 2 fallback, a valid k is always found for every n that is not itself a pure power of 2.*

![A pure power of 2 strips all the way down to an odd part of exactly 1, leaving no candidate left to try, which is exactly why it is the only impossible case.](../images/cf-1285d-k-good/1786379443985-734973240.png)

*A pure power of 2 strips all the way down to an odd part of exactly 1, leaving no candidate left to try, which is exactly why it is the only impossible case.*

### Code walkthrough

**python**

```python
def solve(n):
    if n % 2 == 1:
        return 2

    v = 0
    m = n
    while m % 2 == 0:
        m //= 2
        v += 1

    if m == 1:
        return -1

    if n >= m * (m + 1) // 2:
        return m

    k2 = 1 << (v + 1)
    return k2
```

**java**

```java
static long solve(long n) {
    if (n % 2 == 1) return 2;

    int v = 0;
    long m = n;
    while (m % 2 == 0) {
        m /= 2;
        v++;
    }

    if (m == 1) return -1;

    if (n >= m * (m + 1) / 2) return m;

    return 1L << (v + 1);
}
```

**cpp**

```cpp
long long solve(long long n) {
    if (n % 2 == 1) return 2;

    int v = 0;
    long long m = n;
    while (m % 2 == 0) {
        m /= 2;
        v++;
    }

    if (m == 1) return -1;

    if (n >= m * (m + 1) / 2) return m;

    return 1LL << (v + 1);
}
```

---

## Further Optimization (If Possible)

Since stripping factors of 2 out of n takes time proportional only to the number of bits in n, and every remaining step is a constant number of arithmetic operations, this approach already runs in essentially logarithmic time, which is about as fast as inspecting n's own binary structure can ever be, so no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Determining how many times 2 divides n inherently requires examining n's binary structure, which is already achieved directly, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every candidate k) | O(square root of n) | O(1) additional space | Correct but far too slow across many large queries. |
| Odd part and power of 2 candidate check | O(log n) | O(1) additional space | The expected and correct approach, derived directly from n's own factor of 2 structure. |

---

## Key Takeaways

The core idea is that k distinct remainders modulo k must be every remainder exactly once, pinning down both a minimum achievable total and its reachable multiples beyond that, and that odd n, an even n's odd part, and a specific power of 2 fallback together cover every possible case except n being a pure power of 2.

### Common Mistakes

- Forgetting that k distinct remainders modulo k must include remainder 0, requiring at least 1 piece equal to a multiple of k rather than 0 itself.
- Checking only whether k divides n without also checking the minimum required total for that k.
- Forgetting the power of 2 fallback entirely and only trying the odd part, missing valid answers for smaller even n.
- Misidentifying whether n is a pure power of 2, especially confusing it with merely being even.

### Edge Cases

| Case | Detail |
|---|---|
| n a pure power of 2 | Correctly identified as impossible, reporting negative 1. |
| n odd and equal to the smallest allowed value | Correctly handled by k equal to 2 immediately. |
| n even with a large odd part relative to its power of 2 factor | Correctly handled by using that odd part directly as k. |
| n even with a small odd part relative to its power of 2 factor | Correctly falls back to the specific power of 2 candidate. |

### Interview Tips

This problem rewards translating an unfamiliar condition, distinct remainders modulo k, into its only possible concrete meaning, then working out exactly which totals become reachable from there. Clearly explaining why only a small number of candidate k values, derived directly from n's own binary structure, ever need to be checked demonstrates strong modular arithmetic reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if negative integers were also allowed among the k pieces, think about how the minimum achievable total would change entirely, since negative values could offset each other freely.  
>   
> If they say what if you needed every valid k instead of just 1, think about how the minimum total and reachable multiples condition would need to be checked across a wider range of candidates.  
>   
> If they say can you prove why a pure power of 2 never has a valid k, think about how every odd part strips away to exactly 1, leaving no odd candidate and no way for the power of 2 fallback to differ from n itself in a useful way.

### Interview Follow up Questions

- How would you find every valid k for a given n, not just 1?
- Can you prove why n being a pure power of 2 always makes the answer negative 1?
- How would this approach change if the pieces needed to be distinct from each other as values, not just have distinct remainders?
- What is the actual explicit construction of k positive integers achieving the reported answer, once k is known?

### Pattern Connections

- Residue completeness reasoning, a pattern that appears whenever a count of required distinct remainders exactly matches the modulus itself.
- Minimum sum plus free multiples, a foundational idea for understanding exactly which totals are reachable under a modular constraint.
- Deriving a small candidate set directly from a number's own factorization structure, a valuable technique for avoiding broad search.

> **Complexity Summary**
> 
> The odd part and power of 2 candidate check approach runs in O(log n) time, from stripping factors of 2 out of n, using O(1) additional space.

---

## Final Summary

- Pattern: residue completeness with a minimum sum, resolved through a small candidate set.
- Core Idea: k distinct remainders modulo k must be every remainder exactly once, and odd n, an even n's odd part, or a specific power of 2 fallback together cover every case except pure powers of 2.
- Time: O(log n), from stripping factors of 2 out of n.
- Space: O(1) additional space beyond the extracted odd part and factor count.
- Most Important Observation: n is impossible exactly when it is a pure power of 2, leaving no usable odd part.
- Interview Difficulty: advanced, since deriving the minimum sum condition and the correct fallback candidate takes real modular arithmetic insight.
- One line memory trick: odd n uses 2, even n tries its odd part first, then falls back to 1 specific power of 2, and pure powers of 2 are always impossible.

---

# Practice in the code editor

## Problem

We say that a positive integer n is k-good for some positive integer k if n can be written as a sum of k positive integers that give k distinct remainders when divided by k.

Given a positive integer n, find some k >= 2 such that n is k-good, or report that no such k exists.

For example, 20 is 5-good: 20 = 1 + 2 + 3 + 4 + 10, and these five numbers give the remainders 1, 2, 3, 4 and 0 modulo 5.

It can be shown that n is k-good exactly when n >= k * (k + 1) / 2 and n - k * (k + 1) / 2 is divisible by k.

On Codeforces any valid k is accepted; here one specific k is expected. Write n = 2^p * q with q odd. If q = 1 (n is a power of two), no valid k exists, so print -1. Otherwise both q and 2^(p+1) satisfy the divisibility condition, and the smaller of the two always satisfies the size condition too; print min(q, 2^(p+1)).

Input format: a single line containing the integer n.

Output format: print the value of k described above, or -1 if no k >= 2 works.

## Examples

**Example 1**

```
Input:  n = 20
Output: 5
```

20 = 2^2 * 5, so q = 5 and 2^(p+1) = 8. The smaller one is 5, and indeed 20 = 1 + 2 + 3 + 4 + 10 uses 5 numbers with distinct remainders modulo 5.
**Example 2**

```
Input:  n = 10
Output: 4
```

10 = 2 * 5, so q = 5 and 2^(p+1) = 4. The answer is 4: 10 = 1 + 2 + 3 + 4, and the remainders modulo 4 are 1, 2, 3 and 0.
**Example 3**

```
Input:  n = 8
Output: -1
```

8 is a power of two, so it is not k-good for any k >= 2.

## Constraints

- `2 <= n <= 10^18`

## Hints

<details><summary>Hint 1</summary>

k distinct remainders modulo k must be every remainder from 0 through k minus 1 exactly once.

</details>

<details><summary>Hint 2</summary>

For odd n, k equal to 2 always works.

</details>

<details><summary>Hint 3</summary>

For even n, try its odd part as k first, then fall back to a specific power of 2 if that fails; pure powers of 2 are always impossible.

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
const n = Number(require('fs').readFileSync(0, 'utf-8').trim());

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
5
```

