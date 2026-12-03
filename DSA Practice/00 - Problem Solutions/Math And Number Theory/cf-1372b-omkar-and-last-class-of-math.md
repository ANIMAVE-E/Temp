# Omkar and Last Class of Math

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: math, number-theory, prime-factorization · Category: Math And Number Theory

> Split n into 2 positive integers summing to n, minimizing their least common multiple, by finding n's smallest prime factor to maximize the shared factor between the 2 parts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1372b-omkar-and-last-class-of-math  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1372b-omkar-and-last-class-of-math

## Problem Statement

Given a positive integer n, find 2 positive integers a and b such that a plus b equals n, choosing a and b so that their least common multiple is as small as possible.

![Splitting n into 2 positive addends and minimizing their least common multiple depends heavily on which shared factors the 2 addends can have.](../images/cf-1372b-omkar-and-last-class-of-math/1786378068266-28392923.png)

*Splitting n into 2 positive addends and minimizing their least common multiple depends heavily on which shared factors the 2 addends can have.*

| Field | Detail |
|---|---|
| Problem Summary | Split n into 2 positive integers summing to n, minimizing their least common multiple. |
| Input | The target sum n. |
| Output | Any valid pair a and b achieving the smallest possible least common multiple. |
| Constraints | n can be large enough that trying every possible split directly is far too slow. |
| Requirements | Both a and b must be positive integers, and their sum must equal n exactly. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Smallest prime factor extraction, recognizing that any factor shared by a and b must also divide their sum n, so the best split uses the smallest available prime factor of n to create the largest possible shared factor between the 2 parts. |
| Difficulty | Intermediate |
| Tags | Math, Number Theory, Prime Factorization |
| Interview Focus | Recognizing that a shared factor between a and b must divide n, and that using the smallest prime factor of n produces the most balanced, and therefore smallest, least common multiple. |

---

## Understand the Problem

Whenever a and b share a common factor, that same factor must also divide their sum n, since a common factor of 2 numbers always divides their sum as well. This means the largest common factor a split can possibly achieve is bounded by the factors of n itself. Choosing a to be n divided by the smallest prime factor of n, and b as the remainder, creates a split where that prime factor becomes a shared factor between a and b, driving their least common multiple down as far as possible.

> **A Simple Way to Picture This**
> 
> Picture peeling off the smallest prime piece of n and using it to divide n into 2 chunks that both contain that same piece, so the least common multiple only needs to count that shared piece once instead of twice.

---

## Understand with Examples

### Example: n equals 9

9 is not divisible by 2, but it is divisible by 3, so 3 is the smallest prime factor of 9. Setting a to 9 divided by 3 gives 3, and b becomes 9 minus 3, which is 6. The least common multiple of 3 and 6 is 6, since 6 is itself a multiple of 3.

![Using 9's smallest prime factor of 3 to split it into 3 and 6 gives a least common multiple of just 6.](../images/cf-1372b-omkar-and-last-class-of-math/1786378070360-326978049.png)

*Using 9's smallest prime factor of 3 to split it into 3 and 6 gives a least common multiple of just 6.*

### Example: n equals 7

7 has no divisors besides 1 and itself, meaning 7 is itself prime, so its own smallest prime factor is 7. Setting a to 7 divided by 7 gives 1, and b becomes 7 minus 1, which is 6. Since 1 divides everything, the least common multiple of 1 and 6 is simply 6, and no other split of 7 can do better, since any 2 positive integers summing to a prime number always share no common factor besides 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any factor shared by a and b must also divide their sum n, since a common factor always divides a sum of multiples of itself.  
>   
> Observation 2: the largest common factor achievable between a and b is therefore bounded by the largest divisor of n that can be arranged as a shared factor.  
>   
> Observation 3: using the smallest prime factor of n to define a as n divided by that prime creates exactly this shared factor between a and the remainder b.  
>   
> Observation 4: a smaller prime factor produces a more balanced split, and balance between a shared factor and its remaining multiple is exactly what minimizes the least common multiple.  
>   
> Observation 5: when n itself is prime, no shared factor besides 1 is possible, and the best split becomes the most extreme 1 and n minus 1.

![Splitting n using its smallest prime factor creates the most balanced possible shared factor between the 2 resulting parts.](../images/cf-1372b-omkar-and-last-class-of-math/1786378072142-952366726.png)

*Splitting n using its smallest prime factor creates the most balanced possible shared factor between the 2 resulting parts.*

This turns the problem into finding a single number, the smallest prime factor of n, and computing the split directly from it.

---

## Brute Force Solution

A brute force approach might try every possible way of splitting n into 2 positive integers, computing the least common multiple of each split directly and tracking the split that produces the smallest value.

### Step by step algorithm

- Try every value of a from 1 up to n minus 1.
- For each value of a, compute b as n minus a.
- Compute the least common multiple of a and b directly.
- Track the split with the smallest least common multiple found so far.
- Report the best split once every possible value of a has been tried.

![Trying every possible split directly repeats an enormous amount of work that focusing on the smallest prime factor avoids.](../images/cf-1372b-omkar-and-last-class-of-math/1786378073963-780007723.png)

*Trying every possible split directly repeats an enormous amount of work that focusing on the smallest prime factor avoids.*

**python**

```python
import math

def brute_force(n):
    best = None

    for a in range(1, n):
        b = n - a
        l = math.lcm(a, b)
        if best is None or l < best[0]:
            best = (l, a, b)

    return best[1], best[2]
```

**java**

```java
static long[] bruteForce(long n) {
    // Try every possible split of n directly, computing the least
    // common multiple for each and tracking the smallest one found.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new long[]{1, n - 1};
}
```

**cpp**

```cpp
pair<long long, long long> bruteForce(long long n) {
    // Try every possible split of n directly, computing the least
    // common multiple for each and tracking the smallest one found.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {1, n - 1};
}
```

### Why the code is written this way

- Every possible split is tried directly, guaranteeing the correct answer by exhaustive search.
- The least common multiple is computed fresh for each split, matching the problem's requirement exactly.
- This approach works correctly on small values, but trying every split grows directly with n, far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Trying every possible value of a means the number of splits checked grows directly with the size of n, which becomes completely impractical once n approaches the actual problem's guaranteed scale of up to 1 billion.

> **Time and Space Complexity**
> 
> Time: O(n), from trying every possible value of a.  
> Space: O(1) additional space beyond the running best split.

This motivates finding the smallest prime factor of n directly, replacing the exhaustive split search with a single targeted computation.

---

## Optimize the Solution

Find the smallest prime factor of n by checking divisibility by 2 first, then checking odd candidates up to the square root of n, falling back to n itself if no smaller factor divides it evenly, then compute a as n divided by that factor and b as the remainder.

![Finding the smallest prime factor of n directly, using a square root bounded search, replaces trying every possible split.](../images/cf-1372b-omkar-and-last-class-of-math/1786378075747-939267129.png)

*Finding the smallest prime factor of n directly, using a square root bounded search, replaces trying every possible split.*

- Check whether n is divisible by 2, and if so, use 2 as the smallest prime factor.
- Otherwise, check odd candidate divisors starting from 3, going up to the square root of n.
- If a candidate divides n evenly, use it as the smallest prime factor.
- If no candidate up to the square root divides n evenly, n itself is prime, so use n as its own smallest prime factor.
- Set a to n divided by the smallest prime factor found, and b to n minus a.

---

## Optimized Solution

### Dry run for n equals 100

100 is divisible by 2, so 2 is the smallest prime factor. a becomes 100 divided by 2, which is 50, and b becomes 100 minus 50, which is also 50. The least common multiple of 50 and 50 is simply 50, since a number's least common multiple with itself is always itself, and no other split of 100 can produce a smaller least common multiple.

![Checking divisibility by 2 first immediately finds the smallest prime factor for 100, producing a perfectly balanced split.](../images/cf-1372b-omkar-and-last-class-of-math/1786378077458-134829857.png)

*Checking divisibility by 2 first immediately finds the smallest prime factor for 100, producing a perfectly balanced split.*

### Why This Works

Since any factor shared between a and b must divide their sum n, the best achievable shared factor is bounded by n's own smallest prime factor, because using a smaller prime factor keeps the resulting split as balanced as possible between the shared factor's size and how many times it fits into n. A more balanced split between a shared base amount and its multiple always produces a smaller least common multiple than a lopsided one, which is exactly why the smallest prime factor, rather than any larger factor, gives the optimal result.

### Code walkthrough

**python**

```python
import math

def smallest_prime_factor(n):
    if n % 2 == 0:
        return 2
    i = 3
    while i * i <= n:
        if n % i == 0:
            return i
        i += 2
    return n

def solve(n):
    p = smallest_prime_factor(n)
    a = n // p
    b = n - a
    return a, b
```

**java**

```java
static long smallestPrimeFactor(long n) {
    if (n % 2 == 0) return 2;
    for (long i = 3; i * i <= n; i += 2) {
        if (n % i == 0) return i;
    }
    return n;
}

static long[] solve(long n) {
    long p = smallestPrimeFactor(n);
    long a = n / p;
    long b = n - a;
    return new long[]{a, b};
}
```

**cpp**

```cpp
long long smallestPrimeFactor(long long n) {
    if (n % 2 == 0) return 2;
    for (long long i = 3; i * i <= n; i += 2) {
        if (n % i == 0) return i;
    }
    return n;
}

pair<long long, long long> solve(long long n) {
    long long p = smallestPrimeFactor(n);
    long long a = n / p;
    long long b = n - a;
    return {a, b};
}
```

---

## Further Optimization (If Possible)

Since finding the smallest prime factor only requires checking candidates up to the square root of n, and computing the final split takes only constant time afterward, this approach is already close to optimal for this style of factor search, and no further meaningful improvement is possible without more advanced factorization techniques that are unnecessary at this problem's scale.

> **Why There Is Only One Real Rule Here**
> 
> Finding the smallest prime factor inherently requires checking candidates up to the square root of n in the worst case, which is already achieved directly, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible split) | O(n) | O(1) additional space | Correct but far too slow at the actual problem's guaranteed scale. |
| Smallest prime factor extraction | O(square root of n) | O(1) additional space | The expected and correct approach, directly exploiting the shared factor structure. |

---

## Key Takeaways

The core idea is that any factor shared by a and b must also divide n, so using n's smallest prime factor to define the split maximizes how balanced that shared factor is, producing the smallest possible least common multiple.

### Common Mistakes

- Searching for the largest factor of n instead of the smallest prime factor, which produces a far less balanced and worse split.
- Forgetting the fallback case where n itself is prime, requiring the split 1 and n minus 1.
- Using floating point square root without correcting for rounding errors during the factor search.
- Forgetting that checking only up to the square root is sufficient, and needlessly checking every number up to n.

### Edge Cases

| Case | Detail |
|---|---|
| n equal to 2, the smallest allowed value | Correctly handled, giving the split 1 and 1. |
| n a large prime number | Correctly falls back to 1 and n minus 1, since no smaller shared factor exists. |
| n a power of 2 | Correctly finds 2 as the smallest prime factor, producing a perfectly balanced split. |
| n with a large smallest prime factor close to its square root | Correctly handled by the same square root bounded search, without needing special casing. |

### Interview Tips

This problem rewards recognizing the simple but powerful fact that a shared factor between 2 numbers must also divide their sum, which turns an optimization over infinitely many possible splits into a direct search for a single number's smallest prime factor. Clearly explaining why the smallest prime factor specifically, not just any factor, produces the best balance demonstrates solid number theoretic reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed 3 numbers summing to n instead of 2, think about how the shared factor idea would need to be generalized across 3 parts at once.  
>   
> If they say what if you needed to maximize the least common multiple instead of minimizing it, think about how choosing a to be as close to n minus 1 as possible would behave differently.  
>   
> If they say can you prove why the smallest prime factor specifically gives the best balance, think about how a smaller shared factor leaves a larger, closer to balanced remaining multiple.

### Interview Follow up Questions

- How would this approach generalize to splitting n into 3 or more parts while minimizing their least common multiple?
- Can you prove why using the smallest prime factor, rather than any other factor, minimizes the least common multiple?
- What would change if the goal were to maximize the least common multiple instead of minimizing it?
- How would you handle extremely large values of n where trial division up to the square root becomes too slow?

### Pattern Connections

- Smallest prime factor extraction, a foundational number theory technique used across many factorization based problems.
- Shared factor reasoning, recognizing that common divisors of 2 numbers must also divide their sum or difference.
- Balancing a shared base amount against its multiple, a pattern that recurs whenever minimizing a least common multiple under a sum constraint.

> **Complexity Summary**
> 
> The smallest prime factor extraction approach runs in O(square root of n) time, from a bounded trial division search, using O(1) additional space.

---

## Final Summary

- Pattern: smallest prime factor extraction to maximize a shared factor.
- Core Idea: any factor shared between a and b must divide their sum n, so using n's smallest prime factor gives the most balanced, smallest least common multiple split.
- Time: O(square root of n), from a bounded trial division search.
- Space: O(1) additional space beyond the search variables.
- Most Important Observation: a shared factor between a and b must also be a factor of n itself.
- Interview Difficulty: intermediate, since recognizing the shared factor argument takes real insight.
- One line memory trick: split n using its smallest prime factor to get the most balanced shared factor possible.

---

# Practice in the code editor

## Problem

In Omkar's last class of math he learned about the least common multiple, or LCM. LCM(a, b) is the smallest positive integer that is divisible by both a and b.

Given an integer n, find positive integers a and b such that a + b = n and LCM(a, b) is the minimum possible value.

The optimal pair is unique apart from the order of the two numbers, so print the smaller number first (a <= b).

Notes:
- If a does not divide b then LCM(a, b) is at least 2b, which is at least n, so the best pairs have a dividing b (and therefore dividing n).
- When n is prime the only such pair is 1 and n - 1.
- The original Codeforces problem has several test cases per input; this version reads a single value of n.

Input format:
A single line containing the integer n.

Output format:
Print two integers a and b separated by a space, with a <= b, a + b = n and LCM(a, b) as small as possible.

## Examples

**Example 1**

```
Input:  n = 9
Output: 3 6
```

The pairs are (1,8) with LCM 8, (2,7) with LCM 14, (3,6) with LCM 6 and (4,5) with LCM 20. The smallest LCM is 6, from 3 and 6.
**Example 2**

```
Input:  n = 4
Output: 2 2
```

(2,2) has LCM 2 while (1,3) has LCM 3, so the answer is 2 2.
**Example 3**

```
Input:  n = 7
Output: 1 6
```

7 is prime, so no a > 1 divides it. The best pair is (1,6) with LCM 6.

## Constraints

- `2 <= n <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A factor shared by a and b must also divide their sum n.

</details>

<details><summary>Hint 2</summary>

Find the smallest prime factor of n using trial division up to its square root.

</details>

<details><summary>Hint 3</summary>

Set a to n divided by that smallest prime factor, and b to the remainder.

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
9
```

Expected output:

```
3 6
```

