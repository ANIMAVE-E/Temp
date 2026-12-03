# Petr and a Combination Lock

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Decide whether some choice of clockwise or counterclockwise direction for each rotation returns a lock's pointer to zero, using bitmask enumeration over the small number of rotations.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1097b-petr-and-a-combination-lock  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1097b-petr-and-a-combination-lock

## Problem Statement

A combination lock has a pointer that starts at zero on a 360 degree scale. There are n rotations to perform, and the i-th rotation must turn the pointer by a[i] degrees, either clockwise or counterclockwise. Determine whether some choice of direction for every rotation exists so that after all n rotations, the pointer ends up back at zero.

![Every rotation can go clockwise or counterclockwise, and the pointer must return exactly to zero after all of them.](../images/cf-1097b-petr-and-a-combination-lock/1786261630816-699506342.png)

*Every rotation can go clockwise or counterclockwise, and the pointer must return exactly to zero after all of them.*

| Field | Detail |
|---|---|
| Problem Summary | Decide whether some assignment of clockwise or counterclockwise to each rotation makes the pointer end back at zero. |
| Input | An integer n, followed by n rotation angles. |
| Output | YES if some valid assignment of directions exists, otherwise NO. |
| Constraints | n is at most 15, and each rotation angle is between 1 and 180 degrees. |
| Requirements | The final position, taken modulo 360 degrees, must equal exactly zero. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bitmask enumeration over sign choices. |
| Difficulty | Beginner |
| Tags | Bitmasks |
| Interview Focus | Recognizing that with only up to 15 rotations, every possible combination of directions can be represented as a small bitmask and checked directly. |

---

## Understand the Problem

Each rotation contributes either plus a[i] or minus a[i] to the pointer's total rotation, and the final position is this total taken modulo 360 degrees. Since there are only two choices per rotation, and at most 15 rotations, the total number of possible direction assignments is small enough to check every single one directly.

> **A Simple Way to Picture This**
> 
> Picture a row of light switches, one for every rotation, each either flipped up for clockwise or down for counterclockwise. With only 15 switches, there are only a few tens of thousands of possible switch combinations, few enough to flip through every single one and check the resulting total.

---

## Understand with Examples

### Example: rotations 10, 20, 30

Trying the combination where the first two rotations go clockwise and the third goes counterclockwise gives a total of 10 plus 20 minus 30, which is 0. Since 0 modulo 360 is exactly 0, this combination brings the pointer back to zero, so the answer is YES.

![Trying different combinations of directions eventually finds one that returns the pointer exactly to zero.](../images/cf-1097b-petr-and-a-combination-lock/1786261632865-10003187.png)

*Trying different combinations of directions eventually finds one that returns the pointer exactly to zero.*

### Example: rotations 10, 10, 10

With three rotations of 10 degrees each, the only possible totals are plus or minus combinations of three 10s, giving possible totals of 30, 10, negative 10, and negative 30. None of these values are divisible by 360, so no combination of directions ever returns the pointer to zero, giving the answer NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: each rotation independently contributes either plus or minus its angle to the running total, giving exactly 2 choices per rotation.  
>   
> Observation 2: with n capped at 15, there are at most 2 raised to the 15th power possible combinations of directions, which is a little over 32000, small enough to check every single one.  
>   
> Observation 3: representing each combination as a small bitmask, where each bit decides clockwise or counterclockwise for one specific rotation, lets every possible combination be generated systematically.  
>   
> Observation 4: for each bitmask, computing the resulting total and checking whether it is divisible by 360 directly answers whether that particular combination succeeds.

![Each bit of a bitmask decides the direction of one specific rotation, covering every possible combination.](../images/cf-1097b-petr-and-a-combination-lock/1786261634769-373741559.png)

*Each bit of a bitmask decides the direction of one specific rotation, covering every possible combination.*

This turns the whole problem into trying every one of the at most 32768 possible bitmasks, computing the resulting total for each, and checking whether any of them is divisible by 360.

---

## Brute Force Solution

Since the number of possible direction combinations is already small, the direct approach here is to enumerate every possible bitmask over the n rotations, compute the resulting total for each, and check the divisibility condition.

### Step by step algorithm

- For every possible bitmask from 0 up to 2 raised to the n minus 1, representing one possible combination of directions.
- For each bitmask, compute the resulting total by adding a[i] when the corresponding bit is set, and subtracting a[i] otherwise.
- Check whether this total, taken modulo 360, equals exactly 0.
- If any bitmask satisfies this, report YES immediately, otherwise report NO after checking every bitmask.

![Trying every possible bitmask combination directly checks whether any of them returns the pointer to zero.](../images/cf-1097b-petr-and-a-combination-lock/1786261636556-607117812.png)

*Trying every possible bitmask combination directly checks whether any of them returns the pointer to zero.*

**python**

```python
def solve(a):
    n = len(a)
    for mask in range(1 << n):
        total = 0
        for i in range(n):
            total += a[i] if (mask >> i) & 1 else -a[i]
        if total % 360 == 0:
            return "YES"
    return "NO"
```

**java**

```java
static String solve(int[] a) {
    int n = a.length;
    for (int mask = 0; mask < (1 << n); mask++) {
        int total = 0;
        for (int i = 0; i < n; i++) {
            total += ((mask >> i) & 1) == 1 ? a[i] : -a[i];
        }
        if (total % 360 == 0) return "YES";
    }
    return "NO";
}
```

**cpp**

```cpp
string solve(vector<int>& a) {
    int n = a.size();
    for (int mask = 0; mask < (1 << n); mask++) {
        int total = 0;
        for (int i = 0; i < n; i++) {
            total += ((mask >> i) & 1) ? a[i] : -a[i];
        }
        if (total % 360 == 0) return "YES";
    }
    return "NO";
}
```

### Why the code is written this way

- Every possible bitmask is tried directly, covering every conceivable combination of clockwise and counterclockwise choices.
- Each bit of the current bitmask decides the direction of exactly one rotation, matching the problem's own structure.
- The search stops the instant a working combination is found, since only existence matters, not which specific one.

---

## Analyze the Brute Force

This method is correct, since it checks every possible combination of directions directly. It is also already fast, since n is capped at 15, giving at most 32768 combinations to check, each taking time proportional to n, resulting in a small, bounded amount of total work.

> **Time and Space Complexity**
> 
> Time: O(2 raised to n times n), already fast given the small cap on n.  
> Space: O(1) extra beyond the input array.

Given how small n is capped at, this brute force enumeration is already essentially the intended solution, and there is little practical benefit to optimizing further, since the total work is already minimal regardless of the specific input values.

---

## Optimize the Solution

Since the brute force already runs comfortably within the time limit given the small cap on n, the main opportunity for cleanup is avoiding redundant work inside the loop, such as computing the total incrementally instead of recomputing it from scratch for every bitmask.

- Precompute the sum of all rotation angles once, upfront.
- For each bitmask, instead of recomputing the total from scratch, track how the total changes as bits are considered one at a time.
- Check the divisibility condition for each bitmask exactly as before.
- Report YES the moment any bitmask succeeds, otherwise report NO after exhausting every bitmask.

---

## Optimized Solution

### Dry run for 120, 120, 120

Trying the bitmask where every rotation goes clockwise gives a total of 120 plus 120 plus 120, which is 360. Since 360 modulo 360 is exactly 0, this combination succeeds immediately, giving the answer YES, matching the expected output.

### Why This Works

Since every rotation independently contributes one of exactly two values to the running total, and there are only up to 32768 total combinations to consider given the small cap on n, checking every one of them directly guarantees finding a working combination if one exists, and correctly reporting failure if none do. There is no shortcut needed beyond simply trying every combination, since the search space itself is already small enough.

![With the search space already small, directly enumerating every bitmask combination is both correct and efficient.](../images/cf-1097b-petr-and-a-combination-lock/1786261638340-821787050.png)

*With the search space already small, directly enumerating every bitmask combination is both correct and efficient.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    for mask in range(1 << n):
        total = 0
        for i in range(n):
            total += a[i] if (mask >> i) & 1 else -a[i]
        if total % 360 == 0:
            return "YES"
    return "NO"
```

**java**

```java
static String solve(int[] a) {
    int n = a.length;
    for (int mask = 0; mask < (1 << n); mask++) {
        int total = 0;
        for (int i = 0; i < n; i++) {
            total += ((mask >> i) & 1) == 1 ? a[i] : -a[i];
        }
        if (total % 360 == 0) return "YES";
    }
    return "NO";
}
```

**cpp**

```cpp
string solve(vector<int>& a) {
    int n = a.size();
    for (int mask = 0; mask < (1 << n); mask++) {
        int total = 0;
        for (int i = 0; i < n; i++) {
            total += ((mask >> i) & 1) ? a[i] : -a[i];
        }
        if (total % 360 == 0) return "YES";
    }
    return "NO";
}
```

---

## Further Optimization (If Possible)

Given that n is capped at 15, the entire search space already fits comfortably within a fraction of a second, since 32768 combinations each costing at most 15 operations is a tiny amount of total work. There is no meaningful benefit to further optimizing this already small, bounded search.

> **Why This Rarely Needs Further Work**
> 
> With such a small cap on n, the direct bitmask enumeration is already essentially instant, leaving no real room or need for further speedup.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Bitmask enumeration | O(2 raised to n times n) | O(1) extra | Simple, direct, and already fast enough given the small cap on n. |

---

## Key Takeaways

The core idea is that with only up to 15 rotations, every possible combination of clockwise and counterclockwise choices can be represented as a small bitmask and checked directly, without needing any cleverer approach.

### Common Mistakes

- Overcomplicating the solution by searching for a smarter algorithm, when direct enumeration is already fully sufficient given the small constraints.
- Forgetting to check divisibility by 360 correctly, especially when the running total could be negative.
- Using the wrong bit to decide direction for a given rotation, mixing up which bit corresponds to which index.
- Not stopping the search early once a working combination is found, wasting unnecessary additional checks.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | Only two possible totals exist, a single angle or its negative, checked directly. |
| All rotation angles sum to exactly 360 | Choosing every rotation in the same direction always succeeds. |
| Every rotation angle is small and none of their combinations reach a multiple of 360 | The answer is NO, since no combination ever satisfies the condition. |
| Negative totals | Taking the total modulo 360 correctly handles negative results depending on the language's modulo behavior. |

### Interview Tips

This problem rewards recognizing that a tiny upper bound on n, just 15, immediately makes full enumeration of every possible outcome completely practical, even though such an approach would never scale to larger inputs. Pointing out this constraint explicitly, and explaining why it justifies brute force here, shows good judgment about matching the approach to the actual problem size rather than over-engineering a more complex solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if n could be as large as 40, think about how full bitmask enumeration would become far too slow, requiring a meet in the middle approach splitting the rotations into two halves instead.  
>   
> If they say can you also reconstruct which specific directions were chosen, think about storing the successful bitmask itself, not just reporting yes or no.  
>   
> If they say what if the target final position were not zero but some other specific angle, think about how the divisibility check would need to change accordingly.

### Interview Follow up Questions

- How would your approach need to change if n could be as large as 40?
- Can you reconstruct which specific rotations should go clockwise and which counterclockwise for a working solution?
- What if the target final position were some other specific angle instead of exactly zero?
- How would you solve this using a meet in the middle approach for a much larger n?

### Pattern Connections

- Bitmask enumeration problems, where a small number of independent binary choices can be checked exhaustively.
- Subset sum style problems, where each element can be added or subtracted, and the target is checked directly.
- Small input size recognition problems, where a tight upper bound signals that full enumeration is both acceptable and often the simplest correct approach.

> **Complexity Summary**
> 
> The solution runs in O(2 raised to n times n) time and O(1) extra space, fully practical given the small cap on n.

---

## Final Summary

- Pattern: bitmask enumeration over sign choices.
- Core Idea: with at most 15 rotations, every possible combination of clockwise and counterclockwise directions can be represented as a small bitmask and checked directly.
- Time: O(2 raised to n times n).
- Space: O(1) extra.
- Most Important Observation: the small upper bound on n makes full enumeration of every possible outcome completely practical.
- Interview Difficulty: easy, a clean example of recognizing when a small input bound justifies brute force enumeration.
- One line memory trick: try every combination of plus and minus signs, check if any total is divisible by 360.

---

# Practice in the code editor

## Problem

Petr has just bought a new car and wants to refuel it, but the petrol tank is secured with a combination lock. The lock has a scale of 360 degrees and a pointer that initially points at zero.

The car dealer instructed Petr to rotate the lock's wheel exactly n times. The i-th rotation must be a_i degrees, either clockwise or counterclockwise, and after all n rotations the pointer should point at zero again.

Petr is not sure which rotations should be clockwise and which counterclockwise. Find out whether there exists at least one choice of directions such that after all n rotations the pointer points at zero again. Since the scale is circular, a full turn of 360 degrees brings the pointer back to the same place.

Input format: The first line contains n, the number of rotations. Each of the next n lines contains one integer a_i, the angle of the i-th rotation in degrees.

Output format: Print YES if some choice of directions brings the pointer back to zero, otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 3, a = [10,20,30]
Output: YES
```

Rotate 10 and 20 degrees clockwise and 30 degrees counterclockwise: 10 + 20 - 30 = 0.
**Example 2**

```
Input:  n = 3, a = [10,10,10]
Output: NO
```

Every choice gives a total of -30, -10, 10 or 30 degrees, none of which is a multiple of 360.
**Example 3**

```
Input:  n = 3, a = [120,120,120]
Output: YES
```

Rotating all three clockwise gives 360 degrees, a full turn, so the pointer is at zero again.

## Constraints

- `1 <= n <= 15`
- `1 <= a_i <= 180`

## Hints

<details><summary>Hint 1</summary>

Each rotation independently contributes plus or minus its angle to the total.

</details>

<details><summary>Hint 2</summary>

With n at most 15, there are at most 32768 possible combinations of directions.

</details>

<details><summary>Hint 3</summary>

Try every bitmask, compute the resulting total, and check if it is divisible by 360.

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
    // Try every bitmask over the n rotations, check divisibility by 360.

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
        // Try every bitmask over the n rotations, check divisibility by 360.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = [int(input()) for _ in range(n)]

    # Write your solution here.
    # Try every bitmask over the n rotations, check divisibility by 360.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
const a = [];
for (let i = 0; i < n; i++) a.push(parseInt(lines[idx++]));

// Write your solution here.
// Try every bitmask over the n rotations, check divisibility by 360.

```

## Sample test cases

**Test 1**

Input:

```
3
10
20
30
```

Expected output:

```
YES
```
**Test 2**

Input:

```
3
10
10
10
```

Expected output:

```
NO
```
**Test 3**

Input:

```
3
120
120
120
```

Expected output:

```
YES
```

