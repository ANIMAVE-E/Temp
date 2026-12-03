# Longest Turbulent Subarray

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: kadane-s-algorithm · Category: Kadane S Algorithm

> Brute force to optimized: validating every candidate window's alternation directly versus dual Kadane's-style streaks, one per direction.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-turbulent-subarray  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-turbulent-subarray

## 1. Problem Statement

Given an integer array **arr**, return the length of the longest TURBULENT subarray: a contiguous subarray where the comparison between every pair of adjacent elements strictly alternates between "greater than" and "less than" (never staying the same direction twice in a row, and never equal).

![](../images/longest-turbulent-subarray/1785010996041-531083689.png)

*Track two running streaks in parallel: one ending on an "up" step, one ending on a "down" step*

| Aspect | Detail |
|---|---|
| Input | An integer array arr |
| Output | The length of the longest contiguous subarray whose adjacent comparisons strictly alternate between increasing and decreasing |
| Goal | Find this in a single linear pass, without checking every possible subarray individually |
| Constraints | 1 <= arr.length <= 4 * 10^4; 0 <= arr[i] <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the LONGEST contiguous run satisfying an alternating condition | Kadane's "extend or reset" recurrence, but needing to track TWO parallel streaks (one per direction) instead of one |
| Whether a step extends a streak depends on the DIRECTION of the previous step | Track "streak ending on an up-step" and "streak ending on a down-step" separately, since only one of them can ever be extended by a given new comparison |
| Equal adjacent elements break turbulence entirely | Both streaks reset to 1 whenever two adjacent elements are equal |

---

## 3. Understand the Problem

Given an integer array arr, find the length of the longest contiguous subarray where every adjacent pair of elements alternates between strictly increasing and strictly decreasing.

> **Analogy: The Longest Unbroken Zigzag Walk**
> 
> Like walking along a path with varying elevation and tracking the longest unbroken zigzag: up, then down, then up, then down, with no two consecutive steps going the same direction and no flat steps allowed at all. Since each step can only continue a zigzag if it goes the OPPOSITE direction of the step before it, tracking "longest zigzag ending here, going up" and "longest zigzag ending here, going down" separately captures both possibilities cleanly.

![](../images/longest-turbulent-subarray/1785010997873-707893909.png)

*An up-step can only extend a streak that just went down, and vice versa; equal steps reset both*

---

## 4. Understand with Examples

### Example: arr = [9,4,2,10,7,8,8,1,9]

| Step | Result | Why |
|---|---|---|
| The subarray [4,2,10,7,8] (indices 1-5) alternates down, up, down, up | Streak length 5 | Every adjacent comparison strictly alternates direction across this entire stretch |
| Answer | 5 | The subarray [4,2,10,7,8] achieves the longest strictly alternating run |

### Example: arr = [4,8,12,16]

| Step | Result | Why |
|---|---|---|
| Every step goes strictly upward: 4<8<12<16, never alternating | Longest turbulent run: 2 | Any 2 adjacent elements trivially alternate (there's only one comparison to make), but a 3rd element continuing upward breaks the alternation |
| Answer | 2 | No 3 consecutive elements here ever alternate direction |

### Edge case: arr has only one element

A single element has no adjacent pairs to compare at all, so it is trivially turbulent (vacuously), giving an answer of 1.

---

## 5. How Should We Think?

Before checking every possible subarray's alternation directly, notice that whether a new step extends a turbulent streak depends entirely on whether the PREVIOUS step went the opposite direction.

> 💡 **Building the Intuition**
> 
> Observation 1: A new "up" step (arr[i] > arr[i-1]) can only ever extend a turbulent streak whose last step was "down" (since two ups in a row breaks alternation); similarly, a new "down" step can only extend a streak whose last step was "up".  
>   
> Observation 2: This means two parallel running values are needed: up (length of the turbulent streak ending here, with its last step being an increase) and down (length ending here, with its last step being a decrease).  
>   
> Observation 3: At each new comparison, exactly one of the two streaks gets extended (using the OTHER streak's previous value, plus 1), while the other resets to 1, since it can no longer be validly continued.  
>   
> Observation 4: If two adjacent elements are equal, alternation is broken entirely, and BOTH streaks reset to 1.  
>   
> Recognizing this as Kadane's "extend or reset" recurrence, doubled to track both possible directions in parallel, is what collapses an apparently expensive multi-directional check into a single linear pass.

This is Kadane's Algorithm generalized to track two mutually-exclusive running streaks simultaneously, since the direction of the very next needed step alternates with every extension.

---

## 6. Brute Force Solution

For every possible pair of starting and ending indices, check directly whether every adjacent comparison within that range alternates correctly.

### Step by step algorithm

- For every possible (start, end) pair, walk through every adjacent comparison within that range.
- A candidate window is valid only if no two adjacent elements are equal, and no two consecutive comparisons go the same direction.

**python**

```python
def max_turbulence_size(arr):
    n = len(arr)
    best = 1
    for start in range(n):
        for end in range(start, n):
            ok = True
            for i in range(start, end):
                if arr[i] == arr[i + 1]:
                    ok = False
                    break                                                    # equal adjacent elements can never be turbulent
                if i > start:
                    prev_increasing = arr[i] > arr[i - 1]
                    cur_increasing = arr[i + 1] > arr[i]
                    if prev_increasing == cur_increasing:
                        ok = False
                        break                                                # direction must alternate at every step
            if ok:
                best = max(best, end - start + 1)
    return best


if __name__ == "__main__":
    print(max_turbulence_size([9, 4, 2, 10, 7, 8, 8, 1, 9]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxTurbulenceSize(int[] arr) {
        int n = arr.length;
        int best = 1;
        for (int start = 0; start < n; start++) {
            for (int end = start; end < n; end++) {
                boolean ok = true;
                for (int i = start; i < end; i++) {
                    if (arr[i] == arr[i + 1]) { ok = false; break; }               // equal adjacent elements can never be turbulent
                    if (i > start) {
                        boolean prevIncreasing = arr[i] > arr[i - 1];
                        boolean curIncreasing = arr[i + 1] > arr[i];
                        if (prevIncreasing == curIncreasing) { ok = false; break; }  // direction must alternate at every step
                    }
                }
                if (ok) best = Math.max(best, end - start + 1);
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxTurbulenceSize(new int[]{9, 4, 2, 10, 7, 8, 8, 1, 9}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxTurbulenceSize(vector<int>& arr) {
    int n = (int)arr.size();
    int best = 1;
    for (int start = 0; start < n; start++) {
        for (int end = start; end < n; end++) {
            bool ok = true;
            for (int i = start; i < end; i++) {
                if (arr[i] == arr[i + 1]) { ok = false; break; }                 // equal adjacent elements can never be turbulent
                if (i > start) {
                    bool prevIncreasing = arr[i] > arr[i - 1];
                    bool curIncreasing = arr[i + 1] > arr[i];
                    if (prevIncreasing == curIncreasing) { ok = false; break; }    // direction must alternate at every step
                }
            }
            if (ok) best = max(best, end - start + 1);
        }
    }
    return best;
}

int main() {
    vector<int> arr = {9, 4, 2, 10, 7, 8, 8, 1, 9};
    cout << maxTurbulenceSize(arr) << endl;
    return 0;
}
```

### Why the code is written this way

- Every (start, end) pair is tried explicitly, since this brute force does not yet share work between overlapping candidate windows.
- Both the equality check and the direction-alternation check are performed for every adjacent pair within a candidate window, since either violation invalidates the whole window.
- best is updated only for windows that pass both checks entirely.

---

## 7. Analyze the Brute Force

Every possible subarray is checked directly for full alternation, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n cubed) in the worst case, since there are O(n squared) candidate windows, each requiring up to O(n) work to validate.  
> **Space:** O(1) extra.

**Limitation:** re-validating every adjacent comparison from scratch for every candidate window ignores that whether a given comparison extends a turbulent streak depends only on the single comparison right before it, exactly like Kadane's Algorithm.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force re-validates every candidate window from scratch. Instead, maintain two running streak lengths simultaneously: up (ending on an increasing step) and down (ending on a decreasing step). At each new comparison, exactly one of these extends from the OTHER's previous value (since alternation requires switching direction), while the other resets to 1. On an equal comparison, both reset to 1. Track the maximum of both streaks throughout a single linear pass.

Maintain up and down, both initialized to 1. At each position i (from the second element onward), if arr[i] > arr[i-1], set up = down + 1 and down = 1; if arr[i] < arr[i-1], set down = up + 1 and up = 1; if equal, reset both to 1. Track best as the maximum of up and down seen throughout.

---

## 9. Optimized Solution

Track two running streaks in parallel, swapping which one extends based on the direction of each new comparison.

### Dry run for arr = [9,4,2,10,7,8,8,1,9]

| i | arr[i] | vs arr[i-1] | up | down | best |
|---|---|---|---|---|---|
| 0 | 9 | (initial) | 1 | 1 | 1 |
| 1 | 4 | 9 > 4, down | 1 | 2 | 2 |
| 2 | 2 | 4 > 2, down | 1 | 2 | 2 |
| 3 | 10 | 2 < 10, up | 3 | 1 | 3 |
| 4 | 7 | 10 > 7, down | 1 | 4 | 4 |
| 5 | 8 | 7 < 8, up | 5 | 1 | 5 |
| 6 | 8 | 8 == 8, equal | 1 | 1 | 5 |
| 7 | 1 | 8 > 1, down | 1 | 2 | 5 |
| 8 | 9 | 1 < 9, up | 3 | 1 | 5 |

**python**

```python
def max_turbulence_size(arr):
    up = 1                                                                  # length of turbulent streak ending here, with the LAST step increasing
    down = 1                                                                # length of turbulent streak ending here, with the LAST step decreasing
    best = 1
    for i in range(1, len(arr)):
        if arr[i] > arr[i - 1]:
            up = down + 1                                                  # this increasing step can only extend a streak that just went DOWN
            down = 1
        elif arr[i] < arr[i - 1]:
            down = up + 1                                                  # this decreasing step can only extend a streak that just went UP
            up = 1
        else:
            up = 1                                                         # equal elements break both streaks completely
            down = 1
        best = max(best, up, down)
    return best


if __name__ == "__main__":
    print(max_turbulence_size([9, 4, 2, 10, 7, 8, 8, 1, 9]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxTurbulenceSize(int[] arr) {
        int up = 1;                                                               // length of turbulent streak ending here, with the LAST step increasing
        int down = 1;                                                             // length of turbulent streak ending here, with the LAST step decreasing
        int best = 1;
        for (int i = 1; i < arr.length; i++) {
            if (arr[i] > arr[i - 1]) {
                up = down + 1;                                                     // this increasing step can only extend a streak that just went DOWN
                down = 1;
            } else if (arr[i] < arr[i - 1]) {
                down = up + 1;                                                     // this decreasing step can only extend a streak that just went UP
                up = 1;
            } else {
                up = 1;                                                            // equal elements break both streaks completely
                down = 1;
            }
            best = Math.max(best, Math.max(up, down));
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxTurbulenceSize(new int[]{9, 4, 2, 10, 7, 8, 8, 1, 9}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxTurbulenceSize(vector<int>& arr) {
    int up = 1;                                                                 // length of turbulent streak ending here, with the LAST step increasing
    int down = 1;                                                               // length of turbulent streak ending here, with the LAST step decreasing
    int best = 1;
    for (int i = 1; i < (int)arr.size(); i++) {
        if (arr[i] > arr[i - 1]) {
            up = down + 1;                                                       // this increasing step can only extend a streak that just went DOWN
            down = 1;
        } else if (arr[i] < arr[i - 1]) {
            down = up + 1;                                                       // this decreasing step can only extend a streak that just went UP
            up = 1;
        } else {
            up = 1;                                                              // equal elements break both streaks completely
            down = 1;
        }
        best = max(best, max(up, down));
    }
    return best;
}

int main() {
    vector<int> arr = {9, 4, 2, 10, 7, 8, 8, 1, 9};
    cout << maxTurbulenceSize(arr) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with O(1) work per element.  
> **Space:** O(1) extra.

### Why This Works

An increasing step can only validly continue a turbulent streak whose most recent step was decreasing (never one that was also increasing), so up is correctly computed from down's PREVIOUS value plus 1; the symmetric argument holds for down being computed from up's previous value. Since the two streaks are mutually exclusive by construction (a streak's last step is either up or down, never both), tracking them in parallel and taking their maximum at every position covers every possible turbulent subarray.

| Case | What happens |
|---|---|
| arr[i] > arr[i-1] (an up-step) | up extends from down's previous value (up = down + 1); down resets to 1 |
| arr[i] < arr[i-1] (a down-step) | down extends from up's previous value (down = up + 1); up resets to 1 |
| arr[i] == arr[i-1] | Both up and down reset to 1, since equal elements break turbulence entirely |

### Code walkthrough

- up and down are both initialized to 1, since a single element is trivially a turbulent subarray of length 1.
- Exactly one of up/down is ever extended per iteration; the other is always reset, since a streak's direction cannot repeat twice in a row by definition.
- best is updated every iteration by comparing against both up and down, since the true longest turbulent subarray could end with either direction.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (validate every candidate window) | O(n cubed) | O(1) extra | Every candidate window independently re-validates every adjacent comparison inside it |
| Optimized (dual Kadane's-style streaks) | O(n) | O(1) extra | Two running streaks (up and down) are carried forward together across a single pass |

---

## 11. Key Takeaways

This problem generalizes Kadane's "extend or reset" recurrence to two mutually-exclusive parallel streaks, since alternation means each new step's validity depends on the OPPOSITE-direction streak's previous length, not its own.

### Common mistakes

- Tracking only a single running streak, missing that an "up" step and a "down" step require entirely separate state to track correctly.
- Extending up from up's own previous value (or down from down's own) instead of swapping, which would incorrectly allow two same-direction steps in a row.
- Forgetting the equal-elements case, which must reset BOTH streaks to 1, not just skip the comparison.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| arr has only 1 element | The answer is always 1 |
| arr is entirely non-decreasing or non-increasing (monotonic) | The answer is 2 if any single valid comparison exists, or 1 if all elements are equal |
| arr strictly alternates for its entire length | The answer is arr.length, the entire array |

### Interview tips

- Explicitly explain why up must be computed from down's PREVIOUS value (and vice versa), since this cross-referencing is the one subtle detail that most easily gets mixed up when first deriving the recurrence.

> **If The Interviewer Says This, Think This**
> 
> "Longest run where a comparison must strictly ALTERNATE direction" points toward tracking two parallel Kadane's-style streaks, one per direction, each extending from the OTHER's previous value.

### Interview Follow-up Questions

- How would you also report the actual turbulent subarray, not just its length? Track a tentative start index for each streak, resetting it whenever that streak resets, and record the (start, end) pair whenever best is updated.
- How would this generalize to requiring a specific PERIOD of alternation (e.g., up-up-down-up-up-down repeating)? A more general state machine tracking "position within the required pattern" would replace the simple two-streak approach.
- What if equal adjacent elements were allowed to count as "either direction"? The reset-to-1 behavior on equality would need to change to something more permissive, likely requiring careful case analysis to avoid double-counting.

### Pattern Connections

- A dual-streak generalization of Kadane's Algorithm / Longest Continuous Increasing Subsequence, tracking two mutually-exclusive running values instead of one, in the same broad "extend or reset" family.

> **Complexity Summary**
> 
> Brute force: O(n cubed) time, O(1) space.  
> Optimized (dual Kadane's-style streaks): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Dual Kadane's-style streak tracking: one running value for streaks ending on an "up" step, one for "down"
- **Core Idea:** An up-step can only extend a streak that just went down, and vice versa; equal elements reset both streaks
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Because direction must strictly alternate, each streak can only ever be extended using the OTHER direction's previous length
- **Interview Difficulty:** Medium
- **One-line memory trick:** up = down + 1 on an increase, down = up + 1 on a decrease, both reset to 1 on equal

---

# Practice in the code editor

## Problem

Given an integer array arr, return the length of a maximum size turbulent subarray of arr.

A subarray is turbulent if the comparison sign flips between each adjacent pair of elements in the subarray.

More formally, a subarray [arr[i], arr[i + 1], ..., arr[j]] of arr is said to be turbulent if and only if:
- For i  arr[k + 1] when k is odd, and
- arr[k]  arr[k + 1] when k is even, and
- arr[k] < arr[k + 1] when k is odd.

Two equal neighbours are never turbulent, because the comparison must be strictly greater or strictly less. A single element is a turbulent subarray of length 1, so the answer is at least 1.

Input format: The first line contains n, the length of arr. The second line contains the n integers of arr separated by spaces.

Output format: Print a single integer, the length of the longest turbulent subarray.

## Examples

**Example 1**

```
Input:  arr = [9,4,2,10,7,8,8,1,9]
Output: 5
```

arr[1] > arr[2]  arr[4]  2  7 < 8, so the subarray [4,2,10,7,8] of length 5 is turbulent.
**Example 2**

```
Input:  arr = [4,8,12,16]
Output: 2
```

The array only increases, so the sign never flips. Any two neighbours, such as [4,8], form a turbulent subarray of length 2.
**Example 3**

```
Input:  arr = [100]
Output: 1
```

A single element is a turbulent subarray of length 1.

## Constraints

- `1 <= arr.length <= 4 * 10^4`
- `0 <= arr[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

An increasing step can only extend a turbulent streak whose last step was decreasing, and vice versa.

</details>

<details><summary>Hint 2</summary>

Track two running streak lengths in parallel: up (ending on an increase) and down (ending on a decrease).

</details>

<details><summary>Hint 3</summary>

At each step, one streak extends from the OTHER's previous value plus 1, while the other resets to 1; equal adjacent elements reset both to 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> arr(n);
    for (int i = 0; i < n; i++) cin >> arr[i];

    // Write your solution here.
    // Print the length of the longest turbulent (strictly alternating
    // up/down) contiguous subarray of arr.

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
        int[] arr = new int[n];
        for (int i = 0; i < n; i++) arr[i] = sc.nextInt();

        // Write your solution here.
        // Print the length of the longest turbulent (strictly alternating
        // up/down) contiguous subarray of arr.
    }
}

```

**python**

```python
def main():
    n = int(input())
    arr = list(map(int, input().split()))

    # Write your solution here.
    # Print the length of the longest turbulent (strictly alternating
    # up/down) contiguous subarray of arr.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const arr = data[1].split(' ').map(Number);

// Write your solution here.
// Print the length of the longest turbulent (strictly alternating
// up/down) contiguous subarray of arr.

```

## Sample test cases

**Test 1**

Input:

```
9
9 4 2 10 7 8 8 1 9
```

Expected output:

```
5
```
**Test 2**

Input:

```
4
4 8 12 16
```

Expected output:

```
2
```
**Test 3**

Input:

```
1
100
```

Expected output:

```
1
```

