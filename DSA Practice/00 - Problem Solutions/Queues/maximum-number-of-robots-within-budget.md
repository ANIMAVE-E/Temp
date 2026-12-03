# Maximum Number of Robots Within Budget

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: queues · Category: Queues

> Brute force to optimized: restarting tracking for every start versus a sliding window combining a monotonic deque (max) with a running sum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-number-of-robots-within-budget  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-number-of-robots-within-budget

## 1. Problem Statement

You have n robots, with chargeTimes[i] and runningCosts[i] for each. Running a CONSECUTIVE group of k robots together costs max(chargeTimes in the group) + k * sum(runningCosts in the group). Return the MAXIMUM number of consecutive robots you can run together without the total cost exceeding budget.

![](../images/maximum-number-of-robots-within-budget/1785056022646-422271495.png)

*A sliding window, tracked by a monotonic deque (for the max charge time) plus a running sum (for total running cost), directly evaluates each window's cost*

| Aspect | Detail |
|---|---|
| Input | Arrays chargeTimes and runningCosts (same length n), and an integer budget |
| Output | The maximum size of a consecutive group whose total cost is within budget |
| Goal | Find this maximum size in a single linear pass |
| Constraints | 1 <= chargeTimes.length == runningCosts.length <= 5*10^4; 1 <= chargeTimes[i], runningCosts[i] <= 10^5; 1 <= budget <= 10^15 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A CONSECUTIVE group's cost depends on both a MAX (charge time) and a SUM (running cost) | A sliding window, needing FAST access to the window's current max (a monotonic deque) alongside a simple running sum |
| "Maximum size" of a valid consecutive group, with a budget constraint | A classic variable-size sliding window: expand while possible, shrink from the left whenever the constraint is violated |

---

## 3. Understand the Problem

The cost formula combines two different aggregate quantities over the SAME window: the MAXIMUM charge time (only one robot's charge time matters, whichever is largest) and the SUM of running costs (multiplied by how many robots are in the group, since they all run together for the same duration).

> **Analogy: Renting a Group of Machines With a Shared Setup Fee Plus Per-Machine Running Costs**
> 
> Imagine renting a consecutive group of machines for a job: there is ONE shared setup fee (determined by whichever machine in the group has the LONGEST setup time, since everyone must wait for it), plus each machine's own running cost, all multiplied by how many machines are running together (since they all run for the same duration). Finding the LARGEST group that still fits within a budget requires tracking both the group's current maximum setup time AND its total running cost as the group's membership changes.

![](../images/maximum-number-of-robots-within-budget/1785056024459-52159274.png)

*The window's cost (max charge + k times running sum) is checked after every expansion; exceeding budget triggers shrinking from the left*

---

## 4. Understand with Examples

### Example: chargeTimes = [3,6,1,3,4], runningCosts = [2,1,3,4,5], budget = 25

| Window | max charge | sum running | k | cost | Within budget? |
|---|---|---|---|---|---|
| [3,6,1] | 6 | 2+1+3=6 | 3 | 6+3*6=24 | Yes (24<=25) |
| [3,6,1,3] | 6 | 6+4=10 | 4 | 6+4*10=46 | No (46>25) |

> **Answer**
> 
> 3, the largest valid consecutive group size found

---

## 5. How Should We Think?

Before recomputing the max charge time and sum of running costs from scratch for every candidate window (expensive), notice that a sliding window, combined with a monotonic deque (for the max) and a running sum, can maintain BOTH quantities incrementally as the window expands and shrinks.

> 💡 **Building the Intuition**
> 
> Observation 1: The window's cost formula needs TWO different aggregates: the MAXIMUM charge time (best tracked with a monotonic decreasing deque, exactly as in Sliding Window Maximum) and the SUM of running costs (best tracked with a simple running total, adjusted by addition/subtraction as the window changes).  
>   
> Observation 2: As the window expands (right pointer moves), the new robot's charge time updates the monotonic deque (popping any now-dominated smaller charge times from the back), and its running cost is simply added to the running sum.  
>   
> Observation 3: After each expansion, the current window's cost (deque's front + k * running sum) is checked; if it exceeds budget, the window must shrink from the LEFT, removing the leftmost robot's running cost from the sum, and popping it from the deque's FRONT if it happened to be the current max.  
>   
> Observation 4: The best (largest) window size found throughout this single pass is the final answer, since the window is always exactly as large as currently possible at every point.

This is a variable-size sliding window technique, combining a monotonic deque (for the window's max charge time) with a running sum (for total running cost), shrinking from the left whenever the combined cost exceeds the budget.

---

## 6. Brute Force Solution

For each possible starting index, extend the window rightward one robot at a time, tracking the running max charge time and sum of running costs, stopping the moment the cost exceeds budget.

### Step by step algorithm

- For each starting index i, extend the window (index j from i onward), updating the running max charge time and sum of running costs.
- At each step, compute the current window's cost; if within budget, update the best size found; if not, stop extending from this starting point (any longer window would only cost more).

**python**

```python
def maximum_robots(charge_times, running_costs, budget):
    n = len(charge_times)
    best = 0
    for i in range(n):
        max_charge = 0
        sum_running = 0
        for j in range(i, n):                                              # extend the window one robot at a time
            max_charge = max(max_charge, charge_times[j])
            sum_running += running_costs[j]
            k = j - i + 1
            cost = max_charge + k * sum_running
            if cost <= budget:
                best = max(best, k)
            else:
                break                                                       # further extension only makes k (and thus cost) larger
    return best


if __name__ == "__main__":
    print(maximum_robots([3, 6, 1, 3, 4], [2, 1, 3, 4, 5], 25))
```

**java**

```java
import java.util.*;

public class Main {
    int maximumRobots(int[] chargeTimes, int[] runningCosts, long budget) {
        int n = chargeTimes.length;
        int best = 0;
        for (int i = 0; i < n; i++) {
            int maxCharge = 0;
            long sumRunning = 0;
            for (int j = i; j < n; j++) {                                            // extend the window one robot at a time
                maxCharge = Math.max(maxCharge, chargeTimes[j]);
                sumRunning += runningCosts[j];
                int k = j - i + 1;
                long cost = maxCharge + (long) k * sumRunning;
                if (cost <= budget) {
                    best = Math.max(best, k);
                } else {
                    break;                                                              // further extension only makes k (and thus cost) larger
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] chargeTimes = {3, 6, 1, 3, 4};
        int[] runningCosts = {2, 1, 3, 4, 5};
        System.out.println(solution.maximumRobots(chargeTimes, runningCosts, 25));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maximumRobots(vector<int>& chargeTimes, vector<int>& runningCosts, long long budget) {
    int n = chargeTimes.size();
    int best = 0;
    for (int i = 0; i < n; i++) {
        int maxCharge = 0;
        long long sumRunning = 0;
        for (int j = i; j < n; j++) {                                                // extend the window one robot at a time
            maxCharge = max(maxCharge, chargeTimes[j]);
            sumRunning += runningCosts[j];
            int k = j - i + 1;
            long long cost = maxCharge + (long long)k * sumRunning;
            if (cost <= budget) {
                best = max(best, k);
            } else {
                break;                                                                  // further extension only makes k (and thus cost) larger
            }
        }
    }
    return best;
}

int main() {
    vector<int> chargeTimes = {3, 6, 1, 3, 4};
    vector<int> runningCosts = {2, 1, 3, 4, 5};
    cout << maximumRobots(chargeTimes, runningCosts, 25) << endl;
    return 0;
}
```

### Why the code is written this way

- Tracking the running max and sum incrementally avoids rescanning the whole window at every extension step.
- Breaking out once the cost exceeds budget is a valid pruning, since the cost formula only ever grows (both the max charge time and k*sum can only increase or stay the same) as the window extends further.

---

## 7. Analyze the Brute Force

Correctly finds the largest valid consecutive group, since every possible starting point is directly checked, extending until the budget is exceeded.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case.  
> **Space:** O(1) extra.

**Limitation:** O(n^2) does not scale to the problem's constraints (up to 5*10^4 robots); a sliding window combining a monotonic deque and a running sum resolves the identical question in O(n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force restarts tracking from scratch for every starting point. Instead, maintain a single sliding window (never restarting), tracked by a monotonic decreasing deque (for the current max charge time) and a running sum (for total running cost). As the window expands, update both; whenever the cost exceeds budget, shrink the window from the left, adjusting the running sum and popping the deque's front if needed.

Maintain a maxDeque (decreasing), a left pointer, and a running sumRunning. For each right index: update the deque (pop dominated back entries, push right), add runningCosts[right] to sumRunning. While the current window's cost (charge times[maxDeque.front] + k * sumRunning) exceeds budget: shrink left (subtract runningCosts[left] from sumRunning, pop the deque's front if it equals left), incrementing left. Update the best size as k = right - left + 1.

---

## 9. Optimized Solution

Maintain a sliding window tracked by a monotonic deque (for max charge time) and a running sum (for total running cost), shrinking from the left whenever the cost exceeds budget.

### Dry run for chargeTimes = [11,12,19], runningCosts = [10,8,7], budget = 19

| right | maxDeque | sumRunning | k | cost | Action |
|---|---|---|---|---|---|
| 0 | [0] | 10 | 1 | 11+1*10=21 | Exceeds budget (21>19): shrink left to 1, popping deque front 0 |
| 0 (after shrink) | [] | 0 | 0 | - | Window now empty |
| 1 | [1] | 8 | 1 | 12+1*8=20 | Exceeds budget (20>19): shrink left to 2, popping deque front 1 |
| 2 | [2] | 7 | 1 | 19+1*7=26 | Exceeds budget (26>19): shrink left to 3, popping deque front 2 |

> **Final answer**
> 
> Every single-robot window already exceeds the budget, so the maximum valid group size is 0, matching the expected result.

**python**

```python
from collections import deque

def maximum_robots(charge_times, running_costs, budget):
    max_deque = deque()                                                    # DECREASING deque of indices: front is always the window's max charge time
    left = 0
    sum_running = 0
    best = 0
    for right in range(len(charge_times)):
        while max_deque and charge_times[max_deque[-1]] <= charge_times[right]:
            max_deque.pop()                                                # maintain decreasing order
        max_deque.append(right)
        sum_running += running_costs[right]

        k = right - left + 1
        while max_deque and charge_times[max_deque[0]] + k * sum_running > budget:
            if max_deque[0] == left:
                max_deque.popleft()                                        # the window's current max leaves as we shrink
            sum_running -= running_costs[left]
            left += 1
            k = right - left + 1

        best = max(best, k)
    return best


if __name__ == "__main__":
    print(maximum_robots([3, 6, 1, 3, 4], [2, 1, 3, 4, 5], 25))
```

**java**

```java
import java.util.*;

public class Main {
    int maximumRobots(int[] chargeTimes, int[] runningCosts, long budget) {
        Deque<Integer> maxDeque = new ArrayDeque<>();                                // DECREASING deque of indices: front is always the window's max charge time
        int left = 0;
        long sumRunning = 0;
        int best = 0;
        for (int right = 0; right < chargeTimes.length; right++) {
            while (!maxDeque.isEmpty() && chargeTimes[maxDeque.peekLast()] <= chargeTimes[right]) {
                maxDeque.pollLast();                                                    // maintain decreasing order
            }
            maxDeque.addLast(right);
            sumRunning += runningCosts[right];

            int k = right - left + 1;
            while (!maxDeque.isEmpty() && chargeTimes[maxDeque.peekFirst()] + (long) k * sumRunning > budget) {
                if (maxDeque.peekFirst() == left) maxDeque.pollFirst();                    // the window's current max leaves as we shrink
                sumRunning -= runningCosts[left];
                left++;
                k = right - left + 1;
            }

            best = Math.max(best, k);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] chargeTimes = {3, 6, 1, 3, 4};
        int[] runningCosts = {2, 1, 3, 4, 5};
        System.out.println(solution.maximumRobots(chargeTimes, runningCosts, 25));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maximumRobots(vector<int>& chargeTimes, vector<int>& runningCosts, long long budget) {
    deque<int> maxDeque;                                                                // DECREASING deque of indices: front is always the window's max charge time
    int left = 0;
    long long sumRunning = 0;
    int best = 0;
    for (int right = 0; right < (int)chargeTimes.size(); right++) {
        while (!maxDeque.empty() && chargeTimes[maxDeque.back()] <= chargeTimes[right]) {
            maxDeque.pop_back();                                                            // maintain decreasing order
        }
        maxDeque.push_back(right);
        sumRunning += runningCosts[right];

        int k = right - left + 1;
        while (!maxDeque.empty() && chargeTimes[maxDeque.front()] + (long long)k * sumRunning > budget) {
            if (maxDeque.front() == left) maxDeque.pop_front();                                // the window's current max leaves as we shrink
            sumRunning -= runningCosts[left];
            left++;
            k = right - left + 1;
        }

        best = max(best, k);
    }
    return best;
}

int main() {
    vector<int> chargeTimes = {3, 6, 1, 3, 4};
    vector<int> runningCosts = {2, 1, 3, 4, 5};
    cout << maximumRobots(chargeTimes, runningCosts, 25) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n): each index is pushed onto the deque exactly once and popped at most once (from either end) across the entire algorithm.  
> **Space:** O(n), for the deque in the worst case.

### Why This Works

The monotonic decreasing deque always exposes the window's current maximum charge time at its front, exactly as in the standard sliding window maximum technique. The running sum stays perfectly synchronized with the window's total running cost, since it is updated by exactly the amount the window's membership changes by. Checking the combined cost formula directly against these two efficiently-maintained values (no rescanning) correctly determines validity at every step, and shrinking exactly when needed maintains the invariant that the window is always as large as currently possible.

| Case | What happens |
|---|---|
| The window expands (a new robot joins) | The deque and running sum are both updated to reflect the new member |
| The window's cost exceeds budget | The window shrinks from the left, adjusting the running sum and (if needed) the deque's front |
| The window is valid | Its size is compared against the best size found so far |

### Code walkthrough

- The deque stores INDICES (not charge times), so checking "does the window's left boundary now exclude the deque's front" during shrinking is a simple index comparison.
- The running sum (sumRunning) is adjusted by simple addition (on expansion) and subtraction (on shrinking), never recomputed from scratch.
- Using a wide integer type (long/long long) for the cost calculation is essential, since k * sumRunning can grow very large given the problem's constraints.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (restart tracking for every start index) | O(n^2) | O(1) extra | Correct, but repeats overlapping work across different starting points |
| Optimized (sliding window, monotonic deque + running sum) | O(n) | O(n) | Maintains both the window's max charge time and running cost sum incrementally |

---

## 11. Key Takeaways

When a sliding window's validity depends on a COMBINATION of aggregates (here, a max AND a sum), each aggregate can be tracked with its own appropriate technique (a monotonic deque for the max, a running total for the sum) simultaneously, all updated incrementally as the window both grows and shrinks.

### Common mistakes

- Forgetting that the cost formula multiplies the running cost SUM by k (the current window size), not just adding a flat sum, which changes as the window's size itself changes.
- Using a 32-bit integer type for the cost calculation, risking overflow given how large k * sumRunning can become.
- Forgetting to update the monotonic deque's FRONT during shrinking, leaving a stale (out-of-window) index that would give an incorrect max charge time.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Even a SINGLE robot exceeds the budget | The window keeps shrinking to size 0, and the correct answer is 0 |
| The entire array fits within budget | The window never needs to shrink, and the answer is the full array length |
| budget is very large (near the constraint limit) | The wide integer type correctly handles the large cost values without overflow |

### Interview tips

- Explicitly identifying that the cost formula needs BOTH a max (monotonic deque) and a sum (running total) tracked simultaneously demonstrates recognizing this as a combination of two familiar sliding-window sub-techniques.

> **If The Interviewer Says This, Think This**
> 
> "A sliding window's cost/validity depends on BOTH a max and a sum" points toward combining a monotonic deque (for the max) with a simple running total (for the sum), maintained together.

### Interview Follow-up Questions

- How does this build on Sliding Window Maximum? It reuses the EXACT SAME monotonic deque technique for tracking the window's max, here combined with an additional running sum for the second part of the cost formula.
- Why is it safe to always shrink from the LEFT (never needing to reconsider a different shrinking strategy)? Because the window represents a CONTIGUOUS group, and once its cost exceeds budget, removing the LEFTMOST element is the only way to shrink it while keeping it contiguous; there is no alternative removal strategy to consider.
- How would you adapt this if MULTIPLE different cost formulas needed to be checked simultaneously? Each additional aggregate (max, min, sum, etc.) needing efficient window-tracking would require its own appropriate technique (deque for extremes, running total for sums), all maintained in parallel exactly as done here.

### Pattern Connections

- A direct combination of the monotonic deque technique from Sliding Window Maximum with a simple running-sum sliding window, both foundational techniques reused throughout this category.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(1) extra space.  
> Optimized (sliding window, monotonic deque + running sum): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Sliding window combining a monotonic deque (for max) with a running sum
- **Core Idea:** Track the window's max charge time via a monotonic decreasing deque, and its total running cost via a simple running sum; shrink from the left whenever the combined cost (max + k*sum) exceeds budget
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** The window's cost depends on TWO different aggregates (a max and a sum), each requiring its own appropriate incremental-tracking technique, maintained together
- **Interview Difficulty:** Medium
- **One-line memory trick:** Monotonic deque for max charge; running sum for running costs; while max+k*sum>budget, shrink left

---

# Practice in the code editor

## Problem

You have n robots. You are given two 0-indexed integer arrays, chargeTimes and runningCosts, both of length n. The ith robot costs chargeTimes[i] units to charge and costs runningCosts[i] units to run. You are also given an integer budget.

The total cost of running k chosen robots is equal to max(chargeTimes) + k * sum(runningCosts), where max(chargeTimes) is the largest charge cost among the k robots and sum(runningCosts) is the sum of running costs among the k robots.

Return the maximum number of consecutive robots you can run such that the total cost does not exceed budget.

Consecutive means the chosen robots form a contiguous block of indices. The cost may be equal to budget. If even a single robot costs more than budget, the answer is 0.

Input format: The first line contains two integers n and budget. The second line contains the n integers of chargeTimes. The third line contains the n integers of runningCosts.

Output format: Print a single integer, the maximum number of consecutive robots.

## Examples

**Example 1**

```
Input:  chargeTimes = [3,6,1,3,4], runningCosts = [2,1,3,4,5], budget = 25
Output: 3
```

It is possible to run all individual and consecutive pairs of robots within budget. To obtain answer 3, consider the first 3 robots. The total cost will be max(3,6,1) + 3 * sum(2,1,3) = 6 + 3 * 6 = 24 which is less than 25. It can be shown that it is not possible to run more than 3 consecutive robots within budget, so we return 3.
**Example 2**

```
Input:  chargeTimes = [11,12,19], runningCosts = [10,8,7], budget = 19
Output: 0
```

No robot can be run that does not exceed the budget: the single robots cost 11 + 10 = 21, 12 + 8 = 20 and 19 + 7 = 26. So we return 0.

## Constraints

- `chargeTimes.length == runningCosts.length == n`
- `1 <= n <= 5 * 10^4`
- `1 <= chargeTimes[i], runningCosts[i] <= 10^5`
- `1 <= budget <= 10^15`

## Hints

<details><summary>Hint 1</summary>

Use a sliding window; track the window's max charge time with a monotonic decreasing deque of indices, and its total running cost with a running sum.

</details>

<details><summary>Hint 2</summary>

The window's cost is deque_front's charge time + (window size) * running sum.

</details>

<details><summary>Hint 3</summary>

Whenever the cost exceeds budget, shrink the window from the left (adjust the running sum, and pop the deque's front if it equals the left boundary).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long budget;
    cin >> n >> budget;
    vector<int> chargeTimes(n), runningCosts(n);
    for (int i = 0; i < n; i++) cin >> chargeTimes[i];
    for (int i = 0; i < n; i++) cin >> runningCosts[i];

    // Write your solution here.
    // Find the maximum size of a consecutive group of robots whose
    // cost (max(chargeTimes in group) + size * sum(runningCosts in
    // group)) is <= budget. Use a sliding window: a monotonic
    // decreasing deque of indices tracks the window's max charge
    // time; a running sum tracks total running cost. Shrink from the
    // left whenever the cost exceeds budget. Print the maximum size.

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
        long budget = sc.nextLong();
        int[] chargeTimes = new int[n];
        int[] runningCosts = new int[n];
        for (int i = 0; i < n; i++) chargeTimes[i] = sc.nextInt();
        for (int i = 0; i < n; i++) runningCosts[i] = sc.nextInt();

        // Write your solution here.
        // Find the maximum size of a consecutive group of robots whose
        // cost (max(chargeTimes in group) + size * sum(runningCosts in
        // group)) is <= budget. Use a sliding window: a monotonic
        // decreasing deque of indices tracks the window's max charge
        // time; a running sum tracks total running cost. Shrink from the
        // left whenever the cost exceeds budget. Print the maximum size.
    }
}

```

**python**

```python
def main():
    n, budget = map(int, input().split())
    charge_times = list(map(int, input().split()))
    running_costs = list(map(int, input().split()))

    # Write your solution here.
    # Find the maximum size of a consecutive group of robots whose
    # cost (max(chargeTimes in group) + size * sum(runningCosts in
    # group)) is <= budget. Use a sliding window: a monotonic
    # decreasing deque of indices tracks the window's max charge
    # time; a running sum tracks total running cost. Shrink from the
    # left whenever the cost exceeds budget. Print the maximum size.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, budget] = data[0].split(' ').map(Number);
const chargeTimes = data[1].split(' ').map(Number);
const runningCosts = data[2].split(' ').map(Number);

// Write your solution here.
// Find the maximum size of a consecutive group of robots whose
// cost (max(chargeTimes in group) + size * sum(runningCosts in
// group)) is <= budget. Use a sliding window: a monotonic
// decreasing deque of indices tracks the window's max charge
// time; a running sum tracks total running cost. Shrink from the
// left whenever the cost exceeds budget. Print the maximum size.

```

## Sample test cases

**Test 1**

Input:

```
5 25
3 6 1 3 4
2 1 3 4 5
```

Expected output:

```
3
```
**Test 2**

Input:

```
3 19
11 12 19
10 8 7
```

Expected output:

```
0
```

