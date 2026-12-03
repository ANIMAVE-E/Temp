# Mocha and Math

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Find the minimum achievable maximum of an array after repeated mirrored AND operations within any chosen interval, by recognizing the answer is simply the AND of the whole array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1559a-mocha-and-math  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1559a-mocha-and-math

## Problem Statement

You are given a sequence a of length n. In one operation, you may select an interval from l to r, and for every position i within that interval, simultaneously replace the value at the position mirrored from the left with the AND of itself and the value mirrored from the right within that same interval. This operation can be performed any number of times, on any chosen interval. Find the minimum possible value of the maximum element in the sequence, after performing any number of these operations.

![Repeatedly AND-ing mirrored pairs within chosen intervals can eventually bring every position down toward the AND of the whole array.](../images/cf-1559a-mocha-and-math/1786263339932-735940225.png)

*Repeatedly AND-ing mirrored pairs within chosen intervals can eventually bring every position down toward the AND of the whole array.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum achievable maximum value of the sequence after repeatedly AND-ing mirrored pairs within any chosen interval, any number of times. |
| Input | Several test cases, each with n and the array a. |
| Output | For each test case, the minimum achievable maximum value. |
| Constraints | n is up to 100, and array values are up to 1000000000. |
| Requirements | None beyond correctly determining the smallest possible maximum after any number of operations. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Global AND invariant as the achievable minimum. |
| Difficulty | Beginner |
| Tags | Bitmasks |
| Interview Focus | Recognizing that the bitwise AND operation can never introduce a new set bit, so the AND of the entire array is both a hard lower bound and a value that repeated operations can actually reach. |

---

## Understand the Problem

Since every operation only ever replaces a value with the AND of itself and some other value, no bit that is already 0 anywhere involved can ever become a 1 again. This means the bitwise AND of the entire array can never increase through any sequence of operations, and every element's final value can never be smaller than this array-wide AND either, since that AND already represents removing every bit that is missing from at least one position.

> **A Simple Way to Picture This**
> 
> Picture every bit position as a light that starts on only if every single element in the array has that specific light turned on. AND-ing values together can only ever turn lights off, never back on, and the array-wide AND represents exactly the set of lights that survive no matter how much AND-ing happens. The question becomes whether this exact set of surviving lights can actually be reached by every position at once, and it turns out it always can.

---

## Understand with Examples

### Example: a = 1 2

Choosing the interval covering both positions, the first position becomes 1 AND 2, and the second position becomes 2 AND 1, both giving 0. Since 1 AND 2 in binary is 01 AND 10, which shares no common set bit, the result is 0, matching the array's overall AND, and giving the expected minimum maximum of 0.

![AND-ing every element together directly reveals the lowest possible value every position could ever be brought down to.](../images/cf-1559a-mocha-and-math/1786263342161-152017134.png)

*AND-ing every element together directly reveals the lowest possible value every position could ever be brought down to.*

### Example: a = 1 1 3

Choosing the interval covering all three positions, the first position becomes 1 AND 3, the middle position becomes 1 AND 1, and the last position becomes 3 AND 1, giving the array 1, 1, 1. This matches the AND of the entire original array, 1 AND 1 AND 3, which is also 1, giving the expected minimum maximum of 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the AND operation can only ever remove set bits from a value, never add any new ones, so no bit missing from even a single array element can ever reappear in that element after any operation.  
>   
> Observation 2: the AND of the entire array, computed directly from the original values, represents a hard floor, since it already reflects every bit that is missing somewhere, and no operation could ever recover a bit that some element never had to begin with.  
>   
> Observation 3: choosing the interval covering the entire array in one single operation immediately brings every position down to a value based on pairing with its mirrored partner, and repeating this kind of full-array operation, or clever partial ones, can bring every single position all the way down to this exact array-wide AND.  
>   
> Observation 4: since this floor value is both unavoidable and achievable, the minimum possible maximum after any number of operations is exactly the AND of the entire original array.

![The AND of the entire array is both a guaranteed lower bound and a value every position can actually reach.](../images/cf-1559a-mocha-and-math/1786263343831-797562983.png)

*The AND of the entire array is both a guaranteed lower bound and a value every position can actually reach.*

This turns the whole problem into a single computation, taking the bitwise AND of every element in the array directly.

---

## Brute Force Solution

A more roundabout way to think about this is to actually simulate applying operations to the array repeatedly, checking the resulting maximum after each one, and searching for the smallest maximum achievable across many different sequences of operations.

### Step by step algorithm

- Starting from the original array, try applying an operation to some chosen interval.
- After each operation, compute the current maximum value in the array.
- Continue applying further operations from this new state, exploring different choices of intervals.
- Track the smallest maximum value found across every sequence of operations explored.

![Simulating different sequences of operations eventually finds a good result, but at large and unnecessary cost.](../images/cf-1559a-mocha-and-math/1786263345762-193528887.png)

*Simulating different sequences of operations eventually finds a good result, but at large and unnecessary cost.*

**python**

```python
def brute_force(a, depth_limit=3):
    n = len(a)
    best = [max(a)]

    def explore(state, depth):
        best[0] = min(best[0], max(state))
        if depth == 0:
            return
        for l in range(n):
            for r in range(l, n):
                new_state = state[:]
                length = r - l + 1
                for i in range(length):
                    new_state[l + i] = state[l + i] & state[r - i]
                explore(new_state, depth - 1)

    explore(a[:], depth_limit)
    return best[0]
```

**java**

```java
static int bruteForce(int[] a, int depthLimit) {
    // Recursively try applying the mirrored AND operation on every possible interval,
    // tracking the smallest maximum value seen across every explored sequence.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a, int depthLimit) {
    // Recursively try applying the mirrored AND operation on every possible interval,
    // tracking the smallest maximum value seen across every explored sequence.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return 0;
}
```

### Why the code is written this way

- Every possible interval is tried at every step, exploring the branching space of possible operation sequences.
- The maximum value is recomputed and compared against the best found after every single operation applied.
- The search continues for a limited depth, since exploring indefinitely would never terminate.

---

## Analyze the Brute Force

This method is correct only within its limited search depth, since a genuinely optimal sequence of operations might require exploring far beyond any reasonable depth cutoff. The number of possible interval choices at every step, combined with how many steps might be needed, makes this approach grow completely impractical very quickly.

> **Time and Space Complexity**
> 
> Time: exponential in both n and the search depth, infeasible in general.  
> Space: O(n) per explored state.

The brute force wastes enormous effort searching through specific sequences of operations, when the final achievable minimum maximum can actually be determined directly, without simulating any operation at all, just by computing one array-wide AND.

---

## Optimize the Solution

Compute the bitwise AND of every element in the array directly, since this single value is both the unavoidable floor and the value every position can actually be brought down to.

- Start a running AND value initialized to the first array element, or to all bits set if starting from an identity value.
- AND this running value with every remaining element in the array, one at a time.
- Report the final running AND value as the answer.

---

## Optimized Solution

### Dry run for a = 3 11 3 7

Starting with 3, AND-ing with 11 gives 3, since 3 in binary is 0011 and 11 is 1011, sharing exactly the lowest two bits. AND-ing this result with the next 3 leaves it unchanged at 3. AND-ing with 7, which is 0111 in binary, still leaves 3 unchanged, since 3's bits are already a subset of 7's. The final AND is 3, matching the expected answer directly.

### Why This Works

Since AND-ing can only ever remove bits and never add them, the array-wide AND represents the absolute floor that no operation could ever go below, as it already accounts for every bit missing from at least one element. Because this exact value is also achievable, through repeated mirrored AND operations that gradually bring every position's value down to share only the bits common to the entire array, the minimum possible maximum is always exactly this single computed value.

![A single pass AND-ing every element together directly computes the guaranteed achievable minimum maximum.](../images/cf-1559a-mocha-and-math/1786263347393-9095701.png)

*A single pass AND-ing every element together directly computes the guaranteed achievable minimum maximum.*

### Code walkthrough

**python**

```python
def solve(a):
    result = a[0]
    for v in a[1:]:
        result &= v
    return result
```

**java**

```java
static int solve(int[] a) {
    int result = a[0];
    for (int i = 1; i < a.length; i++) {
        result &= a[i];
    }
    return result;
}
```

**cpp**

```cpp
int solve(vector<int>& a) {
    int result = a[0];
    for (size_t i = 1; i < a.size(); i++) {
        result &= a[i];
    }
    return result;
}
```

---

## Further Optimization (If Possible)

Computing the AND of every element already takes only a single pass through the array, and every element must be examined at least once to know the true array-wide AND. This is already the fastest possible approach, with no further speedup available.

> **Why There Is Only One Real Rule Here**
> 
> The entire problem reduces to a single AND accumulation over the whole array. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate sequences of operations) | Exponential in n and search depth | O(n) per state | Correct only for very limited depth, infeasible in general. |
| Optimized (single pass array-wide AND) | O(n) | O(1) extra | The expected answer, one direct pass with no simulation needed. |

---

## Key Takeaways

The core idea is that the AND operation can only ever remove bits, never restore them, making the array-wide AND both an unavoidable floor and a value that is always actually achievable through repeated operations.

### Common Mistakes

- Attempting to simulate operations directly instead of recognizing that only the array-wide AND ultimately matters.
- Confusing this problem with one requiring OR instead of AND, leading to an entirely different, incorrect result.
- Forgetting to include every single array element when computing the running AND, accidentally skipping one.
- Assuming additional operations beyond a single well chosen one are needed, when the final floor value is already fixed regardless of how many operations are used.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | No meaningful operation changes anything, and the answer is simply that single element. |
| Every element is already equal | The AND of the array equals that shared value directly, and no operation could ever reduce it further. |
| The array already contains a 0 | The array-wide AND is immediately 0, and the answer is 0 regardless of the other values. |
| Every element shares no common bit | The array-wide AND is 0, achievable by bringing every position down to 0. |

### Interview Tips

This problem rewards recognizing the fixed, unavoidable floor imposed by a monotonic operation like bitwise AND, rather than getting drawn into simulating the operation's mechanics directly. Explaining clearly why the array-wide AND is both a hard lower bound and a guaranteed achievable target demonstrates a solid grasp of how such invariant-based reasoning can bypass an otherwise complex simulation entirely.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the operation used bitwise OR instead of AND, think about how the achievable floor would instead become a ceiling, tied to the array-wide OR, and the direction of the reasoning would flip.  
>   
> If they say can you explicitly construct the exact sequence of operations needed, think about how a single full-array operation, or a few carefully chosen ones, could be shown to reach the array-wide AND directly.  
>   
> If they say what if operations could only be applied to intervals of a fixed, limited size, think about whether the same floor value would still always be reachable.

### Interview Follow up Questions

- Can you construct an explicit sequence of operations that provably reaches the array-wide AND?
- What changes if the operation used bitwise OR instead of bitwise AND?
- How would the answer change if operations were restricted to intervals of some fixed maximum length?
- Can you prove rigorously that the array-wide AND is always achievable, not just that it is a valid lower bound?

### Pattern Connections

- Monotonic operation invariant problems, where an operation that only ever removes information reveals a fixed, unavoidable floor or ceiling.
- Global aggregate as the answer problems, where a single array-wide computation replaces an otherwise complex simulation.
- Bitmask floor and ceiling problems, where AND and OR respectively define the tightest achievable bounds under repeated pairwise combination.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, a single pass AND-ing every array element together.

---

## Final Summary

- Pattern: global AND invariant as the achievable minimum.
- Core Idea: the AND operation can only ever remove bits, so the AND of the entire array is both an unavoidable floor and a value that is always achievable.
- Time: O(n) for the optimized method. Exponential for the brute force simulation.
- Space: O(1) extra for the optimized method.
- Most Important Observation: no sequence of AND operations could ever restore a bit that some array element never had to begin with.
- Interview Difficulty: easy, a clean example of recognizing a fixed floor imposed by a monotonic bitwise operation.
- One line memory trick: the answer is simply the AND of the whole array.

---

# Practice in the code editor

## Problem

Mocha is a young girl from high school. She has learned a lot of interesting things from her teachers, especially her math teacher. Recently, Mocha has been learning about the binary system and is very interested in bitwise operations.

This day, Mocha got a sequence a of length n. In each operation, she can select an arbitrary interval [l, r] and, for all values i (0 <= i <= r - l), replace a_{l+i} with a_{l+i} & a_{r-i} at the same time, where & denotes the bitwise AND operation. This operation can be performed any number of times.

For example, if n = 5, the array is [a_1, a_2, a_3, a_4, a_5], and Mocha selects the interval [2, 5], then the new array is [a_1, a_2 & a_5, a_3 & a_4, a_4 & a_3, a_5 & a_2].

Now Mocha wants to minimize the maximum value in the sequence. As her best friend, can you help her find that minimum?

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, and the second contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one integer on its own line, the minimal possible value of the maximum element after any number of operations.

## Examples

**Example 1**

```
Input:  t = 4, cases: a = [1,2], a = [1,1,3], a = [3,11,3,7], a = [11,7,15,3,7]
Output: 0
1
3
3
```

Case 1: choose [1,2] to get [1 & 2, 2 & 1] = [0,0], so 0. Case 2: choose [1,3] to get [1 & 3, 1 & 1, 3 & 1] = [1,1,1], so 1. Cases 3 and 4: the AND of every element is 3, and no element can drop below that value, so the answer is 3 in both.

## Constraints

- `1 <= t <= 100`
- `1 <= n <= 100`
- `0 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

The AND operation can only ever remove bits, never add them back.

</details>

<details><summary>Hint 2</summary>

The AND of the entire array is a hard lower bound on the final maximum.

</details>

<details><summary>Hint 3</summary>

This exact value is always achievable, so the answer is simply the AND of the whole array.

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
        cin >> n;
        vector<int> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
        // AND every element together.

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
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

            // Write your solution here.
            // AND every element together.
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
        a = list(map(int, input().split()))

        # Write your solution here.
        # AND every element together.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
  // AND every element together.
}

```

## Sample test cases

**Test 1**

Input:

```
4
2
1 2
3
1 1 3
4
3 11 3 7
5
11 7 15 3 7
```

Expected output:

```
0
1
3
3
```

