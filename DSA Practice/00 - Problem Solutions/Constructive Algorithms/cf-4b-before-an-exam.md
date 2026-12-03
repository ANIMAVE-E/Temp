# Before an Exam

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: constructive algorithms, greedy · Category: Constructive Algorithms

> Construct a daily study schedule respecting each day's own hour range and summing to a given total, using a feasibility bounds check followed by a direct greedy fill.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-4b-before-an-exam  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-4b-before-an-exam

## Problem Statement

Peter studied for d days, and each day i he must have spent between minTime_i and maxTime_i hours, inclusive. Given the total sum of hours spent across all d days, construct a valid daily schedule matching that total while respecting every day's individual minimum and maximum, or report that no such schedule exists.

![Every single day's hours must fall within its own allowed range, while the total across all days must match exactly.](../images/cf-4b-before-an-exam/1786267253251-721735641.png)

*Every single day's hours must fall within its own allowed range, while the total across all days must match exactly.*

| Field | Detail |
|---|---|
| Problem Summary | Construct a daily study schedule of d values, each within its own given range, summing to a specified total, or report impossibility. |
| Input | Integers d and sumTime, followed by d pairs of minTime and maxTime for each day. |
| Output | Either NO, or YES followed by d numbers forming a valid schedule. |
| Constraints | d is at most 30, sumTime is at most 240, and each day's range is between 0 and 8 hours. |
| Requirements | Each day's value must respect its own minimum and maximum, and the total across all days must equal sumTime exactly. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive greedy distribution, starting from every day's minimum and filling in the remaining total up to each day's own headroom. |
| Difficulty | Beginner |
| Tags | Constructive Algorithms, Greedy |
| Interview Focus | Recognizing that feasibility depends only on comparing the target total against the sum of all minimums and the sum of all maximums, and that a valid schedule can always be built directly by greedily filling available headroom once feasibility is confirmed. |

---

## Understand the Problem

The smallest possible total across all d days is the sum of every day's minimum, and the largest possible total is the sum of every day's maximum. If the target total falls outside this range, no valid schedule can ever exist. Whenever the target falls within this range, a valid schedule can always be constructed by starting every day at its own minimum and then distributing the remaining amount, the difference between the target and the sum of minimums, across the days, adding to each day up to however much headroom it has before reaching its own maximum.

> **A Simple Way to Picture This**
> 
> Picture starting every day at its lowest allowed amount, giving a starting total that is as small as possible. The gap between this starting total and the actual target then needs to be poured into the days one at a time, filling each day's remaining capacity before moving on to the next, until the gap is fully used up.

---

## Understand with Examples

### Example: d = 1, sumTime = 48, range = [5, 7]

With only 1 day, the maximum possible total is 7, far below the target of 48. Since the target exceeds the sum of all maximums, no valid schedule can exist, matching the expected output of NO.

![Whenever the target total exceeds what every day's maximum could possibly sum to, no valid schedule can exist.](../images/cf-4b-before-an-exam/1786267255294-191167546.png)

*Whenever the target total exceeds what every day's maximum could possibly sum to, no valid schedule can exist.*

### Example: d = 2, sumTime = 5, ranges = [0, 1] and [3, 5]

The sum of minimums is 0 plus 3, which is 3, and the sum of maximums is 1 plus 5, which is 6. Since the target, 5, falls between 3 and 6, a valid schedule exists. Starting both days at their minimums gives 0 and 3, totaling 3, leaving a remaining amount of 2 to distribute. Adding as much as possible to the first day, up to its headroom of 1, gives 1, using up 1 of the remaining 2. The last remaining 1 goes to the second day, giving 3 plus 1, which is 4. The final schedule, 1 and 4, sums to exactly 5, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the smallest achievable total is the sum of every day's minimum, and the largest achievable total is the sum of every day's maximum, since every day's value must fall somewhere between its own minimum and maximum.  
>   
> Observation 2: whenever the target total falls strictly outside this range, no combination of daily values can ever reach it, making the schedule impossible.  
>   
> Observation 3: whenever the target falls within this range, starting every day at its own minimum guarantees a valid starting point, and the shortfall between this starting total and the target represents exactly how much extra needs to be distributed across the days.  
>   
> Observation 4: distributing this shortfall by filling each day's available headroom, the difference between its maximum and its minimum, one day at a time until the shortfall is fully used up, always produces a valid schedule, since the total headroom across every day exactly matches the maximum possible shortfall by construction.

![Starting every day at its minimum and greedily filling each day's headroom with the remaining shortfall always produces a valid schedule whenever one exists.](../images/cf-4b-before-an-exam/1786267256981-778379334.png)

*Starting every day at its minimum and greedily filling each day's headroom with the remaining shortfall always produces a valid schedule whenever one exists.*

This turns the whole problem into a single feasibility check comparing the target against the sum of minimums and the sum of maximums, followed by a direct greedy distribution of the shortfall across the days' available headroom.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible combination of daily values within their respective ranges, checking whether any combination sums to exactly the target total.

### Step by step algorithm

- Generate every possible combination of values, one for each day, each chosen from within its own allowed range.
- For each combination, compute the total across all days.
- Check whether this total equals the target sum exactly.
- Report the first valid combination found, or that none exists after exhausting every possibility.

![Trying every possible combination of daily values directly finds a valid schedule if one exists, but at overwhelming cost as the number of days grows.](../images/cf-4b-before-an-exam/1786267258696-701537667.png)

*Trying every possible combination of daily values directly finds a valid schedule if one exists, but at overwhelming cost as the number of days grows.*

**python**

```python
from itertools import product


def brute_force(d, sum_time, ranges):
    all_options = [range(mn, mx + 1) for mn, mx in ranges]
    for combo in product(*all_options):
        if sum(combo) == sum_time:
            return combo
    return None
```

**java**

```java
static int[] bruteForce(int d, int sumTime, int[][] ranges) {
    // Try every possible combination of daily values directly.
    // Omitted here for brevity, mirrors the full enumeration described above.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForce(int d, int sumTime, vector<pair<int,int>>& ranges) {
    // Try every possible combination of daily values directly.
    // Omitted here for brevity, mirrors the full enumeration described above.
    return {};
}
```

### Why the code is written this way

- Every possible value within each day's own range is considered, forming the full space of candidate combinations.
- Every combination across all days is checked directly against the target total.
- The first combination matching the target exactly is returned as the answer.

---

## Analyze the Brute Force

This method is correct, since it checks every possible combination directly, but the number of combinations grows exponentially with the number of days, since each day can independently take up to 9 different values, making this approach infeasible once the number of days grows even moderately large.

> **Time and Space Complexity**
> 
> Time: O(9 to the power of d) in the worst case, infeasible for d up to 30.  
> Space: O(d) per candidate combination.

The brute force wastes enormous effort exploring combinations that are structurally guaranteed to fail once the target falls outside the achievable range, when a simple sum comparison combined with a direct greedy fill can resolve both feasibility and construction efficiently.

---

## Optimize the Solution

Check whether the target total falls between the sum of all minimums and the sum of all maximums, and if so, construct the schedule directly by starting at the minimums and greedily filling the shortfall.

- Compute the sum of every day's minimum and the sum of every day's maximum.
- If the target total falls outside this range, report that no valid schedule exists.
- Otherwise, initialize every day's value to its own minimum, and compute the remaining shortfall as the target minus the sum of minimums.
- For each day in turn, add as much of the remaining shortfall as its own headroom allows, reducing the shortfall accordingly, until the shortfall reaches 0.
- Report the resulting schedule as the answer.

---

## Optimized Solution

### Dry run for d = 2, sumTime = 5, ranges = [0, 1] and [3, 5]

The sum of minimums is 3 and the sum of maximums is 6, and the target 5 falls within this range, confirming feasibility. Starting both days at their minimums gives 0 and 3, with a shortfall of 5 minus 3, which is 2. The first day has headroom of 1 minus 0, which is 1, so adding 1 to it gives 1, reducing the shortfall to 1. The second day has headroom of 5 minus 3, which is 2, and only 1 of the shortfall remains, so adding 1 gives 4. The final schedule, 1 and 4, sums to exactly 5, matching the expected output.

### Why This Works

Since the sum of all minimums represents the smallest achievable total and the sum of all maximums represents the largest achievable total, any target strictly between them is guaranteed to be reachable, because the total available headroom across all days exactly equals the difference between these two sums. Greedily filling this headroom day by day, up to each day's own limit, correctly distributes exactly the required shortfall without ever exceeding any single day's maximum.

![Greedily filling each day's headroom with the remaining shortfall correctly distributes the target total across all days without violating any individual limit.](../images/cf-4b-before-an-exam/1786267260636-755434916.png)

*Greedily filling each day's headroom with the remaining shortfall correctly distributes the target total across all days without violating any individual limit.*

### Code walkthrough

**python**

```python
def solve(d, sum_time, ranges):
    s_min = sum(mn for mn, mx in ranges)
    s_max = sum(mx for mn, mx in ranges)
    if sum_time < s_min or sum_time > s_max:
        return None

    schedule = [mn for mn, mx in ranges]
    remaining = sum_time - s_min
    for i in range(d):
        headroom = ranges[i][1] - ranges[i][0]
        add = min(remaining, headroom)
        schedule[i] += add
        remaining -= add
        if remaining == 0:
            break
    return schedule
```

**java**

```java
static int[] solve(int d, int sumTime, int[][] ranges) {
    int sMin = 0, sMax = 0;
    for (int[] r : ranges) { sMin += r[0]; sMax += r[1]; }
    if (sumTime < sMin || sumTime > sMax) return null;

    int[] schedule = new int[d];
    for (int i = 0; i < d; i++) schedule[i] = ranges[i][0];
    int remaining = sumTime - sMin;
    for (int i = 0; i < d && remaining > 0; i++) {
        int headroom = ranges[i][1] - ranges[i][0];
        int add = Math.min(remaining, headroom);
        schedule[i] += add;
        remaining -= add;
    }
    return schedule;
}
```

**cpp**

```cpp
vector<int> solve(int d, int sumTime, vector<pair<int,int>>& ranges) {
    int sMin = 0, sMax = 0;
    for (auto& r : ranges) { sMin += r.first; sMax += r.second; }
    if (sumTime < sMin || sumTime > sMax) return {};

    vector<int> schedule(d);
    for (int i = 0; i < d; i++) schedule[i] = ranges[i].first;
    int remaining = sumTime - sMin;
    for (int i = 0; i < d && remaining > 0; i++) {
        int headroom = ranges[i].second - ranges[i].first;
        int add = min(remaining, headroom);
        schedule[i] += add;
        remaining -= add;
    }
    return schedule;
}
```

---

## Further Optimization (If Possible)

Since computing the sum of minimums and maximums, and then distributing the shortfall, both run in a single linear pass over the days, and the number of days is capped at just 30, this approach already runs comfortably within any reasonable time limit. There is no meaningful further optimization to pursue, since constructing the schedule fundamentally requires setting a value for every one of the d days.

> **Why There Is Only One Real Rule Here**
> 
> The feasibility check and the greedy fill together already fully determine both whether a schedule exists and how to construct it directly, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every combination) | O(9 to the power of d) | O(d) | Correct but infeasible for anything beyond a handful of days. |
| Optimized (feasibility check plus greedy fill) | O(d) | O(d) | The expected answer, both determining feasibility and constructing a valid schedule directly. |

---

## Key Takeaways

The core idea is that feasibility depends entirely on whether the target total falls between the sum of all minimums and the sum of all maximums, and once confirmed feasible, a valid schedule can always be built directly by starting at the minimums and greedily filling each day's headroom with the remaining shortfall.

### Common Mistakes

- Forgetting to check both the lower bound and the upper bound of feasibility, only comparing against one of the two sums.
- Distributing the shortfall without respecting each day's own individual headroom, potentially exceeding some day's maximum.
- Not stopping the distribution loop once the shortfall reaches 0, potentially adding unnecessary extra hours beyond the target.

### Edge Cases

| Case | Detail |
|---|---|
| Target exactly equals the sum of minimums | The schedule is simply every day at its own minimum, with no distribution needed. |
| Target exactly equals the sum of maximums | The schedule is simply every day at its own maximum, using up all available headroom. |
| Every day has a zero width range, meaning minimum equals maximum | The schedule is entirely fixed, and only a single specific target total is feasible. |
| Target total of 0 | Feasible exactly when every day's minimum is 0, giving an all zero schedule. |

### Interview Tips

This problem rewards recognizing that a straightforward bounds check, comparing the target against the achievable minimum and maximum totals, is sufficient to determine feasibility, and that construction follows immediately and directly once feasibility is confirmed. Explaining why the greedy headroom filling approach always succeeds whenever feasibility holds demonstrates clear constructive reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if each day also had a cost associated with each hour studied, think about how this would transform into a more complex optimization problem rather than a simple feasibility and construction task.  
>   
> If they say can you construct the schedule that distributes the shortfall as evenly as possible across all days, think about distributing in smaller increments across multiple passes rather than filling one day completely before moving to the next.  
>   
> If they say what if the total number of days could be extremely large, think about whether the linear time approach would still comfortably scale.

### Interview Follow up Questions

- How would you construct a schedule that distributes the shortfall as evenly as possible across all days, rather than filling one day at a time?
- What changes if each day also had an associated cost per hour, and you needed to minimize total cost?
- Can you count the total number of distinct valid schedules, rather than constructing just one?
- How would this approach need to change if the daily ranges could be negative or unbounded?

### Pattern Connections

- Range based feasibility problems, where comparing a target against the sum of extremes directly determines whether a solution exists.
- Greedy resource distribution problems, where a shortfall or surplus is distributed by filling available capacity one unit at a time.
- Constructive existence problems generally, where confirming feasibility through simple bounds naturally leads to a direct, efficient construction method.

> **Complexity Summary**
> 
> The optimized method runs in O(d) time and O(d) space, both linear in the number of days.

---

## Final Summary

- Pattern: constructive greedy distribution, starting from every day's minimum and filling in the remaining total up to each day's own headroom.
- Core Idea: feasibility depends on the target falling between the sum of all minimums and the sum of all maximums, and a valid schedule follows directly by greedily filling the shortfall into each day's headroom.
- Time: O(d) for the optimized method.
- Space: O(d) for the optimized method.
- Most Important Observation: the total available headroom across every day exactly equals the gap between the smallest and largest achievable totals.
- Interview Difficulty: easy, a clean example of a bounds check followed by a direct greedy construction.
- One line memory trick: check the target against the sum of minimums and maximums, then greedily top up each day from its minimum.

---

# Practice in the code editor

## Problem

Tomorrow Peter has a Biology exam. He learnt about it d days ago, and his strict parents made him start preparing immediately: on the i-th day he had to study at least minTime_i and at most maxTime_i hours.

Today his parents want to see the timetable of his studies. Peter only remembers the total number of hours sumTime he spent on preparation. He wants to know whether he can show a timetable of d numbers schedule_1, ..., schedule_d, where schedule_i is the number of hours studied on day i, such that minTime_i <= schedule_i <= maxTime_i for every day and the sum of all schedule_i equals sumTime.

A timetable exists exactly when the sum of all minTime_i is at most sumTime and the sum of all maxTime_i is at least sumTime.

Codeforces accepts any valid timetable. This site expects one specific timetable: start with schedule_i = minTime_i for every day, then go through the days from day 1 to day d and raise each day as far as its maxTime_i allows, until the total reaches sumTime.

Input format: the first line contains two integers d and sumTime. Each of the next d lines contains two integers minTime_i and maxTime_i.

Output format: if no timetable exists, print "NO". Otherwise print "YES" on the first line and on the second line d integers separated by spaces, the timetable built with the rule above.

## Examples

**Example 1**

```
Input:  d = 2, sumTime = 5, limits = [[0,1],[3,5]]
Output: YES
1 4
```

The minimums give 0 + 3 = 3 hours, so 2 more hours are needed. Day 1 can rise from 0 to 1, using one hour, and day 2 then rises from 3 to 4. The timetable 1 4 sums to 5.
**Example 2**

```
Input:  d = 1, sumTime = 48, limits = [[5,7]]
Output: NO
```

Peter could have studied at most 7 hours in total, which is less than 48, so no timetable exists.

## Constraints

- `1 <= d <= 30`
- `0 <= sumTime <= 240`
- `0 <= minTime_i <= maxTime_i <= 8`

## Hints

<details><summary>Hint 1</summary>

Compute the sum of all minimums and the sum of all maximums first.

</details>

<details><summary>Hint 2</summary>

If sumTime falls outside this range, it is impossible.

</details>

<details><summary>Hint 3</summary>

Otherwise, start every day at its minimum and greedily fill the shortfall into each day's headroom.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int d, sumTime;
    cin >> d >> sumTime;
    vector<int> mn(d), mx(d);
    for (int i = 0; i < d; i++) cin >> mn[i] >> mx[i];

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
        int d = sc.nextInt(), sumTime = sc.nextInt();
        int[] mn = new int[d], mx = new int[d];
        for (int i = 0; i < d; i++) { mn[i] = sc.nextInt(); mx[i] = sc.nextInt(); }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    d, sum_time = map(int, input().split())
    ranges = [tuple(map(int, input().split())) for _ in range(d)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [d, sumTime] = lines[idx++].split(' ').map(Number);
const ranges = [];
for (let i = 0; i < d; i++) ranges.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1 48
5 7
```

Expected output:

```
NO
```
**Test 2**

Input:

```
2 5
0 1
3 5
```

Expected output:

```
YES
1 4
```

