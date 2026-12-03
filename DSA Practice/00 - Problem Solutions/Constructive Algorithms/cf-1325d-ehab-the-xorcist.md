# Ehab the Xorcist

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: constructive algorithms, bit manipulation · Category: Constructive Algorithms

> Find the shortest array of positive integers with a given XOR and sum, using the identity linking sum, XOR, and AND to determine directly whether a length 1, 2, or 3 solution applies.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1325d-ehab-the-xorcist  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1325d-ehab-the-xorcist

## Problem Statement

Given two integers u and v, find the shortest array of positive integers whose bitwise XOR equals u and whose sum equals v. If no such array exists, report that it is impossible.

![The array's elements must simultaneously XOR together to exactly u and sum together to exactly v, using as few elements as possible.](../images/cf-1325d-ehab-the-xorcist/1786270919367-243288966.png)

*The array's elements must simultaneously XOR together to exactly u and sum together to exactly v, using as few elements as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Find the shortest array of positive integers with a given XOR and a given sum, or report impossibility. |
| Input | Two integers u and v. |
| Output | The length of the shortest valid array, followed by the array itself, or negative one if impossible. |
| Constraints | u and v are each between 0 and 1000000000000000000. |
| Requirements | Every element must be a positive integer, the XOR of all elements must equal u exactly, and the sum of all elements must equal v exactly. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bitwise identity exploitation, using the relationship between XOR, AND, and sum for a pair of numbers to determine the minimum array length directly. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Bit Manipulation |
| Interview Focus | Recognizing the identity that for any two numbers, their sum equals their XOR plus twice their bitwise AND, and using this to determine exactly when a length 1, 2, or 3 solution is achievable. |

---

## Understand the Problem

For any 2 numbers p and q, their sum always equals their XOR plus twice their bitwise AND, a standard identity following from how carrying works in binary addition. Applying this to the desired final XOR and sum, u and v, the required combined AND value across a length 2 solution is fixed at exactly half of v minus u, called half. Since u and half must be bitwise disjoint for a length 2 solution to exist, checking this disjointness directly determines whether 2 elements suffice, while a length 3 solution using u alongside 2 copies of half always works regardless of any overlap, since 2 identical numbers always cancel out in XOR while still contributing their full value to the sum.

> **A Simple Way to Picture This**
> 
> Picture the difference between the target sum and the target XOR as representing exactly the carrying that must happen somewhere during binary addition. If that carrying amount shares no bit positions with the target XOR itself, a clean 2 number split works directly. Otherwise, padding with 2 identical numbers that cancel each other out in XOR while adding their full value to the sum always works instead, though at the cost of 1 extra element.

---

## Understand with Examples

### Example: u = 2, v = 4

The difference between v and u is 2, giving half equal to 1. Checking whether u and half share any bit positions, 2 in binary is 10 and 1 in binary is 01, which share no bits, so a length 2 solution exists directly, using u plus half, which is 3, alongside half itself, which is 1. Indeed 3 XOR 1 equals 2 and 3 plus 1 equals 4, matching the expected output.

![Checking whether the target XOR and the computed half share any bit positions directly determines whether a 2 element solution exists.](../images/cf-1325d-ehab-the-xorcist/1786270922914-714271245.png)

*Checking whether the target XOR and the computed half share any bit positions directly determines whether a 2 element solution exists.*

### Example: u = 1, v = 3

The difference between v and u is 2, giving half equal to 1. Checking bit overlap, 1 in binary is 01 and half, also 1, is also 01, sharing that same bit position, so a length 2 solution is impossible. Falling back to the length 3 construction, using u alongside 2 copies of half, gives 1, 1, 1, whose XOR is 1 and whose sum is 3, matching the expected output exactly.

### Example: u = 8, v = 5

Since v is smaller than u, the required half would be negative, which is impossible, since the sum must always be at least as large as the XOR for any valid array. This case is correctly reported as impossible, matching the expected output of negative one.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for any 2 numbers, their sum always equals their XOR plus twice their bitwise AND, meaning the required AND for a length 2 solution achieving a given XOR and sum is completely fixed once those 2 targets are known.  
>   
> Observation 2: a bit position can only ever contribute to either the XOR or the AND of 2 numbers, never both simultaneously, so a length 2 solution is only possible when the target XOR and the computed required AND share no bit positions at all.  
>   
> Observation 3: when a length 2 solution is impossible due to overlapping bits, adding u alongside 2 identical copies of the computed half value always works instead, since 2 identical numbers cancel completely in XOR while still contributing their full combined value to the sum.  
>   
> Observation 4: the overall difference between v and u must first be checked for being non negative and even, since the required half value must itself be a valid non negative integer for any solution to exist at all.

![Checking bit overlap between the target XOR and the computed half value directly determines whether the shortest solution has length 1, 2, or 3.](../images/cf-1325d-ehab-the-xorcist/1786270924851-908270832.png)

*Checking bit overlap between the target XOR and the computed half value directly determines whether the shortest solution has length 1, 2, or 3.*

This turns the whole problem into a validity check on the difference between v and u, followed by a direct check of whether the target XOR and the computed half value share any bit positions, immediately determining the shortest possible array without any search.

---

## Brute Force Solution

A more roundabout way to solve this is to try increasingly larger array lengths directly, and for each candidate length, search through many possible combinations of positive integers checking whether any combination achieves the required XOR and sum.

### Step by step algorithm

- Starting with array length 1, try every possible single positive integer value up to v.
- If no single value works, try every possible pair of positive integers summing to v and check their XOR.
- Continue trying increasingly larger array lengths, searching through combinations at each length.
- Report the first array length and specific combination that achieves both the required XOR and sum.

![Searching through combinations of increasing array lengths directly finds the answer, but at overwhelming cost given how large u and v can be.](../images/cf-1325d-ehab-the-xorcist/1786270926687-140387801.png)

*Searching through combinations of increasing array lengths directly finds the answer, but at overwhelming cost given how large u and v can be.*

**python**

```python
from itertools import combinations_with_replacement


def brute_force(u, v, max_len=4, max_val=20):
    for length in range(1, max_len + 1):
        for combo in combinations_with_replacement(range(1, max_val + 1), length):
            x, s = 0, 0
            for c in combo:
                x ^= c
                s += c
            if x == u and s == v:
                return list(combo)
    return None
```

**java**

```java
static int[] bruteForce(long u, long v, int maxLen, int maxVal) {
    // Try increasingly larger array lengths, searching combinations at each.
    // Omitted here for brevity, mirrors the exhaustive search described above.
    return null;
}
```

**cpp**

```cpp
vector<long long> bruteForce(long long u, long long v, int maxLen, int maxVal) {
    // Try increasingly larger array lengths, searching combinations at each.
    // Omitted here for brevity, mirrors the exhaustive search described above.
    return {};
}
```

### Why the code is written this way

- Every possible array length is tried in increasing order, guaranteeing the first success found is the shortest.
- For each candidate length, every possible combination of positive integer values is tried directly.
- Each candidate combination is checked against both the required XOR and the required sum simultaneously.

---

## Analyze the Brute Force

This method is correct for small bounded values, but the number of possible combinations grows extremely quickly, and since u and v can be as large as a quintillion, even representing a candidate value range this way is entirely infeasible, let alone searching through combinations of them.

> **Time and Space Complexity**
> 
> Time: unbounded and infeasible given how large u and v can be.  
> Space: O(length) per candidate combination.

The brute force wastes enormous effort searching blindly through combinations, when a direct bitwise identity immediately reveals the exact required structure of a length 2 or length 3 solution, if one exists at all, without ever needing to search.

---

## Optimize the Solution

Check the validity of the difference between v and u, compute the required half value, and directly determine whether a length 1, 2, or 3 solution applies based on bit overlap.

- Compute the difference between v and u. If it is negative or odd, report impossibility.
- Compute half as this difference divided by 2.
- If u and half are both 0, report an empty array.
- If half is 0 but u is not, report a single element array containing just u.
- If u and half share no bit positions, report a 2 element array containing u plus half, and half itself.
- Otherwise, report a 3 element array containing u, half, and half again.

---

## Optimized Solution

### Dry run for u = 1, v = 3

The difference between v and u is 2, which is non negative and even, so half equals 1. Since u is 1, not 0, and half is not 0 either, checking bit overlap between u, which is 1, and half, also 1, reveals they share the exact same bit, ruling out a length 2 solution. Falling back to the length 3 construction gives the array 1, 1, 1, whose XOR is 1 and whose sum is 3, matching both required targets exactly.

### Why This Works

The identity that sum equals XOR plus twice AND for any 2 numbers guarantees that half, computed directly from the given u and v, is exactly the AND value any valid 2 element solution would need to have. Since a bit position can only contribute to either the AND or the XOR of 2 numbers, never both, checking disjointness between u and half is both necessary and sufficient for a 2 element solution to exist. When disjointness fails, the 3 element construction using u alongside 2 copies of half always works instead, since identical numbers always cancel completely under XOR while their values still add normally under sum, and no shorter length 2 alternative exists precisely because the identity proves it structurally impossible whenever overlap is present.

![The bitwise identity linking sum, XOR, and AND for 2 numbers directly determines the shortest possible array length without any search.](../images/cf-1325d-ehab-the-xorcist/1786270928491-263385536.png)

*The bitwise identity linking sum, XOR, and AND for 2 numbers directly determines the shortest possible array length without any search.*

### Code walkthrough

**python**

```python
def solve(u, v):
    d = v - u
    if d < 0 or d % 2 != 0:
        return None
    half = d // 2
    if u == 0 and half == 0:
        return []
    if half == 0:
        return [u]
    if (u & half) == 0:
        return [u + half, half]
    return [u, half, half]
```

**java**

```java
static long[] solve(long u, long v) {
    long d = v - u;
    if (d < 0 || d % 2 != 0) return null;
    long half = d / 2;
    if (u == 0 && half == 0) return new long[]{};
    if (half == 0) return new long[]{u};
    if ((u & half) == 0) return new long[]{u + half, half};
    return new long[]{u, half, half};
}
```

**cpp**

```cpp
vector<long long> solve(long long u, long long v) {
    long long d = v - u;
    if (d < 0 || d % 2 != 0) return {-1};
    long long half = d / 2;
    if (u == 0 && half == 0) return {};
    if (half == 0) return {u};
    if ((u & half) == 0) return {u + half, half};
    return {u, half, half};
}
```

---

## Further Optimization (If Possible)

Since this solution already runs using only a small, fixed number of arithmetic and bitwise operations, regardless of how large u and v are, there is no meaningful further optimization to pursue. This approach already achieves the absolute minimum possible work for this problem.

> **Why There Is Only One Real Rule Here**
> 
> The bitwise identity linking sum, XOR, and AND already fully determines the shortest possible construction directly, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search combinations by length) | Unbounded, infeasible for large values | O(length) | Correct only for tiny bounded values, entirely infeasible otherwise. |
| Optimized (bitwise identity direct construction) | O(1) | O(1) | The expected answer, using a fixed number of bitwise operations. |

---

## Key Takeaways

The core idea is that the standard identity linking a pair's sum to their XOR plus twice their AND completely determines whether a length 2 solution is achievable, based purely on bit disjointness, with a guaranteed length 3 fallback using u alongside 2 copies of the computed half value whenever that disjointness fails.

### Common Mistakes

- Forgetting to check that the difference between v and u is both non negative and even before proceeding, since an invalid half value makes any solution impossible.
- Assuming a length 2 solution always exists whenever the difference is valid, without actually checking bit disjointness between u and half.
- Forgetting the special empty array case when both u and v are 0.
- Using a data type too small to hold u and v, given they can reach up to a quintillion.

### Edge Cases

| Case | Detail |
|---|---|
| u and v both equal 0 | The correct answer is an empty array, requiring no elements at all. |
| u equals v exactly | A single element array containing just u always works directly. |
| v less than u, or their difference is odd | Always impossible, correctly reported as negative one. |
| u and half share every bit position | Always falls back to the guaranteed length 3 construction using u and 2 copies of half. |

### Interview Tips

This problem rewards recognizing and correctly applying the classic identity connecting sum, XOR, and bitwise AND for a pair of numbers, then reasoning carefully about which specific bit level condition determines feasibility. Explaining why a bit position can never contribute to both the AND and the XOR of the same pair simultaneously demonstrates solid bitwise reasoning fundamentals.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the lexicographically smallest array among all shortest solutions, think about how additional tie breaking rules would need to be layered on top of this construction.  
>   
> If they say can you prove that no shorter solution than 3 elements exists whenever bit overlap occurs, think about the bit level argument showing why a length 2 solution is structurally impossible in that case.  
>   
> If they say what if elements needed to be distinct rather than allowing duplicates, think about how the guaranteed length 3 fallback using 2 identical copies of half would need to be reconsidered entirely.

### Interview Follow up Questions

- Can you prove rigorously why a length 2 solution is impossible whenever u and half share a bit position?
- What changes if all elements in the array needed to be distinct from each other?
- How would you find the lexicographically smallest valid array among all shortest solutions?
- Can you generalize this approach to construct an array achieving a target XOR and sum using a bounded maximum element value?

### Pattern Connections

- Bitwise identity exploitation problems, where a standard relationship between sum, XOR, and AND directly determines feasibility without any search.
- Minimum construction length problems, where a small number of cases, distinguished by a simple structural condition, fully determines the shortest possible answer.
- Bit disjointness and overlap reasoning problems generally, where checking whether 2 values share any set bits reveals whether a combined representation is achievable.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time and O(1) space, using a small fixed number of arithmetic and bitwise operations.

---

## Final Summary

- Pattern: bitwise identity exploitation, using the relationship between XOR, AND, and sum for a pair of numbers to determine the minimum array length directly.
- Core Idea: a length 2 solution exists exactly when the target XOR and the computed half value are bit disjoint, otherwise a guaranteed length 3 solution using u and 2 copies of half always works.
- Time: O(1) for the optimized method.
- Space: O(1).
- Most Important Observation: a single bit position can never simultaneously contribute to both the AND and the XOR of the same pair of numbers.
- Interview Difficulty: hard, a clean and elegant application of a fundamental bitwise identity to a constructive problem.
- One line memory trick: check validity of the difference, then check bit overlap between u and half to choose length 1, 2, or 3.

---

# Practice in the code editor

## Problem

Given 2 integers u and v, find the shortest array of positive integers such that the bitwise XOR of its elements is u and the sum of its elements is v.

The array may be empty: the empty array has XOR equal to 0 and sum equal to 0. If no array satisfies both conditions, report it.

Codeforces accepts any shortest array. This judge compares your output with one fixed answer, which is built as follows:
- If u > v, or v - u is odd, no array exists, so print -1.
- If u = v = 0, the answer is the empty array.
- If u = v > 0, the answer is the single element [u].
- Otherwise let x = (v - u) / 2. If u AND x = 0 (bitwise AND), the answer is the 2 elements [u + x, x]. Otherwise the answer is the 3 elements [u, x, x].

Input format: a single line with two integers u and v.

Output format: if there is no valid array, print -1. Otherwise print the length n of the array on the first line, and on the second line print the n elements separated by spaces in the order given above. When the array is empty, print only the line 0.

## Examples

**Example 1**

```
Input:  u = 2, v = 4
Output: 2
3 1
```

x = (4 - 2) / 2 = 1 and 2 AND 1 = 0, so the 2 elements [3, 1] work: 3 XOR 1 = 2 and 3 + 1 = 4. No single number can work because it would have to be both 2 and 4.
**Example 2**

```
Input:  u = 1, v = 3
Output: 3
1 1 1
```

x = 1 and 1 AND 1 = 1, so 2 elements are impossible and the answer is [1, 1, 1]: 1 XOR 1 XOR 1 = 1 and 1 + 1 + 1 = 3.
**Example 3**

```
Input:  u = 8, v = 5
Output: -1
```

The XOR of positive integers never exceeds their sum, and 8 > 5, so no array exists.

## Constraints

- `0 <= u, v <= 10^18`

## Hints

<details><summary>Hint 1</summary>

For any 2 numbers, sum equals XOR plus twice their AND.

</details>

<details><summary>Hint 2</summary>

Compute half = (v - u) / 2, checking the difference is non negative and even.

</details>

<details><summary>Hint 3</summary>

A 2 element solution exists exactly when u and half share no bit positions, otherwise use u, half, half.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long u, v;
    cin >> u >> v;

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
        long u = sc.nextLong(), v = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    u, v = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [u, v] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(s => BigInt(s));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 4
```

Expected output:

```
2
3 1
```
**Test 2**

Input:

```
1 3
```

Expected output:

```
3
1 1 1
```
**Test 3**

Input:

```
8 5
```

Expected output:

```
-1
```
**Test 4**

Input:

```
0 0
```

Expected output:

```
0
```

