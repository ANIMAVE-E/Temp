# Array Sharpening

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: sorting, greedy, arrays · Category: Sorting And Searching

> Determine whether an array can be made to strictly rise to a peak and then strictly fall, using only decrease operations, with a greedy minimal value sweep from both ends.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1095b-array-sharpening  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1095b-array-sharpening

## Problem Statement

Given an array of non negative integers, an operation repeatedly chooses any strictly positive element and decreases it by 1, and may be applied any number of times to any elements. An array is called sharpened if there exists some position such that every element before it is strictly increasing up to that position, and every element from that position onward is strictly decreasing, with a purely increasing or purely decreasing array also counting as sharpened. Determine whether the given array can be made sharpened using some number of these decrease operations.

![Only decreasing elements is ever allowed, and the goal is to reach a shape that strictly rises to a single peak and then strictly falls.](../images/cf-1095b-array-sharpening/1786388086431-596689068.png)

*Only decreasing elements is ever allowed, and the goal is to reach a shape that strictly rises to a single peak and then strictly falls.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether an array can be made to strictly rise to a peak and then strictly fall, using only decrease operations. |
| Input | The array of non negative integers. |
| Output | Yes if the array can be made sharpened, No otherwise. |
| Constraints | The array length stays large enough that trying every possible way of decreasing elements directly is far too slow. |
| Requirements | Every operation can only decrease a strictly positive element by 1, never increase any element, and the peak position may be anywhere, including at either end. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy minimal value propagation, recognizing that since elements can only ever decrease, using the smallest workable value at each step, moving inward from either end, always preserves the most room for the rest of the sequence to keep climbing. |
| Difficulty | Intermediate |
| Tags | Math, Number Theory, Greedy |
| Interview Focus | Recognizing that decreasing only means the achievable strictly increasing prefix, and the achievable strictly decreasing suffix, can each be determined independently with a single greedy sweep, then combined by checking every possible peak position. |

---

## Understand the Problem

Since elements can only ever be decreased, never increased, building a strictly increasing run from the left means each position needs a final value strictly greater than the position before it, while staying at or below its own original value. Using the smallest value that still satisfies this requirement at each step leaves the most possible room for later positions to keep climbing, since any larger choice can only make things harder for what follows. The exact same reasoning, mirrored, applies to building a strictly decreasing run from the right. A peak position works whenever both of these greedy sweeps remain valid up through that position.

> **A Simple Way to Picture This**
> 
> Picture sliding a bar upward from the left, always allowing it to rise by just 1 more than the step before, and stopping the moment an element is too small to support that rise, and picture the same thing happening independently from the right, then checking any point where both sides successfully reach.

---

## Understand with Examples

### Example: array 2, 2

Keeping the first 2 as it is, and decreasing the second 2 down to 1, gives the array 2, 1, which is strictly decreasing from the very first position onward, a valid sharpened shape. So this array can be made sharpened.

![Reducing the second element from 2 to 1 turns the array 2, 2 into the strictly decreasing, and therefore sharpened, array 2, 1.](../images/cf-1095b-array-sharpening/1786388088904-343699666.png)

*Reducing the second element from 2 to 1 turns the array 2, 2 into the strictly decreasing, and therefore sharpened, array 2, 1.*

### Example: array 1, 2, 1, 2, 1

Sweeping from the left, the first 2 positions can reach values 0 and 1 successfully, but the third position, with an original value of only 1, cannot support the required value of 2, so the increasing sweep fails from there onward. Sweeping from the right gives the same kind of failure by symmetry. Since neither sweep ever reaches far enough to meet in the middle at a common valid peak, this array cannot be made sharpened no matter how it is decreased.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since elements can only decrease, a strictly increasing run needs each position to exceed the previous position's final value while staying within its own original value.  
>   
> Observation 2: using the smallest possible value at each step of this run always leaves the most room for future positions, since a smaller starting point can only help later comparisons.  
>   
> Observation 3: this greedy idea, tracking the smallest workable value while sweeping left to right, determines exactly how far a valid increasing run can extend.  
>   
> Observation 4: the mirrored version of the same idea, sweeping right to left, determines exactly how far a valid decreasing run can extend from the other side.  
>   
> Observation 5: the array can be made sharpened exactly when some position is reachable by both sweeps at once, serving as the peak.

![2 independent greedy sweeps, 1 from each end, together determine every position that could ever serve as a valid peak.](../images/cf-1095b-array-sharpening/1786388090669-525310800.png)

*2 independent greedy sweeps, 1 from each end, together determine every position that could ever serve as a valid peak.*

This turns the problem into 2 simple linear sweeps, each tracking a single running value, followed by 1 combined check across every position.

---

## Brute Force Solution

A brute force approach might try every possible peak position directly, and for each one, try every possible way of decreasing the elements on either side, checking whether the resulting array is genuinely sharpened.

### Step by step algorithm

- Try every possible peak position in the array.
- For the elements before the peak, try every possible combination of decreased values that could form a strictly increasing run.
- For the elements from the peak onward, try every possible combination of decreased values that could form a strictly decreasing run.
- Check whether any such combination, for any peak position, produces a genuinely sharpened array.
- Report success if any combination works, otherwise report failure.

![Trying every possible combination of decreased values directly repeats an enormous amount of work that 2 simple greedy sweeps can replace.](../images/cf-1095b-array-sharpening/1786388092355-814504800.png)

*Trying every possible combination of decreased values directly repeats an enormous amount of work that 2 simple greedy sweeps can replace.*

**python**

```python
def brute_force(a):
    from itertools import product
    n = len(a)

    def is_sharpened(arr):
        for k in range(len(arr)):
            ok = True
            for i in range(k):
                if not (arr[i] < arr[i + 1]):
                    ok = False
                    break
            if ok:
                for i in range(k, len(arr) - 1):
                    if not (arr[i] > arr[i + 1]):
                        ok = False
                        break
            if ok:
                return True
        return False

    for combo in product(*[range(v + 1) for v in a]):
        if is_sharpened(list(combo)):
            return True

    return False
```

**java**

```java
static boolean bruteForce(int[] a) {
    // Try every possible combination of decreased values directly,
    // checking whether the result is genuinely sharpened.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(vector<int>& a) {
    // Try every possible combination of decreased values directly,
    // checking whether the result is genuinely sharpened.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

### Why the code is written this way

- Every possible combination of decreased values is explored directly, guaranteeing correctness by exhaustive search.
- The sharpened check mirrors the problem's own definition exactly.
- This approach works correctly on tiny arrays with small values, but the number of combinations grows explosively, far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Trying every possible way of decreasing every element means the number of combinations grows explosively with both the array length and the size of the original values, which becomes completely impractical once either approaches the actual problem's guaranteed scale.

> **Time and Space Complexity**
> 
> Time: grows explosively with the product of every element's possible decreased values.  
> Space: proportional to the array length for each combination checked.

This motivates replacing the combinatorial search with 2 simple greedy sweeps, each determining how far a valid run can extend from 1 side.

---

## Optimize the Solution

Sweep left to right, tracking the smallest workable value for a strictly increasing run, and separately sweep right to left doing the same for a strictly decreasing run, then check whether any single position is reachable by both sweeps at once.

![2 independent linear sweeps, each tracking a single running value, replace the entire combinatorial search.](../images/cf-1095b-array-sharpening/1786388094288-939220652.png)

*2 independent linear sweeps, each tracking a single running value, replace the entire combinatorial search.*

- Start a running value 1 below the smallest possible value, and sweep left to right.
- At each position, check whether the running value plus 1 does not exceed the original element there.
- If it fits, record this position as reachable, update the running value to that new value, and continue.
- If it does not fit, mark this position, and every position after it, as unreachable from the left.
- Repeat the mirrored process from right to left, then check whether any position is reachable from both directions at once.

---

## Optimized Solution

### Dry run for array 2, 2

Sweeping left to right, the running value starts 1 below the minimum, so position 0 can reach value 0, since the original value 2 easily supports it. Position 1 would need to reach value 1, and since its original value 2 also supports this, it succeeds too, reaching value 1. Sweeping right to left, position 1 can reach value 0, and position 0 would need to reach value 1, which its original value 2 also supports. Position 0 is reachable from the right sweep, and since it is also reachable from the left sweep, it works as a valid peak, confirming the array can be made sharpened.

### Why This Works

Since values can only ever decrease, using the smallest workable value at each step of a run, exactly 1 more than the step before, is always at least as good as using any larger workable value, because a smaller value only makes it easier for the very next step to also succeed. This means the greedy sweep, tracking this minimal running value, correctly identifies the furthest a valid increasing or decreasing run can possibly extend from either end, and checking for any position reachable from both directions at once correctly identifies every valid peak.

![Trying to reach exactly 1 more than the previous step, and no more, is what makes both sweeps as far reaching as possible.](../images/cf-1095b-array-sharpening/1786388095970-194856403.png)

*Trying to reach exactly 1 more than the previous step, and no more, is what makes both sweeps as far reaching as possible.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    left_ok = [False] * n
    prev = -1
    for i in range(n):
        if prev + 1 <= a[i]:
            left_ok[i] = True
            prev += 1
        else:
            break

    right_ok = [False] * n
    prev = -1
    for i in range(n - 1, -1, -1):
        if prev + 1 <= a[i]:
            right_ok[i] = True
            prev += 1
        else:
            break

    return any(left_ok[i] and right_ok[i] for i in range(n))
```

**java**

```java
static boolean solve(int[] a) {
    int n = a.length;
    boolean[] leftOk = new boolean[n];
    int prev = -1;
    for (int i = 0; i < n; i++) {
        if (prev + 1 <= a[i]) {
            leftOk[i] = true;
            prev++;
        } else {
            break;
        }
    }

    boolean[] rightOk = new boolean[n];
    prev = -1;
    for (int i = n - 1; i >= 0; i--) {
        if (prev + 1 <= a[i]) {
            rightOk[i] = true;
            prev++;
        } else {
            break;
        }
    }

    for (int i = 0; i < n; i++) {
        if (leftOk[i] && rightOk[i]) return true;
    }
    return false;
}
```

**cpp**

```cpp
bool solve(vector<int>& a) {
    int n = a.size();
    vector<bool> leftOk(n, false);
    int prev = -1;
    for (int i = 0; i < n; i++) {
        if (prev + 1 <= a[i]) {
            leftOk[i] = true;
            prev++;
        } else {
            break;
        }
    }

    vector<bool> rightOk(n, false);
    prev = -1;
    for (int i = n - 1; i >= 0; i--) {
        if (prev + 1 <= a[i]) {
            rightOk[i] = true;
            prev++;
        } else {
            break;
        }
    }

    for (int i = 0; i < n; i++) {
        if (leftOk[i] && rightOk[i]) return true;
    }
    return false;
}
```

---

## Further Optimization (If Possible)

Since each sweep examines every element exactly once, using only a constant amount of work per element, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every element must be examined at least once by each sweep, which is already achieved in 2 linear passes, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every decreased combination) | Grows explosively with array length and value size | Proportional to the array length per combination | Correct on tiny cases only, completely impractical at the actual problem's scale. |
| Greedy minimal value propagation from both ends | O(array length) | O(array length) for the reachability arrays | The expected and correct approach, directly exploiting the decrease only structure. |

---

## Key Takeaways

The core idea is that since elements can only decrease, using the smallest workable value at each step of a run always preserves the most room for what follows, letting 2 independent greedy sweeps determine exactly which positions could serve as a valid peak.

### Common Mistakes

- Forgetting that values can only decrease, and mistakenly allowing an increase somewhere in the reasoning.
- Using the original array value directly instead of the running minimal value when checking whether a step can extend.
- Forgetting that a purely increasing or purely decreasing array is itself already considered sharpened.
- Checking only the array's original shape instead of considering that decreases can still make an unsharpened looking array valid.

### Edge Cases

| Case | Detail |
|---|---|
| A single element array | Correctly always sharpened, needing no operations at all. |
| An array containing a 0 | Correctly handled, since a 0 can only ever support a value of 0 itself, potentially blocking a sweep from continuing. |
| An already strictly increasing or strictly decreasing array | Correctly identified as sharpened immediately, with the peak at either end. |
| An array where every element is identical | Correctly requires actual decreases to succeed, unless the array has only 1 element. |

### Interview Tips

This problem rewards recognizing that an operation restricted to only 1 direction, decreasing, strongly suggests a greedy strategy that always chooses the smallest workable option to preserve future flexibility. Clearly explaining why the minimal running value sweep never loses correctness compared to any other valid choice demonstrates confident greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if increases were also allowed instead of only decreases, think about how the greedy minimal value strategy would no longer apply, since values could always be raised to fit any requirement.  
>   
> If they say what if you needed to report the actual peak position and 1 valid final array, think about how the greedy sweeps already construct that array directly as they run.  
>   
> If they say can you prove the greedy minimal choice is always optimal, think about how any larger choice at a given step can never make a later step easier, only harder or the same.

### Interview Follow up Questions

- How would this approach change if increases were also allowed alongside decreases?
- Can you modify this approach to also output 1 explicit sharpened array achieving the answer?
- What would change if the array needed to be strictly sharpened with no purely monotonic array allowed?
- How would you prove that the greedy minimal value choice at each step is always at least as good as any other valid choice?

### Pattern Connections

- Greedy minimal value propagation, a pattern that recurs whenever an operation is restricted to only 1 direction and future flexibility needs to be preserved.
- 2 sided sweep combination, a widely useful technique for problems involving a single peak or turning point.
- Recognizing when the smallest valid choice is always safe, a valuable general greedy proof technique.

> **Complexity Summary**
> 
> The greedy minimal value propagation approach runs in O(array length) time, from 2 independent linear sweeps, using O(array length) space for the reachability arrays.

---

## Final Summary

- Pattern: greedy minimal value propagation from both ends of the array.
- Core Idea: since values can only decrease, using the smallest workable value at each step always preserves the most room for the rest of the run.
- Time: O(array length), from 2 independent linear sweeps.
- Space: O(array length), for the left and right reachability arrays.
- Most Important Observation: a smaller value used at any step can never make a later step harder to satisfy.
- Interview Difficulty: intermediate, since recognizing the greedy minimal value strategy takes real insight.
- One line memory trick: sweep from both ends using the smallest value that still fits, and check where they can meet.

---

# Practice in the code editor

## Problem

You are given an array a_1, ..., a_n of n non-negative integers.

Call it sharpened if and only if there exists an integer 1  a_{k+1} > ... > a_n. In particular, any strictly increasing or strictly decreasing array is sharpened. For example:
- the arrays [4], [0, 1], [12, 10, 8] and [3, 11, 15, 9, 7, 4] are sharpened;
- the arrays [2, 8, 2, 8, 6, 5], [0, 1, 1, 0] and [2, 5, 6, 9, 8, 8] are not sharpened.

You can do the following operation as many times as you want: choose any strictly positive element of the array and decrease it by one. Formally, choose any i (1  0 and assign a_i := a_i - 1.

Tell whether it is possible to make the array sharpened using some number (possibly zero) of these operations. The original problem contains several test cases; this version contains a single array.

Input format: The first line contains n. The second line contains n integers a_1, a_2, ..., a_n.

Output format: Print YES if the array can be made sharpened, otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 2, a = [2,2]
Output: YES
```

Decrease the first element to get [1,2], which is strictly increasing and therefore sharpened.
**Example 2**

```
Input:  n = 5, a = [1,2,1,2,1]
Output: NO
```

The values can only go down, and no way of decreasing them produces a single strict peak, so the answer is NO.
**Example 3**

```
Input:  n = 4, a = [0,1,1,0]
Output: NO
```

To be sharpened, the middle two elements would have to differ while both being at least 1 and at most 1. That is impossible, so the answer is NO.

## Constraints

- `1 <= n <= 3 * 10^5`
- `0 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Since values only ever decrease, use the smallest workable value at each step of a run.

</details>

<details><summary>Hint 2</summary>

Sweep left to right tracking how far a valid increasing run can reach.

</details>

<details><summary>Hint 3</summary>

Sweep right to left tracking how far a valid decreasing run can reach, then look for overlap.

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
    for (auto &v : a) cin >> v;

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2
2 2
```

Expected output:

```
YES
```

