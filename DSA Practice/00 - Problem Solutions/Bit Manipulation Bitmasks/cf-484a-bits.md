# Bits

Difficulty: **Advanced** · Level 1 · 8 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Find the value within a range with the maximum number of set bits, choosing the smallest such value, using the greedy OR-with-x-plus-1 lowest-zero-bit filling trick.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-484a-bits  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-484a-bits

## Problem Statement

For a non-negative integer x, let the count of set bits denote how many 1 bits appear in its binary representation. Given several queries, each with integers l and r, find the value x with l at most x at most r that has the maximum possible count of set bits. If several values achieve this maximum, report the smallest one among them.

![Greedily filling in the lowest available zero bit repeatedly builds the number with the most set bits still within range.](../images/cf-484a-bits/1786263017694-495872046.png)

*Greedily filling in the lowest available zero bit repeatedly builds the number with the most set bits still within range.*

| Field | Detail |
|---|---|
| Problem Summary | Find the value within a given range that has the most set bits in binary, choosing the smallest such value if there are ties. |
| Input | Several queries, each with two integers l and r. |
| Output | For each query, the value achieving the maximum bit count within the range. |
| Constraints | l and r are between 0 and 1000000000000000000. |
| Requirements | The answer must lie within the inclusive range from l to r. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy lowest-zero-bit filling. |
| Difficulty | Advanced |
| Tags | Bitmasks |
| Interview Focus | Recognizing that repeatedly turning the lowest zero bit of the current value into a one, as long as the result stays within range, always increases the bit count without ever overshooting the upper bound. |

---

## Understand the Problem

Starting from l, the goal is to turn as many zero bits into one bits as possible, while never exceeding r, and while keeping the resulting value as small as possible among every choice achieving the maximum bit count. Turning the lowest available zero bit into a one always increases the total bit count by exactly one, and doing this repeatedly, always targeting the lowest zero bit first, builds up the value in the smallest possible increments at every step.

> **A Simple Way to Picture This**
> 
> Picture filling in empty parking spots along a row, always choosing the very first empty spot you find rather than skipping ahead to a later one. Filling spots this way, one at a time from the front, packs in the most cars possible before running past the end of the row, and always does so using the smallest possible arrangement along the way.

---

## Understand with Examples

### Example: l = 2, r = 4

Starting at 2, written in binary as 10, the lowest zero bit is in the ones place. Turning it into a one gives 11, which is 3, still within the range up to 4. Trying to turn the next lowest zero bit into a one would require moving to 111 in binary, which is 7, exceeding the range. So the process stops at 3, matching the expected answer.

![Filling in the lowest zero bit repeatedly, stopping the moment the range would be exceeded, finds the best achievable value.](../images/cf-484a-bits/1786263020383-387250034.png)

*Filling in the lowest zero bit repeatedly, stopping the moment the range would be exceeded, finds the best achievable value.*

### Example: l = 1, r = 10

Starting at 1, written in binary as 001, filling in the next lowest zero bit gives 011, which is 3, still within range. Filling in the next lowest zero bit gives 111, which is 7, still within range. Trying to fill in the next bit would require reaching 1111, which is 15, exceeding the range. So the process stops at 7, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: exclusive oring or oring a value x with x plus 1 exactly turns the lowest zero bit of x into a one, since x plus 1 in binary flips every trailing one bit to zero and the next zero bit to one, and combining this with the original x using OR restores those flipped trailing ones while keeping the newly set bit.  
>   
> Observation 2: repeatedly applying this operation, checking each time whether the result still fits within the allowed range, greedily fills in zero bits from the lowest position upward.  
>   
> Observation 3: filling the lowest zero bit first, rather than skipping ahead to a higher one, always produces the smallest possible value for any given bit count achieved, satisfying the tie breaking requirement automatically.  
>   
> Observation 4: stopping the moment filling the next lowest zero bit would exceed r guarantees the maximum achievable bit count within the range has been reached.

![Repeatedly filling the lowest zero bit, stopping just before exceeding r, greedily builds the optimal answer.](../images/cf-484a-bits/1786263022115-728377597.png)

*Repeatedly filling the lowest zero bit, stopping just before exceeding r, greedily builds the optimal answer.*

This turns the whole problem into a simple loop, starting from l and repeatedly filling in the lowest zero bit using the OR trick, stopping the instant doing so would exceed r.

---

## Brute Force Solution

A more roundabout way to solve this is to check every possible value from l to r directly, count its set bits, and track the value achieving the highest count, breaking ties by preferring smaller values.

### Step by step algorithm

- Loop over every integer x from l to r.
- For each x, count the number of set bits in its binary representation.
- Track the value achieving the highest bit count seen so far, only updating when a strictly higher count is found, which naturally keeps the smallest qualifying value.
- Report the tracked value after checking every integer in the range.

![Checking every value in the range directly finds the true best answer, but at a cost that grows with the size of the range.](../images/cf-484a-bits/1786263024124-69844139.png)

*Checking every value in the range directly finds the true best answer, but at a cost that grows with the size of the range.*

**python**

```python
def brute_force(l, r):
    best_x = l
    best_count = bin(l).count("1")
    for x in range(l, r + 1):
        count = bin(x).count("1")
        if count > best_count:
            best_count = count
            best_x = x
    return best_x
```

**java**

```java
static long bruteForce(long l, long r) {
    long bestX = l;
    int bestCount = Long.bitCount(l);
    for (long x = l; x <= r; x++) {
        int count = Long.bitCount(x);
        if (count > bestCount) {
            bestCount = count;
            bestX = x;
        }
    }
    return bestX;
}
```

**cpp**

```cpp
long long bruteForce(long long l, long long r) {
    long long bestX = l;
    int bestCount = __builtin_popcountll(l);
    for (long long x = l; x <= r; x++) {
        int count = __builtin_popcountll(x);
        if (count > bestCount) {
            bestCount = count;
            bestX = x;
        }
    }
    return bestX;
}
```

### Why the code is written this way

- Every value in the range is checked directly, covering every possible candidate.
- The bit count is computed fresh for each candidate to compare against the current best.
- Only a strictly larger bit count updates the tracked answer, which naturally preserves the smallest value among ties, since earlier, smaller values are only replaced by strictly better ones.

---

## Analyze the Brute Force

This method is correct, since it checks every value in the range directly. But the range from l to r can span up to a quintillion values, making a loop over every one of them completely infeasible within any reasonable time limit, especially across up to 10000 queries.

> **Time and Space Complexity**
> 
> Time: O of the range size, per query, far too slow for the given constraints.  
> Space: O(1) extra.

The brute force wastes enormous effort checking values one at a time, when the optimal value can be constructed directly using a small number of greedy bit-filling steps, without ever needing to inspect most of the range.

---

## Optimize the Solution

Starting from l, repeatedly fill in the lowest zero bit using the OR with x plus 1 trick, stopping the instant doing so would exceed r.

- Set the current value to l.
- Repeatedly check whether OR-ing the current value with itself plus 1 would still stay within r.
- If so, update the current value to this new result, filling in its lowest zero bit.
- Stop once filling the next lowest zero bit would exceed r, and report the current value as the answer.

---

## Optimized Solution

### Dry run for l = 1, r = 10

Starting at 1, OR-ing with 2 gives 3, which is still within range, so the current value updates to 3. OR-ing 3 with 4 gives 7, still within range, so the current value updates to 7. OR-ing 7 with 8 gives 15, exceeding the range of 10, so the process stops here. The final answer is 7, matching the expected output.

### Why This Works

OR-ing a value with itself plus 1 always turns exactly its lowest zero bit into a one, since incrementing by 1 flips every trailing one bit to zero and the very next zero bit to one, and combining this result with the original value using OR restores those flipped trailing ones while keeping the newly set bit. Repeating this greedily, always targeting the lowest available zero bit, guarantees both the largest achievable bit count within the range and, since each fill only ever grows the value by the smallest possible amount, the smallest value achieving that count.

![Repeatedly OR-ing the current value with itself plus 1 greedily fills in the lowest zero bit at every step.](../images/cf-484a-bits/1786263026075-779000344.png)

*Repeatedly OR-ing the current value with itself plus 1 greedily fills in the lowest zero bit at every step.*

### Code walkthrough

**python**

```python
def solve(l, r):
    x = l
    while (x | (x + 1)) <= r:
        x |= (x + 1)
    return x
```

**java**

```java
static long solve(long l, long r) {
    long x = l;
    while ((x | (x + 1)) <= r) {
        x |= (x + 1);
    }
    return x;
}
```

**cpp**

```cpp
long long solve(long long l, long long r) {
    long long x = l;
    while ((x | (x + 1)) <= r) {
        x |= (x + 1);
    }
    return x;
}
```

---

## Further Optimization (If Possible)

Since each fill step at least doubles the number of trailing filled bits in the worst case, or at minimum fills one new bit, the loop runs at most around 60 times for the largest allowed values, since that many bits comfortably cover the given constraint. This is already logarithmic in the size of the range, and there is no meaningful way to make this any faster, since every fill step genuinely represents real progress toward the answer.

> **Why There Is Only One Real Rule Here**
> 
> Once the greedy fill rule is recognized, the entire computation collapses into a small, bounded loop. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every value in the range) | O of the range size, per query | O(1) extra | Correct but far too slow for large ranges. |
| Optimized (greedy lowest-zero-bit filling) | O(log r) per query | O(1) extra | The expected answer, a small bounded number of bit-filling steps. |

---

## Key Takeaways

The core idea is that OR-ing a value with itself plus 1 always fills in exactly its lowest zero bit, and repeating this greedily, stopping just before exceeding r, builds the value with the maximum bit count while automatically keeping it as small as possible.

### Common Mistakes

- Trying to fill bits from the highest position downward instead of the lowest, which does not guarantee the smallest value among ties.
- Forgetting to check the bound before applying the fill, potentially overshooting r.
- Using exclusive or instead of the standard OR with x plus 1 trick, which does not correctly fill the lowest zero bit in general.
- Not handling l equal to r correctly, where no filling is possible and the answer is simply l itself.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| l equals r | No filling is possible, and the answer is simply l. |
| l is already all ones in its relevant bits | No further filling is possible, and the answer remains l. |
| r is much larger than l | Multiple fill steps occur, building up the answer through several rounds. |
| l equals 0 | The greedy process still applies directly, filling in bits from the lowest position upward. |

### Interview Tips

This problem rewards recognizing the classic OR with x plus 1 trick for filling the lowest zero bit of a number, a technique that appears across several bitmask problems. Explaining clearly why filling from the lowest bit first guarantees the smallest value among all ties, not just the maximum bit count, demonstrates a solid grasp of why this specific greedy order matters, not just that greedy filling works in general.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the largest value achieving the maximum bit count instead of the smallest, think about how filling from the highest available zero bit downward would need to replace the current lowest-first approach.  
>   
> If they say can you solve this without any loop at all, think about whether a closed form based on directly examining the binary representations of l and r could replace the iterative filling.  
>   
> If they say what if you needed the k-th smallest value achieving the maximum bit count, think about how the greedy fill order would need to be adjusted to skip ahead to later candidates.

### Interview Follow up Questions

- How would you find the largest value achieving the maximum bit count instead of the smallest?
- Can you solve this using a direct bit-by-bit comparison of l and r instead of an iterative loop?
- What changes if you needed the k-th smallest value achieving the maximum bit count?
- How would you adapt this if the range bounds could be even larger than 64-bit integers allow?

### Pattern Connections

- Greedy bit filling problems, where the classic OR with x plus 1 trick fills the lowest zero bit in a single operation.
- Range-constrained optimization problems, where a greedy process stops the instant a boundary would be crossed.
- Tie breaking through greedy order problems, where filling from the lowest position first naturally produces the smallest optimal answer.

> **Complexity Summary**
> 
> The optimized method runs in O(log r) time per query and O(1) extra space, using a small bounded number of greedy fill steps.

---

## Final Summary

- Pattern: greedy lowest-zero-bit filling.
- Core Idea: repeatedly OR-ing the current value with itself plus 1 fills its lowest zero bit, and doing this greedily until the range would be exceeded finds the maximum bit count with the smallest possible value.
- Time: O(log r) per query for the optimized method. O of the range size for the brute force.
- Space: O(1) extra for both methods.
- Most Important Observation: OR-ing a value with itself plus 1 always fills exactly its lowest zero bit, never disturbing any bits above it.
- Interview Difficulty: hard, a strong example of a classic bitmask trick combined with a careful tie-breaking greedy argument.
- One line memory trick: keep filling the lowest zero bit with OR of x and x plus 1, stop just before exceeding r.

---

# Practice in the code editor

## Problem

Let popcount(x) be the number of bits set to 1 in the binary representation of a non negative integer x.

You are given several queries, each a pair of integers l and r. For each query, find the integer x such that l <= x <= r and popcount(x) is as large as possible. If several numbers have the maximum popcount, choose the smallest of them.

Hint: start from x = l and keep setting the lowest 0 bit of x to 1 (x becomes x OR (x + 1)) while the result is still at most r. Each step adds one more 1 bit using the smallest possible increase, so the final x has the most ones and is the smallest such number. Use 64 bit integers, since r can be up to 10^18.

Input format: the first line contains an integer n, the number of queries. Each of the next n lines contains two integers l and r.

Output format: for each query print the answer x on its own line.

## Examples

**Example 1**

```
Input:  queries = [[1,2],[2,4],[1,10]]
Output: 1
3
7
```

In [1,2] both 1 (binary 1) and 2 (binary 10) have one set bit, so the smaller, 1, is chosen. In [2,4] the number 3 (binary 11) has two set bits. In [1,10] the number 7 (binary 111) has three set bits, more than any other number up to 10.

## Constraints

- `1 <= n <= 10^4`
- `0 <= l <= r <= 10^18`

## Hints

<details><summary>Hint 1</summary>

OR-ing a value x with x plus 1 always fills exactly its lowest zero bit.

</details>

<details><summary>Hint 2</summary>

Greedily fill the lowest zero bit repeatedly, checking each time that the result stays within r.

</details>

<details><summary>Hint 3</summary>

Stopping just before exceeding r gives both the maximum bit count and the smallest value achieving it.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    while (n--) {
        long long l, r;
        cin >> l >> r;

        // Write your solution here.
        // Greedily fill the lowest zero bit while staying within r.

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
        int n = sc.nextInt();
        while (n-- > 0) {
            long l = sc.nextLong(), r = sc.nextLong();

            // Write your solution here.
            // Greedily fill the lowest zero bit while staying within r.
        }
    }
}

```

**python**

```python
def main():
    n = int(input())
    for _ in range(n):
        l, r = map(int, input().split())

        # Write your solution here.
        # Greedily fill the lowest zero bit while staying within r.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
for (let q = 0; q < n; q++) {
  const [l, r] = lines[idx++].split(' ').map(BigInt);

  // Write your solution here.
  // Greedily fill the lowest zero bit while staying within r.
}

```

## Sample test cases

**Test 1**

Input:

```
3
1 2
2 4
1 10
```

Expected output:

```
1
3
7
```

