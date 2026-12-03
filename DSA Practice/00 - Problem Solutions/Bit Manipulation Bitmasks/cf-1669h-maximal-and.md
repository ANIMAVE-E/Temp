# Maximal AND

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: bitmasks, greedy, math · Category: Bit Manipulation Bitmasks

> Find the maximum achievable AND of an array using a limited budget of bit-setting operations, by greedily affording the highest-value bit first.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1669h-maximal-and  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1669h-maximal-and

## Problem Statement

You are given an array a of length n and a non-negative integer k. In one operation, you may pick any index and turn on any one specific bit, between bit 0 and bit 30, of that array element, using a bitwise OR. You may perform at most k such operations in total, spread across the array however you like. Find the maximum possible value of the bitwise AND of every element in the array after performing at most k operations.

![Turning on a specific bit for every element that is missing it makes that bit survive into the final AND.](../images/cf-1669h-maximal-and/1786261974520-285548414.png)

*Turning on a specific bit for every element that is missing it makes that bit survive into the final AND.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum possible AND of an entire array, using at most k operations that each turn on one specific bit of one element. |
| Input | Several test cases, each with n, k, and the array a. |
| Output | For each test case, the maximum achievable AND value. |
| Constraints | n is up to 200000, k is up to 1000000000, and array values are less than 2 to the power 31. |
| Requirements | Each operation turns on exactly one bit of exactly one array element, using an OR. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy bit by bit budget allocation. |
| Difficulty | Intermediate |
| Tags | Bitmasks, Greedy, Math |
| Interview Focus | Recognizing that a bit survives into the final AND only if every element already has it, or is given it, and that deciding this independently per bit from the highest bit down maximizes the result under a shared operation budget. |

---

## Understand the Problem

A specific bit appears in the AND of the whole array only if every single element has that bit turned on. For a bit that some elements are already missing, the cost to guarantee it survives is exactly the number of elements currently missing it, since each missing element needs exactly one operation to fix. Since higher bits are worth more than any combination of lower bits, spending the available budget on higher bits first, whenever affordable, always gives the largest possible final AND value.

> **A Simple Way to Picture This**
> 
> Picture a row of doors, one bit position per door, from the most valuable door down to the least valuable. Each door has a price, equal to how many elements are currently missing that bit. With a limited amount of money, always buying the most valuable door you can still afford, working down the list, spends the budget in exactly the way that builds up the largest total value.

---

## Understand with Examples

### Example: a = 2 1 1, k = 2

Checking bit 1 first, the value 4, two of the three elements, the two 1s, are missing this bit, costing 2 operations to fix. Since exactly 2 operations are available, this bit is affordable, using up the entire budget. Checking bit 0 next, no budget remains, so it cannot be fixed even if needed. The result keeps bit 1 set, giving a final AND of 2, matching the expected answer.

![Spending the available budget on the highest affordable bit first builds up the answer greedily.](../images/cf-1669h-maximal-and/1786261976645-427944045.png)

*Spending the available budget on the highest affordable bit first builds up the answer greedily.*

### Example: a = 0, k = 30

With only a single element, the AND of the array is simply that element's own value, and every bit is missing from 0 initially. Checking every bit from 30 down to 1, each costs only 1 operation to fix, since there is only one element, and with 30 operations available, every bit from 30 down to 1 can be turned on, but bit 0 cannot, since the budget runs out. This produces a final value of 2147483646, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a given bit position appears in the final AND exactly when every single array element has that bit turned on, either originally or through an operation.  
>   
> Observation 2: the cost to guarantee a specific bit survives is exactly the number of elements currently missing that bit, since fixing each one requires exactly one operation.  
>   
> Observation 3: since a higher bit is always worth more than the sum of every lower bit combined, it is always better to spend the budget on an affordable higher bit than to save it for several lower bits instead.  
>   
> Observation 4: checking every bit position from the highest down to the lowest, spending the remaining budget on each one whenever it is affordable, always builds the maximum possible final AND value.

![Checking bits from highest to lowest, spending the remaining budget whenever a bit is affordable, maximizes the result.](../images/cf-1669h-maximal-and/1786261978462-275463700.png)

*Checking bits from highest to lowest, spending the remaining budget whenever a bit is affordable, maximizes the result.*

This turns the whole problem into a single pass over the 31 possible bit positions from highest to lowest, computing the cost to fix each one and spending the remaining budget whenever that cost is affordable.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible subset of bits to guarantee across the whole array, compute the total cost for each subset, and keep the one with the largest resulting value that still fits within the budget k.

### Step by step algorithm

- Consider every possible subset of the 31 bit positions as a candidate set of bits to guarantee across the entire array.
- For each candidate subset, compute the total number of operations needed, summing the number of elements missing each bit in the subset.
- Discard any subset whose total cost exceeds the available budget k.
- Among the remaining valid subsets, keep the one whose combined bit value is the largest.

![Trying every possible subset of bits eventually finds the best affordable one, but at overwhelming cost.](../images/cf-1669h-maximal-and/1786261980079-332077295.png)

*Trying every possible subset of bits eventually finds the best affordable one, but at overwhelming cost.*

**python**

```python
from itertools import combinations


def brute_force(a, k):
    n = len(a)
    costs = []
    for bit in range(31):
        missing = sum(1 for x in a if not (x >> bit) & 1)
        costs.append(missing)

    best = 0
    for r in range(32):
        for subset in combinations(range(31), r):
            total_cost = sum(costs[bit] for bit in subset)
            if total_cost <= k:
                value = sum(1 << bit for bit in subset)
                best = max(best, value)
    return best
```

**java**

```java
static long bruteForce(int[] a, long k) {
    // Try every possible subset of the 31 bit positions, sum their costs,
    // and keep the largest affordable combined bit value.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a, long long k) {
    // Try every possible subset of the 31 bit positions, sum their costs,
    // and keep the largest affordable combined bit value.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return 0;
}
```

### Why the code is written this way

- Every possible combination of bit positions is tried directly, covering every conceivable final AND value.
- The exact cost of guaranteeing each subset of bits is computed by summing the missing counts for every bit in it.
- Only combinations that fit within the budget are considered when searching for the best value.

---

## Analyze the Brute Force

This method is correct, since it considers every possible combination of bits directly. But the number of subsets of 31 bit positions is 2 raised to the 31st power, an astronomically large number, making this approach entirely impossible beyond the tiniest inputs.

> **Time and Space Complexity**
> 
> Time: O(2 raised to 31), completely infeasible regardless of n or k.  
> Space: O(31) for the cost table.

The brute force wastes all of its effort exploring subsets that could never be optimal, since a greedy, highest bit first strategy is already guaranteed to find the best combination without ever needing to check every possible subset.

---

## Optimize the Solution

Check each of the 31 bit positions from highest to lowest, computing how many elements are missing that bit, and turning it on in the answer whenever the remaining budget can afford it.

- For each bit position from 30 down to 0, count how many array elements do not currently have that bit set.
- If this missing count is at most the remaining budget, add this bit to the answer and subtract the missing count from the remaining budget.
- If the missing count exceeds the remaining budget, skip this bit and move on to the next lower one.
- After checking every bit position, report the accumulated answer.

---

## Optimized Solution

### Dry run for a = 3 1 3 1, k = 4

Checking bit 30 first, every one of the 4 elements is missing this bit, costing exactly 4 operations to fix, which exactly matches the entire available budget, so this bit is affordable and the full budget is spent here. With no budget left, every bit from 29 down to 1 is now unaffordable, since each still costs at least 2 operations to fix. Checking bit 0 last, the value 1, every element already has this bit set, since 3 and 1 both have it, costing 0 operations, so this bit is free and included at no cost. The final answer combines bit 30 and bit 0, giving 1073741825, matching the expected output.

### Why This Works

Since a higher bit is always worth strictly more than the total value of every lower bit combined, spending the available budget on the highest affordable bit first can never be beaten by saving that budget for a combination of lower bits instead. Checking bits from highest to lowest and greedily spending the budget whenever a bit is affordable therefore always constructs the true maximum possible AND value, without ever needing to consider bit combinations directly.

![Greedily fixing the highest affordable bit first, working downward, builds the maximum possible AND value.](../images/cf-1669h-maximal-and/1786261981744-368823488.png)

*Greedily fixing the highest affordable bit first, working downward, builds the maximum possible AND value.*

### Code walkthrough

**python**

```python
def solve(a, k):
    result = 0
    for bit in range(30, -1, -1):
        missing = sum(1 for x in a if not (x >> bit) & 1)
        if missing <= k:
            result |= (1 << bit)
            k -= missing
    return result
```

**java**

```java
static long solve(int[] a, long k) {
    long result = 0;
    for (int bit = 30; bit >= 0; bit--) {
        long missing = 0;
        for (int x : a) {
            if (((x >> bit) & 1) == 0) missing++;
        }
        if (missing <= k) {
            result |= (1L << bit);
            k -= missing;
        }
    }
    return result;
}
```

**cpp**

```cpp
long long solve(vector<int>& a, long long k) {
    long long result = 0;
    for (int bit = 30; bit >= 0; bit--) {
        long long missing = 0;
        for (int x : a) {
            if (!((x >> bit) & 1)) missing++;
        }
        if (missing <= k) {
            result |= (1LL << bit);
            k -= missing;
        }
    }
    return result;
}
```

---

## Further Optimization (If Possible)

Checking every one of the 31 bit positions, each requiring a single pass over the array to count missing elements, takes time proportional to 31 times n. Since every bit position genuinely needs to be checked, and every array element genuinely needs to be examined for each bit, this is already close to the fastest possible approach for this problem.

> **Why There Is Only One Real Rule Here**
> 
> Once the missing count for a bit position is known, deciding whether to spend the budget there is a single comparison. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset of bits) | O(2 raised to 31) | O(31) | Correct only in theory, completely infeasible in practice. |
| Optimized (greedy bit by bit) | O(31 times n) | O(1) extra | The expected answer, a single pass per bit position, greedily spending the budget. |

---

## Key Takeaways

The core idea is that a higher bit is always worth more than every lower bit combined, so greedily affording the highest bit possible at every step, from bit 30 down to bit 0, always builds the true maximum AND value.

### Common Mistakes

- Checking bit positions from lowest to highest instead of highest to lowest, which does not guarantee the optimal greedy result.
- Forgetting to subtract the actual cost from the remaining budget after successfully affording a bit.
- Recomputing the missing count incorrectly, counting elements that already have the bit set instead of those missing it.
- Using a data type too small to hold values up to 2 to the power 31, causing overflow for large answers.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals 0 | The answer is simply the AND of the original array, with no operations performed. |
| Every element already shares every bit | No operations are needed at all, and the answer equals the original array's AND. |
| k is extremely large, larger than any bit could ever need | Every bit ends up turned on, giving the maximum possible value. |
| n equals 1 | The AND is just that single element, and any missing bit can be fixed with exactly 1 operation each. |

### Interview Tips

This problem rewards recognizing the classic bitmask greedy pattern, that higher bits always outweigh any combination of lower bits, which justifies a simple highest-bit-first spending strategy over a shared budget. Explaining clearly why this greedy choice can never be beaten by saving the budget for lower bits demonstrates a solid grasp of why bit value dominance makes greedy correct here, rather than just applying the pattern by memory.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if operations could also turn bits off instead of only on, think about how the problem would change entirely, since AND-maximizing greedy logic assumes bits can only ever be added.  
>   
> If they say can you also report which specific operations to perform, think about tracking, for each affordable bit, exactly which elements were missing it.  
>   
> If they say what if you wanted to maximize the bitwise OR instead of AND, think about how the greedy argument and the cost of fixing a bit would need to change completely.

### Interview Follow up Questions

- How would you report the exact sequence of operations that achieves the maximum AND?
- What changes if operations could also turn bits off instead of only ever turning them on?
- Can you adapt this greedy approach to maximize the bitwise OR of the array instead?
- How would you solve this if each operation had a different cost depending on which bit it targeted?

### Pattern Connections

- Greedy bit by bit maximization problems, where higher bit value always dominates any combination of lower bits.
- Budget allocation problems, where spending a shared resource on the most valuable affordable option first is always optimal.
- Bitmask cost analysis problems, where the cost of guaranteeing a bit across many elements is counted directly from how many currently lack it.

> **Complexity Summary**
> 
> The optimized method runs in O(31 times n) time, effectively linear in n, and O(1) extra space.

---

## Final Summary

- Pattern: greedy bit by bit budget allocation.
- Core Idea: a higher bit is always worth more than every lower bit combined, so greedily affording the highest possible bit at each step maximizes the final AND value.
- Time: O(31 times n) for the optimized method. O(2 raised to 31) for the brute force.
- Space: O(1) extra for the optimized method.
- Most Important Observation: the cost to guarantee a bit across the whole array is exactly the count of elements currently missing it.
- Interview Difficulty: medium, a strong example of the classic higher-bit-dominates greedy pattern applied under a shared budget.
- One line memory trick: from the highest bit down, buy every bit you can still afford.

---

# Practice in the code editor

## Problem

You are given an array a of n non-negative integers and an integer k.

In one operation you choose an index i (1 <= i <= n) and a bit position j (0 <= j <= 30), and replace a_i with a_i OR 2^j. In other words, the operation turns on bit j of the element a_i. If that bit is already on, the operation changes nothing but it is still counted.

You may perform at most k operations in total (you may also perform fewer, or none). Your goal is to make the bitwise AND of the whole array, a_1 AND a_2 AND ... AND a_n, as large as possible. Output that maximum possible value.

Notes:
- A bit is present in the AND only if it is on in every element of the array.
- Only bits 0 through 30 can be turned on, so the answer is always smaller than 2^31.
- When n = 1 the AND is just the single element itself.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains two integers n and k. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print a single line with one integer: the maximum possible value of a_1 AND a_2 AND ... AND a_n after performing at most k operations.

## Examples

**Example 1**

```
Input:  t = 4
n = 3, k = 2, a = [2, 1, 1]
n = 7, k = 0, a = [4, 6, 6, 28, 6, 6, 12]
n = 1, k = 30, a = [0]
n = 4, k = 4, a = [3, 1, 3, 1]
Output: 2
4
2147483646
1073741825
```

Test 1: turn on bit 1 of a_2 and of a_3 (2 operations). The array becomes [2, 3, 3] and its AND is 2. No answer with bit 2 or higher is reachable with only 2 operations.
Test 2: k = 0, so nothing can change. 4 AND 6 AND 6 AND 28 AND 6 AND 6 AND 12 = 4.
Test 3: the single element 0 can receive 30 bits. Turning on bits 1 through 30 gives 2^31 - 2 = 2147483646, which is larger than using bit 0 instead of bit 1.
Test 4: bit 30 is missing in all 4 elements, so the 4 operations are spent on it. Bit 0 is already on everywhere. The AND becomes 2^30 + 1 = 1073741825.

## Constraints

- `1 <= t <= 100`
- `1 <= n <= 2 * 10^5`
- `0 <= k <= 10^9`
- `0 <= a_i < 2^31`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

A bit survives into the final AND only if every element has it, either originally or via an operation.

</details>

<details><summary>Hint 2</summary>

The cost to guarantee a bit is exactly the count of elements currently missing it.

</details>

<details><summary>Hint 3</summary>

Check bit positions from highest to lowest, greedily affording each one whenever the remaining budget allows.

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
        int n;
        long long k;
        cin >> n >> k;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
        // Check bits from highest to lowest, greedily spending the budget.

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
            int n = sc.nextInt();
            long k = sc.nextLong();
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
            // Check bits from highest to lowest, greedily spending the budget.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, k = map(int, input().split())
        a = list(map(int, input().split()))

        # Write your solution here.
        # Check bits from highest to lowest, greedily spending the budget.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, k] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // Check bits from highest to lowest, greedily spending the budget.
}

```

## Sample test cases

**Test 1**

Input:

```
4
3 2
2 1 1
7 0
4 6 6 28 6 6 12
1 30
0
4 4
3 1 3 1
```

Expected output:

```
2
4
2147483646
1073741825
```

