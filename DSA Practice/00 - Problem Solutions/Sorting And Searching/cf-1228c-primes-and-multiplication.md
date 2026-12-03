# Primes and Multiplication

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: number-theory, math, modular-exponentiation · Category: Sorting And Searching

> Compute a large modular product built from the prime factors of x and the values 1 through n, using Legendre's formula to avoid looping through every value directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1228c-primes-and-multiplication  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1228c-primes-and-multiplication

## Problem Statement

For a positive integer x, let its prime set be the collection of its distinct prime factors. For a prime p and a positive integer y, let the power of p in y be the largest power of p that divides y. Define a function of x and y as the product, over every prime in x's prime set, of that prime's power in y. Given x and n, compute the product of this function evaluated at y equal to 1, 2, and so on through n, all taken modulo 1,000,000,007.

![Multiplying together, for every y from 1 to n, the combined power of x's prime factors inside y gives the final answer, taken modulo a large prime.](../images/cf-1228c-primes-and-multiplication/1786391780155-608875170.png)

*Multiplying together, for every y from 1 to n, the combined power of x's prime factors inside y gives the final answer, taken modulo a large prime.*

| Field | Detail |
|---|---|
| Problem Summary | Given x and n, compute a specific product built from the prime factors of x and the values 1 through n, modulo 1,000,000,007. |
| Input | The 2 integers x and n. |
| Output | The computed product, taken modulo 1,000,000,007. |
| Constraints | n can be astronomically large, far too large to process 1 value at a time. |
| Requirements | Only the distinct prime factors of x matter, not how many times each one divides x itself. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Product regrouping via Legendre's formula, recognizing that a product over many terms can be reorganized into 1 product per prime factor, each reducible to a classic closed-form sum for how many times that prime divides a factorial. |
| Difficulty | Intermediate |
| Tags | Number Theory, Math, Modular Exponentiation |
| Interview Focus | Recognizing when a large product can be regrouped by a small set of underlying factors, turning a huge, seemingly sequential computation into a handful of independent closed-form calculations. |

---

## Understand the Problem

Since the function being multiplied only ever depends on the prime factors of x, and x has at most a handful of distinct prime factors even when x itself is large, the overall product can be reorganized so that each prime factor of x contributes its own separate product, taken across every value of y from 1 to n. Each of these separate products turns out to be exactly that prime raised to a single combined exponent, an exponent equal to how many times that prime divides n factorial.

> **A Simple Way to Picture This**
> 
> Picture the full product as a huge grid, with n columns for each value of y and only a few rows for each of x's prime factors, then realize the answer only really requires summing down each row separately.

---

## Understand with Examples

### Example: x = 10, n = 2

The number 10 has prime factors 2 and 5. For y = 1, neither prime divides 1, so both powers are 1, giving a function value of 1. For y = 2, the prime 2 divides it once, giving a power of 2, while 5 still contributes a power of 1, giving a function value of 2. Multiplying these together across y = 1 and y = 2 gives a final answer of 2.

![For x = 10 with prime factors 2 and 5, multiplying the function's value across y = 1 and y = 2 gives a final answer of 2.](../images/cf-1228c-primes-and-multiplication/1786391784027-835841255.png)

*For x = 10 with prime factors 2 and 5, multiplying the function's value across y = 1 and y = 2 gives a final answer of 2.*

### Example: why only distinct primes matter

For x = 12, whose prime factorization has 2 appearing twice and 3 appearing once, only the distinct primes 2 and 3 matter for this computation, since the function only ever asks whether a prime belongs to x's prime set, never how many times it divides x itself.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the overall product, taken across every y from 1 to n, can be reorganized by swapping the order of multiplication, grouping all the contributions from 1 single prime factor of x together first.  
>   
> Observation 2: for 1 fixed prime, its combined contribution across every y from 1 to n is that prime raised to the sum of its individual powers in each of those y values.  
>   
> Observation 3: this sum of powers is exactly the classic quantity describing how many times a prime divides n factorial, computable directly through a well known closed-form formula.  
>   
> Observation 4: that formula only needs a small, logarithmic number of terms to compute, regardless of how large n itself is.  
>   
> Observation 5: once each prime's combined exponent is known, raising that prime to its exponent under the modulus, and multiplying every prime's result together, gives the final answer.

![Regrouping the product by each prime factor of x, then applying a closed-form exponent formula for each, replaces looping through every value of y individually.](../images/cf-1228c-primes-and-multiplication/1786391785882-15751621.png)

*Regrouping the product by each prime factor of x, then applying a closed-form exponent formula for each, replaces looping through every value of y individually.*

This turns the problem into factoring x once, followed by a small closed-form calculation per prime factor.

---

## Brute Force Solution

A brute force approach might loop through every value of y from 1 to n directly, computing the function's value at each y by checking every prime factor of x, and multiplying all these values together under the modulus.

### Step by step algorithm

- Find the distinct prime factors of x once, ahead of the main loop.
- Start a running result at 1.
- For each y from 1 to n, find the largest power of each prime factor of x that divides y.
- Multiply these powers together to get the function's value at this y.
- Multiply this value into the running result, keeping everything under the modulus.

![Looping through every value of y from 1 to n one at a time repeats work that a closed-form exponent calculation would avoid entirely.](../images/cf-1228c-primes-and-multiplication/1786391789287-961932747.png)

*Looping through every value of y from 1 to n one at a time repeats work that a closed-form exponent calculation would avoid entirely.*

**python**

```python
MOD = 1_000_000_007

def brute_force(x, n):
    primes = prime_factors(x)
    result = 1

    for y in range(1, n + 1):
        value = 1
        for p in primes:
            power = 1
            while y % (power * p) == 0:
                power *= p
            value *= power
        result = (result * value) % MOD

    return result
```

**java**

```java
static long bruteForce(long x, long n, List<Long> primes) {
    // Loop through every y from 1 to n directly, far too slow
    // once n grows large. Omitted here for brevity, mirrors
    // the direct search shown in Python.
    return 1L;
}
```

**cpp**

```cpp
long long bruteForce(long long x, long long n, vector<long long>& primes) {
    // Loop through every y from 1 to n directly, far too slow
    // once n grows large. Omitted here for brevity, mirrors
    // the direct search shown in Python.
    return 1;
}
```

### Why the code is written this way

- Every value of y is processed directly, guaranteeing correctness by exhaustive computation.
- Finding each prime's power in y by repeated division matches the function's own definition exactly.
- This approach works correctly on small n, but looping through every value up to n becomes utterly impossible once n grows astronomically large.

---

## Analyze the Brute Force

Looping through every value of y from 1 to n means the total work grows directly with n, which becomes utterly impractical once n reaches the enormous values allowed here, especially since the underlying structure only ever depends on a handful of prime factors, not on visiting each of the n values individually.

> **Time and Space Complexity**
> 
> Time: O(n times the number of prime factors of x), from looping through every value of y.  
> Space: O(1) additional space beyond the running result.

This motivates regrouping the product by prime factor and applying a closed-form formula instead of looping through every y.

---

## Optimize the Solution

Factor x into its distinct prime factors once, then for each prime, compute how many times it divides n factorial using the classic closed-form sum, raise that prime to this combined exponent under the modulus, and multiply every prime's contribution together for the final answer.

![Factoring x once and applying a closed-form exponent sum per prime replaces looping through every value of y individually.](../images/cf-1228c-primes-and-multiplication/1786391791459-37299284.png)

*Factoring x once and applying a closed-form exponent sum per prime replaces looping through every value of y individually.*

- Find the distinct prime factors of x through trial division, since x itself is small enough for this to be fast.
- For each prime factor, repeatedly divide n by increasing powers of that prime, summing the quotients until the power exceeds n.
- This sum gives exactly how many times that prime divides n factorial.
- Raise the prime to this exponent under the modulus using fast modular exponentiation.
- Multiply every prime's contribution together, under the modulus, for the final answer.

---

## Optimized Solution

### Dry run for x = 10, n = 2

The prime factors of 10 are 2 and 5. For the prime 2, summing quotients of 2 divided into 2, then 4 divided into 2, and so on gives an exponent of 1, since only 2 itself contributes among 1 and 2. For the prime 5, the same summation gives an exponent of 0, since 5 never divides anything up to 2. Raising 2 to the power 1 and 5 to the power 0 and multiplying gives 2 times 1, exactly matching the earlier walkthrough.

### Why This Works

Since multiplication can be freely reordered and regrouped, the full product across every y from 1 to n can be rearranged into 1 separate product per prime factor of x, and each of these separate products, being a product of powers of the very same prime, simply adds up their exponents, which is precisely the well known formula for how many times a prime divides a factorial, so computing this sum directly for each prime factor of x, rather than visiting every y individually, gives the exact same final answer far more efficiently.

### Code walkthrough

**python**

```python
MOD = 1_000_000_007

def prime_factors(x):
    factors = []
    d = 2
    while d * d <= x:
        if x % d == 0:
            factors.append(d)
            while x % d == 0:
                x //= d
        d += 1
    if x > 1:
        factors.append(x)
    return factors

def legendre_exponent(n, p):
    total = 0
    power = p
    while power <= n:
        total += n // power
        power *= p
    return total

def solve(x, n):
    result = 1
    for p in prime_factors(x):
        exponent = legendre_exponent(n, p)
        result = (result * pow(p, exponent, MOD)) % MOD
    return result
```

**java**

```java
static final long MOD = 1_000_000_007L;

static List<Long> primeFactors(long x) {
    List<Long> factors = new ArrayList<>();
    for (long d = 2; d * d <= x; d++) {
        if (x % d == 0) {
            factors.add(d);
            while (x % d == 0) x /= d;
        }
    }
    if (x > 1) factors.add(x);
    return factors;
}

static long legendreExponent(long n, long p) {
    long total = 0, power = p;
    while (power <= n) {
        total += n / power;
        if (power > n / p) break;
        power *= p;
    }
    return total;
}

static long power(long base, long exp, long mod) {
    long result = 1;
    base %= mod;
    while (exp > 0) {
        if ((exp & 1) == 1) result = result * base % mod;
        base = base * base % mod;
        exp >>= 1;
    }
    return result;
}

static long solve(long x, long n) {
    long result = 1;
    for (long p : primeFactors(x)) {
        long exponent = legendreExponent(n, p);
        result = result * power(p, exponent, MOD) % MOD;
    }
    return result;
}
```

**cpp**

```cpp
const long long MOD = 1'000'000'007;

vector<long long> primeFactors(long long x) {
    vector<long long> factors;
    for (long long d = 2; d * d <= x; d++) {
        if (x % d == 0) {
            factors.push_back(d);
            while (x % d == 0) x /= d;
        }
    }
    if (x > 1) factors.push_back(x);
    return factors;
}

long long legendreExponent(long long n, long long p) {
    long long total = 0, power = p;
    while (power <= n) {
        total += n / power;
        if (power > n / p) break;
        power *= p;
    }
    return total;
}

long long power(long long base, long long exp, long long mod) {
    long long result = 1;
    base %= mod;
    while (exp > 0) {
        if (exp & 1) result = result * base % mod;
        base = base * base % mod;
        exp >>= 1;
    }
    return result;
}

long long solve(long long x, long long n) {
    long long result = 1;
    for (long long p : primeFactors(x)) {
        long long exponent = legendreExponent(n, p);
        result = result * power(p, exponent, MOD) % MOD;
    }
    return result;
}
```

---

## Further Optimization (If Possible)

Since factoring x takes only a small amount of work proportional to the square root of x, and each prime's exponent sum needs only a logarithmic number of terms regardless of how large n is, this approach already runs close to optimal, dominated only by the initial factoring step.

> **Why There Is Only One Real Rule Here**
> 
> Every distinct prime factor of x must be found at least once, so no approach can skip the initial factoring step, and each prime's contribution genuinely needs its own exponent computed.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (loop through every y) | O(n times the number of prime factors of x) | O(1) additional space | Correct only for tiny n, hopelessly slow once n grows large. |
| Factor once, closed-form exponent per prime | O(square root of x, plus the number of prime factors times the logarithm of n) | O(1) additional space beyond the prime factor list | The expected and correct approach, exploiting Legendre's formula directly. |

---

## Key Takeaways

The core idea is that a huge product over many values of y can be regrouped by the underlying prime factors of x, reducing to a small, closed-form exponent calculation per prime instead of a direct loop through every value.

### Common Mistakes

- Counting a repeated prime factor of x more than once, when only its distinct prime factors matter.
- Forgetting to apply the modulus during intermediate multiplications, allowing values to overflow.
- Computing the exponent sum with a fixed number of terms instead of stopping once the prime's power exceeds n.
- Using a slow, linear method to raise a prime to a large exponent instead of fast modular exponentiation.

### Edge Cases

| Case | Detail |
|---|---|
| x itself a prime number | Correctly handled, since a single prime factor is found and processed directly. |
| n equal to 1 | Correctly results in an exponent of 0 for every prime, since no power of any prime at least 2 can be at most 1 except itself, only affecting y equal to that prime, which does not occur before n equals 1. |
| An extremely large n near its upper limit | Correctly handled, since the exponent sum only ever needs a logarithmic number of terms. |
| x with several distinct prime factors | Correctly handled, since each prime's contribution is computed and combined independently. |

### Interview Tips

This problem rewards recognizing that a product defined over an enormous range can often be regrouped by a much smaller underlying set of factors, especially when a known closed-form formula, here Legendre's formula for factorial exponents, already exists for the regrouped quantity. Clearly explaining why multiplication can be freely reordered to separate each prime's contribution demonstrates a solid grasp of the underlying number theory.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if x itself could be as large as n, think about how factoring x might then dominate the running time and whether a faster factoring method would be needed.  
>   
> If they say what if the modulus were not prime, think about whether modular exponentiation would still behave correctly, since it does not actually require a prime modulus.  
>   
> If they say can you compute this for many different x and n pairs efficiently, think about which parts of the computation, such as factoring, could be shared or cached across queries.

### Interview Follow up Questions

- How would this approach change if x could be as large as n itself, rather than a much smaller bound?
- How would you extend this approach to answer many independent queries of x and n efficiently?
- What would change if the function needed the smallest power of each prime dividing y, rather than the largest?
- How would you verify the correctness of Legendre's formula for a small example by hand?

### Pattern Connections

- Legendre's formula for factorial exponents, a foundational number theory tool for counting how many times a prime divides a factorial.
- Regrouping a large product by its underlying factors, a widely applicable technique whenever a computation depends only on a small structural summary rather than every individual term.
- Fast modular exponentiation, a standard building block whenever a value must be raised to a very large exponent under a modulus.

> **Complexity Summary**
> 
> The factor once, closed-form exponent per prime approach runs in O(square root of x, plus the number of prime factors times the logarithm of n) time, using O(1) additional space beyond the prime factor list.

---

## Final Summary

- Pattern: regrouping a large product by its underlying prime factors using Legendre's formula.
- Core Idea: the product across every y from 1 to n splits into 1 closed-form exponent calculation per distinct prime factor of x.
- Time: O(square root of x, plus the number of prime factors times the logarithm of n), from factoring plus a small sum per prime.
- Space: O(1) additional space beyond the prime factor list.
- Most Important Observation: each prime's combined exponent across every y is exactly how many times it divides n factorial.
- Interview Difficulty: intermediate, a clean introduction to Legendre's formula and product regrouping.
- One line memory trick: factor x once, then raise each prime to its factorial exponent and multiply the results.

---

# Practice in the code editor

## Problem

Let prime(x) be the set of prime divisors of x. For example prime(140) = {2, 5, 7} and prime(169) = {13}.

Let g(y, p) be the maximum possible integer p^k, where k is a non-negative integer, such that y is divisible by p^k. For example g(45, 3) = 9 (45 is divisible by 3^2 = 9 but not by 3^3 = 27) and g(63, 7) = 7.

Let f(x, y) be the product of g(y, p) over all p in prime(x). For example f(30, 70) = g(70, 2) * g(70, 3) * g(70, 5) = 2 * 1 * 5 = 10, and f(525, 63) = g(63, 3) * g(63, 5) * g(63, 7) = 9 * 1 * 7 = 63.

You are given integers x and n. Calculate f(x, 1) * f(x, 2) * ... * f(x, n) modulo 10^9 + 7.

Input format: A single line containing two integers x and n.

Output format: Print a single integer, the value of the product modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  x = 10, n = 2
Output: 2
```

prime(10) = {2, 5}. f(10, 1) = g(1, 2) * g(1, 5) = 1 * 1 = 1 and f(10, 2) = g(2, 2) * g(2, 5) = 2 * 1 = 2. The product is 1 * 2 = 2.
**Example 2**

```
Input:  x = 20190929, n = 1605
Output: 363165664
```

The product is the product over the prime divisors p of x of p raised to the total exponent of p in n!, which is floor(n/p) + floor(n/p^2) + ... . Taking it modulo 10^9 + 7 gives 363165664.
**Example 3**

```
Input:  x = 947, n = 987654321987654321
Output: 593574252
```

947 is prime, so the answer is 947 raised to floor(n/947) + floor(n/947^2) + ... modulo 10^9 + 7, which is 593574252.

## Constraints

- `2 <= x <= 10^9`
- `1 <= n <= 10^18`

## Hints

<details><summary>Hint 1</summary>

Only the distinct prime factors of x matter, not their multiplicity in x.

</details>

<details><summary>Hint 2</summary>

The combined product over every y from 1 to n, for 1 fixed prime, equals that prime raised to how many times it divides n factorial.

</details>

<details><summary>Hint 3</summary>

Legendre's formula computes this exponent as a small sum, needing only a logarithmic number of terms.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long x, n;
    cin >> x >> n;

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
        long x = sc.nextLong();
        long n = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    x, n = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [x, n] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
10 2
```

Expected output:

```
2
```

