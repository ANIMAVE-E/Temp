# Count Good Numbers

Difficulty: **Intermediate** · Level 2 · 6 min read · Tags: math, combinatorics, fast exponentiation · Category: Maths Geometry

> Brute force to optimized: multiplying one position at a time versus binary exponentiation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-good-numbers  
Code editor: https://algorithmxlr8.io/solve-dsa/count-good-numbers

## 1. Problem Statement

**Problem Summary:** Count the digit strings of length n where every even index holds an even digit and every odd index holds a prime digit, modulo 10^9 + 7.

| Aspect | Detail |
|---|---|
| Input | An integer n with 1 <= n <= 10^15 |
| Output | The number of good strings of length n modulo 10^9 + 7 |
| Key Insight | The answer is 5^ceil(n / 2) * 4^floor(n / 2), computed with fast power |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Number of strings" with a rule per position | Multiply the choices of independent positions |
| n up to 10^15 | Anything linear in n is too slow, so use fast exponentiation |
| "Modulo 10^9 + 7" | Modular multiplication at every step |

---

## 3. Understand the Problem

The rule for each index does not depend on the other indices. An even index can hold 0, 2, 4, 6 or 8, which is 5 choices. An odd index can hold 2, 3, 5 or 7, which is 4 choices. By the multiplication principle the number of good strings is the product of the choices at all n indices. Indices 0, 2, 4, ... are ceil(n / 2) in number and indices 1, 3, 5, ... are floor(n / 2).

> **Analogy: A Combination Lock**
> 
> Picture a lock with n dials. Dials in even slots only click into 5 positions and dials in odd slots only into 4. The number of combinations is 5 times 4 times 5 times 4 and so on, one factor per dial.

---

## 4. Understand with Examples

### Example: n = 1

Only index 0, which is even, so there are 5 good strings.

### Example: n = 4

Indices 0 and 2 give 5 choices each and indices 1 and 3 give 4 each: 5 * 4 * 5 * 4 = 400.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Positions are independent, so the counts multiply.  
>   
> Observation 2: Even indices: (n + 1) / 2 of them, 5 choices each. Odd indices: n / 2 of them, 4 choices each.  
>   
> Observation 3: With n near 10^15 we need a^b mod m in O(log b) time, which is binary exponentiation.

So the answer is power(5, (n + 1) / 2) * power(4, n / 2) mod 10^9 + 7, with a hand written fast power.

---

## 6. Brute Force Solution

Walk over the n indices one by one and multiply a running answer by 5 for an even index and by 4 for an odd index, taking the modulo each time.

**python**

```python
def count_good_numbers(n):
    MOD = 10**9 + 7
    ans = 1
    for i in range(n):
        ans = ans * (5 if i % 2 == 0 else 4) % MOD
    return ans
```

**java**

```java
class Solution {
    public int countGoodNumbers(long n) {
        final long MOD = 1_000_000_007L;
        long ans = 1;
        for (long i = 0; i < n; i++) {
            ans = ans * (i % 2 == 0 ? 5 : 4) % MOD;
        }
        return (int) ans;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int countGoodNumbers(long long n) {
        const long long MOD = 1000000007LL;
        long long ans = 1;
        for (long long i = 0; i < n; i++) {
            ans = ans * (i % 2 == 0 ? 5 : 4) % MOD;
        }
        return (int) ans;
    }
};
```

### Why the code is written this way

- Each index contributes an independent factor, so one multiplication per index is enough.
- Taking the modulo after every multiplication keeps the number below 10^9 + 7 times 5.
- n is a long because it can be as large as 10^15.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1).

**Limitation:** n can be 10^15, so a loop with one step per index would run for days. We need the product of many equal factors without multiplying them one at a time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The product is 5 multiplied (n + 1) / 2 times and 4 multiplied n / 2 times. Raising to a power can be done by repeated squaring: look at the exponent in binary, square the base at every bit, and multiply the result by the current base whenever the bit is 1. This needs only about log2(10^15), roughly 50, steps per power.

Binary exponentiation computes each power in O(log n), so the whole answer takes O(log n).

---

## 9. Optimized Solution

### Dry run for n = 5 (even indices 0, 2, 4 and odd indices 1, 3)

| Call | exp | Lowest bit | result | base after squaring |
|---|---|---|---|---|
| power(5, 3) | 3 | 1 | 1 * 5 = 5 | 25 |
| power(5, 3) | 1 | 1 | 5 * 25 = 125 | 625 |
| power(4, 2) | 2 | 0 | 1 | 16 |
| power(4, 2) | 1 | 1 | 1 * 16 = 16 | 256 |
| Answer |  |  | 125 * 16 = 2000 |  |

**python**

```python
def count_good_numbers(n):
    MOD = 10**9 + 7

    def power(base, exp):
        result = 1
        base %= MOD
        while exp > 0:
            if exp & 1:
                result = result * base % MOD
            base = base * base % MOD
            exp >>= 1
        return result

    return power(5, (n + 1) // 2) * power(4, n // 2) % MOD
```

**java**

```java
class Solution {
    private static final long MOD = 1_000_000_007L;

    private long power(long base, long exp) {
        long result = 1;
        base %= MOD;
        while (exp > 0) {
            if ((exp & 1) == 1) result = result * base % MOD;
            base = base * base % MOD;
            exp >>= 1;
        }
        return result;
    }

    public int countGoodNumbers(long n) {
        return (int) (power(5, (n + 1) / 2) * power(4, n / 2) % MOD);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    static const long long MOD = 1000000007LL;

    long long power(long long base, long long exp) {
        long long result = 1;
        base %= MOD;
        while (exp > 0) {
            if (exp & 1) result = result * base % MOD;
            base = base * base % MOD;
            exp >>= 1;
        }
        return result;
    }
public:
    int countGoodNumbers(long long n) {
        return (int) (power(5, (n + 1) / 2) * power(4, n / 2) % MOD);
    }
};
```

### Why This Works

By the multiplication principle the count is 5^ceil(n / 2) * 4^floor(n / 2). Fast power is correct because b^e = (b^2)^(e / 2) when e is even and b * (b^2)^((e - 1) / 2) when e is odd: each loop step handles one binary digit of the exponent, multiplying the result by the base exactly when that digit is 1, while the base walks through b, b^2, b^4, b^8, .... Every product is reduced modulo 10^9 + 7, so values stay below about 10^18 and fit in 64 bit integers.

> **Time and Space Complexity**
> 
> **Time:** O(log n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Enumerate all digit strings | O(10^n * n) | O(n) | Only for n up to about 6. |
| Multiply index by index | O(n) | O(1) | Too slow for n = 10^15. |
| Fast power | O(log n) | O(1) | Recommended. |

---

## 11. Key Takeaways

When a count is a product of independent choices and the length is huge, write it as powers and evaluate them with binary exponentiation. Modular fast power is one of the most reused tools in counting problems.

### Common Mistakes

- Swapping the counts: even indices are ceil(n / 2), not floor(n / 2).
- Counting 5 primes instead of 4 (1 is not prime and 9 is not prime).
- Multiplying two values below 10^9 + 7 in a 32 bit int and overflowing before the modulo.
- Using a floating point pow, which loses precision immediately.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | 5. |
| n = 2 | 5 * 4 = 20. |
| n = 3 | 5 * 4 * 5 = 100. |
| n = 10^15 | Fast power needs only about 50 squarings per power. |

### Interview Tips

Derive the formula first with n = 1, 2, 3, 4 (5, 20, 100, 400), then write fast power yourself. Many interviewers want to see the binary exponentiation loop rather than a library call.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"n can be 10^15"**, think: any linear loop is out, the answer must come from a closed form evaluated with O(log n) fast power.

### Interview Follow-up Questions

- How would you compute x^n for a negative n (Pow(x, n))?
- What changes if even indices could hold any digit except the one before them?
- How would you compute a^(b^c) mod p using Fermat's little theorem?

### Pattern Connections

- Pow(x, n) (the same repeated squaring).
- Super Pow (modular exponentiation with a huge exponent).
- Prime Arrangements (counting with modular arithmetic).

> **Complexity Summary**
> 
> Enumeration is exponential and the per index product is linear; fast power answers in O(log n) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** counting with independent positions plus fast power.
- **Formula:** 5^ceil(n / 2) * 4^floor(n / 2) mod 10^9 + 7.
- **Power:** binary exponentiation.
- **Time:** O(log n); **Space:** O(1).

---

# Practice in the code editor

## Problem

A digit string is good if the digits (0-indexed) at even indices are even and the digits at odd indices are prime (2, 3, 5, or 7).

- For example, "2582" is good because the digits (2 and 8) at even positions are even and the digits (5 and 2) at odd positions are prime. However, "3245" is not good because 3 is at an even index but is not even.

Given an integer n, return the total number of good digit strings of length n. Since the answer may be large, return it modulo 10^9 + 7.

A digit string is a string consisting of digits 0 through 9 that may contain leading zeros.

Input format: one line containing n.

Output format: a single integer, the number of good digit strings of length n modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  n = 1
Output: 5
```

The good numbers of length 1 are "0", "2", "4", "6", "8".
**Example 2**

```
Input:  n = 4
Output: 400
```

Indices 0 and 2 each have 5 even choices and indices 1 and 3 each have 4 prime choices, so there are 5 * 4 * 5 * 4 = 400 good strings.
**Example 3**

```
Input:  n = 50
Output: 564908303
```

There are 25 even indices and 25 odd indices, so the answer is 5^25 * 4^25 modulo 10^9 + 7 = 564908303.

## Constraints

- `1 <= n <= 10^15`

## Hints

<details><summary>Hint 1</summary>

Every position is independent: an even index has 5 choices and an odd index has 4 choices.

</details>

<details><summary>Hint 2</summary>

There are ceil(n / 2) even indices and floor(n / 2) odd indices, so the answer is 5^ceil(n / 2) * 4^floor(n / 2).

</details>

<details><summary>Hint 3</summary>

n can be 10^15, so compute the powers with fast exponentiation (repeated squaring) modulo 10^9 + 7.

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
1
```

Expected output:

```
5
```
**Test 2**

Input:

```
4
```

Expected output:

```
400
```
**Test 3**

Input:

```
50
```

Expected output:

```
564908303
```

