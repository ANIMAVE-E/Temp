# Capacity to Ship Packages Within D Days

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: binary-search, array, greedy · Category: Binary Search

> Brute force to optimized: sequential capacity testing versus binary search on the ship capacity, using a greedy daily-loading simulation as the feasibility check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/capacity-to-ship-packages-within-d-days  
Code editor: https://algorithmxlr8.io/solve-dsa/capacity-to-ship-packages-within-d-days

## 1. Problem Statement

**Problem Summary:** A conveyor belt has packages (given as weights, in the fixed order they must be shipped) that must be shipped within days days. Each day, the ship loads packages (in the given order, without splitting any package) up to its weight capacity. Return the MINIMUM ship capacity that allows all packages to be shipped within days days.

![](../images/capacity-to-ship-packages-within-d-days/1785419685611-432263304.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | weights (package weights, in fixed shipping order), days (days available) |
| Output | The minimum ship capacity allowing all packages to ship within days days |
| Goal | Find the minimum feasible capacity efficiently, exploiting the monotonic relationship between capacity and days needed |
| Constraints | 1 <= days <= weights.length <= 5*10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum capacity to finish within a day/time limit" | Binary search on the answer: larger capacity always needs fewer or equal days (monotonic) |
| A feasibility check (simulate greedy daily loading, count days used) that is easy to compute directly | Binary search the capacity, using that feasibility check at each candidate |

---

## 3. Understand the Problem

As the ship's capacity increases, the number of days needed to ship everything can only decrease or stay the same, never increase. This monotonic relationship between capacity and days needed is exactly the structure "binary search on the answer" exploits, searching directly over candidate capacities.

> **Analogy: Choosing the Smallest Truck That Still Meets a Delivery Deadline**
> 
> Picture a fixed sequence of boxes that must be loaded onto a truck in order, without splitting any box across trips, and wanting the smallest truck capacity that still finishes within a delivery deadline of a fixed number of trips. A bigger truck always needs fewer or equal trips, so you can binary search directly on the truck's capacity.

![](../images/capacity-to-ship-packages-within-d-days/1785419687996-772567151.png)

*A larger ship capacity always needs fewer or equal days, a monotonic relationship enabling binary search*

---

## 4. Understand with Examples

### Example: weights = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10], days = 5

Result: 15. With capacity 15: day1=[1,2,3,4,5](15), day2=[6,7](13), day3=[8](8... wait needs recompute), the greedy packing fits within 5 days.

---

## 5. How Should We Think?

Before testing capacities sequentially from max(weights) upward, notice that the number of days needed (via greedy daily loading) is a monotonically non-increasing function of capacity, which is exactly the signal for binary searching directly on the candidate capacity.

> 💡 **Building the Intuition**
> 
> Observation 1: For a fixed candidate capacity, the number of days needed can be computed directly with a single greedy pass: keep adding the next package to the current day's load as long as it fits; once it does not, start a new day.  
>   
> Observation 2: The minimum possible capacity is max(weights) (since no single package can be split, the capacity must at least accommodate the heaviest one), and the maximum useful capacity is sum(weights) (shipping everything in a single day).  
>   
> Observation 3: As candidate capacity increases within this range, the greedy days-needed computation can only decrease or stay the same, a monotonic relationship.  
>   
> Observation 4: Binary search over this range, using the greedy days-needed computation as the feasibility check (days needed <= days), converges on the minimum feasible capacity.

This leads to binary searching over candidate capacities in [max(weights), sum(weights)], computing the days needed via a greedy pass at each candidate, and narrowing toward the minimum feasible capacity.

---

## 6. Brute Force Solution

Try capacities starting from max(weights) upward, computing the greedy days needed at each, stopping at the first capacity fitting within days days.

### Step by step algorithm

- Starting from capacity = max(weights), simulate greedy daily loading and count the days needed.
- If the days needed is at most "days," return this capacity.
- Otherwise, increment the capacity and repeat.

**python**

```python
def ship_within_days_brute(weights, days):
    def days_needed(cap):
        d, cur = 1, 0
        for w in weights:
            if cur + w > cap:
                d += 1
                cur = 0
            cur += w
        return d

    cap = max(weights)
    while True:                                    # check every capacity in order
        if days_needed(cap) <= days:
            return cap
        cap += 1
```

**java**

```java
public class Main {
    static int daysNeeded(int[] weights, int cap) {
        int d = 1, cur = 0;
        for (int w : weights) {
            if (cur + w > cap) { d++; cur = 0; }
            cur += w;
        }
        return d;
    }

    static int shipWithinDaysBrute(int[] weights, int days) {
        int cap = 0;
        for (int w : weights) cap = Math.max(cap, w);
        while (true) {                                    // check every capacity in order
            if (daysNeeded(weights, cap) <= days) return cap;
            cap++;
        }
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int daysNeeded(vector<int>& weights, int cap) {
    int d = 1, cur = 0;
    for (int w : weights) {
        if (cur + w > cap) { d++; cur = 0; }
        cur += w;
    }
    return d;
}

int shipWithinDaysBrute(vector<int>& weights, int days) {
    int cap = *max_element(weights.begin(), weights.end());
    while (true) {                                        // check every capacity in order
        if (daysNeeded(weights, cap) <= days) return cap;
        cap++;
    }
}
```

### Why the code is written this way

- Trying every capacity starting from max(weights) directly finds the smallest feasible one, guaranteed correct.
- This could require up to sum(weights) - max(weights) iterations, potentially slow for large arrays with large weights.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O((sum(weights) - max(weights)) times n), checking every capacity sequentially.  
> **Space:** O(1).

**Limitation:** since days needed is monotonic in capacity, binary search finds the minimum feasible capacity in O(n times log(sum(weights))) instead of a full linear scan over capacities.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why sequential capacity testing is slow: with weights potentially summing into the millions, testing every capacity from max(weights) upward could take a huge number of iterations.  
>   
> The binary search insight: since increasing capacity can only decrease (or keep the same) the days needed, this is a classic monotonic feasibility function, exactly the structure binary search on the answer exploits.  
>   
> Defining the feasibility check: for a candidate capacity, greedily simulate loading packages day by day (adding the next package if it fits, otherwise starting a new day), and count the days used; if this is <= days, the capacity is feasible.  
>   
> The core idea: binary search directly on the candidate capacity, using the greedy days-needed simulation as the feasibility check.

Binary search capacity in [max(weights), sum(weights)]. At each step, greedily simulate daily loading at that capacity, counting days needed; if <= days, move hi to the candidate (searching for a possibly smaller feasible capacity); otherwise move lo higher.

---

## 9. Optimized Solution

### Dry run for weights = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10], days = 5

| lo | hi | cap (mid) | Days needed at this capacity | Action |
|---|---|---|---|---|
| 10 | 55 | 32 | greedy packing needs 2 days, 2<=5 | hi = 32 (feasible, search smaller) |
| 10 | 32 | 21 | greedy packing needs 3 days, 3<=5 | hi = 21 |
| 10 | 21 | 15 | greedy packing needs 5 days, 5<=5 | hi = 15 (still feasible) |
| ... | ... | ... | ... | converges to 15 |

![](../images/capacity-to-ship-packages-within-d-days/1785419691053-645592085.png)

*Binary search on capacity, using a greedy daily-loading simulation as the feasibility check*

**python**

```python
def ship_within_days(weights, days):
    def days_needed(cap):
        d, cur = 1, 0
        for w in weights:
            if cur + w > cap:                        # would overflow this day's capacity
                d += 1
                cur = 0
            cur += w
        return d

    lo, hi = max(weights), sum(weights)
    while lo < hi:
        mid = lo + (hi - lo) // 2
        if days_needed(mid) <= days:
            hi = mid                                    # feasible, search for a smaller capacity
        else:
            lo = mid + 1                                 # infeasible, need more capacity
    return lo
```

**java**

```java
public class Main {
    static int daysNeeded(int[] weights, int cap) {
        int d = 1, cur = 0;
        for (int w : weights) {
            if (cur + w > cap) { d++; cur = 0; }             // would overflow this day's capacity
            cur += w;
        }
        return d;
    }

    static int shipWithinDays(int[] weights, int days) {
        int lo = 0, hi = 0;
        for (int w : weights) { lo = Math.max(lo, w); hi += w; }
        while (lo < hi) {
            int mid = lo + (hi - lo) / 2;
            if (daysNeeded(weights, mid) <= days) hi = mid;    // feasible, search smaller
            else lo = mid + 1;                                    // infeasible, need more
        }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int daysNeeded(vector<int>& weights, int cap) {
    int d = 1, cur = 0;
    for (int w : weights) {
        if (cur + w > cap) { d++; cur = 0; }                  // would overflow this day's capacity
        cur += w;
    }
    return d;
}

int shipWithinDays(vector<int>& weights, int days) {
    int lo = *max_element(weights.begin(), weights.end());
    int hi = accumulate(weights.begin(), weights.end(), 0);
    while (lo < hi) {
        int mid = lo + (hi - lo) / 2;
        if (daysNeeded(weights, mid) <= days) hi = mid;         // feasible, search smaller
        else lo = mid + 1;                                         // infeasible, need more
    }
    return lo;
}
```

### Why This Works

Since the greedy days-needed function is monotonically non-increasing in capacity, the binary search invariant holds: if a candidate capacity is feasible (days needed <= days), a smaller capacity might still be feasible, so the search continues in the lower half (inclusive); if infeasible, every smaller capacity is also infeasible, so the search must move higher. The greedy daily-loading simulation itself is correct because packing packages in their given order, filling each day's capacity as much as possible before starting a new day, is provably optimal (any other valid packing uses at least as many days).

> **Time and Space Complexity**
> 
> **Time:** O(n times log(sum(weights))).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sequential capacity testing | O((sum(weights) - max(weights)) times n) | O(1) | Correct, but far too slow for large weight sums. |
| Binary search on capacity | O(n times log(sum(weights))) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Capacity to Ship Packages Within D Days is another instance of the "binary search on the answer" template, this time with a greedy simulation as the feasibility check, showing how the same pattern reapplies across differently-worded problems.

### Common Mistakes

- Setting the initial search range incorrectly (must start at max(weights), not 0 or 1, since no package can be split).
- Forgetting the "greedy" daily-loading logic must respect the FIXED given order of packages, not repack them for a better fit.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| days equals weights.length | Forces the minimum possible capacity: max(weights), one package per day. |
| days = 1 | Forces the maximum possible capacity: sum(weights), everything in a single day. |

### Interview Tips

Recognizing this as structurally identical to Koko Eating Bananas (binary search on a monotonic rate/capacity, using a greedy or direct feasibility check) shows strong pattern transfer across "binary search on the answer" problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimum capacity to finish within a fixed number of days/trips"**, think: binary search on the capacity, using a greedy simulation as the feasibility check.

### Interview Follow-up Questions

- How would you adapt this if packages could be reordered for better packing?
- How would you extend this to multiple ships running in parallel?

### Pattern Connections

- Koko Eating Bananas and Divide Chocolate, near-identical applications of the same "binary search on a rate/capacity" technique.
- Split Array Largest Sum, a closely related problem using the same binary-search-plus-greedy-feasibility-check technique.

> **Complexity Summary**
> 
> Sequential capacity testing costs O((sum(weights) - max(weights)) times n) time; binary search on capacity costs O(n times log(sum(weights))) time, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search on the answer (capacity), using a greedy daily-loading simulation as the monotonic feasibility check.
- **Core Idea:** binary search capacity in [max(weights), sum(weights)]; greedily simulate daily loading to count days needed; narrow toward the minimum feasible capacity.
- **Time:** O((sum(weights) - max(weights)) times n) for sequential testing, O(n times log(sum(weights))) for binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** capacity and days-needed have a monotonic (inverse) relationship, enabling binary search directly on the capacity.
- **Interview Difficulty:** a very well-known "binary search on the answer" template problem, structurally identical to several others.
- **One line memory trick:** binary search the capacity; greedily simulate daily loading as the feasibility check.

---

# Practice in the code editor

## Problem

A conveyor belt has packages that must be shipped from one port to another within days days.

The i-th package on the conveyor belt has a weight of weights[i]. Each day, we load the ship with packages on the conveyor belt in the order given by weights. We may not load more weight than the maximum weight capacity of the ship, and a package can never be split across two days.

Return the least weight capacity of the ship that will result in all the packages on the conveyor belt being shipped within days days.

Notes:
- The order of the packages can not be changed. Each day ships a contiguous group of the remaining packages, starting from the front of the belt.
- A day may ship any number of packages as long as their total weight does not exceed the capacity. Using fewer than days days is also fine.
- The capacity must be at least the heaviest single package, otherwise that package could never be shipped.

Input format: the first line contains two integers n and days, where n is the number of packages. The second line contains n space separated integers, the weights in belt order.

Output format: print a single integer, the minimum ship capacity.

## Examples

**Example 1**

```
Input:  weights = [1,2,3,4,5,6,7,8,9,10], days = 5
Output: 15
```

A ship capacity of 15 is the minimum to ship all the packages in 5 days like this: 1st day: 1, 2, 3, 4, 5 (total 15). 2nd day: 6, 7 (total 13). 3rd day: 8. 4th day: 9. 5th day: 10. With capacity 14 the packages would need 6 days, and splitting the packages into parts like (2, 3, 4, 5), (1, 6, 7), (8), (9), (10) is not allowed because the order must be kept.
**Example 2**

```
Input:  weights = [3,2,2,4,1,4], days = 3
Output: 6
```

A ship capacity of 6 ships everything in 3 days: 1st day: 3, 2 (total 5). 2nd day: 2, 4 (total 6). 3rd day: 1, 4 (total 5). With capacity 5 the days would be (3, 2), (2), (4, 1), (4), which is 4 days.

## Constraints

- `1 <= days <= weights.length <= 5 * 10^4`
- `1 <= weights[i] <= 500`

## Hints

<details><summary>Hint 1</summary>

Binary search capacity in [max(weights), sum(weights)].

</details>

<details><summary>Hint 2</summary>

At a candidate capacity, greedily simulate daily loading, counting days needed.

</details>

<details><summary>Hint 3</summary>

If days needed <= days, the capacity is feasible; search for a possibly smaller one.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, days;
    cin >> n >> days;
    vector<int> weights(n);
    for (int i = 0; i < n; i++) cin >> weights[i];

    // Write your solution here.
    // Print the minimum capacity.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), days = sc.nextInt();
        int[] weights = new int[n];
        for (int i = 0; i < n; i++) weights[i] = sc.nextInt();

        // Write your solution here.
        // Print the minimum capacity.
    }
}

```

**python**

```python
def main():
    n, days = map(int, input().split())
    weights = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum capacity.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, days] = data[0].split(' ').map(Number);
const weights = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum capacity.

```

## Sample test cases

**Test 1**

Input:

```
10 5
1 2 3 4 5 6 7 8 9 10
```

Expected output:

```
15
```

