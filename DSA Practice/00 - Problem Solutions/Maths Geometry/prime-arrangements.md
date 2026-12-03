# Prime Arrangements

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: math, combinatorics, primes · Category: Maths Geometry

> Brute force to optimized: trial division for every number versus the Sieve of Eratosthenes, followed by two factorials.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/prime-arrangements  
Code editor: https://algorithmxlr8.io/solve-dsa/prime-arrangements

## 1. Problem Statement

**Problem Summary:** Count the permutations of 1..n where every prime value sits at a prime position (1 indexed) and every non prime sits at a non prime position. Answer modulo 10^9 + 7.

| Aspect | Detail |
|---|---|
| Input | An integer n with 1 <= n <= 100 |
| Output | The number of valid permutations modulo 10^9 + 7 |
| Key Insight | Primes shuffle among prime positions, the rest among the other positions: p! * (n - p)! |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Number of permutations" with constraints | Combinatorics, not enumeration |
| "Prime" | Count primes with a sieve or trial division |
| "Modulo 10^9 + 7" | Multiply with the modulo at every step |

---

## 3. Understand the Problem

There are p prime numbers between 1 and n and also exactly p prime positions. Primes must fill exactly those positions, in any order, so there are p! ways to place them. The remaining n - p numbers fill the remaining n - p positions in any order, giving (n - p)! ways. The two choices are independent, so we multiply.

> **Analogy: Seating at a Wedding**
> 
> Family members must sit at the family tables and friends at the friends tables. Inside each group anyone can sit anywhere. The number of seatings is (ways to seat family) times (ways to seat friends).

---

## 4. Understand with Examples

### Example: n = 5

Primes are 2, 3, 5, so p = 3. Answer = 3! * 2! = 6 * 2 = 12.

### Example: n = 100

There are 25 primes up to 100. Answer = 25! * 75! mod (10^9 + 7) = 682289015.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The number of prime values equals the number of prime positions, both are p.  
>   
> Observation 2: Placements inside the two groups are independent.  
>   
> Observation 3: Only p matters, so counting primes up to n is the real work.

The answer is p! * (n - p)! modulo 10^9 + 7.

---

## 6. Brute Force Solution

Count primes by testing each number from 2 to n with trial division up to its square root. Then multiply the two factorials with the modulo.

**python**

```python
def num_prime_arrangements(n):
    MOD = 10**9 + 7

    def is_prime(x):
        if x < 2:
            return False
        d = 2
        while d * d <= x:
            if x % d == 0:
                return False
            d += 1
        return True

    p = sum(1 for x in range(1, n + 1) if is_prime(x))
    ans = 1
    for i in range(1, p + 1):
        ans = ans * i % MOD
    for i in range(1, n - p + 1):
        ans = ans * i % MOD
    return ans
```

**java**

```java
class Solution {
    private boolean isPrime(int x) {
        if (x < 2) return false;
        for (int d = 2; d * d <= x; d++) if (x % d == 0) return false;
        return true;
    }

    public int numPrimeArrangements(int n) {
        final long MOD = 1_000_000_007L;
        int p = 0;
        for (int x = 1; x <= n; x++) if (isPrime(x)) p++;
        long ans = 1;
        for (int i = 1; i <= p; i++) ans = ans * i % MOD;
        for (int i = 1; i <= n - p; i++) ans = ans * i % MOD;
        return (int) ans;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    bool isPrime(int x) {
        if (x < 2) return false;
        for (int d = 2; d * d <= x; d++) if (x % d == 0) return false;
        return true;
    }
public:
    int numPrimeArrangements(int n) {
        const long long MOD = 1000000007LL;
        int p = 0;
        for (int x = 1; x <= n; x++) if (isPrime(x)) p++;
        long long ans = 1;
        for (int i = 1; i <= p; i++) ans = ans * i % MOD;
        for (int i = 1; i <= n - p; i++) ans = ans * i % MOD;
        return (int) ans;
    }
};
```

### Why the code is written this way

- A number is prime when no d with d * d <= x divides it.
- The counting formula needs only p.
- Taking the modulo after each multiplication keeps numbers small.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n * sqrt(n)) for the prime tests plus O(n) for the factorials.  
> **Space:** O(1).

**Limitation:** each number is tested separately and repeats work. A sieve finds all primes up to n at once.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Use the Sieve of Eratosthenes: mark every number as prime, then for each prime i starting at 2, cross out i * i, i * i + i, and so on. After the sieve, p is the number of unmarked values from 2 to n. The factorial part stays the same.

The sieve counts all primes in O(n log log n), then two modular factorials give the answer.

---

## 9. Optimized Solution

### Dry run for n = 5

| Step | Value |
|---|---|
| Primes up to 5 | 2, 3, 5 |
| p | 3 |
| p! | 6 |
| (n - p)! | 2! = 2 |
| Answer | 6 * 2 = 12 |

**python**

```python
def num_prime_arrangements(n):
    MOD = 10**9 + 7
    is_prime = [False, False] + [True] * (n - 1)
    i = 2
    while i * i <= n:
        if is_prime[i]:
            for j in range(i * i, n + 1, i):
                is_prime[j] = False
        i += 1
    p = sum(is_prime[: n + 1])
    ans = 1
    for i in range(1, p + 1):
        ans = ans * i % MOD
    for i in range(1, n - p + 1):
        ans = ans * i % MOD
    return ans
```

**java**

```java
class Solution {
    public int numPrimeArrangements(int n) {
        final long MOD = 1_000_000_007L;
        boolean[] composite = new boolean[n + 1];
        int p = 0;
        for (int i = 2; i <= n; i++) {
            if (composite[i]) continue;
            p++;
            for (long j = (long) i * i; j <= n; j += i) composite[(int) j] = true;
        }
        long ans = 1;
        for (int i = 1; i <= p; i++) ans = ans * i % MOD;
        for (int i = 1; i <= n - p; i++) ans = ans * i % MOD;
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
    int numPrimeArrangements(int n) {
        const long long MOD = 1000000007LL;
        vector<bool> composite(n + 1, false);
        int p = 0;
        for (int i = 2; i <= n; i++) {
            if (composite[i]) continue;
            p++;
            for (long long j = 1LL * i * i; j <= n; j += i) composite[j] = true;
        }
        long long ans = 1;
        for (int i = 1; i <= p; i++) ans = ans * i % MOD;
        for (int i = 1; i <= n - p; i++) ans = ans * i % MOD;
        return (int) ans;
    }
};
```

### Why This Works

The sieve crosses out exactly the multiples of each prime, so the numbers left are precisely the primes. With p primes there are p prime positions; primes can be permuted among them in p! ways and non primes among the remaining positions in (n - p)! ways. By the multiplication principle the total is the product.

> **Time and Space Complexity**
> 
> **Time:** O(n log log n) for the sieve and O(n) for the factorials.  
> **Space:** O(n) for the sieve array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Enumerate all permutations | O(n! * n) | O(n) | Impossible beyond n = 10. |
| Trial division + factorials | O(n sqrt(n)) | O(1) | Fine for n <= 100. |
| Sieve + factorials | O(n log log n) | O(n) | Recommended. |

---

## 11. Key Takeaways

When a counting problem splits objects into groups that must stay in matching slots, count each group's arrangements separately and multiply. Then the remaining work is usually a simple count such as the number of primes.

### Common Mistakes

- Treating 1 as a prime number.
- Forgetting the modulo and overflowing 64 bit integers (25! is already huge).
- Multiplying before taking the modulo of a large intermediate value in languages without big integers.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | No primes; the answer is 1! = 1. |
| n = 2 | One prime (2) and one non prime: 1! * 1! = 1. |
| n = 100 | 25 primes: 25! * 75! mod 10^9 + 7. |

### Interview Tips

Explain the multiplication principle before writing code. Then mention the modulo early, so the interviewer sees you planned for overflow.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"count primes up to 5 * 10^6"**, think: Count Primes, which needs the sieve; trial division would be too slow.

### Interview Follow-up Questions

- How would you count primes below 5 * 10^6 quickly (Count Primes)?
- How would you compute nCr modulo a prime for many queries?
- What if only even numbers had to sit at even positions?

### Pattern Connections

- Count Primes (Sieve of Eratosthenes).
- Unique Paths (counting with factorials).
- Count Good Numbers (counting with modular arithmetic).

> **Complexity Summary**
> 
> Brute force enumeration is factorial; counting primes and multiplying factorials is near linear.

---

## 12. Final Summary

- **Pattern:** combinatorics with a prime count.
- **Formula:** p! * (n - p)! mod 10^9 + 7.
- **Prime count:** Sieve of Eratosthenes.
- **Time:** O(n log log n).

---

# Practice in the code editor

## Problem

Return the number of permutations of 1 to n so that prime numbers are at prime indices (1-indexed).

Recall that an integer is prime if and only if it is greater than 1, and cannot be written as a product of two positive integers both smaller than it.

Since the answer may be large, return the answer modulo 10^9 + 7.

Input format: one line containing n.

Output format: a single integer, the number of valid permutations modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  n = 5
Output: 12
```

For example [1,2,5,4,3] is a valid permutation, but [5,2,3,4,1] is not because the prime number 5 is at index 1.
**Example 2**

```
Input:  n = 100
Output: 682289015
```

## Constraints

- `1 <= n <= 100`

## Hints

<details><summary>Hint 1</summary>

Count the primes p between 1 and n.

</details>

<details><summary>Hint 2</summary>

Primes can be arranged among the p prime positions in p! ways.

</details>

<details><summary>Hint 3</summary>

The other n - p numbers fill the remaining positions in (n - p)! ways. Multiply, taking the modulo at every step.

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
5
```

Expected output:

```
12
```
**Test 2**

Input:

```
100
```

Expected output:

```
682289015
```

