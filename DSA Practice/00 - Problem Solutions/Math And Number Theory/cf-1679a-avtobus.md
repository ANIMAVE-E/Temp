# AvtoBus

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: greedy, math, number-theory · Category: Math And Number Theory

> Find the minimum and maximum possible number of buses (4-wheel or 6-wheel) given a total wheel count, using greedy extreme case construction with modular parity reasoning.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1679a-avtobus  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1679a-avtobus

## Problem Statement

A bus fleet consists of buses with either 2 axles, having 4 wheels each, or 3 axles, having 6 wheels each. Given the total number of wheels across every bus in the fleet, determine the minimum and maximum possible number of buses that could make up the fleet, or determine that no valid combination exists.

![Determining the smallest and largest possible number of buses, using only 4 wheel and 6 wheel buses, that together account for a given total wheel count.](../images/cf-1679a-avtobus/1786365143868-194625906.png)

*Determining the smallest and largest possible number of buses, using only 4 wheel and 6 wheel buses, that together account for a given total wheel count.*

| Field | Detail |
|---|---|
| Problem Summary | Given a total wheel count, find the minimum and maximum number of buses, each having either 4 or 6 wheels, that could produce that total. |
| Input | The total number of wheels across the fleet, for multiple test cases. |
| Output | The minimum and maximum possible number of buses, or negative 1 if no valid combination exists. |
| Constraints | The total wheel count can be extremely large, requiring a direct formula rather than iteration. |
| Requirements | Every bus has either exactly 4 or exactly 6 wheels, and the combined wheel count across every bus must exactly equal the given total. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy extreme case construction, recognizing that maximizing the bus count favors using as many 4 wheel buses as possible, while minimizing the bus count favors using as many 6 wheel buses as possible, subject to a simple divisibility and parity constraint. |
| Difficulty | Beginner |
| Tags | Greedy, Math, Number Theory |
| Interview Focus | Recognizing that since 4 wheel buses contribute fewer wheels per bus, using as many of them as possible maximizes the total bus count, while using as many 6 wheel buses as possible minimizes it, with the exact achievable counts determined by a simple divisibility check based on the total wheel count. |

---

## Understand the Problem

Every combination of 4 wheel and 6 wheel buses that sums to the given total wheel count represents 1 valid possible fleet composition, and among all such valid combinations, the one using the fewest 6 wheel buses, or equivalently the most 4 wheel buses, produces the maximum total bus count, since 4 wheel buses contribute less per bus. Conversely, the combination using the fewest 4 wheel buses, or equivalently the most 6 wheel buses, produces the minimum total bus count. Both extremes can be found directly by adjusting the count of 6 wheel buses up or down from 0 or from its largest possible value, respecting a specific parity requirement tied to the total wheel count.

> **A Simple Way to Picture This**
> 
> Picture wanting as many buses as possible by using mostly 4 wheel buses, and as few buses as possible by using mostly 6 wheel buses. In both cases, only a very small adjustment to the number of 6 wheel buses is ever needed to make the remaining wheel count divide evenly among 4 wheel buses.

---

## Understand with Examples

### Example: total wheel count 24

For the maximum bus count, using 0 six wheel buses leaves 24 wheels for 4 wheel buses, giving 6 such buses, for a maximum total of 6 buses. For the minimum bus count, using as many 6 wheel buses as possible, the largest count that still leaves a wheel count divisible by 4 turns out to be 4 six wheel buses, using all 24 wheels with 0 four wheel buses remaining, for a minimum total of 4 buses. This matches the expected result of a minimum of 4 and a maximum of 6.

![Adjusting the number of 6 wheel buses to its smallest or largest valid value directly produces the maximum and minimum total bus counts.](../images/cf-1679a-avtobus/1786365145972-178656029.png)

*Adjusting the number of 6 wheel buses to its smallest or largest valid value directly produces the maximum and minimum total bus counts.*

### Example: total wheel count 7

Since every bus contributes either 4 or 6 wheels, both even numbers, the total wheel count across any valid fleet must always be even. Since 7 is odd, no combination of 4 wheel and 6 wheel buses can ever sum to exactly 7, correctly resulting in an impossible determination.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since both bus types contribute an even number of wheels, the total wheel count must always be even for any valid fleet to exist.  
>   
> Observation 2: maximizing the total bus count means using as few 6 wheel buses as possible, ideally 0 or the smallest valid count.  
>   
> Observation 3: minimizing the total bus count means using as many 6 wheel buses as possible, up to the largest count that still leaves a wheel count divisible by 4.  
>   
> Observation 4: whether the smallest valid count of 6 wheel buses is 0 or 1, and whether the largest valid count is even or odd, is determined entirely by the total wheel count taken modulo 4.  
>   
> Observation 5: computing these 2 extreme valid counts of 6 wheel buses directly, without any iteration, gives both the maximum and minimum total bus counts immediately.

![Determining the smallest and largest valid counts of 6 wheel buses directly, based on the total wheel count modulo 4, gives both extreme bus counts immediately.](../images/cf-1679a-avtobus/1786365147559-203711171.png)

*Determining the smallest and largest valid counts of 6 wheel buses directly, based on the total wheel count modulo 4, gives both extreme bus counts immediately.*

This turns the problem into a direct arithmetic computation based on the total wheel count's remainder when divided by 4, rather than any search or iteration.

---

## Brute Force Solution

A brute force approach might try every possible number of 6 wheel buses, from 0 up to the total wheel count divided by 6, checking for each whether the remaining wheels divide evenly among 4 wheel buses, and tracking the smallest and largest total bus counts found.

### Step by step algorithm

- Try every possible number of 6 wheel buses, starting from 0 and increasing.
- For each candidate count, check whether the remaining wheel count, after accounting for these 6 wheel buses, divides evenly by 4.
- If it does, compute the total bus count for this combination, and update the tracked minimum and maximum total bus counts found so far.
- Report the tracked minimum and maximum after trying every possible candidate count.

![Trying every possible number of 6 wheel buses one at a time becomes impractically slow given how large the total wheel count can be.](../images/cf-1679a-avtobus/1786365149211-969785570.png)

*Trying every possible number of 6 wheel buses one at a time becomes impractically slow given how large the total wheel count can be.*

**python**

```python
def brute_force(n):
    best_min = None
    best_max = None

    for b in range(0, n // 6 + 1):
        remaining = n - 6 * b
        if remaining % 4 == 0:
            a = remaining // 4
            total = a + b
            if best_min is None or total < best_min:
                best_min = total
            if best_max is None or total > best_max:
                best_max = total

    return (best_min, best_max) if best_min is not None else None
```

**java**

```java
static long[] bruteForce(long n) {
    // Try every possible number of 6 wheel buses one at a time,
    // checking divisibility and tracking extreme totals.
    // Omitted here for brevity, impractically slow for large n.
    return null;
}
```

**cpp**

```cpp
pair<long long,long long> bruteForce(long long n) {
    // Try every possible number of 6 wheel buses one at a time,
    // checking divisibility and tracking extreme totals.
    // Omitted here for brevity, impractically slow for large n.
    return {-1, -1};
}
```

### Why the code is written this way

- Every possible number of 6 wheel buses is tried directly, guaranteeing the correct minimum and maximum are eventually found.
- The divisibility check confirms whether a given candidate count produces a valid combination.
- This approach only works correctly on very small total wheel counts, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

Since the total wheel count can be as large as 1 followed by 18 zeros, trying every possible number of 6 wheel buses one at a time is completely impractical, requiring a number of iterations directly proportional to this enormous total.

> **Time and Space Complexity**
> 
> Time: O(total wheel count), from trying every possible number of 6 wheel buses individually.  
> Space: O(1) additional space beyond the tracked minimum and maximum.

This motivates directly computing the extreme valid counts of 6 wheel buses using simple arithmetic based on the total wheel count's remainder when divided by 4, rather than searching through every possibility.

---

## Optimize the Solution

Determine the required parity of the number of 6 wheel buses based on the total wheel count modulo 4. Use this parity to directly compute the smallest valid count of 6 wheel buses, giving the maximum total bus count, and the largest valid count, giving the minimum total bus count.

- Check the total wheel count modulo 4, reporting impossible immediately if this does not correspond to a valid even total.
- Determine the required parity, even or odd, that the number of 6 wheel buses must have based on this remainder.
- Compute the smallest count of 6 wheel buses matching this parity, either 0 or 1, and use it to compute the maximum total bus count.
- Compute the largest count of 6 wheel buses matching this parity, starting from the total wheel count divided by 6 and adjusting down if needed, and use it to compute the minimum total bus count.
- Report both computed extreme totals as the final answer.

---

## Optimized Solution

### Dry run for total wheel count 24

Since 24 modulo 4 equals 0, the number of 6 wheel buses must be even. The smallest even count is 0, giving 24 divided by 4, equal to 6, four wheel buses, for a maximum total of 6 buses. The largest even count of 6 wheel buses not exceeding 24 divided by 6, equal to 4, is exactly 4, using all 24 wheels with 0 four wheel buses remaining, for a minimum total of 4 buses. This exactly matches the expected minimum of 4 and maximum of 6.

### Why This Works

Since 4 wheel buses contribute fewer wheels per bus than 6 wheel buses, using as many of them as possible, meaning as few 6 wheel buses as possible, always maximizes the total bus count for a fixed total wheel count. Similarly, using as many 6 wheel buses as possible always minimizes the total bus count. The specific parity requirement on the number of 6 wheel buses arises directly from needing the remaining wheel count to divide evenly by 4, and computing the extreme valid counts matching this parity directly, without any search, correctly and efficiently produces both the minimum and maximum total bus counts.

![Directly computing the smallest and largest valid counts of 6 wheel buses, based on the required parity, correctly produces both extreme total bus counts.](../images/cf-1679a-avtobus/1786365150919-949648453.png)

*Directly computing the smallest and largest valid counts of 6 wheel buses, based on the required parity, correctly produces both extreme total bus counts.*

### Code walkthrough

**python**

```python
def solve(n):
    if n % 4 == 0:
        parity = 0
    elif n % 4 == 2:
        parity = 1
    else:
        return None

    b_min = 0 if parity == 0 else 1
    if b_min * 6 > n:
        return None
    max_total = (n - b_min * 6) // 4 + b_min

    b_max = n // 6
    if b_max % 2 != parity:
        b_max -= 1
    if b_max < 0:
        return None
    min_total = (n - b_max * 6) // 4 + b_max

    return (min_total, max_total)
```

**java**

```java
static long[] solve(long n) {
    int parity;
    if (n % 4 == 0) parity = 0;
    else if (n % 4 == 2) parity = 1;
    else return null;

    long bMin = parity == 0 ? 0 : 1;
    if (bMin * 6 > n) return null;
    long maxTotal = (n - bMin * 6) / 4 + bMin;

    long bMax = n / 6;
    if (bMax % 2 != parity) bMax--;
    if (bMax < 0) return null;
    long minTotal = (n - bMax * 6) / 4 + bMax;

    return new long[]{minTotal, maxTotal};
}
```

**cpp**

```cpp
bool solve(long long n, long long& minTotal, long long& maxTotal) {
    int parity;
    if (n % 4 == 0) parity = 0;
    else if (n % 4 == 2) parity = 1;
    else return false;

    long long bMin = parity == 0 ? 0 : 1;
    if (bMin * 6 > n) return false;
    maxTotal = (n - bMin * 6) / 4 + bMin;

    long long bMax = n / 6;
    if (bMax % 2 != parity) bMax--;
    if (bMax < 0) return false;
    minTotal = (n - bMax * 6) / 4 + bMax;

    return true;
}
```

---

## Further Optimization (If Possible)

Since this approach already computes both extreme totals directly through a small, fixed number of arithmetic operations, without any iteration or search, it is already optimal, with no further meaningful improvement possible.

> **Why There Is Only One Real Rule Here**
> 
> Since the answer is computed directly through simple modular arithmetic without any iteration, this approach is already as efficient as possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible 6 wheel bus count) | O(total wheel count) | O(1) additional space | Correct but completely impractical given how large the total wheel count can be. |
| Greedy direct extreme case computation | O(1) | O(1) additional space | The expected and correct approach, directly exploiting the parity requirement and extreme case reasoning. |

---

## Key Takeaways

The core idea is that maximizing bus count favors fewer 6 wheel buses while minimizing bus count favors more of them, and the exact achievable extremes are determined directly by a simple parity requirement tied to the total wheel count modulo 4.

### Common Mistakes

- Forgetting that the total wheel count must be even, attempting to process an inherently impossible odd total.
- Confusing which extreme, minimum or maximum bus count, corresponds to favoring 4 wheel buses versus 6 wheel buses.
- Computing the largest valid count of 6 wheel buses incorrectly, forgetting to adjust down by 1 when the initial estimate has the wrong parity.
- Forgetting to verify that the smallest valid count of 6 wheel buses does not itself exceed the total available wheels.

### Edge Cases

| Case | Detail |
|---|---|
| An odd total wheel count | Correctly results in an impossible determination immediately. |
| A total wheel count that is a small multiple of 4 | Correctly results in a matching minimum and maximum when only 1 valid combination exists. |
| An extremely large total wheel count near the maximum allowed value | Correctly handled, since the computation involves only simple arithmetic regardless of magnitude. |
| A total wheel count that is a multiple of 12 | Correctly handled by the same general formula, with no special casing needed. |

### Interview Tips

This problem rewards recognizing that extreme value questions involving a fixed sum split between 2 different denominations often reduce to a simple parity or modular argument, avoiding any need for search. Clearly explaining why favoring the smaller denomination maximizes count while favoring the larger one minimizes it demonstrates precise extreme case reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if a 3rd bus type with a different wheel count were introduced, think about how the simple parity argument would need to generalize into a more careful modular analysis involving all 3 denominations.  
>   
> If they say what if you needed every possible achievable bus count, not just the minimum and maximum, think about how the achievable counts actually form a simple arithmetic sequence between these 2 extremes.  
>   
> If they say can you prove why adjusting the 6 wheel bus count by small parity based steps always finds the true extremes, think through why any other valid combination could always be transformed into 1 of these 2 extremes by shifting wheels between bus types in pairs.

### Interview Follow up Questions

- How would this approach need to change if a 3rd bus type with a different wheel count were introduced?
- How would you determine every possible achievable total bus count, not just the minimum and maximum?
- Can you prove why the true extremes are always found by adjusting the 6 wheel bus count using the smallest possible parity based steps?
- Why must the total wheel count always be even for any valid combination to exist?

### Pattern Connections

- Greedy extreme case construction, a widely applicable technique whenever a fixed total must be split between 2 denominations to either maximize or minimize a resulting count.
- Modular arithmetic reasoning, a foundational technique for determining feasibility and constructing solutions directly without search.
- Recognizing that favoring the smaller unit maximizes count while favoring the larger unit minimizes it, a broadly useful insight across many similar denomination based problems.

> **Complexity Summary**
> 
> The greedy direct extreme case computation runs in O(1) time and space, computing both the minimum and maximum bus counts through simple arithmetic.

---

## Final Summary

- Pattern: greedy extreme case construction using modular parity reasoning.
- Core Idea: favoring 4 wheel buses maximizes the total bus count while favoring 6 wheel buses minimizes it, with the exact extremes determined by the total wheel count modulo 4.
- Time: O(1), computed directly through simple arithmetic.
- Space: O(1) additional space beyond the computed minimum and maximum.
- Most Important Observation: the number of 6 wheel buses must have a specific, fixed parity determined entirely by the total wheel count modulo 4.
- Interview Difficulty: beginner, a clean introduction to modular reasoning for extreme value construction problems.
- One line memory trick: check total modulo 4, then push the 6 wheel bus count to its smallest or largest valid value for max or min buses.

---

# Practice in the code editor

## Problem

Spring has come, and the management of the AvtoBus bus fleet has given the order to replace winter tires with summer tires on all buses.

You own a small bus service business and you have just received an order to replace n tires. You know that the bus fleet owns two types of buses: with two axles (these buses have 4 wheels) and with three axles (these buses have 6 wheels).

You do not know how many buses of each type the AvtoBus fleet owns, so you wonder how many buses the fleet might have. Determine the minimum and the maximum number of buses that can be in the fleet if you know that the total number of wheels of all buses is n.

In other words, among all pairs of non-negative integers (x, y) with 4x + 6y = n, find the minimum and the maximum of x + y. If no such pair exists, the number of wheels is impossible and you must report -1.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains one integer n, the total number of wheels.

Output format: For each test case print one line. If a fleet with exactly n wheels exists, print two integers separated by a space: the minimum possible number of buses and the maximum possible number of buses. Otherwise print -1.

## Examples

**Example 1**

```
Input:  t = 4, n values = [4, 7, 24, 998244353998244352]
Output: 1 1
-1
4 6
166374058999707392 249561088499561088
```

n = 4: the only fleet is one 4 wheel bus, so both the minimum and maximum are 1.
n = 7: every bus has an even number of wheels, so 7 wheels are impossible and the answer is -1.
n = 24: four 6 wheel buses give the minimum 4, and six 4 wheel buses give the maximum 6.
n = 998244353998244352: the minimum uses as many 6 wheel buses as possible, n / 6 = 166374058999707392, and the maximum uses only 4 wheel buses, n / 4 = 249561088499561088.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 10^18`

## Hints

<details><summary>Hint 1</summary>

Both bus types contribute an even number of wheels, so n must be even.

</details>

<details><summary>Hint 2</summary>

Maximize bus count by using as few 6-wheel buses as possible (0 or 1).

</details>

<details><summary>Hint 3</summary>

Minimize bus count by using as many 6-wheel buses as possible, respecting the required parity.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        long long n;
        cin >> n;

        // Write your solution here.
    }

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            long n = sc.nextLong();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
for (let i = 1; i <= t; i++) {
  const n = parseInt(lines[i]);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
4
4
7
24
998244353998244352
```

Expected output:

```
1 1
-1
4 6
166374058999707392 249561088499561088
```

