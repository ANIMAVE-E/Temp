# Primitive Primes

Difficulty: **Advanced** · Level 1 · 9 min read · Tags: constructive-algorithms, math, ternary-search · Category: Binary Search

> Find a coefficient of a polynomial product not divisible by a given prime, by adding together the smallest surviving power from each original polynomial.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1316c-primitive-primes  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1316c-primitive-primes

## Problem Statement

You are given two polynomials, f of x with n positive integer coefficients and g of x with m positive integer coefficients, where the greatest common divisor of each polynomial's own coefficients is exactly 1. Let h of x be the product of f and g, with n plus m minus 1 coefficients. Given a prime number p, find any power t such that the coefficient of x to the power t in h is not divisible by p. It is guaranteed that such a power always exists.

![Multiplying two polynomials produces a longer polynomial, and some coefficient of the product is guaranteed to avoid the prime p.](../images/cf-1316c-primitive-primes/1786229383840-929943912.png)

*Multiplying two polynomials produces a longer polynomial, and some coefficient of the product is guaranteed to avoid the prime p.*

| Field | Detail |
|---|---|
| Problem Summary | Find any exponent t whose coefficient in the product of two polynomials is not divisible by a given prime p. |
| Input | Two integers n and m, the number of terms in each polynomial, a prime p, and the coefficient lists of both polynomials. |
| Output | Any valid exponent t whose coefficient in the product is not divisible by p. |
| Constraints | n and m are each up to 1000000, coefficients are up to 1000000000, and p is a prime up to 1000000000. |
| Requirements | The greatest common divisor of each polynomial's own coefficients is exactly 1, guaranteeing a valid answer exists. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Smallest non-divisible coefficient identification using modular arithmetic. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Math, Ternary Search |
| Interview Focus | Recognizing that the smallest-index coefficients of each polynomial not divisible by p combine directly to produce a coefficient in the product that also avoids p. |

---

## Understand the Problem

Since the coefficients of each polynomial share no common factor, not every coefficient of a given polynomial can be divisible by p, since p would then be a common factor. This guarantees that within each polynomial, some coefficient avoids being divisible by p. The key challenge is figuring out how the specific positions of these surviving coefficients in f and g combine to guarantee a surviving coefficient in the product h.

> **A Simple Way to Picture This**
> 
> Picture every coefficient of f and g as either invisible, if it is divisible by p, or visible otherwise. Since not every coefficient of either polynomial can be invisible, each has a first visible one starting from the lowest power. When multiplying, the coefficient of the product at the exact sum of these two positions turns out to be the very first place where a visible contribution shows up undisturbed by earlier terms.

---

## Understand with Examples

### Example: f = 1 + x + 2x squared, g = 2 + x, p = 2

Looking at f's coefficients, 1, 1, and 2, the first one not divisible by 2 is the coefficient at power 0, which is 1. Looking at g's coefficients, 2 and 1, the first one not divisible by 2 is the coefficient at power 1, which is 1. Adding these two positions together gives power 1, and indeed the coefficient of x to the power 1 in the product, which works out to 3, is not divisible by 2, matching one of the accepted answers.

![Adding the first surviving power from each polynomial locates a power in the product that also survives.](../images/cf-1316c-primitive-primes/1786229386194-734178299.png)

*Adding the first surviving power from each polynomial locates a power in the product that also survives.*

### Example: f = 2 + x, g = 3 + x, p = 999999937

Since this prime is extremely large, none of the coefficients 2, 1, 3, and 1 are divisible by it, so the first surviving power in both f and g is simply power 0. Adding these gives power 0 in the product, and indeed the constant term of the product, 6, is not divisible by this large prime.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: find the smallest power i in f whose coefficient is not divisible by p, and the smallest power j in g whose coefficient is not divisible by p. Both are guaranteed to exist.  
>   
> Observation 2: the coefficient of the product at power i plus j is a sum of many pairwise products of f and g coefficients whose indices add up to i plus j.  
>   
> Observation 3: every pairwise product in that sum other than the one using exactly index i from f and index j from g involves either an f coefficient with a smaller index than i, or a g coefficient with a smaller index than j, both of which are divisible by p by the very definition of i and j being the smallest surviving indices.  
>   
> Observation 4: since every other term in that sum is divisible by p, the entire sum modulo p reduces to just the one surviving term, the product of the two surviving coefficients, which cannot be divisible by p since p is prime and neither factor is.

![Every term in the product's coefficient at power i plus j vanishes modulo p except the one pairing the two surviving coefficients.](../images/cf-1316c-primitive-primes/1786229388145-224640629.png)

*Every term in the product's coefficient at power i plus j vanishes modulo p except the one pairing the two surviving coefficients.*

This turns the whole problem into finding the smallest surviving index in each polynomial separately, using a single linear scan through each one, and adding the two indices together for the final answer.

---

## Brute Force Solution

A more roundabout way to solve this is to actually compute every coefficient of the full product polynomial and check each one directly for divisibility by p.

### Step by step algorithm

- Multiply the two polynomials directly, computing every coefficient of the product as a sum of pairwise products of the original coefficients.
- For each resulting coefficient, check whether it is divisible by p.
- Report the first power found whose coefficient is not divisible by p.

![Computing the entire product polynomial directly and checking each coefficient eventually finds a valid answer, but at large cost.](../images/cf-1316c-primitive-primes/1786229389833-286942955.png)

*Computing the entire product polynomial directly and checking each coefficient eventually finds a valid answer, but at large cost.*

**python**

```python
def brute_force(n, m, p, a, b):
    c = [0] * (n + m - 1)
    for i in range(n):
        for j in range(m):
            c[i + j] += a[i] * b[j]
    for t, val in enumerate(c):
        if val % p != 0:
            return t
    return -1
```

**java**

```java
static int bruteForce(int n, int m, long p, long[] a, long[] b) {
    long[] c = new long[n + m - 1];
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) {
            c[i + j] += a[i] * b[j];
        }
    }
    for (int t = 0; t < c.length; t++) {
        if (c[t] % p != 0) return t;
    }
    return -1;
}
```

**cpp**

```cpp
int bruteForce(int n, int m, long long p, vector<long long>& a, vector<long long>& b) {
    vector<long long> c(n + m - 1, 0);
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < m; j++) {
            c[i + j] += a[i] * b[j];
        }
    }
    for (int t = 0; t < (int)c.size(); t++) {
        if (c[t] % p != 0) return t;
    }
    return -1;
}
```

### Why the code is written this way

- Every pairwise product of coefficients is summed into its correct position in the product polynomial, exactly matching how polynomial multiplication works.
- Each coefficient of the resulting product is checked for divisibility by p directly.
- The first power found meeting the condition is returned immediately.

---

## Analyze the Brute Force

This method is correct, since it computes the exact product polynomial and checks every coefficient directly. But computing the full product takes time proportional to the product of the two polynomial lengths, and with each length reaching up to a million, this becomes far too slow and also requires enormous memory to store every coefficient.

> **Time and Space Complexity**
> 
> Time: O(n times m), completely infeasible for the given constraints.  
> Space: O(n plus m), to store the resulting product polynomial.

The brute force wastes enormous effort computing every coefficient of the product when only one specific, easily identified coefficient is ever actually needed to answer the question.

---

## Optimize the Solution

Scan through each polynomial once to find the smallest power whose coefficient is not divisible by p, then add the two positions together directly, without ever computing the actual product polynomial.

- Scan through f's coefficients from the lowest power upward, and record the first power whose coefficient is not divisible by p.
- Scan through g's coefficients from the lowest power upward, and record the first power whose coefficient is not divisible by p.
- Add the two recorded powers together.
- Report this sum as the answer, without ever needing to compute any coefficient of the product polynomial itself.

---

## Optimized Solution

### Dry run for f = 1 + x + 2x squared, g = 2 + x, p = 2

Scanning f's coefficients 1, 1, 2 from the lowest power, the coefficient at power 0, which is 1, is not divisible by 2, so the first surviving power in f is 0. Scanning g's coefficients 2, 1 from the lowest power, the coefficient at power 0, which is 2, is divisible by 2, but the coefficient at power 1, which is 1, is not, so the first surviving power in g is 1. Adding these gives 0 plus 1, equal to 1, matching one of the accepted answers directly, without ever computing the actual product polynomial.

### Why This Works

Since the coefficient of the product at the sum of the two surviving powers reduces, modulo p, to exactly the product of those two surviving coefficients, and neither of them is divisible by p, their product also cannot be divisible by p, since p is prime. Every other term contributing to that same coefficient necessarily involves at least one coefficient from before its polynomial's first surviving power, which is divisible by p by definition, vanishing from the sum modulo p entirely.

![Adding the two smallest surviving powers directly locates a coefficient in the product guaranteed to avoid the prime p.](../images/cf-1316c-primitive-primes/1786229391941-49500337.png)

*Adding the two smallest surviving powers directly locates a coefficient in the product guaranteed to avoid the prime p.*

### Code walkthrough

**python**

```python
def solve(n, m, p, a, b):
    i = next(idx for idx, v in enumerate(a) if v % p != 0)
    j = next(idx for idx, v in enumerate(b) if v % p != 0)
    return i + j
```

**java**

```java
static int solve(int n, int m, long p, long[] a, long[] b) {
    int i = 0;
    while (a[i] % p == 0) i++;
    int j = 0;
    while (b[j] % p == 0) j++;
    return i + j;
}
```

**cpp**

```cpp
int solve(int n, int m, long long p, vector<long long>& a, vector<long long>& b) {
    int i = 0;
    while (a[i] % p == 0) i++;
    int j = 0;
    while (b[j] % p == 0) j++;
    return i + j;
}
```

---

## Further Optimization (If Possible)

Since finding the first surviving coefficient in each polynomial only ever requires a single pass through that polynomial's coefficients, and both scans together take time proportional to n plus m, this is already the fastest possible approach, since every coefficient must potentially be read at least once to find the first surviving one.

> **Why There Is Only One Real Rule Here**
> 
> Once the two smallest surviving positions are found, the entire answer is a single addition. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (compute the full product polynomial) | O(n times m) | O(n plus m) | Correct but far too slow and memory-heavy for the given constraints. |
| Optimized (smallest surviving coefficient in each polynomial) | O(n plus m) | O(1) extra | The expected answer, two simple linear scans and one addition. |

---

## Key Takeaways

The core idea is that adding together the smallest powers whose coefficients avoid a given prime in each polynomial always locates a coefficient in the product that also avoids that prime, since every other contributing term is guaranteed to vanish modulo that prime.

### Common Mistakes

- Attempting to compute the actual product polynomial instead of reasoning about which single coefficient is guaranteed to work.
- Forgetting that the guarantee only applies to the smallest surviving index in each polynomial, not any arbitrary surviving index.
- Using the wrong modulus in the divisibility check, confusing p with some unrelated constant.
- Not handling potential overflow when checking coefficient divisibility, since coefficients can be as large as 1000000000.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| p is very large compared to every coefficient | The first surviving position in both polynomials is simply power 0. |
| The first coefficient of a polynomial is already divisible by p | The scan continues forward until a genuinely surviving coefficient is found. |
| n or m equals 1 | The polynomial has a single coefficient, which must itself be the surviving one, since its own gcd condition guarantees it is not zero. |
| Multiple valid answers exist | Any one of them is acceptable, only this specific constructed one is guaranteed correct by the argument. |

### Interview Tips

This problem rewards recognizing that a seemingly computational question about polynomial multiplication can be answered with pure reasoning about which terms survive modulo a prime, avoiding any actual multiplication at all. Explaining clearly why every other term in the target coefficient's sum is forced to vanish, due to the minimality of the two chosen indices, demonstrates the exact kind of proof-first thinking that turns an expensive computation into a two-line answer.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if p were not guaranteed to be prime, think about how the argument would break, since a product of two values divisible by different factors of a composite p could still avoid p itself.  
>   
> If they say can you find every power whose coefficient avoids p, not just one, think about how many additional coefficients would need actual computation rather than this shortcut.  
>   
> If they say what if the gcd condition did not hold for one of the polynomials, think about why a valid answer might not exist at all in that case.

### Interview Follow up Questions

- How would this argument break down if p were not guaranteed to be a prime number?
- Can you find every exponent whose coefficient in the product avoids p, not just one guaranteed example?
- What changes if the coefficients could be negative instead of strictly positive?
- How would you adapt this reasoning to a product of three or more polynomials instead of just two?

### Pattern Connections

- Modular arithmetic problems, where reasoning about which terms vanish modulo a value replaces direct computation.
- Polynomial multiplication structure problems, where a specific coefficient's contributing terms can be reasoned about without computing the whole product.
- Extremal index problems, where the smallest or largest index satisfying a property is exactly what makes a larger guarantee hold.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus m) time and O(1) extra space, using two simple linear scans.

---

## Final Summary

- Pattern: smallest non-divisible coefficient identification using modular arithmetic.
- Core Idea: adding together the smallest surviving power in each polynomial locates a coefficient in the product guaranteed to also survive, since every other contributing term vanishes modulo the prime.
- Time: O(n plus m) for the optimized method. O(n times m) for the brute force.
- Space: O(1) extra for the optimized method. O(n plus m) for the brute force.
- Most Important Observation: every term contributing to the target coefficient other than the one pairing the two surviving coefficients is guaranteed divisible by p.
- Interview Difficulty: hard, a strong example of replacing computation with a direct modular arithmetic proof.
- One line memory trick: find the first surviving coefficient in each polynomial, and add their positions together.

---

# Practice in the code editor

## Problem

You are given two polynomials f(x) = a_0 + a_1 x + ... + a_{n-1} x^{n-1} and g(x) = b_0 + b_1 x + ... + b_{m-1} x^{m-1} with positive integer coefficients. It is guaranteed that the greatest common divisor of the coefficients is 1 for both polynomials, that is, gcd(a_0, a_1, ..., a_{n-1}) = gcd(b_0, b_1, ..., b_{m-1}) = 1.

Let h(x) = f(x) * g(x) = c_0 + c_1 x + ... + c_{n+m-2} x^{n+m-2}. You are also given a prime number p.

Find a power t such that the coefficient c_t is not divisible by p. Under these conditions such a t always exists.

On Codeforces any such t is accepted; here one specific answer is expected: print the smallest t for which c_t is not divisible by p.

Input format: the first line contains three integers n, m and p. The second line contains n integers a_0, a_1, ..., a_{n-1}, the coefficients of f. The third line contains m integers b_0, b_1, ..., b_{m-1}, the coefficients of g. The input can be large, so use fast input.

Output format: print a single integer t, the smallest power whose coefficient in h is not divisible by p.

## Examples

**Example 1**

```
Input:  n = 3, m = 2, p = 2, a = [1,1,2], b = [2,1]
Output: 1
```

f(x) = 1 + x + 2x^2 and g(x) = 2 + x, so h(x) = 2 + 3x + 5x^2 + 2x^3. c_0 = 2 is divisible by 2, but c_1 = 3 is not, so the answer is 1. (t = 2 would also be valid on Codeforces, but the smallest is expected.)
**Example 2**

```
Input:  n = 2, m = 2, p = 999999937, a = [2,1], b = [3,1]
Output: 0
```

f(x) = 2 + x and g(x) = 3 + x, so h(x) = 6 + 5x + x^2. c_0 = 6 is not divisible by 999999937, so the answer is 0.

## Constraints

- `1 <= n, m <= 10^6`
- `2 <= p <= 10^9, p is prime`
- `1 <= a_i, b_i <= 10^9`
- `gcd(a_0, ..., a_{n-1}) = gcd(b_0, ..., b_{m-1}) = 1`

## Hints

<details><summary>Hint 1</summary>

Find the smallest power i in f whose coefficient is not divisible by p, and similarly the smallest power j in g.

</details>

<details><summary>Hint 2</summary>

The coefficient of the product at power i + j is a sum where every term except a[i] times b[j] involves an index before i or before j.

</details>

<details><summary>Hint 3</summary>

Since p is prime and neither a[i] nor b[j] is divisible by it, their product survives, making t = i + j a valid answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    long long p;
    cin >> n >> m >> p;
    vector<long long> a(n), b(m);
    for (auto &x : a) cin >> x;
    for (auto &x : b) cin >> x;

    // Write your solution here.
    // Find the first surviving power in each polynomial, then add them.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        long p = sc.nextLong();
        long[] a = new long[n], b = new long[m];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();
        for (int i = 0; i < m; i++) b[i] = sc.nextLong();

        // Write your solution here.
        // Find the first surviving power in each polynomial, then add them.
    }
}

```

**python**

```python
def main():
    n, m, p = map(int, input().split())
    a = list(map(int, input().split()))
    b = list(map(int, input().split()))

    # Write your solution here.
    # Find the first surviving power in each polynomial, then add them.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m, p] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);
const b = lines[2].split(' ').map(Number);

// Write your solution here.
// Find the first surviving power in each polynomial, then add them.

```

## Sample test cases

**Test 1**

Input:

```
3 2 2
1 1 2
2 1
```

Expected output:

```
1
```
**Test 2**

Input:

```
2 2 999999937
2 1
3 1
```

Expected output:

```
0
```

