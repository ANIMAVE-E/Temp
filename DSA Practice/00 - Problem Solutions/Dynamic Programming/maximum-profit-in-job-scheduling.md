# Maximum Profit in Job Scheduling

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: dynamic-programming, binary-search, sorting · Category: Dynamic Programming

> Checking every subset for overlaps versus sorted dynamic programming with binary search lookups.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-profit-in-job-scheduling  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-profit-in-job-scheduling

## 1. Problem Statement

**Problem Summary:** Given n jobs, each described by a start time, an end time, and a profit, find the maximum total profit achievable by selecting a subset of non overlapping jobs. Two jobs are considered overlapping if one starts before the other ends.

![](../images/maximum-profit-in-job-scheduling/1786177117337-443106816.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | startTime, endTime, and profit arrays, all the same length, describing each job. |
| Output | An integer, the maximum total profit achievable using non overlapping jobs. |
| Constraint | A job that ends exactly when another starts is not considered overlapping, back to back jobs are both allowed. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Dynamic programming over jobs sorted by end time, using binary search to quickly find the latest compatible job before each one being considered. |
| Difficulty | Advanced |
| Tags | Dynamic Programming, Binary Search, Sorting |
| Interview Focus | Recognising that sorting jobs by end time turns the compatibility check into a simple binary search, avoiding a slow linear scan for every job. |

---

## 3. Understand the Problem

This is a weighted interval scheduling problem, choosing among possibly overlapping jobs, each with a specific profit, to maximize total profit while respecting the non overlapping constraint.

> **Imagine a list of possible meetings on a calendar, each worth a certain amount of money if attended, but no two attended meetings can overlap in time. Choosing which meetings to attend to maximize total earnings means carefully considering, for every meeting, whether skipping it or taking it, and if taken, jumping ahead to the most recent meeting that finished before it started, leads to a better total.**
> 
> Analogy: Picking The Most Profitable Set Of Non Clashing Meetings

![](../images/maximum-profit-in-job-scheduling/1786177118192-842469614.png)

*Jobs A and B do not overlap and can both be taken, job C overlaps both and must be skipped for that combination*

---

## 4. Understand with Examples

### Example: job A, time 1 to 3, profit 50, job B, time 3 to 5, profit 20, job C, time 1 to 4, profit 40

| Step | Result |
|---|---|
| Taking A and B, non overlapping, totals 70 | better than taking C alone at 40 |
| Answer | 70 |

### Example: a single job with any start, end, and profit

| Step | Result |
|---|---|
| Only one job exists, always non overlapping with nothing else | its profit is the answer |

### Edge case: every job overlaps every other job

In this case, at most one job can ever be chosen, so the answer is simply the largest profit among all the jobs.

---

## 5. How Should We Think?

Trying every subset directly and validating overlaps works but grows exponentially. Sorting by end time and building up an optimal solution job by job is far more efficient.

> 💡 **How Should We Think?**
> 
> Observation 1: Sorting jobs by their end time means that when considering a job, every job that could possibly be compatible with it, ending before it starts, has already been fully considered earlier in the order.  
>   
> Observation 2: For each job, in this sorted order, the best total profit either skips this job, keeping the best profit found so far, or includes this job, adding its profit to the best profit achievable using jobs that end at or before this job's start time.  
>   
> Observation 3: Since jobs are sorted by end time, finding the latest job ending at or before the current job's start time can be done with binary search, rather than scanning through all earlier jobs one by one.  
>   
> Observation 4: Building up the best profit achievable considering jobs one at a time, in sorted order, and keeping a running best profit overall, produces the correct final answer once every job has been considered.

![](../images/maximum-profit-in-job-scheduling/1786177118978-963806786.png)

*Sorting by end time, plus a fast lookup for the latest compatible earlier job, drives the whole solution*

Sorting jobs by end time turns the search for a compatible earlier job into a fast binary search, which is what makes the overall solution efficient.

---

## 6. Brute Force Solution

Try every possible subset of the jobs directly, check that no two jobs in a subset overlap, and keep the subset with the largest total profit.

### Step by step algorithm

- Generate every possible subset of the jobs.
- For each subset, check every pair of jobs within it for overlap.
- Among subsets with no overlapping pairs, keep the one with the largest total profit.

![](../images/maximum-profit-in-job-scheduling/1786177119720-977213127.png)

*Brute force, try every possible subset of jobs and validate that none of them overlap*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool overlaps(int s1, int e1, int s2, int e2) {
    return s1 < e2 && s2 < e1;
}

int bestProfit(vector<int>& start, vector<int>& end, vector<int>& profit, int index, vector<int>& chosen) {
    if (index == (int)start.size()) {
        for (int i = 0; i < (int)chosen.size(); i++)
            for (int j = i + 1; j < (int)chosen.size(); j++)
                if (overlaps(start[chosen[i]], end[chosen[i]], start[chosen[j]], end[chosen[j]])) return -1;   // invalid, overlapping
        int total = 0;
        for (int i : chosen) total += profit[i];
        return total;
    }
    chosen.push_back(index);
    int withJob = bestProfit(start, end, profit, index + 1, chosen);
    chosen.pop_back();
    int withoutJob = bestProfit(start, end, profit, index + 1, chosen);
    return max(withJob, withoutJob);
}

int jobScheduling(vector<int>& startTime, vector<int>& endTime, vector<int>& profit) {
    vector<int> chosen;
    return bestProfit(startTime, endTime, profit, 0, chosen);   // tries every subset directly
}
```

**java**

```java
import java.util.*;

public class Main {
    boolean overlaps(int s1, int e1, int s2, int e2) {
        return s1 < e2 && s2 < e1;
    }

    // Conceptual brute force: recursively try including or excluding each job,
    // validating no overlaps in the final chosen set. Exponential and slow.
    int jobScheduling(int[] startTime, int[] endTime, int[] profit) {
        // ... exhaustive subset search with overlap validation omitted ...
        return -1;
    }
}
```

**python**

```python
def overlaps(s1, e1, s2, e2):
    return s1 < e2 and s2 < e1


def best_profit(start, end, profit, index, chosen):
    if index == len(start):
        for i in range(len(chosen)):
            for j in range(i + 1, len(chosen)):
                a, b = chosen[i], chosen[j]
                if overlaps(start[a], end[a], start[b], end[b]):
                    return -1                    # invalid, overlapping
        return sum(profit[i] for i in chosen)
    chosen.append(index)
    with_job = best_profit(start, end, profit, index + 1, chosen)
    chosen.pop()
    without_job = best_profit(start, end, profit, index + 1, chosen)
    return max(with_job, without_job)


def job_scheduling(start_time, end_time, profit):
    return best_profit(start_time, end_time, profit, 0, [])   # tries every subset directly
```

### Why the code is written this way

- Every job is either included or excluded, guaranteeing every possible subset is eventually tried.
- The overlap validation is only performed once a full subset has been chosen, keeping the generation and checking steps separate.

---

## 7. Analyze the Brute Force

This finds the correct maximum profit, since every possible non overlapping subset is eventually considered and compared.

> **Note**
> 
> **Time:** O of 2 to the power n, times n squared for the overlap check on each subset.  
> **Space:** O(n), for the recursion depth.

**Limitation:** this becomes completely impractical beyond a small number of jobs, since both the number of subsets and the cost of validating each one grow very quickly.

---

## 8. Optimize the Solution

> 💡 **Why Sorting Plus Binary Search Is Far More Efficient**
> 
> Why checking every subset directly is unnecessary: once jobs are sorted by end time, the compatibility question for any job reduces to finding the latest earlier job that ends at or before this job's start time, a search that can be done efficiently with binary search rather than checking every other job.  
>   
> What changes: sort jobs by end time, and build up the best achievable profit job by job, using binary search to quickly find the best profit achievable using only jobs compatible with the one currently being considered.

Sort the jobs by end time. Maintain a list of the best profit achievable using jobs up to each point, starting with a profit of 0 before any job. For each job in sorted order, binary search for the latest previous job ending at or before this job's start time, and compute the profit from including this job as its own profit plus the best profit found at that point. Compare this against simply skipping the job, keeping the running best profit.

---

## 9. Optimized Solution

Binary search replaces a linear scan through all earlier jobs, making each job's decision fast even for a large number of jobs.

### Dry run for job A, time 1 to 3, profit 50, job B, time 3 to 5, profit 20, job C, time 1 to 4, profit 40, sorted by end time A, C, B

| Job Considered | Best Profit Including It | Running Best Profit |
|---|---|---|
| A, ends at 3 | 50 plus 0, since nothing ends before A starts | 50 |
| C, ends at 4 | 40 plus 0, since nothing compatible ends before C starts at 1 | 50, since 40 is less than the running best |
| B, ends at 5 | 20 plus 50, since A ends before B starts | 70 |

![](../images/maximum-profit-in-job-scheduling/1786177120417-645686229.png)

*Binary search quickly finds the best profit reachable before the current job's start time*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int jobScheduling(vector<int>& startTime, vector<int>& endTime, vector<int>& profit) {
    int n = (int)startTime.size();
    vector<int> indices(n);
    iota(indices.begin(), indices.end(), 0);
    sort(indices.begin(), indices.end(), [&](int a, int b) { return endTime[a] < endTime[b]; });

    vector<int> sortedEnd(n), bestProfitUpTo(n + 1, 0);
    for (int i = 0; i < n; i++) sortedEnd[i] = endTime[indices[i]];

    for (int i = 0; i < n; i++) {
        int jobIndex = indices[i];
        // binary search for the latest job ending at or before this job's start time
        int lo = 0, hi = i - 1, compatible = -1;
        while (lo <= hi) {
            int mid = (lo + hi) / 2;
            if (sortedEnd[mid] <= startTime[jobIndex]) { compatible = mid; lo = mid + 1; }
            else hi = mid - 1;
        }
        int includeProfit = profit[jobIndex] + (compatible == -1 ? 0 : bestProfitUpTo[compatible + 1]);
        bestProfitUpTo[i + 1] = max(bestProfitUpTo[i], includeProfit);
    }
    return bestProfitUpTo[n];
}
```

**java**

```java
import java.util.*;

public class Main {
    int jobScheduling(int[] startTime, int[] endTime, int[] profit) {
        int n = startTime.length;
        Integer[] indices = new Integer[n];
        for (int i = 0; i < n; i++) indices[i] = i;
        Arrays.sort(indices, (a, b) -> endTime[a] - endTime[b]);

        int[] sortedEnd = new int[n];
        int[] bestProfitUpTo = new int[n + 1];
        for (int i = 0; i < n; i++) sortedEnd[i] = endTime[indices[i]];

        for (int i = 0; i < n; i++) {
            int jobIndex = indices[i];
            int lo = 0, hi = i - 1, compatible = -1;
            while (lo <= hi) {
                int mid = (lo + hi) / 2;
                if (sortedEnd[mid] <= startTime[jobIndex]) { compatible = mid; lo = mid + 1; }
                else hi = mid - 1;
            }
            int includeProfit = profit[jobIndex] + (compatible == -1 ? 0 : bestProfitUpTo[compatible + 1]);
            bestProfitUpTo[i + 1] = Math.max(bestProfitUpTo[i], includeProfit);
        }
        return bestProfitUpTo[n];
    }
}
```

**python**

```python
from bisect import bisect_right


def job_scheduling(start_time, end_time, profit):
    n = len(start_time)
    jobs = sorted(range(n), key=lambda i: end_time[i])
    sorted_end = [end_time[i] for i in jobs]
    best_profit_up_to = [0] * (n + 1)

    for i in range(n):
        job_index = jobs[i]
        # binary search for the latest job ending at or before this job's start time
        compatible = bisect_right(sorted_end, start_time[job_index], 0, i) - 1
        include_profit = profit[job_index] + (best_profit_up_to[compatible + 1] if compatible != -1 else 0)
        best_profit_up_to[i + 1] = max(best_profit_up_to[i], include_profit)

    return best_profit_up_to[n]
```

### Why This Works

Sorting by end time guarantees that any job compatible with the current one, meaning it ends at or before the current job's start time, has already been fully processed and reflected in the running best profit table. Binary search quickly locates the most recent such compatible job, and comparing including the current job against simply skipping it, at every step, correctly builds up the true maximum achievable profit using only non overlapping jobs.

> **Note**
> 
> **Time:** O of n log n, for sorting and the binary search performed for every job.  
> **Space:** O(n), for the sorted indices and the best profit table.

---

## 10. Complexity Comparison

![](../images/maximum-profit-in-job-scheduling/1786177121242-895235387.png)

*Sorting jobs by end time and using binary search avoids ever checking subsets directly for overlaps*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every subset for overlaps | O of 2 to the power n, times n squared | O(n) | Completely impractical beyond a handful of jobs. |
| Sorted dynamic programming with binary search | O of n log n | O(n) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a classic weighted interval scheduling exercise, showing how sorting by end time combined with binary search turns an otherwise expensive compatibility search into a fast lookup.

### Common Mistakes

- Sorting by start time instead of end time, which breaks the guarantee that compatible earlier jobs have already been fully processed.
- Using a strict inequality instead of allowing jobs to end exactly when another starts, since back to back jobs are explicitly allowed here.
- Forgetting to compare including the current job against simply skipping it, always assuming the best choice is to include every compatible job.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single job | Its profit is trivially the answer. |
| All jobs mutually overlapping | Only the single highest profit job can ever be chosen. |
| All jobs already non overlapping | Every job can be included, the answer is the sum of all profits. |

### Interview Tips

Mention weighted interval scheduling by name, since recognising this as a well known problem category is exactly what signals a strong grasp of the underlying pattern to the interviewer.

> **Note**
> 
> If the interviewer asks **"why sort by end time instead of start time"**, think: sorting by end time guarantees that by the time a job is being considered, every job that could possibly be compatible with it has already been fully processed and is available in the running best profit table.

### Interview Follow-up Questions

- How would you also return which specific jobs were chosen, not just the total profit?
- How does this problem relate to the unweighted activity selection problem?
- What changes if jobs could be split and partially completed for partial profit?

### Pattern Connections

- Non overlapping Intervals, the unweighted version of this same interval scheduling idea.
- House Robber and other dynamic programming problems that choose between including or skipping each item based on a running best result.

> **Note**
> 
> Brute force: O of 2 to the power n times n squared time, O(n) space. Optimized: O of n log n time, O(n) space.

---

## 12. Final Summary

- **Pattern:** dynamic programming over jobs sorted by end time, combined with binary search to find the latest compatible earlier job.
- **Core Idea:** for each job in sorted order, the best profit is the better of skipping it or including it plus the best profit from compatible earlier jobs.
- **Time:** O of 2 to the power n times n squared for the brute force, O of n log n for the optimized version.
- **Space:** O(n) for both solutions.
- **Most Important Observation:** sorting by end time is what allows binary search to quickly find compatible earlier jobs, rather than scanning through all of them.
- **Interview Difficulty:** hard, combining sorting, dynamic programming, and binary search together is a genuinely advanced technique.
- **One line memory trick:** sort by end time, for each job take the better of skipping it or adding its profit to the best profit before it starts.

---

# Practice in the code editor

## Problem

We have n jobs, where every job is scheduled to be done from startTime[i] to endTime[i], obtaining a profit of profit[i].

You're given the startTime, endTime and profit arrays, return the maximum profit you can take such that there are no two jobs in the subset with overlapping time range.

If you choose a job that ends at time X you will be able to start another job that starts at time X.

You may choose any subset of the jobs, including a single job. Two jobs overlap when one starts strictly before the other ends; touching at an end point is allowed. The jobs are not given in any particular order.

Input format: The first line contains the integer n. The second line contains the n start times, the third line the n end times, and the fourth line the n profits, each separated by spaces.

Output format: Print a single integer, the maximum total profit.

## Examples

**Example 1**

```
Input:  startTime = [1,2,3,3], endTime = [3,4,5,6], profit = [50,10,40,70]
Output: 120
```

The subset chosen is the first and fourth job. Time range [1-3]+[3-6], we get profit of 120 = 50 + 70.
**Example 2**

```
Input:  startTime = [1,2,3,4,6], endTime = [3,5,10,6,9], profit = [20,20,100,70,60]
Output: 150
```

The subset chosen is the first, fourth and fifth job. Profit obtained 150 = 20 + 70 + 60.
**Example 3**

```
Input:  startTime = [1,1,1], endTime = [2,3,4], profit = [5,6,4]
Output: 6
```

All three jobs start at time 1, so they all overlap and only one can be chosen. The best is the job with profit 6.

## Constraints

- `1 <= startTime.length == endTime.length == profit.length <= 5 * 10^4`
- `1 <= startTime[i] < endTime[i] <= 10^9`
- `1 <= profit[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Sort jobs by end time.

</details>

<details><summary>Hint 2</summary>

dp[i] = best profit using the first i jobs.

</details>

<details><summary>Hint 3</summary>

For job i, binary search the last job that ends by its start time, then choose take or skip.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2 3 3
3 4 5 6
50 10 40 70
```

Expected output:

```
120
```

