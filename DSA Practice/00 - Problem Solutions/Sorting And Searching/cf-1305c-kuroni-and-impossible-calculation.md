# Kuroni and Impossible Calculation

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: math, pigeonhole-principle, brute-force · Category: Sorting And Searching

> Compute the product of every pairwise absolute difference among n numbers, modulo m, using the pigeonhole principle to instantly resolve cases where the count exceeds the modulus.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1305c-kuroni-and-impossible-calculation  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1305c-kuroni-and-impossible-calculation

## Problem Statement

Given n numbers and a modulus m, compute the product of the absolute difference between every possible pair of these numbers, taken modulo m. Report this single resulting value.

![Multiplying together the absolute difference of every pair of numbers, then reducing modulo m, is exactly what needs to be computed.](../images/cf-1305c-kuroni-and-impossible-calculation/1786392268363-711181303.png)

*Multiplying together the absolute difference of every pair of numbers, then reducing modulo m, is exactly what needs to be computed.*

| Field | Detail |
|---|---|
| Problem Summary | Compute the product of every pairwise absolute difference among n given numbers, modulo m. |
| Input | The count n, the modulus m, followed by the n numbers themselves. |
| Output | The product of every pairwise absolute difference, taken modulo m. |
| Constraints | n can be large, while m stays comparatively small. |
| Requirements | Every unordered pair of the n numbers contributes exactly 1 factor to the product. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Pigeonhole shortcut, recognizing that once the count of numbers exceeds the modulus, 2 of them are forced to share a remainder, instantly making the entire product 0 without any further computation. |
| Difficulty | Intermediate |
| Tags | Math, Pigeonhole Principle, Brute Force |
| Interview Focus | Recognizing when a small bound on 1 input parameter, here the modulus, can be exploited through the pigeonhole principle to instantly resolve cases that would otherwise require processing an enormous number of pairs. |

---

## Understand the Problem

Since the modulus stays comparatively small no matter how many numbers are given, there are only ever a limited number of distinct remainders any number can leave when divided by the modulus. Once the count of given numbers exceeds this limited number of remainders, at least 2 of the numbers are guaranteed to share the exact same remainder, and their difference then becomes an exact multiple of the modulus, which alone is enough to make the entire product 0 under that modulus.

> **A Simple Way to Picture This**
> 
> Picture m labeled boxes, 1 for each possible remainder, and dropping every given number into its matching box, if there are more numbers than boxes, some box is guaranteed to end up with more than 1 number inside it.

---

## Understand with Examples

### Example: numbers 8 and 5, modulus 10

With only 2 numbers given, their absolute difference is 3, and since the modulus is 10, the final answer is simply 3 reduced modulo 10, which is still 3.

![With only a small count of numbers, computing every pairwise difference directly and multiplying them together is entirely practical.](../images/cf-1305c-kuroni-and-impossible-calculation/1786392270954-523168295.png)

*With only a small count of numbers, computing every pairwise difference directly and multiplying them together is entirely practical.*

### Example: numbers 1, 4, 5, modulus 12

The 3 pairwise differences are 3, 4, and 1, whose product is 12, and since the modulus is also 12, this product reduces to exactly 0, illustrating how a product can vanish under a modulus even without any single pair sharing a remainder outright, simply because the combined product happens to land on a multiple of the modulus.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the modulus is guaranteed to stay small, meaning only a limited number of distinct remainders are ever possible.  
>   
> Observation 2: if the count of given numbers exceeds this limited number of remainders, 2 of the numbers are forced, by the pigeonhole principle, to share the exact same remainder.  
>   
> Observation 3: 2 numbers sharing the same remainder always have a difference that is an exact multiple of the modulus.  
>   
> Observation 4: multiplying even a single such difference into the overall product is enough to make that entire product reduce to 0 under the modulus.  
>   
> Observation 5: whenever the count of numbers does not exceed the modulus, the count itself is small enough that computing every pairwise difference directly remains entirely practical.

![Once the count of numbers exceeds the number of possible remainders, the pigeonhole principle guarantees a shared remainder, and the answer becomes 0 immediately.](../images/cf-1305c-kuroni-and-impossible-calculation/1786392272615-387935644.png)

*Once the count of numbers exceeds the number of possible remainders, the pigeonhole principle guarantees a shared remainder, and the answer becomes 0 immediately.*

This turns the problem into a single size check, followed by either an immediate answer or a small direct computation.

---

## Brute Force Solution

A brute force approach might always compute every pairwise absolute difference directly, regardless of how many numbers are given, multiplying them all together under the modulus.

### Step by step algorithm

- Start a running product at 1.
- For every pair of numbers among the n given values, compute their absolute difference.
- Multiply this difference into the running product, keeping everything reduced modulo m.
- Repeat for every possible pair.
- Report the final running product as the answer.

![Always computing every pairwise difference directly, even when the count of numbers is enormous, repeats far more work than the pigeonhole shortcut requires.](../images/cf-1305c-kuroni-and-impossible-calculation/1786392274259-928148751.png)

*Always computing every pairwise difference directly, even when the count of numbers is enormous, repeats far more work than the pigeonhole shortcut requires.*

**python**

```python
def brute_force(a, m):
    n = len(a)
    result = 1 % m

    for i in range(n):
        for j in range(i + 1, n):
            result = (result * abs(a[i] - a[j])) % m

    return result
```

**java**

```java
static long bruteForce(long[] a, long m) {
    int n = a.length;
    long result = 1 % m;

    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            result = (result * Math.abs(a[i] - a[j])) % m;
        }
    }
    return result;
}
```

**cpp**

```cpp
long long bruteForce(vector<long long>& a, long long m) {
    int n = a.size();
    long long result = 1 % m;

    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            result = (result * abs(a[i] - a[j])) % m;
        }
    }
    return result;
}
```

### Why the code is written this way

- Every pair is processed directly, guaranteeing correctness by exhaustive computation.
- Reducing modulo m after every multiplication keeps intermediate values under control.
- This approach works correctly, but processing every pair becomes utterly impossible once the count of numbers grows large, since the number of pairs grows with its square.

---

## Analyze the Brute Force

Always computing every pairwise difference means the total work grows with the square of how many numbers are given, which becomes utterly impractical once that count grows large, especially since, in exactly those large cases, the pigeonhole principle already guarantees the final answer is 0 without needing to compute a single difference.

> **Time and Space Complexity**
> 
> Time: O(count of numbers squared), from checking every pair.  
> Space: O(1) additional space beyond the running product.

This motivates checking the count of numbers against the modulus first, before ever computing a single pairwise difference.

---

## Optimize the Solution

Compare the count of given numbers against the modulus first. If the count exceeds the modulus, report 0 immediately, since the pigeonhole principle guarantees a shared remainder somewhere among them. Otherwise, the count is already small enough to compute every pairwise difference directly and multiply them together under the modulus.

![Checking the count against the modulus first, before any multiplication, replaces always computing every pairwise difference regardless of size.](../images/cf-1305c-kuroni-and-impossible-calculation/1786392275965-603629808.png)

*Checking the count against the modulus first, before any multiplication, replaces always computing every pairwise difference regardless of size.*

- Compare the count of given numbers against the modulus.
- If the count exceeds the modulus, report 0 immediately and stop.
- Otherwise, start a running product at 1.
- Compute every pairwise absolute difference among the given numbers, multiplying each into the running product under the modulus.
- Report the final running product as the answer.

---

## Optimized Solution

### Dry run for numbers 1, 4, 5 and modulus 12

With 3 numbers given and a modulus of 12, the count does not exceed the modulus, so every pairwise difference is computed directly: 3, 4, and 1, whose product is 12, reducing to 0 under a modulus of 12, matching the earlier walkthrough exactly.

### Why This Works

Since the modulus limits how many distinct remainders are ever possible, once the count of given numbers exceeds that limit, 2 of them are guaranteed, by the pigeonhole principle, to share a remainder, and their difference then becomes an exact multiple of the modulus, forcing the overall product to 0 the moment that pair's difference is multiplied in, so checking this size condition first correctly and safely replaces computing every pairwise difference whenever the count grows too large to process directly.

### Code walkthrough

**python**

```python
def solve(a, m):
    n = len(a)
    if n > m:
        return 0

    result = 1 % m
    for i in range(n):
        for j in range(i + 1, n):
            result = (result * abs(a[i] - a[j])) % m

    return result
```

**java**

```java
static long solve(long[] a, long m) {
    int n = a.length;
    if (n > m) return 0;

    long result = 1 % m;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            result = (result * Math.abs(a[i] - a[j])) % m;
        }
    }
    return result;
}
```

**cpp**

```cpp
long long solve(vector<long long>& a, long long m) {
    int n = a.size();
    if (n > m) return 0;

    long long result = 1 % m;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            result = (result * abs(a[i] - a[j])) % m;
        }
    }
    return result;
}
```

---

## Further Optimization (If Possible)

Since the count of numbers is only ever processed pairwise when it does not exceed the modulus, and the modulus itself stays comparatively small, the total work in that case is already bounded by the modulus squared, leaving no meaningful further optimization available beyond the pigeonhole shortcut already applied.

> **Why There Is Only One Real Rule Here**
> 
> Every pair must be examined at least once whenever the count of numbers does not exceed the modulus, since no single pair's difference can be known without computing it directly.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (always compute every pair) | O(count of numbers squared) | O(1) additional space | Correct but far too slow whenever the count of numbers grows large. |
| Pigeonhole shortcut, then direct computation | O(minimum of the count of numbers and the modulus, squared) | O(1) additional space | The expected and correct approach, exploiting the pigeonhole principle to bound the work by the modulus. |

---

## Key Takeaways

The core idea is that a small modulus limits how many distinct remainders are possible, so once the count of numbers exceeds that limit, the pigeonhole principle guarantees a shared remainder, instantly resolving the answer to 0 without any further computation.

### Common Mistakes

- Always computing every pairwise difference directly, without first checking the count against the modulus.
- Forgetting to reduce the running product modulo m after every multiplication, allowing values to grow unnecessarily large.
- Misapplying the pigeonhole check with an off by 1 error, comparing the count against the modulus incorrectly.
- Assuming the shortcut only applies when 2 numbers are literally equal, rather than when they merely share a remainder.

### Edge Cases

| Case | Detail |
|---|---|
| The modulus equal to 1 | Correctly results in an answer of 0, since everything reduces to 0 modulo 1. |
| Exactly as many numbers as the modulus allows | Correctly still requires direct computation, since the pigeonhole principle only guarantees a collision once the count strictly exceeds the modulus. |
| 2 numbers already sharing a remainder among a small set | Correctly handled naturally, since their difference, once multiplied in, already reduces the product to 0. |
| A very large count of numbers, far exceeding the modulus | Correctly and immediately resolved to 0, without ever needing to inspect the numbers themselves. |

### Interview Tips

This problem rewards recognizing the pigeonhole principle as a shortcut whenever 1 input parameter is guaranteed small, since it can instantly resolve otherwise enormous cases. Clearly explaining why exceeding the modulus in count guarantees a shared remainder, and why that alone forces the product to 0, demonstrates a solid, precise grasp of the underlying number theory.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the modulus were not guaranteed small, think about how the pigeonhole shortcut would no longer apply, and a different approach would be needed for large counts.  
>   
> If they say what if you needed the product without taking a modulus at all, think about how quickly the true product would overflow even a very large numeric type.  
>   
> If they say can you determine just whether the product is 0, without computing its exact value, think about how the same pigeonhole check alone already answers that question directly.

### Interview Follow up Questions

- How would this approach change if the modulus were not guaranteed to stay small?
- How would you prove that exceeding the modulus in count always guarantees a shared remainder?
- What would change if you needed to compute the product exactly, without any modulus at all?
- How would you adapt this approach to answer many independent queries with different moduli efficiently?

### Pattern Connections

- The pigeonhole principle, a foundational counting argument whenever 1 quantity is guaranteed to exceed the number of available categories.
- Bounding brute force work by a small guaranteed parameter, a recurring technique whenever 1 input is explicitly capped even while another grows unbounded.
- Modular arithmetic shortcuts, a common pattern whenever a product or sum is asked for under a modulus rather than exactly.

> **Complexity Summary**
> 
> The pigeonhole shortcut approach runs in O(minimum of the count of numbers and the modulus, squared) time, using O(1) additional space beyond the running product.

---

## Final Summary

- Pattern: pigeonhole shortcut bounding brute force work by a small guaranteed parameter.
- Core Idea: once the count of numbers exceeds the modulus, 2 of them must share a remainder, forcing the product to 0 immediately.
- Time: O(minimum of the count of numbers and the modulus, squared), from the bounded pairwise computation.
- Space: O(1) additional space beyond the running product.
- Most Important Observation: a shared remainder between any 2 numbers alone is enough to make the whole product vanish under the modulus.
- Interview Difficulty: intermediate, a clean introduction to the pigeonhole principle in modular arithmetic.
- One line memory trick: more numbers than the modulus means the answer is 0, otherwise just multiply every pair directly.

---

# Practice in the code editor

## Problem

You are given n integers a_1, a_2, ..., a_n and an integer m.

Calculate the product of |a_i - a_j| over all pairs of indices 1 <= i < j <= n, that is

|a_1 - a_2| * |a_1 - a_3| * ... * |a_1 - a_n| * |a_2 - a_3| * ... * |a_{n-1} - a_n|.

Here |x| is the absolute value of x. Since the result can be very big, print it modulo m.

Note that there are n * (n - 1) / 2 factors, so the product cannot be computed directly for large n. If two of the numbers are equal, one factor is 0 and the product is 0.

Input format: the first line contains two integers n and m. The second line contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format: print a single integer, the product of all |a_i - a_j| with i < j, taken modulo m.

## Examples

**Example 1**

```
Input:  n = 2, m = 10, a = [8,5]
Output: 3
```

The only pair gives |8 - 5| = 3, and 3 mod 10 = 3.
**Example 2**

```
Input:  n = 3, m = 12, a = [1,4,5]
Output: 0
```

The product is |1 - 4| * |1 - 5| * |4 - 5| = 3 * 4 * 1 = 12, and 12 mod 12 = 0.
**Example 3**

```
Input:  n = 3, m = 7, a = [1,4,9]
Output: 1
```

The product is |1 - 4| * |1 - 9| * |4 - 9| = 3 * 8 * 5 = 120, and 120 mod 7 = 1.

## Constraints

- `2 <= n <= 2 * 10^5`
- `1 <= m <= 1000`
- `0 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

The modulus stays small, so only a limited number of distinct remainders exist.

</details>

<details><summary>Hint 2</summary>

If the count of numbers exceeds the modulus, 2 numbers must share a remainder by the pigeonhole principle.

</details>

<details><summary>Hint 3</summary>

A shared remainder means their difference is a multiple of the modulus, making the whole product 0.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, m;
    cin >> n >> m;
    vector<long long> a(n);
    for (auto &v : a) cin >> v;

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
        int n = sc.nextInt();
        long m = sc.nextLong();
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 10
8 5
```

Expected output:

```
3
```

