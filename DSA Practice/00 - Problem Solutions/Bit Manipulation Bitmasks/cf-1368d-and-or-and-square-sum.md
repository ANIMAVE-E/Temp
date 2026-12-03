# AND, OR and square sum

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: bitmasks, math, constructive-algorithms, greedy · Category: Bit Manipulation Bitmasks

> Maximize the sum of squares of an array after repeated AND-OR pairwise operations, by counting per-bit holder counts and concentrating them into a consistent leading group of positions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1368d-and-or-and-square-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1368d-and-or-and-square-sum

## Problem Statement

You are given n non-negative integers. You may repeatedly choose two distinct indices i and j, and replace the pair with their bitwise AND and bitwise OR respectively, in either order any number of times. After performing any number of such operations, find the largest possible value of the sum of squares of all n numbers.

![Each AND-OR operation redistributes which of the two chosen numbers holds a given bit, without changing how many numbers in total hold it.](../images/cf-1368d-and-or-and-square-sum/1786262717776-207396455.png)

*Each AND-OR operation redistributes which of the two chosen numbers holds a given bit, without changing how many numbers in total hold it.*

| Field | Detail |
|---|---|
| Problem Summary | Maximize the sum of squares of an array after repeatedly replacing pairs with their AND and OR. |
| Input | An integer n, followed by n non-negative integers. |
| Output | The maximum achievable sum of squares. |
| Constraints | n is up to 200000, and every value is less than 2 to the power 20. |
| Requirements | None beyond correctly redistributing bits to maximize the final sum of squares. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Per-bit count invariant with greedy concentration. |
| Difficulty | Advanced |
| Tags | Bitmasks, Math, Constructive Algorithms, Greedy |
| Interview Focus | Recognizing that the AND-OR operation preserves, for every individual bit position, exactly how many of the n numbers hold that bit, and that these counts can be freely reassigned to any subset of that size. |

---

## Understand the Problem

Applying the AND-OR operation to a pair of numbers never changes how many of the two hold any specific bit, it only ever redistributes that bit between the two chosen numbers, moving it to whichever of the pair should logically hold it. Repeating this operation across every possible pair means that, for each individual bit position, any of the n numbers can end up holding it, as long as the total count of numbers holding that bit stays exactly the same as it started.

> **A Simple Way to Picture This**
> 
> Picture 20 separate piles of poker chips, one pile per bit position, with each pile's total chip count fixed from the start. Every operation just lets you move chips of a single pile between two players without ever changing how many chips that pile has in total. To make the biggest possible pile in front of one player, you want every pile's chips funneled toward the same handful of players rather than spread evenly.

---

## Understand with Examples

### Example: a = 1 3 5

Written in binary, 1 is 001, 3 is 011, and 5 is 101. Counting how many of the three numbers hold each bit, bit 0 is held by all 3 numbers, bit 1 is held by only 1 number, and bit 2 is held by only 1 number. Since only 1 number can ever hold bit 1, and only 1 number can ever hold bit 2, funneling both of these into the same single number, alongside bit 0 which every number already holds, produces one large value of 7, while the remaining two numbers are left holding just bit 0 each, giving values of 1 and 1. The resulting sum of squares is 7 squared plus 1 squared plus 1 squared, which is 51, matching the expected output.

![Funneling every bit that only a few numbers can hold into the same handful of numbers builds one large value instead of several small ones.](../images/cf-1368d-and-or-and-square-sum/1786262720169-599864148.png)

*Funneling every bit that only a few numbers can hold into the same handful of numbers builds one large value instead of several small ones.*

### Example: a = 123

With only a single number in the array, no operation is ever possible, since every operation requires two distinct indices. The sum of squares is simply 123 squared, which is 15129, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for every one of the 20 possible bit positions, count exactly how many of the n numbers currently hold that bit, and this count never changes no matter how many operations are performed.  
>   
> Observation 2: through repeated operations, this fixed count of numbers holding a given bit can be freely reassigned to any subset of that same size among the n numbers.  
>   
> Observation 3: since squaring rewards concentration far more than spreading values out evenly, the sum of squares is maximized by funneling the bits from every position into the same small group of numbers, rather than distributing them across many different numbers.  
>   
> Observation 4: assigning every bit position's count of holders to the first that many positions, sorted consistently across all bit positions, builds the largest possible values in the fewest possible numbers, achieving the true maximum sum of squares.

![Assigning every bit's count of holders to the same consistent group of positions concentrates value as much as possible.](../images/cf-1368d-and-or-and-square-sum/1786262721969-955854677.png)

*Assigning every bit's count of holders to the same consistent group of positions concentrates value as much as possible.*

This turns the whole problem into counting how many numbers hold each of the 20 bit positions, then reconstructing final values by assigning each bit to the same consistent group of positions sized exactly to that bit's count.

---

## Brute Force Solution

A more roundabout way to solve this is to actually try applying operations directly, searching through different sequences of pairwise AND-OR operations, and tracking the best sum of squares found.

### Step by step algorithm

- Starting from the initial array, try applying an AND-OR operation to some pair of indices.
- After each operation, compute the current sum of squares of the array.
- Continue trying further operations from this new state, exploring different sequences of choices.
- Track the best sum of squares found across every sequence of operations explored.

![Exploring different sequences of operations directly eventually finds a good result, but at overwhelming cost.](../images/cf-1368d-and-or-and-square-sum/1786262723792-365124836.png)

*Exploring different sequences of operations directly eventually finds a good result, but at overwhelming cost.*

**python**

```python
def brute_force(a, depth_limit=6):
    n = len(a)
    best = [sum(v * v for v in a)]

    def explore(state, depth):
        s = sum(v * v for v in state)
        best[0] = max(best[0], s)
        if depth == 0:
            return
        for i in range(n):
            for j in range(n):
                if i == j:
                    continue
                new_state = state[:]
                x, y = new_state[i], new_state[j]
                new_state[i] = x & y
                new_state[j] = x | y
                explore(new_state, depth - 1)

    explore(a[:], depth_limit)
    return best[0]
```

**java**

```java
static long bruteForce(int[] a, int depthLimit) {
    // Recursively try applying the AND-OR operation to every pair of indices,
    // tracking the best sum of squares seen across every explored sequence.
    // Omitted here for brevity, mirrors the direct search described above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a, int depthLimit) {
    // Recursively try applying the AND-OR operation to every pair of indices,
    // tracking the best sum of squares seen across every explored sequence.
    // Omitted here for brevity, mirrors the direct search described above.
    return 0;
}
```

### Why the code is written this way

- Every possible pair is tried at every step, exploring the full branching space of possible operation sequences.
- The sum of squares is recomputed and compared against the best found after every single operation applied.
- The search continues for a limited depth, since exploring indefinitely would never terminate.

---

## Analyze the Brute Force

This method is correct only within its limited search depth, since the true optimal sequence of operations could require many more steps than any reasonable depth limit allows. The number of possible sequences grows explosively with both n and the search depth, making this approach entirely impractical even for modest array sizes.

> **Time and Space Complexity**
> 
> Time: exponential in both n and the search depth, infeasible for the given constraints.  
> Space: O(n) per explored state.

The brute force wastes enormous effort searching through specific sequences of operations, when the final achievable outcome can actually be determined directly, without ever simulating any operation, just by counting how many numbers hold each bit.

---

## Optimize the Solution

Count how many of the n numbers hold each of the 20 possible bit positions, then reconstruct the maximum sum of squares by assigning every bit to the same consistent group of positions, sized exactly to that bit's count.

- For each of the 20 bit positions, count how many of the n array values currently have that bit set.
- Prepare an array of n final values, all starting at 0.
- For each bit position, add that bit's value to the first however-many final value slots equal to that bit's count.
- Sum the squares of the resulting final values to get the maximum achievable total.

---

## Optimized Solution

### Dry run for a = 1 3 5

Counting bit holders gives 3 numbers holding bit 0, 1 number holding bit 1, and 1 number holding bit 2. Assigning bit 0 to the first 3 final value slots adds 1 to each of them. Assigning bit 1 to the first 1 final value slot adds 2 to just the first one. Assigning bit 2 to the first 1 final value slot adds 4 to just the first one. This gives final values of 1 plus 2 plus 4, which is 7, then 1, then 1. Squaring and summing these gives 49 plus 1 plus 1, which is 51, matching the expected output.

### Why This Works

Since the AND-OR operation preserves exactly how many numbers hold each individual bit while allowing that bit to be freely reassigned among the n positions, the achievable final arrays are exactly those where each bit position's count of holders matches its original count, with complete freedom over which specific positions hold it. Assigning every bit's holders consistently to the same leading group of positions maximizes concentration, and since squaring a value grows faster than linearly, concentrating bits this way always produces a sum of squares at least as large as any other valid assignment.

![Reconstructing final values by consistently assigning every bit to the same leading group of positions maximizes the sum of squares.](../images/cf-1368d-and-or-and-square-sum/1786262725913-597599146.png)

*Reconstructing final values by consistently assigning every bit to the same leading group of positions maximizes the sum of squares.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    bits = 20
    counts = [0] * bits
    for x in a:
        for b in range(bits):
            if (x >> b) & 1:
                counts[b] += 1

    values = [0] * n
    for b in range(bits):
        c = counts[b]
        for i in range(c):
            values[i] += (1 << b)

    return sum(v * v for v in values)
```

**java**

```java
static long solve(int[] a) {
    int n = a.length;
    int bits = 20;
    int[] counts = new int[bits];
    for (int x : a) {
        for (int b = 0; b < bits; b++) {
            if (((x >> b) & 1) == 1) counts[b]++;
        }
    }

    long[] values = new long[n];
    for (int b = 0; b < bits; b++) {
        for (int i = 0; i < counts[b]; i++) {
            values[i] += (1L << b);
        }
    }

    long total = 0;
    for (long v : values) total += v * v;
    return total;
}
```

**cpp**

```cpp
long long solve(vector<int>& a) {
    int n = a.size();
    int bits = 20;
    vector<int> counts(bits, 0);
    for (int x : a) {
        for (int b = 0; b < bits; b++) {
            if ((x >> b) & 1) counts[b]++;
        }
    }

    vector<long long> values(n, 0);
    for (int b = 0; b < bits; b++) {
        for (int i = 0; i < counts[b]; i++) {
            values[i] += (1LL << b);
        }
    }

    long long total = 0;
    for (long long v : values) total += v * v;
    return total;
}
```

---

## Further Optimization (If Possible)

Counting bit holders takes time proportional to n times 20, and reconstructing the final values takes time proportional to the sum of every bit's count, which is also bounded by n times 20. This is already essentially linear in the size of the input, since every value must be examined at least once across its 20 possible bits, making this approach already close to optimal.

> **Why There Is Only One Real Rule Here**
> 
> Once the per-bit counts are known, reconstructing the maximum sum of squares is a direct, mechanical process. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search sequences of operations) | Exponential in n and search depth | O(n) per state | Correct only for very limited depth, infeasible in general. |
| Optimized (per-bit count and concentration) | O(n times 20) | O(n) for the final value array | The expected answer, a direct reconstruction with no search needed. |

---

## Key Takeaways

The core idea is that the AND-OR operation preserves, for every individual bit, exactly how many numbers hold it, and concentrating every bit's holders into the same leading group of positions maximizes the resulting sum of squares.

### Common Mistakes

- Trying to simulate actual operations instead of recognizing that only the per-bit counts matter for the final answer.
- Assigning different bits to different, inconsistent groups of positions instead of the same consistent leading group every time.
- Forgetting that squaring rewards concentration, and instead spreading bits evenly across every position.
- Using a data type too small to hold the sum of squares, since values can reach up to roughly 2 to the power 20 squared, multiplied by n.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | No operations are possible, and the answer is simply that single value squared. |
| Every number is already equal | Every bit's count already matches n or 0, so no meaningful redistribution changes the outcome. |
| All values are 0 | Every bit count is 0, and the answer is simply 0. |
| Every number holds a completely distinct set of bits | Concentrating bits still finds the optimal grouping, even without any bits shared in common originally. |

### Interview Tips

This problem rewards recognizing the key invariant hidden inside the operation, that AND-OR only ever redistributes bits within a fixed per-position count, never changing that count itself. Explaining clearly why concentrating bits into a consistent group of positions is optimal, using the fact that squaring rewards concentration over spreading, demonstrates a solid grasp of how a seemingly complex operation reduces to simple, direct counting and reconstruction.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed to minimize the sum of squares instead of maximize it, think about how spreading each bit's holders as evenly as possible across all positions, rather than concentrating them, would become the goal instead.  
>   
> If they say can you also reconstruct one specific sequence of operations achieving the maximum, think about how a series of pairwise swaps could gradually sort each bit position into its target configuration.  
>   
> If they say what if the operation used a different pair of bitwise functions instead of AND and OR, think about whether the same per-bit count invariant would still hold.

### Interview Follow up Questions

- How would you minimize the sum of squares instead of maximizing it?
- Can you reconstruct an explicit sequence of AND-OR operations achieving the maximum sum of squares?
- What changes if the operation used a different pair of bitwise functions instead of AND and OR?
- How would you solve this if you needed to maximize the sum of cubes instead of squares?

### Pattern Connections

- Per-bit invariant problems, where an operation preserves some quantity independently for each bit position.
- Concentration versus spreading optimization problems, where a convex objective like sum of squares always favors concentrating values together.
- Bitmask reconstruction problems, where the final answer is built directly from counted per-bit statistics rather than simulated operations.

> **Complexity Summary**
> 
> The optimized method runs in O(n times 20) time and O(n) space, effectively linear in the size of the input.

---

## Final Summary

- Pattern: per-bit count invariant with greedy concentration.
- Core Idea: the AND-OR operation preserves how many numbers hold each individual bit, so concentrating every bit's holders into the same leading group of positions maximizes the sum of squares.
- Time: O(n times 20) for the optimized method. Exponential for the brute force search.
- Space: O(n) for the optimized method, to store the reconstructed final values.
- Most Important Observation: squaring rewards concentration, so funneling bits into as few numbers as possible always beats spreading them evenly.
- Interview Difficulty: hard, a strong example of finding a hidden per-bit invariant and exploiting a convexity argument to reconstruct the optimum directly.
- One line memory trick: count holders per bit, then stack every bit into the same leading group of positions.

---

# Practice in the code editor

## Problem

You are given a collection of n non negative integers a_1, a_2, ..., a_n.

You are allowed to perform the following operation any number of times (possibly zero): choose two distinct indices i and j. If before the operation a_i = x and a_j = y, then after the operation a_i = x AND y and a_j = x OR y, where AND and OR are the bitwise AND and bitwise OR operations.

After all operations are done, compute the sum of squares a_1^2 + a_2^2 + ... + a_n^2. What is the largest sum of squares you can achieve?

Notes:
- The operation never changes how many numbers have each bit set; it only moves set bits from one number to another.
- The answer can be much larger than 2^32, so use 64 bit integers.

Input format:
The first line contains an integer n. The second line contains n integers a_1, a_2, ..., a_n.

Output format:
Print a single integer, the largest possible sum of squares.

## Examples

**Example 1**

```
Input:  a = [123]
Output: 15129
```

With only one number no operation is possible, so the answer is 123^2 = 15129.
**Example 2**

```
Input:  a = [1,3,5]
Output: 51
```

Apply the operation to 3 and 5 to get 1 and 7, giving [1,1,7]. The sum of squares is 1 + 1 + 49 = 51, which is the maximum.
**Example 3**

```
Input:  a = [349525,699050]
Output: 1099509530625
```

The two numbers share no set bits, so one operation gives 0 and 1048575 = 2^20 - 1. The sum of squares is 1048575^2 = 1099509530625.

## Constraints

- `1 <= n <= 2 * 10^5`
- `0 <= a_i < 2^20`

## Hints

<details><summary>Hint 1</summary>

The AND-OR operation never changes how many of the n numbers hold a given bit, only which ones hold it.

</details>

<details><summary>Hint 2</summary>

Since squaring rewards concentration, funnel every bit's holders into the same leading group of positions.

</details>

<details><summary>Hint 3</summary>

Count how many numbers hold each of the 20 bits, then reconstruct final values by stacking each bit into the first that-many positions.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &x : a) cin >> x;

    // Write your solution here.
    // Count holders per bit, reconstruct values by concentration, sum squares.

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
        // Count holders per bit, reconstruct values by concentration, sum squares.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.
    # Count holders per bit, reconstruct values by concentration, sum squares.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.
// Count holders per bit, reconstruct values by concentration, sum squares.

```

## Sample test cases

**Test 1**

Input:

```
1
123
```

Expected output:

```
15129
```
**Test 2**

Input:

```
3
1 3 5
```

Expected output:

```
51
```
**Test 3**

Input:

```
2
349525 699050
```

Expected output:

```
1099509530625
```

