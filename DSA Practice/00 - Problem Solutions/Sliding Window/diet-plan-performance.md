# Diet Plan Performance

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: re-summing every fixed-size window versus sliding one running sum forward, scoring each window instantly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/diet-plan-performance  
Code editor: https://algorithmxlr8.io/solve-dsa/diet-plan-performance

## 1. Problem Statement

A diet performance system tracks calories from day to day. For every consecutive sequence of **k** days, if the total calories consumed is less than **lower**, one point is lost; if it exceeds **upper**, one point is gained; otherwise, no points change. Given the array **calories** and integers k, lower, and upper, return the total points scored.

![](../images/diet-plan-performance/1785004829608-319043567.png)

*Slide a window of size k across calories, scoring each window against lower and upper*

| Aspect | Detail |
|---|---|
| Input | An array calories, and integers k (window size), lower, and upper (the scoring thresholds) |
| Output | The total points scored across every consecutive k-day window |
| Goal | Score every window efficiently, without re-summing each one from scratch |
| Constraints | 1 <= k <= calories.length <= 10^5; 0 <= calories[i] <= 20000; 0 <= lower <= upper |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every window is a FIXED size, k days | A fixed-size sliding window, the same shape as Maximum Average Subarray I |
| Every window shares most of its days with its neighbor | Update the running sum incrementally instead of re-summing each window |
| Each window independently contributes -1, 0, or +1 to a running total | Score each window immediately once its sum is known, rather than storing every sum |

---

## 3. Understand the Problem

For every consecutive sequence of k days, if the total calories are below lower, lose a point; if above upper, gain a point; otherwise, nothing changes. Return the total points across every such window.

> **Analogy: A Weekly Fitness Tracker Scoring Every Rolling Week**
> 
> Like a fitness app that checks your total calories over every rolling k-day period, docking a point if you ate too little and awarding one if you ate too much, tallying the result across the whole tracked period.

![](../images/diet-plan-performance/1785004831504-523371293.png)

*Score each rolling k-day window against the lower and upper thresholds*

---

## 4. Understand with Examples

### Example: calories = [1,2,3,4,5], k = 1, lower = 3, upper = 3

With a window size of 1, each single day is compared directly to the thresholds: day values 1 and 2 are below lower (losing a point each), day value 3 matches exactly (no change), and day values 4 and 5 are above upper (gaining a point each). The gains and losses exactly cancel out, giving a total of 0.

### Example: calories = [3,2], k = 2, lower = 0, upper = 1

| Step | Result | Why |
|---|---|---|
| The only window, [3,2], sums to 5 | above upper (1) | A sum of 5 exceeds the upper threshold of 1, gaining a point |
| Answer | 1 | Only one window exists, and it gains exactly one point |

### Edge case: every window sum lands exactly between lower and upper

When a window's sum is neither below lower nor above upper, it contributes nothing at all to the total, neither a gain nor a loss.

---

## 5. How Should We Think?

Before re-summing every k-day window from scratch, notice this is the same fixed-size sliding window shape as Maximum Average Subarray I, just with a scoring rule applied to each window's sum instead of tracking a maximum.

> 💡 **Building the Intuition**
> 
> Observation 1: Every window is exactly k days long, sliding one day at a time, the same shape as any fixed-size sliding window problem.  
>   
> Observation 2: A window sliding forward by one day loses its leftmost day and gains one new rightmost day; the running sum can be updated with one subtraction and one addition instead of a full re-sum.  
>   
> Observation 3: The moment a window's sum is known (once the window has reached its full size of k days), immediately compare it against lower and upper, adjusting the running point total accordingly.  
>   
> Observation 4: There is no need to store every window's sum; each one only needs to be scored once, the instant it becomes available.  
>   
> This is the same "drop the oldest, add the newest" running sum used in every fixed-size sliding window problem, with an immediate scoring step layered on top of each fully-formed window.

Recognizing the fixed-size sliding window shape here, and simply adding a scoring decision at each step, is the entire optimization.

---

## 6. Brute Force Solution

For every possible k-day window, sum its calories directly, and score it against lower and upper.

### Step by step algorithm

- Loop over every valid starting day for a k-day window.
- For each window, sum all k days directly, then adjust the running point total based on whether that sum is below lower, above upper, or neither.

**python**

```python
def diet_plan_performance(calories, k, lower, upper):
    n = len(calories)
    points = 0
    for start in range(n - k + 1):
        window_sum = sum(calories[start:start + k])                     # re-add every element of this window from scratch
        if window_sum < lower:
            points -= 1
        elif window_sum > upper:
            points += 1
    return points


if __name__ == "__main__":
    print(diet_plan_performance([1, 2, 3, 4, 5], 1, 3, 3))
```

**java**

```java
import java.util.*;

public class Main {
    int dietPlanPerformance(int[] calories, int k, int lower, int upper) {
        int n = calories.length;
        int points = 0;
        for (int start = 0; start <= n - k; start++) {
            int windowSum = 0;
            for (int i = start; i < start + k; i++) {
                windowSum += calories[i];                                         // re-add every element of this window from scratch
            }
            if (windowSum < lower) points--;
            else if (windowSum > upper) points++;
        }
        return points;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.dietPlanPerformance(new int[]{1, 2, 3, 4, 5}, 1, 3, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int dietPlanPerformance(vector<int>& calories, int k, int lower, int upper) {
    int n = (int)calories.size();
    int points = 0;
    for (int start = 0; start <= n - k; start++) {
        int windowSum = 0;
        for (int i = start; i < start + k; i++) {
            windowSum += calories[i];                                           // re-add every element of this window from scratch
        }
        if (windowSum < lower) points--;
        else if (windowSum > upper) points++;
    }
    return points;
}

int main() {
    vector<int> calories = {1, 2, 3, 4, 5};
    cout << dietPlanPerformance(calories, 1, 3, 3) << endl;
    return 0;
}
```

### Why the code is written this way

- Each window's sum is computed fully within its own inner loop, keeping the scoring logic simple and directly tied to a freshly-computed sum.
- The scoring uses an if/else-if structure, since a window can only ever be below lower, above upper, or neither, never more than one of these at once.
- points accumulates across all windows in a single running total, exactly as the problem asks for the SUM of points across every window.

---

## 7. Analyze the Brute Force

Every window's true sum is computed directly, so every window is scored correctly.

> **Time and Space Complexity**
> 
> **Time:** O(n * k), since each of the roughly n windows re-sums k elements.  
> **Space:** O(1) extra.

**Limitation:** re-summing k elements for every one of the roughly n windows repeats almost all of the same additions across neighboring windows, since they share k-1 elements.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force redoes nearly identical work for every window, since sliding forward by one day only changes two elements: the one leaving on the left and the one entering on the right. Instead of re-summing all k elements every time, maintain a running sum updated incrementally, scoring each window the instant it reaches its full size. This turns O(n * k) work into O(n) work overall.

Maintain a running sum. Grow it by adding each new day; once the window exceeds size k, subtract the day that is now leaving the window. The instant the window reaches its full size of k days, score it immediately against lower and upper.

---

## 9. Optimized Solution

Maintain a running window sum, scoring each fully-formed window the instant it is available.

### Dry run for calories = [3, 2], k = 2, lower = 0, upper = 1

| Step | Running sum | Scored? | Why |
|---|---|---|---|
| Add calories[0] = 3 | 3 | No | Window has only 1 day so far, not yet the full size of k=2 |
| Add calories[1] = 2 | 5 | Yes, +1 point | Window [3,2] now has its full k=2 days; sum 5 exceeds upper (1), gaining a point |

**python**

```python
def diet_plan_performance(calories, k, lower, upper):
    window_sum = 0
    points = 0
    for i, cal in enumerate(calories):
        window_sum += cal                                                # grow the window from the right
        if i >= k:
            window_sum -= calories[i - k]                                  # shrink from the left once the window exceeds size k
        if i >= k - 1:                                                     # only score once the window has reached its full size
            if window_sum < lower:
                points -= 1
            elif window_sum > upper:
                points += 1
    return points


if __name__ == "__main__":
    print(diet_plan_performance([3, 2], 2, 0, 1))
```

**java**

```java
import java.util.*;

public class Main {
    int dietPlanPerformance(int[] calories, int k, int lower, int upper) {
        int windowSum = 0;
        int points = 0;
        for (int i = 0; i < calories.length; i++) {
            windowSum += calories[i];                                            // grow the window from the right
            if (i >= k) windowSum -= calories[i - k];                              // shrink from the left once the window exceeds size k
            if (i >= k - 1) {                                                      // only score once the window has reached its full size
                if (windowSum < lower) points--;
                else if (windowSum > upper) points++;
            }
        }
        return points;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.dietPlanPerformance(new int[]{3, 2}, 2, 0, 1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int dietPlanPerformance(vector<int>& calories, int k, int lower, int upper) {
    int windowSum = 0;
    int points = 0;
    for (int i = 0; i < (int)calories.size(); i++) {
        windowSum += calories[i];                                              // grow the window from the right
        if (i >= k) windowSum -= calories[i - k];                                // shrink from the left once the window exceeds size k
        if (i >= k - 1) {                                                        // only score once the window has reached its full size
            if (windowSum < lower) points--;
            else if (windowSum > upper) points++;
        }
    }
    return points;
}

int main() {
    vector<int> calories = {3, 2};
    cout << dietPlanPerformance(calories, 2, 0, 1) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass.  
> **Space:** O(1) extra.

### Why This Works

Two consecutive k-day windows differ by exactly one day on each side, so the running sum can be updated with a single subtraction and addition, exactly like any fixed-size sliding window. Scoring happens the instant a window reaches its full size, since the problem only ever cares about each window's final sum, not any intermediate partial sum.

| Case | Scoring result |
|---|---|
| Window sum is below lower | Subtract 1 point |
| Window sum is above upper | Add 1 point |
| Window sum is between lower and upper (inclusive) | No change to the point total |

### Code walkthrough

- The running sum grows by adding the newest day and shrinks by subtracting the day that just fell outside the window, exactly once the window has grown past size k.
- The scoring check only runs once the window has reached its full size (guarded by an index check), never on a partially-formed window.
- The scoring logic itself is a direct three-way comparison against lower and upper, applied identically to every fully-formed window.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (re-sum every window) | O(n * k) | O(1) extra | Repeats almost all additions across overlapping neighboring windows |
| Optimized (sliding window sum) | O(n) | O(1) extra | A single pass; each new window's sum computed in O(1) from the previous one |

---

## 11. Key Takeaways

This problem is a direct application of the fixed-size sliding window sum pattern, with an immediate scoring decision layered on top of each fully-formed window.

### Common mistakes

- Scoring a window before it has actually reached its full size of k days, based on a partial sum.
- Using a plain if/if instead of if/else-if for the scoring, which would be harmless here since the conditions are mutually exclusive, but is worth being deliberate about.
- Forgetting that points accumulates ACROSS every window, not just reflecting the last window checked.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k equals the length of calories | There is only one window, the entire array, scored exactly once |
| lower equals upper | A window scores a point only if its sum is strictly above that single value, or loses one if strictly below it |

### Interview tips

- Explicitly connect this back to the basic fixed-size sliding window sum pattern, since the scoring logic is a simple addition layered on top of an already-familiar technique.

> **If The Interviewer Says This, Think This**
> 
> "Score every FIXED-size window of an array against some thresholds, and sum up the scores" points toward a fixed-size sliding window sum, with a scoring decision applied the instant each window is fully formed.

### Interview Follow-up Questions

- How would this change if the window size k could vary between different scoring periods within the same array? Each distinct k would need its own independent sliding window pass, since window size fundamentally changes which days are grouped together.
- What if scoring needed more than two thresholds, with different point values for different sum ranges? The three-way if/else-if could be extended to a lookup based on which range the sum falls into.
- How would you find the single BEST-scoring k-day window, rather than summing points across all of them? Track the best individual window sum seen, the same way Maximum Average Subarray I tracks a maximum, instead of accumulating a total.

### Pattern Connections

- Directly reuses the fixed-size sliding window sum technique from Maximum Average Subarray I, adding a scoring step on top of each window's sum.
- The "score each window the instant it is fully formed" idea reappears in Number of Sub-arrays of Size K and Average Greater than or Equal to Threshold, elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(n * k) time, O(1) space.  
> Optimized (sliding window sum): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size sliding window sum, with a scoring decision applied to each fully-formed window
- **Core Idea:** Update the running sum incrementally as the window slides, and score each window the instant it reaches its full size
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** This is the standard fixed-size sliding window sum pattern, with an immediate three-way scoring check layered on top of each window
- **Interview Difficulty:** Easy
- **One-line memory trick:** Slide the sum, score each full window the instant it forms

---

# Practice in the code editor

## Problem

A dieter consumes calories[i] calories on the i-th day.

Given an integer k, for every consecutive sequence of k days (calories[i], calories[i+1], ..., calories[i+k-1] for all 0  upper, they performed well on their diet and gain 1 point.
- Otherwise, they performed normally and there is no change in points.

Initially, the dieter has zero points. Return the total number of points the dieter has after dieting for calories.length days. Note that the total points can be negative.

Every window of k consecutive days is scored, and windows overlap, so a single day can take part in up to k windows.

Input format: the first line has four integers n, k, lower and upper, where n is the number of days. The second line has the n integers of calories separated by spaces.

Output format: print a single integer, the total points.

## Examples

**Example 1**

```
Input:  calories = [1,2,3,4,5], k = 1, lower = 3, upper = 3
Output: 0
```

With k = 1 each day is its own window. Days with 1 and 2 calories are below lower and lose a point each, day 3 is normal, and days with 4 and 5 calories are above upper and gain a point each. The total is -2 + 2 = 0.
**Example 2**

```
Input:  calories = [3,2], k = 2, lower = 0, upper = 1
Output: 1
```

There is a single window [3,2] with T = 5. Since 5 > upper = 1, the dieter gains 1 point.
**Example 3**

```
Input:  calories = [6,5,0,0], k = 2, lower = 1, upper = 5
Output: 0
```

The windows are [6,5] with T = 11 > 5 (gain 1), [5,0] with T = 5 (normal) and [0,0] with T = 0 < 1 (lose 1). The total is 0.

## Constraints

- `1 <= k <= calories.length <= 10^5`
- `0 <= calories[i] <= 20000`
- `0 <= lower <= upper`

## Hints

<details><summary>Hint 1</summary>

Maintain a running sum for a window of size k, updated the same way as any fixed-size sliding window.

</details>

<details><summary>Hint 2</summary>

The instant a window reaches its full size of k days, compare its sum against lower and upper.

</details>

<details><summary>Hint 3</summary>

Accumulate the point changes across every window into a single running total.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k, lower, upper;
    cin >> n >> k >> lower >> upper;
    vector<long long> calories(n);
    for (int i = 0; i < n; i++) cin >> calories[i];

    // Write your solution here.
    // Print the total points scored across every consecutive k-day window,
    // losing a point if a window's sum is below lower, gaining one if above
    // upper.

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
        int k = sc.nextInt();
        int lower = sc.nextInt();
        int upper = sc.nextInt();
        long[] calories = new long[n];
        for (int i = 0; i < n; i++) calories[i] = sc.nextLong();

        // Write your solution here.
        // Print the total points scored across every consecutive k-day window,
        // losing a point if a window's sum is below lower, gaining one if above
        // upper.
    }
}

```

**python**

```python
def main():
    n, k, lower, upper = map(int, input().split())
    calories = list(map(int, input().split()))

    # Write your solution here.
    # Print the total points scored across every consecutive k-day window,
    # losing a point if a window's sum is below lower, gaining one if above
    # upper.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k, lower, upper] = data[0].split(/\s+/).map(Number);
const calories = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the total points scored across every consecutive k-day window,
// losing a point if a window's sum is below lower, gaining one if above
// upper.

```

## Sample test cases

**Test 1**

Input:

```
5 1 3 3
1 2 3 4 5
```

Expected output:

```
0
```
**Test 2**

Input:

```
2 2 0 1
3 2
```

Expected output:

```
1
```
**Test 3**

Input:

```
4 2 1 5
6 5 0 0
```

Expected output:

```
0
```

