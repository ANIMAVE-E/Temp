# Count Ways to Make Array With Product

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: math, combinatorics, number theory, dynamic programming · Category: Maths Geometry

> Brute force to optimized: a dynamic program over the divisors of k versus prime factorization plus stars and bars with precomputed factorials.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-ways-to-make-array-with-product  
Code editor: https://algorithmxlr8.io/solve-dsa/count-ways-to-make-array-with-product

## 1. Problem Statement

**Problem Summary:** For every query [n, k], count the arrays of n positive integers whose product is exactly k, where order matters. Return each count modulo 10^9 + 7.

| Aspect | Detail |
|---|---|
| Input | Up to 10^4 queries [n, k] with 1 <= n, k <= 10^4 |
| Output | One count per query, modulo 10^9 + 7 |
| Key Insight | For each prime p^e in k, distribute e identical copies of p into n boxes: C(n + e - 1, e). Multiply over all primes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Number of ways" with a product | Factor the product into primes |
| Order matters, values are positive integers | Each position receives some power of each prime |
| Identical items into distinct boxes | Stars and bars: C(n + e - 1, e) |
| Many queries and a modulo | Precompute factorials and inverse factorials once |

---

## 3. Understand the Problem

Write k as a product of prime powers, for example 660 = 2^2 * 3 * 5 * 11. Any array with product k gives each position some divisor of k, and together the positions must hold exactly two factors of 2, one 3, one 5 and one 11. The factors of one prime are identical, so for prime p with exponent e we only decide how many copies of p each of the n positions receives. That is the classic problem of putting e identical balls into n distinct boxes, which has C(n + e - 1, e) solutions. Different primes are chosen independently, so the answer is the product of these binomial coefficients.

> **Analogy: Handing Out Sweets**
> 
> You have two identical toffees, one mint, one lemon drop and one cherry, and 73 children in a row. How many ways can you hand them all out (some children may get nothing)? The toffees can be split in C(74, 2) ways, and each single sweet can go to any of 73 children. Multiply the choices: that is exactly the [73, 660] query.

---

## 4. Understand with Examples

### Example: [2,6]

6 = 2 * 3. The single 2 can go to either of the 2 positions (2 ways) and so can the single 3 (2 ways). 2 * 2 = 4: [1,6], [2,3], [3,2], [6,1].

### Example: [4,4]

4 = 2^2. Two identical factors of 2 over 4 positions: C(4 + 2 - 1, 2) = C(5, 2) = 10.

### Example: [73,660]

660 = 2^2 * 3 * 5 * 11. C(74, 2) * 73 * 73 * 73 = 2701 * 389017 = 1050734917, which is 50734910 modulo 10^9 + 7.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Any array with product k has every element dividing k.  
>   
> Observation 2: An array is fully described by how many copies of each prime each position gets.  
>   
> Observation 3: The choices for different primes are independent, so their counts multiply.  
>   
> Observation 4: Placing e identical copies into n positions is stars and bars: C(n + e - 1, e).  
>   
> Observation 5: k <= 10^4 means every exponent is at most 13 (2^13 = 8192), so the largest binomial needed is C(10012, 13).

Each query becomes: factorize k by trial division up to sqrt(k), and multiply C(n + e - 1, e) over its primes, using precomputed factorials.

---

## 6. Brute Force Solution

Build the arrays one position at a time. Let dp[d] be the number of arrays of the current length whose product is d, where d is a divisor of k. Start with dp[1] = 1 for the empty array. Each new position multiplies the product by some divisor e, as long as the result still divides k. After n steps the answer is dp[k].

**python**

```python
def ways_to_fill_array(queries):
    MOD = 10**9 + 7
    answer = []
    for n, k in queries:
        divs = [d for d in range(1, k + 1) if k % d == 0]
        dp = {1: 1}
        for _ in range(n):
            nd = {}
            for d, c in dp.items():
                for e in divs:
                    if (k // d) % e == 0:
                        nd[d * e] = (nd.get(d * e, 0) + c) % MOD
            dp = nd
        answer.append(dp.get(k, 0))
    return answer
```

**java**

```java
import java.util.*;

class Solution {
    public int[] waysToFillArray(int[][] queries) {
        final long MOD = 1_000_000_007L;
        int[] answer = new int[queries.length];
        for (int qi = 0; qi < queries.length; qi++) {
            int n = queries[qi][0], k = queries[qi][1];
            List<Integer> divs = new ArrayList<>();
            for (int d = 1; d <= k; d++) if (k % d == 0) divs.add(d);
            Map<Integer, Integer> index = new HashMap<>();
            for (int i = 0; i < divs.size(); i++) index.put(divs.get(i), i);
            long[] dp = new long[divs.size()];
            dp[0] = 1;
            for (int step = 0; step < n; step++) {
                long[] nd = new long[divs.size()];
                for (int i = 0; i < divs.size(); i++) {
                    if (dp[i] == 0) continue;
                    int d = divs.get(i);
                    for (int e : divs) {
                        if ((k / d) % e != 0) continue;
                        int t = index.get(d * e);
                        nd[t] = (nd[t] + dp[i]) % MOD;
                    }
                }
                dp = nd;
            }
            answer[qi] = (int) dp[divs.size() - 1];
        }
        return answer;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> waysToFillArray(vector<vector<int>>& queries) {
        const long long MOD = 1000000007LL;
        vector<int> answer;
        for (auto& q : queries) {
            int n = q[0], k = q[1];
            vector<int> divs;
            for (int d = 1; d <= k; d++) if (k % d == 0) divs.push_back(d);
            unordered_map<int, int> index;
            for (int i = 0; i < (int) divs.size(); i++) index[divs[i]] = i;
            vector<long long> dp(divs.size(), 0);
            dp[0] = 1;
            for (int step = 0; step < n; step++) {
                vector<long long> nd(divs.size(), 0);
                for (int i = 0; i < (int) divs.size(); i++) {
                    if (dp[i] == 0) continue;
                    int d = divs[i];
                    for (int e : divs) {
                        if ((k / d) % e != 0) continue;
                        int t = index[d * e];
                        nd[t] = (nd[t] + dp[i]) % MOD;
                    }
                }
                dp = nd;
            }
            answer.push_back((int) dp.back());
        }
        return answer;
    }
};
```

### Why the code is written this way

- Every element of a valid array divides k, so the product of any prefix is also a divisor of k.
- dp is indexed only by divisors of k, which keeps the state small (at most 64 divisors for k <= 10^4).
- The check (k // d) % e == 0 keeps the new product d * e a divisor of k.
- The divisors are listed in increasing order, so k is the last one and dp at that index is the answer.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(q * (k + n * D^2)) where D is the number of divisors of k. With n = 10^4, D = 64 and 10^4 queries this is around 4 * 10^11 steps.  
> **Space:** O(D) per query.

**Limitation:** it walks through all n positions for every query. With n and q both up to 10^4 it is far too slow, even though the per step work is small.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The DP treats the whole product at once, but primes never interact: the number of 2s each position gets is independent of the number of 3s. So split k into prime powers. For one prime with exponent e we need the number of ways to write e = c1 + c2 + ... + cn with every ci >= 0. Picture e stars and n - 1 bars in a row: every arrangement is one split, so there are C(n + e - 1, e) of them. Multiply over all primes. To get binomials fast, precompute factorials up to 10^4 + 13 and their modular inverses (Fermat's little theorem, since 10^9 + 7 is prime). Then each query costs only the trial division to factor k.

Factor k, apply stars and bars to each prime exponent, and multiply. Each query runs in O(sqrt(k)) after an O(N) precomputation.

---

## 9. Optimized Solution

### Dry run for queries = [[73,660]]

| Prime p | Exponent e | C(n + e - 1, e) | Running answer |
|---|---|---|---|
| 2 | 2 | C(74, 2) = 2701 | 2701 |
| 3 | 1 | C(73, 1) = 73 | 197173 |
| 5 | 1 | C(73, 1) = 73 | 14393629 |
| 11 | 1 | C(73, 1) = 73 | 1050734917 |
| Modulo 10^9 + 7 |  |  | 50734910 |

**python**

```python
def ways_to_fill_array(queries):
    MOD = 10**9 + 7
    LIMIT = 10**4 + 20
    fact = [1] * LIMIT
    for i in range(1, LIMIT):
        fact[i] = fact[i - 1] * i % MOD
    inv = [1] * LIMIT
    inv[LIMIT - 1] = pow(fact[LIMIT - 1], MOD - 2, MOD)
    for i in range(LIMIT - 1, 0, -1):
        inv[i - 1] = inv[i] * i % MOD

    def comb(a, b):
        return fact[a] * inv[b] % MOD * inv[a - b] % MOD

    answer = []
    for n, k in queries:
        res = 1
        p = 2
        while p * p <= k:
            e = 0
            while k % p == 0:
                k //= p
                e += 1
            if e:
                res = res * comb(n + e - 1, e) % MOD
            p += 1
        if k > 1:
            res = res * n % MOD
        answer.append(res)
    return answer
```

**java**

```java
class Solution {
    private static final long MOD = 1_000_000_007L;
    private static final int LIMIT = 10020;
    private final long[] fact = new long[LIMIT];
    private final long[] inv = new long[LIMIT];

    private long power(long b, long e) {
        long r = 1;
        b %= MOD;
        while (e > 0) {
            if ((e & 1) == 1) r = r * b % MOD;
            b = b * b % MOD;
            e >>= 1;
        }
        return r;
    }

    private long comb(int a, int b) {
        return fact[a] * inv[b] % MOD * inv[a - b] % MOD;
    }

    public int[] waysToFillArray(int[][] queries) {
        fact[0] = 1;
        for (int i = 1; i < LIMIT; i++) fact[i] = fact[i - 1] * i % MOD;
        inv[LIMIT - 1] = power(fact[LIMIT - 1], MOD - 2);
        for (int i = LIMIT - 1; i > 0; i--) inv[i - 1] = inv[i] * i % MOD;
        int[] answer = new int[queries.length];
        for (int qi = 0; qi < queries.length; qi++) {
            int n = queries[qi][0], k = queries[qi][1];
            long res = 1;
            for (int p = 2; p * p <= k; p++) {
                int e = 0;
                while (k % p == 0) {
                    k /= p;
                    e++;
                }
                if (e > 0) res = res * comb(n + e - 1, e) % MOD;
            }
            if (k > 1) res = res * n % MOD;
            answer[qi] = (int) res;
        }
        return answer;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    static const long long MOD = 1000000007LL;
    static const int LIMIT = 10020;
    vector<long long> fact, inv;

    long long power(long long b, long long e) {
        long long r = 1;
        b %= MOD;
        while (e > 0) {
            if (e & 1) r = r * b % MOD;
            b = b * b % MOD;
            e >>= 1;
        }
        return r;
    }

    long long comb(int a, int b) {
        return fact[a] * inv[b] % MOD * inv[a - b] % MOD;
    }
public:
    vector<int> waysToFillArray(vector<vector<int>>& queries) {
        fact.assign(LIMIT, 1);
        inv.assign(LIMIT, 1);
        for (int i = 1; i < LIMIT; i++) fact[i] = fact[i - 1] * i % MOD;
        inv[LIMIT - 1] = power(fact[LIMIT - 1], MOD - 2);
        for (int i = LIMIT - 1; i > 0; i--) inv[i - 1] = inv[i] * i % MOD;
        vector<int> answer;
        for (auto& q : queries) {
            int n = q[0], k = q[1];
            long long res = 1;
            for (int p = 2; p * p <= k; p++) {
                int e = 0;
                while (k % p == 0) {
                    k /= p;
                    e++;
                }
                if (e > 0) res = res * comb(n + e - 1, e) % MOD;
            }
            if (k > 1) res = res * n % MOD;
            answer.push_back((int) res);
        }
        return answer;
    }
};
```

### Why This Works

An array with product k is the same thing as choosing, for every prime p of k, how many copies of p each of the n positions receives, with the copies summing to the exponent e. Choices for different primes are independent (unique factorization), so the total is a product. For one prime, the number of non negative solutions of c1 + ... + cn = e is C(n + e - 1, e) by stars and bars. A prime left over after trial division has exponent 1 and contributes C(n, 1) = n. Factorials and inverse factorials turn every binomial into three multiplications modulo the prime 10^9 + 7.

> **Time and Space Complexity**
> 
> **Time:** O(N + q * sqrt(k)) where N is about 10^4 for the factorial tables, about 10^6 steps in total.  
> **Space:** O(N) for the factorial and inverse factorial tables.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Enumerate all arrays | Exponential | O(n) | Only for tiny n and k. |
| DP over divisors of k | O(q * n * D^2) | O(D) | Correct, but too slow for the limits. |
| Prime factorization + stars and bars | O(N + q * sqrt(k)) | O(N) | Recommended. |

---

## 11. Key Takeaways

When a counting problem fixes a product, factor it into primes and count each prime separately. Distributing identical prime copies into distinct positions is stars and bars, and independent choices multiply.

### Common Mistakes

- Forgetting the leftover prime greater than sqrt(k) after trial division, which contributes a factor of n.
- Sizing the factorial table only to 10^4 when C(n + e - 1, e) needs indices up to 10^4 + 12.
- Dividing factorials directly under the modulo instead of multiplying by modular inverses.
- Overflowing 32 bit integers when multiplying two values below 10^9 + 7.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k = 1 | Only the all ones array: answer 1. |
| n = 1 | Only [k]: every C(e, e) is 1, answer 1. |
| k prime | The prime goes to one of n positions: answer n. |
| k = 8192 = 2^13 and n = 10^4 | Largest exponent: C(10012, 13) modulo 10^9 + 7. |

### Interview Tips

Start by saying "order matters, so think of positions as boxes and prime factors as balls". Then derive C(n + e - 1, e) with stars and bars on the whiteboard before coding the factorial tables.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the elements must be greater than 1"**, think: inclusion exclusion over how many positions are forced to be 1, summing (-1)^j * C(n, j) * ways(n - j, k).

### Interview Follow-up Questions

- How would you answer the queries if k could be up to 10^12?
- What changes if each element must be at least 2?
- How would you count arrays whose least common multiple is k instead of the product?

### Pattern Connections

- Unique Paths (binomial coefficients from a grid walk).
- Count Primes (sieve for factorization).
- Count the Number of Ideal Arrays (stars and bars over prime exponents).

> **Complexity Summary**
> 
> The divisor DP is O(n * D^2) per query and times out; factorization plus stars and bars answers each query in O(sqrt(k)) after linear precomputation.

---

## 12. Final Summary

- **Pattern:** number theory plus combinatorics.
- **Per prime:** C(n + e - 1, e) by stars and bars.
- **Combine:** multiply over all primes of k.
- **Time:** O(N + q * sqrt(k)); **Space:** O(N).

---

# Practice in the code editor

## Problem

You are given a 2D integer array, queries. For each queries[i], where queries[i] = [ni, ki], find the number of different ways you can place positive integers into an array of size ni such that the product of the integers is ki. As the number of ways may be too large, the answer to the ith query is the number of ways modulo 10^9 + 7.

Return an integer array answer where answer.length == queries.length, and answer[i] is the answer to the ith query.

Each query is independent. Two arrays count as different ways when they differ at any position, so [2,3] and [3,2] are two different ways to reach the product 6.

Input format: the first line is q, the number of queries. Each of the next q lines has two integers n and k for one query.

Output format: the q answers on one line, separated by single spaces, in the same order as the queries.

## Examples

**Example 1**

```
Input:  queries = [[2,6],[5,1],[73,660]]
Output: [4,1,50734910]
```

Each query is independent. [2,6]: There are 4 ways to fill an array of size 2 that multiply to 6: [1,6], [2,3], [3,2], [6,1]. [5,1]: There is 1 way to fill an array of size 5 that multiply to 1: [1,1,1,1,1]. [73,660]: There are 1050734917 ways to fill an array of size 73 that multiply to 660. 1050734917 modulo 10^9 + 7 = 50734910.
**Example 2**

```
Input:  queries = [[1,1],[2,2],[3,3],[4,4],[5,5]]
Output: [1,2,3,10,5]
```

For example, [4,4]: 4 = 2^2, and the two factors of 2 can be spread over the 4 positions in C(5, 2) = 10 ways. For [5,5] the single factor 5 can go to any of the 5 positions.

## Constraints

- `1 <= queries.length <= 10^4`
- `1 <= ni, ki <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Split k into prime factors. Each prime can be handled on its own, because the choices for different primes do not affect each other.

</details>

<details><summary>Hint 2</summary>

If a prime p appears e times in k, you must hand out e identical copies of p to n positions. That is a stars and bars count: C(n + e - 1, e).

</details>

<details><summary>Hint 3</summary>

Multiply the counts for all primes. Precompute factorials and inverse factorials up to about 10^4 + 13 so each binomial coefficient takes O(1).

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
3
2 6
5 1
73 660
```

Expected output:

```
4 1 50734910
```
**Test 2**

Input:

```
5
1 1
2 2
3 3
4 4
5 5
```

Expected output:

```
1 2 3 10 5
```

