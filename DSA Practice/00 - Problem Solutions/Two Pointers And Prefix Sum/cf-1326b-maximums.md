# Maximums

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: prefix-sum, implementation, greedy · Category: Two Pointers And Prefix Sum

> Reconstruct array a from array b, where each b_i is a_i minus the running maximum of all earlier elements of a, using a single forward pass with a running maximum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1326b-maximums  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1326b-maximums

## Problem Statement

An array a of n non-negative integers was transformed into array b using the following rule: for every position i, let x_i be the maximum of all elements before position i, with x_1 defined as 0 since there are no elements before the first position, then b_i equals a_i minus x_i. Given the array b, reconstruct any valid array a that could have produced it. A unique valid array a is guaranteed to exist.

![Each b_i measures how far a_i sits above or below the running maximum of every element that came before it.](../images/cf-1326b-maximums/1786443498137-415791829.png)

*Each b_i measures how far a_i sits above or below the running maximum of every element that came before it.*

| Field | Detail |
|---|---|
| Problem Summary | Reconstruct array a from array b, where each b_i is a_i minus the running maximum of all earlier elements of a. |
| Input | The size n, followed by the n values of array b. |
| Output | The reconstructed array a of n non-negative integers. |
| Constraints | 3 <= n <= 2*10^5, -10^9 <= b_i <= 10^9, 0 <= a_i <= 10^9, a unique valid array a is guaranteed to exist. |
| Requirements | The reconstructed array must exactly reproduce the given array b under the stated transformation rule. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix maximum reconstruction, recognizing that each value can be rebuilt one position at a time using only a single running summary statistic carried forward from earlier positions. |
| Difficulty | Beginner |
| Tags | Prefix Sum, Implementation, Greedy |
| Interview Focus | Recognizing that a transformation defined using a running maximum can be reversed in a single forward pass, since the running maximum itself only ever depends on values already reconstructed. |

---

## Understand the Problem

The very first value of b is special, since x_1 is defined as exactly 0, meaning a_1 must simply equal b_1 directly. From that point onward, each subsequent a_i depends on the running maximum of every a value reconstructed so far, which itself only ever depends on earlier a values, meaning the entire array can be rebuilt strictly left to right, 1 position at a time.

> **A Simple Way to Picture This**
> 
> Picture walking through the array left to right, carrying forward the single largest value seen so far, and using it together with the current b value to recover exactly what a must have been at that position.

---

## Understand with Examples

### Example: b = [0, 1, 1, -2, 1]

Since a_1 equals b_1 directly, a_1 is 0, and the running maximum becomes 0. At position 2, a_2 equals the running maximum, 0, plus b_2, 1, giving 1, and the running maximum updates to 1. At position 3, a_3 equals 1 plus 1, giving 2, and the running maximum updates to 2. At position 4, a_4 equals 2 plus negative 2, giving 0, but since 0 does not exceed the running maximum, the running maximum stays at 2. At position 5, a_5 equals 2 plus 1, giving 3. The reconstructed array is 0, 1, 2, 0, 3.

![Reconstructing the array left to right, each new value is the running maximum plus the corresponding b value, and the running maximum updates only when the new value exceeds it.](../images/cf-1326b-maximums/1786443500252-716625320.png)

*Reconstructing the array left to right, each new value is the running maximum plus the corresponding b value, and the running maximum updates only when the new value exceeds it.*

### Example: b = [1000, 999999000, -1000000000]

Here a_1 is 1000, and the running maximum becomes 1000. At position 2, a_2 equals 1000 plus 999999000, giving 1000000000, and the running maximum updates to 1000000000. At position 3, a_3 equals 1000000000 plus negative 1000000000, giving 0. The reconstructed array is 1000, 1000000000, 0.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the very first element of a is fully determined immediately, since x_1 is always exactly 0, making a_1 simply equal to b_1.  
>   
> Observation 2: for every later position, x_i is the running maximum of every a value reconstructed so far, a quantity that depends only on already known values.  
>   
> Observation 3: since a_i equals x_i plus b_i, and x_i is already known at the moment position i is reached, a_i can always be computed immediately, 1 position at a time.  
>   
> Observation 4: after computing each a_i, the running maximum only needs to be updated if a_i exceeds it, keeping the running maximum always accurate for the next position.

![Since x_i only ever depends on earlier reconstructed values, the entire array can be rebuilt in a single left to right pass.](../images/cf-1326b-maximums/1786443502164-301563394.png)

*Since x_i only ever depends on earlier reconstructed values, the entire array can be rebuilt in a single left to right pass.*

This turns the problem into 1 forward pass through the array, carrying forward a single running maximum value.

---

## Brute Force Solution

A brute force approach might attempt to guess candidate values for every position independently, then verify whether the guessed array actually reproduces the given array b under the stated transformation rule.

### Step by step algorithm

- Propose a candidate value for every position of array a.
- Compute the running maximum of all elements before each position, from the candidate array.
- Compute what b would be under this candidate array.
- Compare the computed b against the given b array.
- Adjust the candidate values and repeat until a match is found.

![Guessing candidate values for every position independently searches a massive space, since each a_i could be any value up to 10^9.](../images/cf-1326b-maximums/1786443504691-786614898.png)

*Guessing candidate values for every position independently searches a massive space, since each a_i could be any value up to 10^9.*

**python**

```python
def brute_force(b):
    # Attempt to guess candidate values for every position,
    # then verify against the given b array.
    # Omitted here for brevity, since a_i can be any value
    # up to 10^9, making direct guessing infeasible.
    pass
```

**java**

```java
static int[] bruteForce(int[] b) {
    // Attempt to guess candidate values for every position,
    // then verify against the given b array.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return b;
}
```

**cpp**

```cpp
vector<long long> bruteForce(vector<long long>& b) {
    // Attempt to guess candidate values for every position,
    // then verify against the given b array.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return b;
}
```

### Why the code is written this way

- Every position's value is treated as unknown, matching the reconstruction nature of the problem.
- Candidate arrays are verified against the given b array to confirm correctness.
- This approach could work in principle on tiny inputs, but the enormous range of possible values makes direct guessing completely infeasible.

---

## Analyze the Brute Force

Since each element of a can be any non-negative integer up to 10^9, guessing candidate values directly creates a search space far too large to explore, especially since this approach ignores the fact that a_i is actually fully determined the moment the running maximum of all earlier elements is known.

> **Time and Space Complexity**
> 
> Time: infeasible, since the search space grows far beyond what can be explored directly.  
> Space: O(n), for storing the candidate array.

This motivates reconstructing the array left to right directly, using only a single running maximum carried forward from earlier positions.

---

## Optimize the Solution

Walk through the array from left to right, maintaining a running maximum of every reconstructed a value seen so far. At each position, compute a_i directly as the running maximum plus b_i, then update the running maximum if this new value exceeds it.

![A single left to right pass, carrying forward the running maximum, replaces guessing candidate values entirely.](../images/cf-1326b-maximums/1786443506809-14123883.png)

*A single left to right pass, carrying forward the running maximum, replaces guessing candidate values entirely.*

- Read the array b of size n.
- Initialize the running maximum to 0.
- For each position from left to right, compute a_i as the running maximum plus b_i.
- Update the running maximum to the larger of itself and this new a_i.
- Output the fully reconstructed array a.

---

## Optimized Solution

### Dry run for b = [0, 1, 1, -2, 1]

Starting with running maximum 0, a_1 becomes 0 plus 0, giving 0, and the running maximum stays 0. Next, a_2 becomes 0 plus 1, giving 1, and the running maximum updates to 1. Next, a_3 becomes 1 plus 1, giving 2, and the running maximum updates to 2. Next, a_4 becomes 2 plus negative 2, giving 0, and the running maximum stays 2. Finally, a_5 becomes 2 plus 1, giving 3. The reconstructed array is 0, 1, 2, 0, 3.

### Why This Works

Since x_i is defined as the maximum of every a value before position i, and every earlier a value has already been reconstructed by the time position i is reached in a left to right pass, the running maximum tracked so far always exactly equals x_i, letting a_i be recovered directly as the running maximum plus b_i, exactly reversing the original transformation 1 position at a time.

### Code walkthrough

**python**

```python
def solve(b):
    n = len(b)
    a = [0] * n
    running_max = 0
    for i in range(n):
        a[i] = running_max + b[i]
        running_max = max(running_max, a[i])
    return a
```

**java**

```java
static long[] solve(long[] b) {
    int n = b.length;
    long[] a = new long[n];
    long runningMax = 0;
    for (int i = 0; i < n; i++) {
        a[i] = runningMax + b[i];
        runningMax = Math.max(runningMax, a[i]);
    }
    return a;
}
```

**cpp**

```cpp
vector<long long> solve(vector<long long>& b) {
    int n = b.size();
    vector<long long> a(n);
    long long runningMax = 0;
    for (int i = 0; i < n; i++) {
        a[i] = runningMax + b[i];
        runningMax = max(runningMax, a[i]);
    }
    return a;
}
```

---

## Further Optimization (If Possible)

Since every position must be examined at least once to reconstruct its corresponding a value, this single left to right pass already runs in the fastest possible time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every position of b must be read at least once to recover its corresponding a value, so no approach can process fewer than n positions.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (guess and verify candidate arrays) | Infeasible for the given value range | O(n) | Not viable for the given constraints. |
| Left to right reconstruction with running maximum | O(n) | O(n), for the reconstructed array | The expected and correct approach, exploiting the forward-only dependency directly. |

---

## Key Takeaways

The core idea is that a transformation defined using a running maximum can always be reversed in a single forward pass, since the running maximum at any position only ever depends on values that have already been reconstructed by the time that position is reached.

### Common Mistakes

- Forgetting that x_1 is defined as exactly 0, leading to an incorrect first value.
- Updating the running maximum before computing the current a_i, instead of after, using the wrong value for x_i.
- Assuming a_i must always be at least as large as the running maximum, when negative b_i values can make a_i smaller than it.
- Attempting to process the array out of order, when the running maximum dependency requires a strict left to right pass.

### Edge Cases

| Case | Detail |
|---|---|
| b_1 being a large positive value | Correctly handled, since a_1 simply equals b_1 directly regardless of its size. |
| A long run of negative b values after an early peak | Correctly handled, since the running maximum simply stays fixed at that peak throughout. |
| b_i exactly equal to 0 at some position | Correctly handled, since a_i then exactly equals the running maximum, leaving it unchanged. |
| The largest a value occurring at the very last position | Correctly handled, since the running maximum is still updated correctly right up through the final position. |

### Interview Tips

This problem rewards recognizing that a transformation built from a running statistic, here a running maximum, can be inverted directly by simulating that same statistic forward while reconstructing values 1 at a time. Clearly explaining why the running maximum at each step already equals x_i demonstrates strong reasoning about forward dependencies.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if x_i were defined using a running minimum instead of a running maximum, think about how the exact same forward reconstruction idea would still apply symmetrically.  
>   
> If they say what if multiple valid arrays a could produce the same b array, think about how the problem's guarantee of a unique answer here simplifies things, and how you would need to pick 1 consistently if it did not.  
>   
> If they say can you verify your reconstructed array is correct, think about simulating the original transformation forward on your answer and comparing it against the given b array.

### Interview Follow up Questions

- How would this approach change if x_i were defined using a running minimum instead of a running maximum?
- How would you verify that a reconstructed array is correct without redoing the entire reconstruction?
- What would change if the array allowed negative values for a itself, not just for b?
- How would you adapt this approach if x_i were defined as the maximum over only the last k elements instead of all previous elements?

### Pattern Connections

- Prefix maximum reconstruction, a recurring technique whenever a transformation is defined using a running summary statistic over earlier elements.
- Forward-only dependency exploitation, a widely useful idea whenever each value only depends on quantities already computed earlier in a sequence.
- Reversing a transformation through direct simulation, a common theme whenever inverting an operation is easier by simulating it forward on the answer itself.

> **Complexity Summary**
> 
> The left to right reconstruction with running maximum approach runs in O(n) time, using O(n) space for the reconstructed array.

---

## Final Summary

- Pattern: prefix maximum reconstruction through a single forward pass.
- Core Idea: since x_i only depends on earlier reconstructed values, a running maximum carried forward lets each a_i be recovered directly.
- Time: O(n), from 1 left to right pass through the array.
- Space: O(n), for the reconstructed array.
- Most Important Observation: the running maximum tracked while reconstructing always exactly equals x_i at the current position.
- Interview Difficulty: beginner, a clean introduction to reversing running-statistic transformations.
- One line memory trick: a_i equals the running maximum plus b_i, then update the running maximum.

---

# Practice in the code editor

## Problem

Alicia has an array a_1, a_2, ..., a_n of non-negative integers. For each 1 <= i <= n she has found a non-negative integer x_i = max(0, a_1, ..., a_(i-1)). Note that for i = 1, x_1 = 0.

For example, if Alicia had the array a = [0,1,2,0,3], then x = [0,0,1,2,2].

Then she calculated an array b_1, b_2, ..., b_n with b_i = a_i - x_i. For the example above, b = [0-0, 1-0, 2-1, 0-2, 3-2] = [0,1,1,-2,1].

Alicia gives you the values b_1, b_2, ..., b_n and asks you to restore the values a_1, a_2, ..., a_n.

It is guaranteed that for the given b there is a solution in which every element satisfies 0 <= a_i <= 10^9, and it can be shown that the answer is unique.

Input format: the first line contains an integer n, the length of the arrays. The second line contains n integers b_1, b_2, ..., b_n separated by spaces.

Output format: print one line with n integers a_1, a_2, ..., a_n separated by spaces.

## Examples

**Example 1**

```
Input:  n = 5, b = [0,1,1,-2,1]
Output: 0 1 2 0 3
```

a_1 = 0. The running maximum is 0, so a_2 = 1. Now the maximum is 1, so a_3 = 1 + 1 = 2. The maximum is 2, so a_4 = -2 + 2 = 0, and a_5 = 1 + 2 = 3. This is the array from the statement.
**Example 2**

```
Input:  n = 3, b = [1000,999999000,-1000000000]
Output: 1000 1000000000 0
```

a_1 = 1000, then a_2 = 999999000 + 1000 = 1000000000, then a_3 = -1000000000 + 1000000000 = 0.

## Constraints

- `3 <= n <= 2 * 10^5`
- `-10^9 <= b_i <= 10^9`
- `A valid array a with 0 <= a_i <= 10^9 is guaranteed to exist, and it is unique`

## Hints

<details><summary>Hint 1</summary>

a_1 always equals b_1 directly, since x_1 is 0.

</details>

<details><summary>Hint 2</summary>

Track a running maximum of reconstructed a values; at each position a_i equals the running maximum plus b_i.

</details>

<details><summary>Hint 3</summary>

Update the running maximum after computing each a_i, not before.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> b(n);
    for (auto &x : b) cin >> x;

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
        long[] b = new long[n];
        for (int i = 0; i < n; i++) b[i] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    b = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const b = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
0 1 1 -2 1
```

Expected output:

```
0 1 2 0 3
```
**Test 2**

Input:

```
3
1000 999999000 -1000000000
```

Expected output:

```
1000 1000000000 0
```

