# Little Girl and Maximum XOR

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: bitmasks, math, greedy, dp, implementation · Category: Bit Manipulation Bitmasks

> Find the maximum XOR achievable by any pair within a range, by locating the highest bit position where the two endpoints first differ.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-276d-little-girl-and-maximum-xor  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-276d-little-girl-and-maximum-xor

## Problem Statement

You are given two integers l and r. Consider the bitwise exclusive or of a and b for every pair of integers a and b with l at most a, a at most b, and b at most r. Find the maximum value achieved among all such pairs.

![The pair achieving the maximum XOR always straddles the highest bit position where l and r first differ.](../images/cf-276d-little-girl-and-maximum-xor/1786262571791-468964552.png)

*The pair achieving the maximum XOR always straddles the highest bit position where l and r first differ.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum bitwise XOR achievable by any pair a, b with l at most a at most b at most r. |
| Input | Two integers l and r. |
| Output | The maximum XOR value among all valid pairs. |
| Constraints | l and r are between 1 and 1000000000000000000, with l at most r. |
| Requirements | The pair may include a equal to b, always giving an XOR of 0 for that specific pair. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Highest differing bit isolation. |
| Difficulty | Intermediate |
| Tags | Bitmasks, Math, Greedy, DP, Implementation |
| Interview Focus | Recognizing that the maximum XOR achievable within a range depends only on the highest bit position where the two endpoints first differ, since a valid pair can always be found straddling that boundary. |

---

## Understand the Problem

If l and r share every bit down to some position, both numbers, and everything between them, agree on every higher bit, meaning no pair within the range could ever differ at those shared higher positions. The moment l and r first differ, at the highest bit position where they disagree, it becomes possible to choose two numbers within the range that differ at that bit and at every lower bit too, achieving the largest possible XOR value for that specific bit length.

> **A Simple Way to Picture This**
> 
> Picture l and r as two paths through a forest that walk together for a while before finally splitting apart at some fork. Every step they took together, every shared higher bit, can never contribute to a difference, since the entire range between them also follows that same shared path up to the fork. Once past the fork, though, the numbers in the range are free to explore every possible combination of the remaining lower bits, always allowing the maximum possible spread there.

---

## Understand with Examples

### Example: l = 8, r = 16

Written in binary, 8 is 01000 and 16 is 10000. These two numbers first differ at the fifth bit position from the right. Since values throughout the range from 8 to 16 can achieve every possible combination of the remaining 4 lower bits once this highest differing bit is crossed, the maximum achievable XOR is a block of 5 set bits, which is 11111 in binary, equal to 31, matching the expected output.

![Once the highest differing bit position is found, the maximum XOR fills every bit from there down to the last one.](../images/cf-276d-little-girl-and-maximum-xor/1786262574404-941013341.png)

*Once the highest differing bit position is found, the maximum XOR fills every bit from there down to the last one.*

### Example: l = 1, r = 1

Since l and r are equal here, the only possible pair is a equal to b equal to 1, and any number exclusive ored with itself always gives 0. The maximum, and only, achievable value is therefore 0, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: if l equals r, the only possible pair is the number with itself, always giving an XOR of 0.  
>   
> Observation 2: if l and r differ, exclusive oring them together directly reveals every bit position where they disagree.  
>   
> Observation 3: the highest set bit in this exclusive or result marks the highest bit position where l and r first differ, and this is the key boundary that determines the answer.  
>   
> Observation 4: since values throughout the range from l to r can achieve any combination of bits at and below this boundary, the maximum possible XOR is exactly a solid block of set bits from that highest differing position down to the very last bit.

![Exclusive oring l and r directly reveals the highest bit position where the maximum achievable XOR value is determined.](../images/cf-276d-little-girl-and-maximum-xor/1786262576300-968511545.png)

*Exclusive oring l and r directly reveals the highest bit position where the maximum achievable XOR value is determined.*

This turns the whole problem into computing the exclusive or of l and r once, finding the position of its highest set bit, and constructing a value with every bit set from that position down to 0.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible pair of a and b within the range, compute their exclusive or, and track the largest value found.

### Step by step algorithm

- Loop over every possible value of a from l to r.
- For each a, loop over every possible value of b from a to r.
- Compute the exclusive or of a and b for each pair, and update the running maximum if this value is larger than any found so far.
- Report the largest value found after checking every possible pair.

![Trying every possible pair directly finds the true maximum, but at overwhelming cost for a large range.](../images/cf-276d-little-girl-and-maximum-xor/1786262578201-590832300.png)

*Trying every possible pair directly finds the true maximum, but at overwhelming cost for a large range.*

**python**

```python
def brute_force(l, r):
    best = 0
    for a in range(l, r + 1):
        for b in range(a, r + 1):
            best = max(best, a ^ b)
    return best
```

**java**

```java
static long bruteForce(long l, long r) {
    long best = 0;
    for (long a = l; a <= r; a++) {
        for (long b = a; b <= r; b++) {
            best = Math.max(best, a ^ b);
        }
    }
    return best;
}
```

**cpp**

```cpp
long long bruteForce(long long l, long long r) {
    long long best = 0;
    for (long long a = l; a <= r; a++) {
        for (long long b = a; b <= r; b++) {
            best = max(best, a ^ b);
        }
    }
    return best;
}
```

### Why the code is written this way

- Every possible pair with a at most b is tried directly, covering every conceivable combination within the range.
- The exclusive or is computed fresh for every pair, exactly matching the problem's own definition.
- A running maximum tracks the largest value seen across every pair checked so far.

---

## Analyze the Brute Force

This method is correct, since it checks every possible pair directly. But the range from l to r can span up to a quintillion values, making the number of pairs to check astronomically large, far beyond what could ever be checked within any reasonable time limit.

> **Time and Space Complexity**
> 
> Time: O of the range size squared, completely infeasible for the given constraints.  
> Space: O(1) extra.

The brute force wastes all of its effort checking individual pairs, when the maximum achievable value can be determined directly just by comparing the two endpoints of the range, without ever examining any pair explicitly.

---

## Optimize the Solution

Compute the exclusive or of l and r directly, find the position of its highest set bit, and construct the answer as a solid block of set bits from that position down to 0.

- If l equals r, report 0 immediately, since no pair other than a number with itself is possible.
- Otherwise, compute the exclusive or of l and r.
- Find the position of the highest set bit in this exclusive or result.
- Construct the answer as 2 raised to one more than this position, minus 1, giving a value with every bit set from that position down to 0.

---

## Optimized Solution

### Dry run for l = 1, r = 2

Written in binary, 1 is 01 and 2 is 10. Exclusive oring these gives 11, which is 3, with its highest set bit at position 1, counting from 0. Constructing a value with every bit set from position 1 down to 0 gives 11 in binary, which is 3, matching the expected output directly.

### Why This Works

Since l and r share every bit above their highest differing position, no pair anywhere in the range can ever differ at those higher positions either, since every value in the range is bounded between l and r and must also share those same higher bits. Below the highest differing position, however, the range is guaranteed to be flexible enough to realize any possible combination of the remaining bits, since crossing that boundary already confirms enough room exists within the range to reach both a value with all those lower bits set and one with them all cleared.

![The exact position of the highest differing bit between l and r fully determines the maximum achievable XOR value.](../images/cf-276d-little-girl-and-maximum-xor/1786262579873-253528355.png)

*The exact position of the highest differing bit between l and r fully determines the maximum achievable XOR value.*

### Code walkthrough

**python**

```python
def solve(l, r):
    if l == r:
        return 0
    x = l ^ r
    return (1 << x.bit_length()) - 1
```

**java**

```java
static long solve(long l, long r) {
    if (l == r) return 0;
    long x = l ^ r;
    int highestBit = 63 - Long.numberOfLeadingZeros(x);
    return (1L << (highestBit + 1)) - 1;
}
```

**cpp**

```cpp
long long solve(long long l, long long r) {
    if (l == r) return 0;
    long long x = l ^ r;
    int highestBit = 63 - __builtin_clzll(x);
    return (1LL << (highestBit + 1)) - 1;
}
```

---

## Further Optimization (If Possible)

Computing the exclusive or and locating its highest set bit already takes constant time using hardware supported bit operations. This is already the fastest possible approach, since the answer can be determined in a fixed, small number of operations regardless of how large l and r actually are.

> **Why There Is Only One Real Rule Here**
> 
> Once the highest differing bit position is known, the entire answer is a single constructed value. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair) | O of the range size squared | O(1) extra | Correct but completely infeasible for the given constraints. |
| Optimized (highest differing bit) | O(1) | O(1) extra | The expected answer, using a fixed number of bit operations. |

---

## Key Takeaways

The core idea is that the maximum XOR achievable within a range depends only on the highest bit position where the two endpoints first differ, reducing the entire search to a single exclusive or and a highest-bit lookup.

### Common Mistakes

- Forgetting to handle the case where l equals r separately, which always gives an answer of 0.
- Miscounting the highest bit position, off by one errors when constructing the final block of set bits.
- Assuming the maximum XOR pair must be exactly l and r themselves, when it is actually any pair straddling the highest differing bit.
- Using a data type too small to hold values up to a quintillion, given the problem's large constraints.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| l equals r | Always 0, since the only pair is a number with itself. |
| l and r differ only in the lowest bit | The answer is simply 1. |
| l and r differ at the highest possible bit position | The answer is a very large block of set bits, close to the maximum representable value. |
| Very large l and r, near the upper constraint | The bitwise approach still computes the answer instantly. |

### Interview Tips

This problem rewards recognizing that a maximum XOR search over an entire range collapses down to comparing just the two endpoints, since shared higher bits can never contribute to any difference within the range. Explaining clearly why the range is always guaranteed to be flexible enough below the highest differing bit, but never above it, demonstrates a solid grasp of how bounded ranges interact with bitwise structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the maximum XOR restricted to pairs with a strictly less than b, think about whether the same formula still applies, since the maximum pair rarely if ever needs a to equal b anyway.  
>   
> If they say can you also report which specific pair achieves this maximum, think about constructing one value with the lower bits cleared and one with them set, both still within the range.  
>   
> If they say what if you needed the maximum XOR over multiple disjoint ranges combined, think about how the highest differing bit argument would need to be applied separately to each range first.

### Interview Follow up Questions

- Can you construct an explicit pair a and b that achieves the maximum XOR value?
- What changes if a were required to be strictly less than b instead of allowing them to be equal?
- How would you find the maximum XOR across the union of several disjoint ranges?
- Can you adapt this approach to find the minimum XOR between any two distinct values in the range instead?

### Pattern Connections

- Highest set bit problems, where locating the most significant differing bit position directly answers a range based question.
- Range XOR maximization problems, a classic pattern appearing across many bitmask interview questions.
- Boundary crossing problems, where shared higher structure between two endpoints limits what differences are achievable within a bounded range.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time and O(1) extra space, using a fixed number of bitwise operations.

---

## Final Summary

- Pattern: highest differing bit isolation.
- Core Idea: the maximum XOR achievable within a range depends only on the highest bit position where l and r first differ, since the range is always flexible enough below that point.
- Time: O(1) for the optimized method. O of the range size squared for the brute force.
- Space: O(1) extra for both methods.
- Most Important Observation: values sharing every higher bit with both endpoints can never contribute a difference at those positions, no matter which pair is chosen.
- Interview Difficulty: medium, a classic example of reducing a range-wide search to a single comparison between endpoints.
- One line memory trick: XOR the endpoints, find the highest set bit, fill every bit below it.

---

# Practice in the code editor

## Problem

A little girl loves problems on bitwise operations. Here is one of them.

You are given two integers l and r. Consider the values of a XOR b for all pairs of integers a and b such that l <= a <= b <= r. Your task is to find the maximum value among all of them.

XOR is the bitwise exclusive or operation: each bit of the result is 1 exactly when the corresponding bits of the two operands differ. Note that a and b may be equal, in which case a XOR b is 0, so the answer for l = r is 0.

The values can be as large as 10^18, so you need 64 bit integers, and trying all pairs is far too slow. Look at the highest bit where l and r differ: if it is bit p, you can always pick a and b inside the range that differ in bit p and in every lower bit, so the answer is 2^(p+1) - 1.

Input format: a single line with two integers l and r.

Output format: print one integer, the maximum value of a XOR b over all pairs l <= a <= b <= r.

## Examples

**Example 1**

```
Input:  l = 1, r = 2
Output: 3
```

The pairs are (1,1), (1,2) and (2,2) with XOR values 0, 3 and 0. The maximum is 1 XOR 2 = 3.
**Example 2**

```
Input:  l = 8, r = 16
Output: 31
```

Take a = 15 (binary 01111) and b = 16 (binary 10000). They differ in all five bits, so 15 XOR 16 = 31, and no two numbers up to 16 can give more.
**Example 3**

```
Input:  l = 1, r = 1
Output: 0
```

The only pair is (1,1), and 1 XOR 1 = 0.

## Constraints

- `1 <= l <= r <= 10^18`

## Hints

<details><summary>Hint 1</summary>

If l equals r, the answer is always 0.

</details>

<details><summary>Hint 2</summary>

Otherwise, XOR l and r to find every bit position where they differ.

</details>

<details><summary>Hint 3</summary>

The answer is a value with every bit set from the highest differing position down to 0.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long l, r;
    cin >> l >> r;

    // Write your solution here.
    // If l == r, answer is 0. Otherwise find the highest bit of l XOR r.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long l = sc.nextLong(), r = sc.nextLong();

        // Write your solution here.
        // If l == r, answer is 0. Otherwise find the highest bit of l XOR r.
    }
}

```

**python**

```python
def main():
    l, r = map(int, input().split())

    # Write your solution here.
    # If l == r, answer is 0. Otherwise find the highest bit of l XOR r.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [l, r] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(BigInt);

// Write your solution here.
// If l === r, answer is 0. Otherwise find the highest bit of l XOR r.

```

## Sample test cases

**Test 1**

Input:

```
1 2
```

Expected output:

```
3
```
**Test 2**

Input:

```
8 16
```

Expected output:

```
31
```
**Test 3**

Input:

```
1 1
```

Expected output:

```
0
```

