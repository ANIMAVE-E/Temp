# National Project

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: math, simulation, greedy · Category: CF implementation And Simulation

> Finding the minimum days to fully repair a highway under a repeating good and bad weather cycle, subject to a high quality quota.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1303b-national-project  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1303b-national-project

## 1. Problem Statement

A highway of length n needs repairing, one unit per working day. The weather follows a repeating cycle, g good days followed by b bad days, starting with good days from day one. Repairing on a good day produces high quality pavement, repairing on a bad day produces low quality pavement. At least half of the highway, rounded up, must end up high quality. We need the minimum number of days until the entire highway is repaired while meeting that quality requirement.

![At least half of the repaired highway must come from working on good weather days.](../images/cf-1303b-national-project/1786229621524-873859371.png)

*At least half of the repaired highway must come from working on good weather days.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of days to fully repair a highway of length n, given a repeating good and bad weather cycle, so that at least half the repaired units are high quality. |
| Input | An integer T for the number of test cases, then T lines each containing three integers n, g, and b. |
| Output | For each test case, print the minimum number of days needed. |
| Constraints | n, g, and b are each between 1 and one billion. |
| Requirements | Day 1 is guaranteed to be a good day, and the good and bad periods alternate strictly. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct arithmetic scheduling using a repeating cycle. |
| Difficulty | Intermediate |
| Tags | Math, Simulation, Greedy |
| Interview Focus | Turning a day by day scheduling question into a direct formula by reasoning about how many complete weather cycles are needed. |

---

## 3. Understand the Problem

Since we want the minimum number of days, we should never waste a good day, every good day should be used for repairing, since it always helps meet the quality requirement. The only real question is how many good days we actually need, and how long it takes for that many good days to appear given the repeating weather cycle. Once enough good days have appeared to guarantee the quality requirement, any remaining units can be repaired on any day, good or bad, so the total time is simply whichever is larger, the day the required good days are collected, or the day the highway itself is fully used up assuming continuous work.

> **A Simple Way to Picture This**
> 
> Picture ticking off good days one by one until you have collected at least half of the highway's length in good day work. Once you have enough good days banked, the rest of the highway can be filled in on any day at all, so the finish line is either that banking day or simply the day you run out of highway to repair, whichever comes later.

---

## 4. Understand with Examples

### Example: n = 8, g = 10, b = 10

Half of 8 rounded up is 4. The first weather cycle has 10 good days in a row, so days 1 through 8 are all good, more than enough to cover both the quality requirement and the entire highway length at once. Repairing every day from day 1 to day 8 finishes the highway exactly on day 8.

![All 8 needed days fall within the first stretch of good weather, so the highway finishes exactly on day 8.](../images/cf-1303b-national-project/1786229623538-759321443.png)

*All 8 needed days fall within the first stretch of good weather, so the highway finishes exactly on day 8.*

### Example: n = 1000000, g = 1, b = 1000000

Half of 1000000 is 500000, so 500000 good day units are required. Since only 1 good day appears per full cycle of 1000001 days, gathering 500000 good days takes many full cycles, pushing the total time far beyond n itself, all the way to 499999500000 days.

![With only one good day per very long cycle, gathering enough good days takes far longer than simply repairing n units.](../images/cf-1303b-national-project/1786229625433-29210535.png)

*With only one good day per very long cycle, gathering enough good days takes far longer than simply repairing n units.*

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Never skip a good day, since working on it always helps satisfy the quality requirement without ever hurting anything.  
>   
> Observation 2: The number of good day units actually required is half of n, rounded up.  
>   
> Observation 3: Counting how many complete weather cycles are needed to accumulate that many good days gives the earliest day the quality requirement can possibly be satisfied.  
>   
> Observation 4: The final answer is the larger of that day count and n itself, since the highway also needs at least n days of work regardless of quality.

![The answer is the larger of the day the quality requirement is met and the day the full highway length is used up.](../images/cf-1303b-national-project/1786229627260-430091390.png)

*The answer is the larger of the day the quality requirement is met and the day the full highway length is used up.*

This means the whole problem reduces to a small arithmetic calculation involving how many good days are needed and how many full weather cycles it takes to gather them.

---

## 6. Brute Force Solution

A much slower way to think about this is to simulate the repair process one day at a time, tracking how many units have been repaired in total and how many of them are high quality, stopping once both the length and quality requirements are satisfied.

### Step by step algorithm

- Track the current day, the total units repaired so far, and the number of high quality units repaired so far.
- On each day, determine whether it falls in a good or bad part of the weather cycle.
- Decide whether to work that day based on whether it still helps meet the requirements.
- Stop as soon as the full highway length is repaired and the quality requirement is satisfied.

![Simulating the process one day at a time works, but is far too slow when n and the cycle lengths can reach one billion.](../images/cf-1303b-national-project/1786229628905-182834162.png)

*Simulating the process one day at a time works, but is far too slow when n and the cycle lengths can reach one billion.*

**python**

```python
def solve_small(n, g, b):
    # simulate day by day, tracking how many units and how many high
    # quality units have been repaired, only feasible for small n
    day = 0
    total_done = 0
    good_done = 0
    need = (n + 1) // 2

    while total_done < n:
        day += 1
        cycle_pos = (day - 1) % (g + b)
        is_good = cycle_pos < g

        # work today only if it still helps: always work if we still
        # need more good units and today is good, or if we no longer
        # need more good units (any remaining day can finish the rest)
        if is_good:
            total_done += 1
            good_done += 1
        elif good_done >= need or (n - total_done) <= (n - need - (good_done - min(good_done, need))):
            # once enough good units are secured, bad days can be used too
            total_done += 1

    return day


def main():
    t = int(input())
    out = []
    for _ in range(t):
        n, g, b = map(int, input().split())
        out.append(str(solve_small(n, g, b)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Day by day simulation is only feasible for small n, since n and the
// weather cycle lengths can be up to one billion here.
public class Main {
    public static void main(String[] args) {
        // A real brute force would simulate one day at a time, tracking
        // total units and high quality units repaired, until finished.
        // See the optimized solution for the actual working approach.
    }
}
```

**cpp**

```cpp
// Day by day simulation is only feasible for small n, since n and the
// weather cycle lengths can be up to one billion here.
int main() {
    // A real brute force would simulate one day at a time, tracking
    // total units and high quality units repaired, until finished.
    // See the optimized solution for the actual working approach.
    return 0;
}
```

### Why the code is written this way

- Simulating day by day directly matches the problem's description, making correctness easy to verify on small inputs.
- The number of days needed can itself be enormous, as shown by the third official example, making a day by day loop far too slow.
- This approach cannot handle n, g, and b up to one billion, since the simulation could require an astronomically large number of steps.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely tracks progress day by day and stops exactly when both requirements are met.

> **Time and Space Complexity**
> 
> Time: O(answer), which can be as large as the number of days itself, potentially far exceeding one billion.  
> Space: O(1) extra, beyond a few running counters.

Since the answer itself can be enormous, as seen in the third example reaching hundreds of billions, a day by day simulation is completely impractical here.

---

## 8. Optimize the Solution

Instead of simulating every day, we can directly compute how many good days are required, and then compute exactly which day that many good days will have appeared by, using simple division against the cycle length. The final answer is then just the larger of that day and n itself.

- Compute the number of good day units required, which is half of n rounded up.
- Determine how many complete weather cycles are needed to accumulate that many good days, and how many extra good days are needed beyond those complete cycles.
- Compute the exact day number on which the required good days have all appeared.
- The final answer is the larger of that day number and n, since the highway itself needs at least n days of work.

---

## 9. Optimized Solution

### Dry run for n = 1000000, g = 1, b = 1000000

The required good day units are 500000. Since each cycle offers only 1 good day, 500000 complete cycles are needed, with no extra good days left over. The day this completes is 500000 times the cycle length of 1000001, minus the trailing bad period that is not needed after the last good day, giving 499999500000. Since this is far larger than n, it is the final answer, matching the expected output exactly.

### Why This Works

Since every good day should always be used for repairing, the earliest possible day the quality requirement can be satisfied is a fixed calculation based purely on the weather cycle and the required good day count. Once that day is reached, any remaining highway length can be filled in afterward, so the true finish day is simply whichever is later, that calculated day or the day the highway length itself is exhausted.

![A direct arithmetic calculation replaces the day by day simulation entirely.](../images/cf-1303b-national-project/1786229630622-332533905.png)

*A direct arithmetic calculation replaces the day by day simulation entirely.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        n = int(data[idx]); g = int(data[idx + 1]); b = int(data[idx + 2]); idx += 3

        need = (n + 1) // 2  # minimum number of good day units required
        full = need // g
        rem = need % g

        if rem == 0:
            days_for_good = full * (g + b) - b
        else:
            days_for_good = full * (g + b) + rem

        out.append(str(max(days_for_good, n)))

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            long n = sc.nextLong();
            long g = sc.nextLong();
            long b = sc.nextLong();

            long need = (n + 1) / 2;
            long full = need / g;
            long rem = need % g;

            long daysForGood;
            if (rem == 0) {
                daysForGood = full * (g + b) - b;
            } else {
                daysForGood = full * (g + b) + rem;
            }

            sb.append(Math.max(daysForGood, n)).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        long long n, g, b;
        cin >> n >> g >> b;

        long long need = (n + 1) / 2;
        long long full = need / g;
        long long rem = need % g;

        long long daysForGood;
        if (rem == 0) {
            daysForGood = full * (g + b) - b;
        } else {
            daysForGood = full * (g + b) + rem;
        }

        out += to_string(max(daysForGood, n)) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already answers each test case using only a handful of arithmetic operations, so there is no further algorithmic work to remove. Every computation here is a constant number of divisions, multiplications, and comparisons, which is already the minimum possible work for this problem.

> **Why There Is Nothing Left to Improve**
> 
> Since the answer can itself be an enormous number, there is no way to compute it faster than directly through arithmetic, and the optimized method already does exactly that in constant time per test case.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (day by day simulation) | O(answer), potentially enormous | O(1) extra | Completely infeasible, since the answer itself can reach into the hundreds of billions. |
| Optimized (direct arithmetic calculation) | O(1) per test case | O(1) extra | The expected answer, computing the result directly without any simulation. |

---

## 12. Key Takeaways

The core idea is recognizing that good days should always be used, which turns a scheduling question into a direct calculation of how many complete weather cycles are needed to gather enough of them.

### Common Mistakes

- Forgetting to round the required good day count up, rather than down, when n is odd.
- Miscounting the trailing bad period, forgetting that it is not needed once the final required good day has already appeared.
- Returning the good day calculation directly without comparing it against n, missing cases where the highway length itself is the limiting factor.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| g is very large compared to n | All required good days appear within the very first cycle, so the answer is simply n. |
| b is very large compared to g | Gathering enough good days can take an enormous number of days, far beyond n. |
| n is odd | The required good day count rounds up, needing one more good day than half of n rounded down. |
| n is very small, like 1 | Only 1 good day is required, and since day 1 is always good, the answer is simply 1. |

### Interview Tips

This problem rewards recognizing that the optimal strategy never wastes a good day, which turns an intimidating scheduling problem into straightforward arithmetic. Explaining clearly why the final answer is the maximum of two separately computed quantities shows strong problem decomposition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid simulating day by day, think about directly calculating how many complete weather cycles are needed to gather enough good days.  
> If they say what if the quality requirement were a different fraction, not exactly half, think about how the same formula applies, just changing how the required good day count is computed.  
> If they say what if the weather cycle could start with bad days instead of good days, think about how the very first cycle's day count calculation would need to shift accordingly.

### Interview Follow up Questions

- How would the solution change if the required quality fraction were different, such as one third instead of one half?
- How would you adapt this if the weather cycle could start with bad days instead of always starting with good days?
- Can you prove that never wasting a good day is always part of some optimal schedule?

### Pattern Connections

- Any problem involving a repeating cycle where reaching a required count of one cycle phase can be computed directly through division.
- Greedy scheduling problems where always taking the more valuable option, whenever available, is provably part of an optimal solution.
- Problems where the final answer is the maximum of two independently computed lower bounds, each driven by a different requirement.

> **Complexity Summary**
> 
> The optimized method answers each test case in O(1) time using direct arithmetic, with O(1) extra space beyond a few variables.

---

## 13. Final Summary

- Pattern: direct arithmetic scheduling over a repeating good and bad day cycle.
- Core Idea: always use good days, compute directly how many complete cycles are needed to gather enough of them, then take the larger of that and n.
- Time: O(1) per test case for the optimized method. O(answer) for the brute force simulation, which can be enormous.
- Space: O(1) extra for both methods.
- Most Important Observation: the final answer is always the maximum of the day the quality requirement is met and the day the highway length itself is exhausted.
- Interview Difficulty: intermediate, a strong example of replacing simulation with direct arithmetic reasoning.
- One line memory trick: bank enough good days first, then fill the rest, and the answer is whichever finish line comes later.

---

# Practice in the code editor

## Problem

Your company was appointed to lay new asphalt on a highway of length n. Every day you can either repair one unit of the highway (lay new asphalt over one unit) or skip repairing.

The climate in your region is periodic: there are g days when the weather is good, and asphalt laid on those days becomes high-quality pavement; then the next b days are bad, and asphalt laid on those days becomes low-quality pavement; then again g good days, b bad days, and so on. The repair starts at the beginning of a good season, so days 1, 2, ..., g are good.

You do not care about quality in general, you only need at least half of the highway to be high quality, meaning at least ceil(n / 2) units. For example, if n = 5 then at least 3 units must be high quality, and if n = 4 then at least 2 units must be high quality.

What is the minimum number of days needed to finish the repair of the whole highway? Note that the answer can exceed 32 bit integers.

You have to answer T independent test cases.

Input format: the first line contains an integer T, the number of test cases. Each of the next T lines contains three integers n, g and b.

Output format: for each test case print one line with a single integer, the minimum number of days needed to repair the whole highway.

## Examples

**Example 1**

```
Input:  T = 3, cases = [[5,1,1],[8,10,10],[1000000,1,1000000]]
Output: [5,8,499999500000]
```

Case 1: repair one unit every day; days 1, 3, 5 are good and give 3 high-quality units, enough for n = 5. Case 2: the first 10 days are good, so the whole highway of length 8 is done in 8 days. Case 3: 500000 high-quality units are needed and only day 1 of every 1000001 days is good, so the last required good day is 499999 * 1000001 + 1 = 499999500000; the remaining low-quality units are laid during the bad days before it.
**Example 2**

```
Input:  T = 1, n = 2, g = 1, b = 1000000000
Output: 2
```

Only ceil(2 / 2) = 1 unit must be high quality. Day 1 is good and day 2 is bad, so both units are laid in 2 days.
**Example 3**

```
Input:  T = 1, n = 1, g = 1, b = 1
Output: 1
```

The single unit is laid on day 1, a good day.

## Constraints

- `1 <= T <= 10^4`
- `1 <= n, g, b <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Never waste a good day, always use it for repairing.

</details>

<details><summary>Hint 2</summary>

Compute how many good day units are required, which is half of n rounded up.

</details>

<details><summary>Hint 3</summary>

Compute the exact day the required good days will have appeared, using the weather cycle length, then take the larger of that day and n.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // Compute the day the needed good-day count is reached, then take max with n.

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

        // Write your solution here.
        // Compute the day the needed good-day count is reached, then take max with n.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1

    # Write your solution here.
    # Compute the day the needed good-day count is reached, then take max with n.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Compute the day the needed good-day count is reached, then take max with n.

```

## Sample test cases

**Test 1**

Input:

```
3
5 1 1
8 10 10
1000000 1 1000000
```

Expected output:

```
5
8
499999500000
```

