# AND 0, Sum Big

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: bitmasks, combinatorics, math · Category: Bit Manipulation Bitmasks

> Count arrays with a given length and bit-width whose AND is 0 and sum is maximum, by recognizing the answer is n raised to the power k, computed via modular exponentiation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1514b-and-0-sum-big  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1514b-and-0-sum-big

## Problem Statement

Given two integers n and k, count the number of arrays of length n such that every element is an integer between 0 and 2 raised to the power k minus 1 inclusive, the bitwise AND of every element in the array is 0, and the sum of the elements is as large as possible among all arrays satisfying the AND condition. Print the count modulo 1000000007.

![Every bit position needs at least one array element with that bit turned off, while every other element keeps it on to maximize the sum.](../images/cf-1514b-and-0-sum-big/1786261775027-136331358.png)

*Every bit position needs at least one array element with that bit turned off, while every other element keeps it on to maximize the sum.*

| Field | Detail |
|---|---|
| Problem Summary | Count arrays of length n, with values below 2 to the power k, whose bitwise AND is 0 and whose sum is the maximum possible under that constraint. |
| Input | Several test cases, each with two integers n and k. |
| Output | For each test case, the count of maximum-sum, AND-zero arrays, modulo 1000000007. |
| Constraints | n is up to 100000, and k is up to 20. |
| Requirements | Every array element must lie between 0 and 2 raised to the power k minus 1. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Independent per-bit choice counting. |
| Difficulty | Intermediate |
| Tags | Bitmasks, Combinatorics, Math |
| Interview Focus | Recognizing that the AND-zero constraint and the sum both decompose cleanly into independent conditions on each of the k bit positions, letting the counting be done one bit at a time. |

---

## Understand the Problem

The bitwise AND of the whole array being 0 means that for every one of the k bit positions, at least one array element must have that specific bit turned off. To maximize the total sum while still satisfying this requirement, the best strategy for each bit position is to have exactly one element with that bit off, and every other element with that bit on, since turning off more elements than necessary would only ever reduce the sum.

> **A Simple Way to Picture This**
> 
> Picture k separate light switch panels, one panel per bit position, each panel controlling n lights, one per array element. Every panel must have at least one light turned off to satisfy the AND condition for that bit. To keep the total brightness as high as possible, each panel should have exactly one light off and the rest on, and choosing which single light is off on each panel can be done completely independently from every other panel.

---

## Understand with Examples

### Example: n = 2, k = 2

With n equal to 2 and k equal to 2, each of the 2 bit positions needs exactly one of the 2 elements to have that bit off. For each bit position independently, there are 2 choices of which element is off, giving 2 times 2, which is 4 total arrangements. These 4 arrangements exactly correspond to the arrays 3 and 0, 0 and 3, 1 and 2, and 2 and 1, matching the expected answer.

![Choosing, independently for each of the k bit positions, which single element has that bit turned off, counts every maximum-sum array.](../images/cf-1514b-and-0-sum-big/1786261777269-586130072.png)

*Choosing, independently for each of the k bit positions, which single element has that bit turned off, counts every maximum-sum array.*

### Why the maximum sum is achieved this way

For a single bit position, if n minus 1 elements have that bit set and exactly one element does not, that bit contributes n minus 1 times 2 to that bit's power to the total sum, the largest possible contribution while still satisfying the requirement that at least one element has that bit off. Since this reasoning applies independently to every bit position, the overall maximum sum is achieved exactly when every bit position individually reaches this best case.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for the bitwise AND to be 0, every one of the k bit positions independently needs at least one array element with that bit turned off.  
>   
> Observation 2: turning off more than one element's bit at any given position only ever reduces the sum, so the maximum sum is achieved by turning off exactly one element's bit at each position.  
>   
> Observation 3: since the choice of which element is turned off can be made completely independently for each of the k bit positions, the total number of maximum-sum arrays is the product of the number of choices at each position.  
>   
> Observation 4: at each bit position, there are exactly n choices for which single element has that bit turned off, giving n multiplied by itself k times as the final count.

![Multiplying together the n independent choices at each of the k bit positions gives the total count directly.](../images/cf-1514b-and-0-sum-big/1786261778876-584928900.png)

*Multiplying together the n independent choices at each of the k bit positions gives the total count directly.*

This turns the whole problem into recognizing that the answer is simply n raised to the power k, computed using modular exponentiation.

---

## Brute Force Solution

A more roundabout way to solve this is to generate every possible array of length n with values below 2 raised to the power k, check the AND-zero condition and compute the sum for each, and count how many achieve the true maximum sum found.

### Step by step algorithm

- Generate every possible array of length n where each element ranges from 0 up to 2 raised to the power k minus 1.
- For each array, compute the bitwise AND of all its elements, and discard any array where this AND is not 0.
- Among the remaining arrays, compute the sum of elements for each and track the overall largest sum found.
- Count how many arrays achieve exactly this largest sum, and report that count modulo 1000000007.

![Generating every possible array directly finds the true maximum sum and its count, but at astronomical cost.](../images/cf-1514b-and-0-sum-big/1786261780630-686754504.png)

*Generating every possible array directly finds the true maximum sum and its count, but at astronomical cost.*

**python**

```python
from itertools import product


def brute_force(n, k):
    limit = 1 << k
    best_sum = -1
    count = 0
    for arr in product(range(limit), repeat=n):
        band = limit - 1
        for v in arr:
            band &= v
        if band != 0:
            continue
        s = sum(arr)
        if s > best_sum:
            best_sum = s
            count = 1
        elif s == best_sum:
            count += 1
    return count
```

**java**

```java
static long bruteForce(int n, int k) {
    // Generate every array of length n with values below 2^k, filter by AND == 0,
    // and count how many achieve the maximum sum among those.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, int k) {
    // Generate every array of length n with values below 2^k, filter by AND == 0,
    // and count how many achieve the maximum sum among those.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return 0;
}
```

### Why the code is written this way

- Every possible array is generated directly, covering every conceivable combination of element values.
- The AND-zero condition is checked exactly as the problem defines it, discarding any array that fails it.
- The largest sum and its count are tracked together as every valid array is processed.

---

## Analyze the Brute Force

This method is correct, since it directly checks every possible array against the exact problem conditions. But the number of possible arrays grows as 2 raised to the power k, all raised to the power n, an astronomically large number even for small values of n and k, making this approach entirely impossible beyond the tiniest cases.

> **Time and Space Complexity**
> 
> Time: O of 2 raised to the power k times n, all raised to the power n, completely infeasible for the given constraints.  
> Space: O(n) per candidate array.

The brute force wastes all of its effort exploring arrays that could never achieve the maximum sum in the first place. Recognizing that the maximum sum structure decomposes cleanly across bit positions removes the need to consider actual array values at all.

---

## Optimize the Solution

Recognize that the maximum-sum, AND-zero arrays are exactly those where, for every one of the k bit positions, exactly one array element has that bit off and the rest have it on, then count the number of ways to make these independent choices.

- For a single bit position, note there are exactly n ways to choose which one element has that bit turned off.
- Since this choice is made independently for each of the k bit positions, multiply n by itself once for every bit position.
- Compute this product modulo 1000000007 using fast modular exponentiation.
- Report this value as the final count.

---

## Optimized Solution

### Dry run for n = 2, k = 2

For the first bit position, there are 2 choices of which of the 2 elements has that bit off. For the second bit position, independently, there are also 2 choices. Multiplying these together gives 2 times 2, which is 4, matching the expected answer exactly.

### Why This Works

Since the AND-zero requirement and the sum-maximizing strategy both apply independently to each bit position, choosing which single element has each bit turned off can be done completely separately for every one of the k positions, without any interaction between them. Multiplying together the n independent choices at every bit position, using the standard rule for counting independent choices, gives exactly the total number of distinct maximum-sum arrays.

![Multiplying n choices together once per bit position, computed with modular exponentiation, gives the exact count.](../images/cf-1514b-and-0-sum-big/1786261782285-743864732.png)

*Multiplying n choices together once per bit position, computed with modular exponentiation, gives the exact count.*

### Code walkthrough

**python**

```python
MOD = 1_000_000_007


def solve(n, k):
    return pow(n, k, MOD)
```

**java**

```java
static final long MOD = 1_000_000_007L;

static long solve(long n, long k) {
    long result = 1;
    long base = n % MOD;
    long exp = k;
    while (exp > 0) {
        if ((exp & 1) == 1) result = result * base % MOD;
        base = base * base % MOD;
        exp >>= 1;
    }
    return result;
}
```

**cpp**

```cpp
const long long MOD = 1000000007;

long long solve(long long n, long long k) {
    long long result = 1;
    long long base = n % MOD;
    long long exp = k;
    while (exp > 0) {
        if (exp & 1) result = result * base % MOD;
        base = base * base % MOD;
        exp >>= 1;
    }
    return result;
}
```

---

## Further Optimization (If Possible)

Computing n raised to the power k using fast modular exponentiation already takes only a logarithmic number of multiplications relative to k, which is at most 20 here. This is already extremely fast, and there is no meaningful way to reduce the work further, since the answer itself is inherently defined as this single power.

> **Why There Is Only One Real Rule Here**
> 
> Once the problem is recognized as counting n raised to the power k, a single modular exponentiation call is the entire solution. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (enumerate every array) | O of 2 raised to k times n, raised to n | O(n) per candidate | Correct only in theory, completely infeasible in practice. |
| Optimized (fast modular exponentiation) | O(log k) | O(1) extra | The expected answer, a direct application of the counting rule for independent choices. |

---

## Key Takeaways

The core idea is that maximizing the sum under the AND-zero constraint reduces to an independent, per-bit-position choice of exactly one element to turn off, turning the whole counting problem into a single modular exponentiation.

### Common Mistakes

- Trying to reason about actual array values instead of decomposing the problem bit position by bit position.
- Forgetting that turning off more than one element per bit position, while still valid for the AND condition, always reduces the sum below the true maximum.
- Using regular exponentiation instead of modular exponentiation, risking overflow for large n and k.
- Mixing up the roles of n and k, computing k raised to the power n instead of n raised to the power k.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | Every bit must be off in the single element, since its own AND with itself is itself, forcing the value to 0, giving exactly 1 valid array. |
| k equals 1 | Only 1 bit position exists, so the answer is simply n, one choice per element for who holds the single 0. |
| Both n and k at their maximum | Fast modular exponentiation still computes the answer instantly. |
| n or k equal to their smallest allowed values | The formula still applies directly without any special casing needed. |

### Interview Tips

This problem rewards recognizing that a global constraint, the AND of the whole array being 0, actually decomposes into completely independent constraints on each individual bit position. Explaining clearly why maximizing the sum forces exactly one element off per bit position, and why the resulting counting problem is simply a product of independent choices, demonstrates the exact kind of decomposition thinking that turns an intractable combinatorial search into a one-line formula.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the array's AND needed to equal some other specific value instead of 0, think about how bit positions where that target value has a 1 would need every element to keep that bit on instead.  
>   
> If they say can you also construct one such maximum-sum array explicitly, think about assigning, for each bit position, a specific element index to be the one turned off there.  
>   
> If they say what if you needed to count arrays achieving the second largest possible sum instead, think about how exactly one bit position would need exactly two elements turned off instead of one.

### Interview Follow up Questions

- How would the counting change if the target AND value were some nonzero number instead of 0?
- Can you explicitly construct one valid maximum-sum array, not just count them?
- What if you needed to count arrays achieving the second largest possible sum under the same AND constraint?
- How would this problem change if the operation were bitwise OR equal to some maximum value instead of AND equal to 0?

### Pattern Connections

- Independent per-bit counting problems, where a global bitwise condition decomposes cleanly across individual bit positions.
- Modular exponentiation problems, where the final answer is expressed as a single power computed efficiently under a modulus.
- Extremal combinatorics problems, where identifying the exact structure of every optimal solution turns a search into a direct count.

> **Complexity Summary**
> 
> The optimized method runs in O(log k) time using fast modular exponentiation, and O(1) extra space.

---

## Final Summary

- Pattern: independent per-bit choice counting.
- Core Idea: maximizing the sum under the AND-zero constraint requires exactly one element turned off per bit position, and these choices are independent across all k bit positions.
- Time: O(log k) for the optimized method using modular exponentiation. Infeasible for the brute force.
- Space: O(1) extra for the optimized method.
- Most Important Observation: the AND-zero and sum-maximizing conditions both decompose into independent, per-bit-position requirements.
- Interview Difficulty: medium, a strong example of reducing a global bitwise constraint into independent per-position counting.
- One line memory trick: the answer is n raised to the power k, computed modulo 1000000007.

---

# Practice in the code editor

## Problem

Baby Badawy's first words were "AND 0 SUM BIG", so he decided to solve the following problem. Given two integers n and k, count the number of arrays of length n such that:
- all its elements are integers between 0 and 2^k - 1 (inclusive);
- the bitwise AND of all its elements is 0;
- the sum of its elements is as large as possible, among all arrays that satisfy the first two conditions.

Two arrays are different if they differ at some position. Since the answer can be very large, print its remainder when divided by 10^9 + 7.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains two integers n and k.

Output format: For each test case print, on its own line, the number of such arrays modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  t = 2, cases (n, k) = (2, 2), (100000, 20)
Output: 4
226732710
```

For n = 2 and k = 2 the values are 0 to 3. The largest sum with AND equal to 0 is 3, reached by [3,0], [0,3], [1,2] and [2,1], so the answer is 4. For n = 100000 and k = 20 the count modulo 10^9 + 7 is 226732710.

## Constraints

- `1 <= t <= 10`
- `1 <= n <= 10^5`
- `1 <= k <= 20`

## Hints

<details><summary>Hint 1</summary>

The AND-zero requirement means every one of the k bit positions needs at least one element with that bit off.

</details>

<details><summary>Hint 2</summary>

The maximum sum is achieved when exactly one element has each bit off, and every other element has it on.

</details>

<details><summary>Hint 3</summary>

The choice of which element is off can be made independently per bit position, giving n^k total arrays.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 1000000007;

int main() {
    int t;
    cin >> t;
    while (t--) {
        long long n, k;
        cin >> n >> k;

        // Write your solution here.
        // Compute n^k mod MOD using fast modular exponentiation.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static final long MOD = 1_000_000_007L;

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            long n = sc.nextLong(), k = sc.nextLong();

            // Write your solution here.
            // Compute n^k mod MOD using fast modular exponentiation.
        }
    }
}

```

**python**

```python
MOD = 1_000_000_007


def main():
    t = int(input())
    for _ in range(t):
        n, k = map(int, input().split())

        # Write your solution here.
        # Compute n**k mod MOD using pow(n, k, MOD).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
const MOD = 1000000007n;
for (let tc = 0; tc < t; tc++) {
  const [n, k] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Compute n^k mod MOD using fast modular exponentiation with BigInt.
}

```

## Sample test cases

**Test 1**

Input:

```
2
2 2
100000 20
```

Expected output:

```
4
226732710
```

