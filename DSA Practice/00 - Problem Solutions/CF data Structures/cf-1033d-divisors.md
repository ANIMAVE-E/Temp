# Divisors

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: interactive, math, number-theory · Category: CF data Structures

> Finding the number of divisors of the product of numbers each guaranteed to have 3 to 5 divisors, using integer root checks to identify most factorizations and a fast factoring algorithm only for genuine two prime products.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1033d-divisors  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1033d-divisors

## 1. Problem Statement

We are given n integers, each guaranteed to have between 3 and 5 divisors. We need to find the number of divisors of the product of all n integers together, printed modulo the prime 998244353, since the true value can be astronomically large. Note that this problem is technically marked interactive on the judge, purely because of how its answer checking works, but from a solving perspective it is read the input once, compute the answer, and print it once, remembering to flush the output.

![Every input number has exactly 3, 4, or 5 divisors, and we need the divisor count of their combined product.](../images/cf-1033d-divisors/1786229012837-719186819.png)

*Every input number has exactly 3, 4, or 5 divisors, and we need the divisor count of their combined product.*

| Field | Detail |
|---|---|
| Problem Summary | Given n numbers each with 3 to 5 divisors, find the number of divisors of their product, modulo 998244353. |
| Input | First line has n. Each of the next n lines has one integer a_i. |
| Output | The number of divisors of the product of all a_i, modulo 998244353. |
| Constraints | 1 <= n <= 500, 1 <= a_i <= 2 times 10^18, and each a_i has exactly 3, 4, or 5 divisors. |
| Requirements | The output must be flushed, since the judge technically treats this as an interactive problem, though only one line of output is ever produced. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Use the guaranteed divisor count to identify each number's exact prime factorization shape before factoring. |
| Difficulty | Advanced |
| Tags | Interactive, Math, Number Theory |
| Interview Focus | Recognizing that a divisor count of exactly 3, 4, or 5 pins down the prime factorization to only a few possible shapes, most of which can be resolved with simple integer root checks instead of true factoring. |

---

## 3. Understand the Problem

The number of divisors of a number is found by adding 1 to every exponent in its prime factorization and multiplying those results together. A divisor count of exactly 3 forces the number to be the square of a single prime, since 2 plus 1 equals 3. A divisor count of exactly 5 similarly forces the number to be the fourth power of a single prime, since 4 plus 1 equals 5. A divisor count of exactly 4 is the only case with two possibilities, either the cube of a single prime, since 3 plus 1 equals 4, or the product of two distinct primes, since 1 plus 1 times 1 plus 1 also equals 4. Once every number has been reduced to its exact prime factorization this way, the divisors of the entire product can be found by combining every prime's total exponent across all the numbers together.

> **A Simple Way to Picture This**
> 
> Picture being told a box contains either exactly 3, 4, or 5 identical colored balls arranged in a very specific pattern, and being asked to describe the pattern without opening the box. A count of 3 or 5 tells you immediately and uniquely what the pattern must be. A count of 4 leaves only two possible patterns, and you can tell which one it is just by checking a simple property, like whether the total count happens to also be a perfect cube.

---

## 4. Understand with Examples

### Example: the first sample

With the numbers 9, 15, and 143, the number 9 is 3 squared, contributing the prime 3 with exponent 2. The number 15 is 3 times 5, two distinct primes, contributing 3 and 5 each with exponent 1. The number 143 is 11 times 13, contributing 11 and 13 each with exponent 1. Combining everything, the prime 3 ends up with a total exponent of 3, since it appears in both 9 and 15, while 5, 11, and 13 each have exponent 1. The divisor count is 3 plus 1, times 1 plus 1, times 1 plus 1, times 1 plus 1, which equals 4 times 2 times 2 times 2, giving 32, matching the known correct answer.

![Each number's exact prime factorization shape is determined directly by its guaranteed divisor count.](../images/cf-1033d-divisors/1786229016655-691537081.png)

*Each number's exact prime factorization shape is determined directly by its guaranteed divisor count.*

### Example: powers of the same prime

With the numbers 4, 8, and 16, these are 2 squared, 2 cubed, and 2 to the fourth power respectively, all sharing the same single prime 2. Combining their exponents gives a total exponent of 2 plus 3 plus 4, which is 9, and the divisor count of the combined product is simply 9 plus 1, giving 10, matching the known correct answer.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a divisor count of 3 always means a perfect square of a prime, and a divisor count of 5 always means a perfect fourth power of a prime, both detectable directly using integer square root checks.  
>   
> Observation 2: a divisor count of 4 means either a perfect cube of a prime, detectable using an integer cube root check, or a genuine product of two distinct primes.  
>   
> Observation 3: only the genuine two distinct prime case actually requires a real factoring algorithm, since every other case is resolved directly by a simple root check.  
>   
> Observation 4: once every number's prime factorization is known, combining the total exponent of every prime across all numbers and multiplying each exponent plus one together gives the divisor count of the full product.

![Most numbers are resolved instantly by root checks, leaving only genuine two prime products needing real factoring.](../images/cf-1033d-divisors/1786229018699-675188266.png)

*Most numbers are resolved instantly by root checks, leaving only genuine two prime products needing real factoring.*

This turns what looks like a hard general factoring problem into mostly simple root checks, with a fast factoring algorithm needed only for the genuinely tricky remaining case.

---

## 6. Brute Force Solution

A more direct but fundamentally broken way to think about this is to try dividing each number by every small integer up to some fixed bound, hoping to find its prime factors this way.

### Step by step algorithm

- For each number, try dividing it by every integer from 2 up to some fixed bound.
- Whenever a divisor is found, divide it out repeatedly and record the exponent.
- Whatever remains after checking every integer up to the bound is assumed to be a single remaining prime factor.
- Combine the exponents from every number and compute the final divisor count.

![Trial division up to a fixed bound works when a small factor exists, but fails completely when both prime factors are too large.](../images/cf-1033d-divisors/1786229021519-600254095.png)

*Trial division up to a fixed bound works when a small factor exists, but fails completely when both prime factors are too large.*

**python**

```python
MOD = 998244353


def factor_trial_division(a, bound):
    # trying every possible small divisor up to a fixed bound is
    # correct only when a genuinely small factor exists to find
    factors = {}
    d = 2
    remaining = a
    while d <= bound and d * d <= remaining:
        while remaining % d == 0:
            factors[d] = factors.get(d, 0) + 1
            remaining //= d
        d += 1
    if remaining > 1:
        # remaining might still be composite with two large factors,
        # which this simple approach cannot break apart at all
        factors[remaining] = factors.get(remaining, 0) + 1
    return factors


def main():
    n = int(input())
    exponents = {}
    for _ in range(n):
        a = int(input())
        for prime, exp in factor_trial_division(a, 2 * 10 ** 6).items():
            exponents[prime] = exponents.get(prime, 0) + exp

    answer = 1
    for exp in exponents.values():
        answer = answer * (exp + 1) % MOD

    print(answer)


if __name__ == "__main__":
    main()
```

**java**

```java
// Trial division up to a fixed bound is only shown conceptually here,
// since it silently produces a wrong factorization whenever a number's
// two prime factors are both larger than the chosen bound.
public class Main {
    public static void main(String[] args) {
        // A real brute force would divide by every integer up to some
        // bound, but this fails completely for a product of two large
        // primes, both bigger than that bound.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trial division up to a fixed bound is only shown conceptually here,
// since it silently produces a wrong factorization whenever a number's
// two prime factors are both larger than the chosen bound.
int main() {
    // A real brute force would divide by every integer up to some
    // bound, but this fails completely for a product of two large
    // primes, both bigger than that bound.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Trial division is the most direct and intuitive way to try to factor a number.
- Since a_i can be as large as 2 times 10 to the 18th power, a genuine product of two large primes, each far bigger than any reasonable trial division bound, cannot be broken apart this way at all.
- This silently produces a wrong answer rather than simply running slowly, which makes it a dangerous approach to rely on.

---

## 7. Analyze the Brute Force

This method is only correct when every number's prime factors are small enough to be found within the chosen trial division bound, which is not guaranteed at all given the problem's constraints.

> **Time and Space Complexity**
> 
> Time: O(n times bound), where bound must be raised extremely high to have any chance of catching large factors, and even then offers no real guarantee.  
> Space: O(1) extra per number, beyond the recorded factors.

Since a_i can involve two prime factors both larger than any practical trial division bound, this approach is fundamentally unreliable, not just slow, for the actual constraints given.

---

## 8. Optimize the Solution

Instead of trying to factor every number the same way, we first use the guaranteed divisor count to check for the easy shapes directly with integer root checks, and only fall back to a genuine fast factoring algorithm for the one case that truly needs it.

- For each number, compute its integer square root and check if squaring it gives back the original number.
- If so, check whether that square root is itself a perfect square, identifying a fourth power of a prime, otherwise identifying a square of a prime.
- If the number is not a perfect square, compute its integer cube root and check if cubing it gives back the original number, identifying a cube of a prime.
- If none of these checks succeed, the number must be a genuine product of two distinct large primes, so use a fast randomized factoring algorithm together with a primality test to split it into its two prime factors.

---

## 9. Optimized Solution

### Dry run on a mixed case

For the number 9, its integer square root is 3, and 3 squared gives back 9, confirming a perfect square. Checking whether 3 is itself a perfect square fails, so 9 is identified directly as 3 squared, with no factoring algorithm needed at all. For the number 15, it is not a perfect square and not a perfect cube, so it falls through to the fast factoring step, which correctly splits it into the primes 3 and 5.

### Why This Works

Since the problem guarantees every number has exactly 3, 4, or 5 divisors, these root checks are not just heuristics, they are guaranteed to correctly and completely identify every case except the genuine two distinct prime product, because no other shape of prime factorization could ever produce those specific divisor counts. This means the fast factoring algorithm, based on primality testing and a well known randomized factoring technique, is only ever needed for the one case where a simple direct check cannot already resolve the answer.

![Root checks resolve nearly every case directly, with fast randomized factoring reserved only for genuine two prime products.](../images/cf-1033d-divisors/1786229023743-551323399.png)

*Root checks resolve nearly every case directly, with fast randomized factoring reserved only for genuine two prime products.*

### Code walkthrough

**python**

```python
import random
from math import gcd, isqrt

MOD = 998244353


def is_prime(n):
    if n < 2:
        return False
    for p in [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37]:
        if n % p == 0:
            return n == p
    d, r = n - 1, 0
    while d % 2 == 0:
        d //= 2
        r += 1
    for a in [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37]:
        if a >= n:
            continue
        x = pow(a, d, n)
        if x == 1 or x == n - 1:
            continue
        for _ in range(r - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def pollard_rho(n):
    if n % 2 == 0:
        return 2
    while True:
        x = random.randint(2, n - 1)
        y = x
        c = random.randint(1, n - 1)
        d = 1
        while d == 1:
            x = (x * x + c) % n
            y = (y * y + c) % n
            y = (y * y + c) % n
            d = gcd(abs(x - y), n)
        if d != n:
            return d


def icbrt(n):
    lo, hi = 0, 2 * 10 ** 6 + 10
    while lo < hi:
        mid = (lo + hi + 1) // 2
        if mid ** 3 <= n:
            lo = mid
        else:
            hi = mid - 1
    return lo


def structured_factors(a):
    # the guaranteed divisor count of 3, 4, or 5 tells us exactly
    # what shape to look for before ever needing to actually factor
    s = isqrt(a)
    if s * s == a:
        s2 = isqrt(s)
        if s2 * s2 == s:
            return {s2: 4}   # 5 divisors: a perfect 4th power
        return {s: 2}        # 3 divisors: a perfect square

    c = icbrt(a)
    if c ** 3 == a:
        return {c: 3}        # 4 divisors: a perfect cube

    if is_prime(a):
        return {a: 1}

    # only a genuine product of two distinct large primes reaches here
    p = pollard_rho(a)
    q = a // p
    return {p: 1, q: 1}


def main():
    n = int(input())
    exponents = {}
    for _ in range(n):
        a = int(input())
        for prime, exp in structured_factors(a).items():
            exponents[prime] = exponents.get(prime, 0) + exp

    answer = 1
    for exp in exponents.values():
        answer = answer * (exp + 1) % MOD

    print(answer)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;
import java.math.BigInteger;

public class Main {
    static final long MOD = 998244353;
    static Random rnd = new Random();

    static long mulmod(long a, long b, long m) {
        return BigInteger.valueOf(a).multiply(BigInteger.valueOf(b)).mod(BigInteger.valueOf(m)).longValue();
    }

    static long powmod(long a, long d, long m) {
        long result = 1 % m;
        a %= m;
        while (d > 0) {
            if ((d & 1) == 1) result = mulmod(result, a, m);
            a = mulmod(a, a, m);
            d >>= 1;
        }
        return result;
    }

    static boolean isPrime(long n) {
        if (n < 2) return false;
        long[] small = {2,3,5,7,11,13,17,19,23,29,31,37};
        for (long pr : small) {
            if (n % pr == 0) return n == pr;
        }
        long d = n - 1; int r = 0;
        while (d % 2 == 0) { d /= 2; r++; }
        for (long a : small) {
            if (a >= n) continue;
            long x = powmod(a, d, n);
            if (x == 1 || x == n - 1) continue;
            boolean composite = true;
            for (int i = 0; i < r - 1; i++) {
                x = mulmod(x, x, n);
                if (x == n - 1) { composite = false; break; }
            }
            if (composite) return false;
        }
        return true;
    }

    static long pollardRho(long n) {
        if (n % 2 == 0) return 2;
        while (true) {
            long x = 2 + (long) (rnd.nextDouble() * (n - 2));
            long y = x;
            long c = 1 + (long) (rnd.nextDouble() * (n - 1));
            long d = 1;
            while (d == 1) {
                x = (mulmod(x, x, n) + c) % n;
                y = (mulmod(y, y, n) + c) % n;
                y = (mulmod(y, y, n) + c) % n;
                d = BigInteger.valueOf(Math.abs(x - y)).gcd(BigInteger.valueOf(n)).longValue();
            }
            if (d != n) return d;
        }
    }

    static long icbrt(long n) {
        long lo = 0, hi = 2_000_010;
        while (lo < hi) {
            long mid = (lo + hi + 1) / 2;
            if (mid * mid * mid <= n) lo = mid; else hi = mid - 1;
        }
        return lo;
    }

    static Map<Long, Integer> structuredFactors(long a) {
        Map<Long, Integer> res = new HashMap<>();
        long s = (long) Math.sqrt((double) a);
        while (s * s > a) s--;
        while ((s + 1) * (s + 1) <= a) s++;
        if (s * s == a) {
            long s2 = (long) Math.sqrt((double) s);
            while (s2 * s2 > s) s2--;
            while ((s2 + 1) * (s2 + 1) <= s) s2++;
            if (s2 * s2 == s) { res.put(s2, 4); return res; }
            res.put(s, 2); return res;
        }
        long c = icbrt(a);
        if (c * c * c == a) { res.put(c, 3); return res; }
        if (isPrime(a)) { res.put(a, 1); return res; }
        long p = pollardRho(a);
        long q = a / p;
        res.merge(p, 1, Integer::sum);
        res.merge(q, 1, Integer::sum);
        return res;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        Map<Long, Long> exponents = new HashMap<>();
        for (int i = 0; i < n; i++) {
            long a = sc.nextLong();
            for (Map.Entry<Long, Integer> e : structuredFactors(a).entrySet()) {
                exponents.merge(e.getKey(), (long) e.getValue(), Long::sum);
            }
        }
        long answer = 1;
        for (long exp : exponents.values()) answer = answer * ((exp + 1) % MOD) % MOD;
        System.out.println(answer);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
typedef unsigned long long ull;
typedef __int128 lll;

const long long MOD = 998244353;

ull mulmod(ull a, ull b, ull m) { return (ull)((lll)a * b % m); }

ull powmod(ull a, ull d, ull m) {
    ull result = 1 % m;
    a %= m;
    while (d > 0) {
        if (d & 1) result = mulmod(result, a, m);
        a = mulmod(a, a, m);
        d >>= 1;
    }
    return result;
}

bool isPrime(ull n) {
    if (n < 2) return false;
    for (ull pr : {2,3,5,7,11,13,17,19,23,29,31,37}) {
        if (n % pr == 0) return n == pr;
    }
    ull d = n - 1; int r = 0;
    while (d % 2 == 0) { d /= 2; r++; }
    for (ull a : {2,3,5,7,11,13,17,19,23,29,31,37}) {
        if (a >= n) continue;
        ull x = powmod(a, d, n);
        if (x == 1 || x == n - 1) continue;
        bool composite = true;
        for (int i = 0; i < r - 1; i++) {
            x = mulmod(x, x, n);
            if (x == n - 1) { composite = false; break; }
        }
        if (composite) return false;
    }
    return true;
}

ull pollardRho(ull n) {
    if (n % 2 == 0) return 2;
    while (true) {
        ull x = rand() % n, y = x, c = rand() % n + 1, d = 1;
        while (d == 1) {
            x = (mulmod(x, x, n) + c) % n;
            y = (mulmod(y, y, n) + c) % n;
            y = (mulmod(y, y, n) + c) % n;
            ull diff = x > y ? x - y : y - x;
            d = __gcd(diff, n);
        }
        if (d != n) return d;
    }
}

ull icbrt(ull n) {
    ull lo = 0, hi = 2000010;
    while (lo < hi) {
        ull mid = (lo + hi + 1) / 2;
        if (mid * mid * mid <= n) lo = mid; else hi = mid - 1;
    }
    return lo;
}

int main() {
    int n;
    cin >> n;
    unordered_map<ull, ull> exponents;
    for (int i = 0; i < n; i++) {
        ull a; cin >> a;
        ull s = (ull)sqrtl((long double)a);
        while (s * s > a) s--;
        while ((s + 1) * (s + 1) <= a) s++;
        if (s * s == a) {
            ull s2 = (ull)sqrtl((long double)s);
            while (s2 * s2 > s) s2--;
            while ((s2 + 1) * (s2 + 1) <= s) s2++;
            if (s2 * s2 == s) { exponents[s2] += 4; continue; }
            exponents[s] += 2; continue;
        }
        ull c = icbrt(a);
        if (c * c * c == a) { exponents[c] += 3; continue; }
        if (isPrime(a)) { exponents[a] += 1; continue; }
        ull p = pollardRho(a);
        ull q = a / p;
        exponents[p] += 1;
        exponents[q] += 1;
    }

    long long answer = 1;
    for (auto& [prime, exp] : exponents) answer = answer * ((exp + 1) % MOD) % MOD;
    cout << answer << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since the root checks already run in time proportional to the number of digits involved, and the fast factoring algorithm used for the remaining case runs in roughly the fourth root of the number's size, this approach already comfortably handles every number within the given constraints.

> **Why There Is Nothing Left to Improve**
> 
> The root checks are already about as fast as checking a number's basic properties can be, and the fast factoring algorithm used for the remaining hard case is already one of the most efficient general purpose factoring techniques available for numbers of this size.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (trial division up to a bound) | O(n times bound) | O(1) extra per number | Fundamentally unreliable for the given constraints, not just slow. |
| Optimized (root checks plus fast factoring fallback) | O(n times (log a plus a to the power one fourth)) | O(n) for the combined exponent totals | The expected answer, resolving most numbers instantly. |

---

## 12. Key Takeaways

The core idea is that a strong guarantee about a number's divisor count can completely determine its prime factorization shape, letting simple checks replace real factoring in almost every case.

### Common Mistakes

- Forgetting that a perfect square could actually be a fourth power in disguise, and not checking the square root itself for being a perfect square too.
- Applying a general purpose factoring algorithm to every number, even the ones that could have been resolved instantly with a simple root check.
- Not using a reliable primality test before assuming a number found by the factoring step is actually prime.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Multiple numbers sharing the exact same prime factor | Their exponents combine correctly into one shared total for that prime. |
| A number that is a perfect fourth power | Correctly distinguished from a plain perfect square by checking the square root for being a perfect square too. |
| A number that is a genuine product of two very large primes | Correctly handled by the fast randomized factoring step, since no simpler check applies. |
| The final divisor count exceeding the modulus | The modulo operation applied during the running multiplication keeps the result correct and bounded. |

### Interview Tips

This problem is a strong test of using given guarantees to sharply narrow down a search before reaching for a heavier general purpose tool. Explaining why a divisor count of 3 or 5 uniquely determines the factorization, and why only the divisor count of 4 case sometimes needs real factoring, shows strong number theory reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you need to factor every single number the same way, think about what the guaranteed divisor count already tells you before doing any real work.  
> If they say why check for a perfect fourth power separately from a perfect square, think about what happens if you only check the square root once and stop there.  
> If they say what if divisor counts could also be 6 or 7, think about how many distinct prime factorization shapes would need to be considered instead.

### Interview Follow up Questions

- How would you extend this approach to handle numbers with a wider range of guaranteed divisor counts?
- How would you verify that a fast randomized factoring algorithm has genuinely found a correct factor before trusting it?
- What would change if the numbers were not guaranteed to have so few divisors at all?

### Pattern Connections

- Any problem where a given guarantee about a value's properties can be used to skip an expensive general purpose computation for most inputs.
- Number theory problems combining primality testing with a fast general factoring algorithm as a fallback for the truly hard cases.
- Problems that combine information gathered from many separate inputs into one shared running total before producing a final combined answer.

> **Complexity Summary**
> 
> The optimized method runs in roughly O(n times (log a plus a to the power one fourth)) time, using cheap root checks for most numbers and a fast randomized factoring algorithm only when genuinely needed, with O(n) space for the combined prime exponent totals.

---

## 13. Final Summary

- Pattern: use the guaranteed divisor count to identify each number's exact prime factorization shape before factoring.
- Core Idea: a divisor count of 3 or 5 uniquely determines a perfect square or fourth power of a prime, and a divisor count of 4 is either a perfect cube or a genuine two prime product, with only the last case needing real factoring.
- Time: O(n times (log a plus a to the power one fourth)) for the optimized method, unreliable for the brute force method regardless of time spent.
- Space: O(n) for the optimized method, O(1) extra per number for the brute force method.
- Most Important Observation: a strong guarantee about a number's divisor count can replace real factoring with simple, fast checks in almost every case.
- Interview Difficulty: advanced, a strong example of using structural guarantees to avoid unnecessary heavy computation.
- One line memory trick: check square, then fourth power, then cube, and only factor for real as a last resort.

---

# Practice in the code editor

## Problem

You are given n integers a_1, a_2, ..., a_n. Each a_i has between 3 and 5 divisors (inclusive).

Consider a = a_1 * a_2 * ... * a_n, the product of all the given integers. Find the number of divisors of a. As this number may be very large, print it modulo the prime number 998244353.

A divisor of a is a positive integer d such that a is divisible by d. The numbers a_i can be as large as 2 * 10^18, so the product is far too large to compute directly, and the factorization of each a_i is not given.

Input format: The first line contains a single integer n. Each of the next n lines contains one integer a_i.

Output format: Print a single integer, the number of divisors of the product modulo 998244353.

## Examples

**Example 1**

```
Input:  a = [9,15,143]
Output: 32
```

The product is 9 * 15 * 143 = 3^3 * 5 * 11 * 13, which has (3+1) * 2 * 2 * 2 = 32 divisors.
**Example 2**

```
Input:  a = [7400840699802997]
Output: 4
```

This number equals 86028121 * 86028157, a product of two distinct primes, so it has 4 divisors.
**Example 3**

```
Input:  a = [4,8,16]
Output: 10
```

The product is 2^2 * 2^3 * 2^4 = 2^9, which has 10 divisors.

## Constraints

- `1 <= n <= 500`
- `1 <= a_i <= 2 * 10^18`
- `Each a_i has between 3 and 5 divisors`

## Hints

<details><summary>Hint 1</summary>

3 divisors means p^2; 5 divisors means p^4 -- both found via integer square root checks (check if the square root is itself a perfect square to tell them apart).

</details>

<details><summary>Hint 2</summary>

4 divisors means either p^3 (integer cube root check) or p*q for two distinct primes.

</details>

<details><summary>Hint 3</summary>

Only the p*q case needs real factoring: use Miller-Rabin primality testing plus Pollard's rho to split it, then combine every prime's total exponent across all numbers and multiply (exponent+1) together mod 998244353.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> a(n);
    for (auto& x : a) cin >> x;

    // Write your solution here.
    // Check perfect square / 4th power / cube first; only use Pollard's rho for genuine p*q cases.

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
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();

        // Write your solution here.
        // Check perfect square / 4th power / cube first; only use Pollard's rho for genuine p*q cases.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = [int(input()) for _ in range(n)]

    # Write your solution here.
    # Check perfect square / 4th power / cube first; only use Pollard's rho for genuine p*q cases.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const nums = lines.slice(1, 1 + n).map(s => BigInt(s));

// Write your solution here.
// Check perfect square / 4th power / cube first; only use Pollard's rho for genuine p*q cases.

```

## Sample test cases

**Test 1**

Input:

```
3
9
15
143
```

Expected output:

```
32
```
**Test 2**

Input:

```
1
7400840699802997
```

Expected output:

```
4
```
**Test 3**

Input:

```
3
4
8
16
```

Expected output:

```
10
```

