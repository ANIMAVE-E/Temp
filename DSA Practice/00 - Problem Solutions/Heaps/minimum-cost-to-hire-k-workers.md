# Minimum Cost to Hire K Workers

Difficulty: **Advanced** · Level 3 · 12 min read · Tags: heap, greedy, sorting · Category: Heaps

> Brute force to optimized: re-sorting all eligible workers by quality for every candidate ratio versus a capped max-heap swept in ratio order.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-cost-to-hire-k-workers  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-cost-to-hire-k-workers

## 1. Problem Statement

**Problem Summary:** There are n workers, each with a quality and a minimum wage expectation. Paying a group of hired workers must follow two rules: every worker in the group is paid in proportion to their quality, and every worker must be paid at least their minimum wage expectation. Given quality, wage, and an integer k, hire exactly k workers to form a group with the smallest possible total pay satisfying both rules.

![](../images/minimum-cost-to-hire-k-workers/1785404952700-16753161.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | quality, wage (arrays), k |
| Output | The minimum total cost to hire exactly k workers, satisfying the ratio and minimum-wage rules |
| Goal | Find this without checking every possible group of k workers |
| Constraints | 1 <= k <= quality.length <= 10000; 1 <= quality[i], wage[i] <= 10000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every worker in a group must be paid at the SAME wage-to-quality ratio | The group's ratio is fixed by whichever worker demands the highest wage-to-quality ratio in that group |
| For a fixed ratio, cheaper total cost means minimizing total quality | A max-heap capped at size k, always keeping the k workers with smallest quality seen so far |

---

## 3. Understand the Problem

Pick exactly k workers to hire. All hired workers must be paid at a single common ratio of pay to quality, and that ratio must be at least each hired worker's own wage-to-quality ratio (their minimum acceptable rate). The total cost is that common ratio multiplied by the sum of the hired workers' qualities; find the group minimizing this total.

> **Analogy: Paying a Team Fairly at Everyone's Minimum Acceptable Rate**
> 
> Picture assembling a team where everyone must be paid proportionally to their skill level, at a single shared rate. That shared rate must be at least high enough to satisfy the most demanding team member's own minimum rate, so picking a group with a lower "most demanding" rate, and lower total skill, keeps costs down.

![](../images/minimum-cost-to-hire-k-workers/1785404954499-433819862.png)

*A group's ratio is fixed by its most demanding member; total cost = that ratio times total quality*

---

## 4. Understand with Examples

### Example: quality = [10,20,5], wage = [70,50,30], k = 2

Worker 0 demands a ratio of 70/10 = 7; hiring workers 0 and 2 at ratio 7 costs 7 times (10 plus 5) = 105.00000.

### Example: quality = [3,1,10,10,1], wage = [4,8,2,2,7], k = 3

The optimal group achieves a total cost of approximately 30.66667.

---

## 5. How Should We Think?

Before checking every possible group of k workers, notice that once a group's "most demanding" ratio is fixed, minimizing cost is purely about minimizing total quality among eligible workers.

> 💡 **Building the Intuition**
> 
> Observation 1: If workers are considered in increasing order of their own wage-to-quality ratio, and a specific worker is treated as the group's most demanding member (the highest ratio allowed in the group), then every OTHER group member must have a ratio at most that value, meaning they can only be chosen from workers already considered.  
>   
> Observation 2: For a FIXED most-demanding ratio, the cheapest possible group of k workers picks the k smallest-quality workers among those eligible (ratio at most the fixed one), since cost is ratio times total quality.  
>   
> Observation 3: Sweeping workers in increasing ratio order, and maintaining a max-heap of quality capped at size k, always keeps exactly the k smallest-quality eligible workers seen so far, discarding the largest quality whenever the heap overflows.  
>   
> Observation 4: Whenever the heap reaches exactly size k, the current worker's ratio times the heap's total quality is a valid candidate cost; the minimum across all such candidates is the answer.

This leads to sorting workers by their own ratio, then sweeping through them while maintaining a size-k max-heap of quality, computing a candidate cost every time the heap is full.

---

## 6. Brute Force Solution

Sort workers by ratio. For each worker treated as the group's most demanding member, freshly gather and sort every eligible worker by quality, take the k smallest, and compute the cost.

### Step by step algorithm

- Sort workers by their own wage-to-quality ratio, ascending.
- For each worker i (0-indexed after sorting), consider it as the group's most demanding ratio.
- Collect the qualities of workers 0 through i, sort them, and take the k smallest.
- If at least k eligible workers exist, compute ratio[i] times their total quality, and track the minimum across every i.

![](../images/minimum-cost-to-hire-k-workers/1785404956067-78306853.png)

*Brute force flow: for each candidate max-ratio worker, freshly re-sort eligible workers by quality*

**python**

```python
def min_cost_to_hire_workers(quality, wage, k):
    n = len(quality)
    workers = sorted(range(n), key=lambda i: wage[i] / quality[i])
    best = float('inf')
    for i in range(n):
        ratio = wage[workers[i]] / quality[workers[i]]
        eligible = sorted(quality[workers[j]] for j in range(i + 1))  # re-sort from scratch each time
        if len(eligible) >= k:
            cost = ratio * sum(eligible[:k])
            best = min(best, cost)
    return best
```

**java**

```java
import java.util.*;

public class Main {
    static double minCostToHireWorkers(int[] quality, int[] wage, int k) {
        int n = quality.length;
        Integer[] idx = new Integer[n];
        for (int i = 0; i < n; i++) idx[i] = i;
        Arrays.sort(idx, (a, b) -> Double.compare((double) wage[a] / quality[a], (double) wage[b] / quality[b]));

        double best = Double.MAX_VALUE;
        for (int i = 0; i < n; i++) {
            double ratio = (double) wage[idx[i]] / quality[idx[i]];
            List<Integer> eligible = new ArrayList<>();
            for (int j = 0; j <= i; j++) eligible.add(quality[idx[j]]);
            Collections.sort(eligible);                    // re-sort from scratch each time
            if (eligible.size() >= k) {
                double sum = 0;
                for (int j = 0; j < k; j++) sum += eligible.get(j);
                best = Math.min(best, ratio * sum);
            }
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double minCostToHireWorkers(vector<int>& quality, vector<int>& wage, int k) {
    int n = quality.size();
    vector<int> idx(n);
    iota(idx.begin(), idx.end(), 0);
    sort(idx.begin(), idx.end(), [&](int a, int b) {
        return (double)wage[a] / quality[a] < (double)wage[b] / quality[b];
    });

    double best = 1e18;
    for (int i = 0; i < n; i++) {
        double ratio = (double)wage[idx[i]] / quality[idx[i]];
        vector<int> eligible;
        for (int j = 0; j <= i; j++) eligible.push_back(quality[idx[j]]);
        sort(eligible.begin(), eligible.end());               // re-sort from scratch each time
        if ((int)eligible.size() >= k) {
            double sum = 0;
            for (int j = 0; j < k; j++) sum += eligible[j];
            best = min(best, ratio * sum);
        }
    }
    return best;
}
```

### Why the code is written this way

- Workers are sorted once by ratio up front, since that ordering determines which workers are eligible for each candidate group.
- For every candidate max-ratio worker, the entire eligible set is re-sorted by quality from scratch, which is where the repeated work comes from.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared log n), re-sorting up to n eligible workers by quality, for each of n candidate max-ratio workers.  
> **Space:** O(n) per candidate.

**Limitation:** the eligible set only ever grows by one worker at a time as i increases, but the brute force re-sorts it completely from scratch every time, instead of incrementally maintaining just the k smallest qualities seen so far.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-sorting the eligible set every time is wasteful: as i increases by one, only a single new worker's quality is added to the eligible set, the rest is unchanged.  
>   
> What structure tracks "the k smallest qualities seen so far" incrementally: a max-heap capped at size k; push the new quality in, and if the heap now exceeds size k, pop the largest quality, since it is no longer among the k smallest.  
>   
> The core idea: sweep workers in ratio order, maintaining a running sum of the k smallest qualities via a capped max-heap, and compute a candidate cost every time the heap reaches exactly size k.

Sort workers by ratio. Sweep through them, pushing each worker's quality onto a max-heap and adding it to a running quality sum. If the heap exceeds size k, pop the largest quality and subtract it from the sum. Whenever the heap holds exactly k workers, compute the current worker's ratio times the running quality sum as a candidate cost, tracking the minimum.

---

## 9. Optimized Solution

### Dry run for quality = [10,20,5], wage = [70,50,30], k = 2

| Worker (sorted by ratio) | Heap after push (size <= k) | Quality sum | Candidate cost |
|---|---|---|---|
| Worker 1 (ratio 50/20=2.5) | {20} | 20 | heap size 1 < k, no candidate yet |
| Worker 2 (ratio 30/5=6) | {20,5} | 25 | size 2 = k: 6 times 25 = 150 |
| Worker 0 (ratio 70/10=7) | push 10: {20,10,5}, pop max 20: {10,5} | 15 | size 2 = k: 7 times 15 = 105 (best) |

![](../images/minimum-cost-to-hire-k-workers/1785404957480-140095156.png)

*Optimized flow: sweep in ratio order, maintain a capped max-heap of quality*

**python**

```python
import heapq

def min_cost_to_hire_workers(quality, wage, k):
    n = len(quality)
    workers = sorted(range(n), key=lambda i: wage[i] / quality[i])
    max_heap = []                          # negated values simulate a max-heap
    quality_sum = 0
    best = float('inf')
    for i in workers:
        ratio = wage[i] / quality[i]
        heapq.heappush(max_heap, -quality[i])
        quality_sum += quality[i]
        if len(max_heap) > k:
            quality_sum += heapq.heappop(max_heap)     # remove the largest quality (add back its negation)
        if len(max_heap) == k:
            best = min(best, ratio * quality_sum)
    return best
```

**java**

```java
import java.util.*;

public class Main {
    static double minCostToHireWorkers(int[] quality, int[] wage, int k) {
        int n = quality.length;
        Integer[] idx = new Integer[n];
        for (int i = 0; i < n; i++) idx[i] = i;
        Arrays.sort(idx, (a, b) -> Double.compare((double) wage[a] / quality[a], (double) wage[b] / quality[b]));

        PriorityQueue<Integer> maxHeap = new PriorityQueue<>(Collections.reverseOrder());
        long qualitySum = 0;
        double best = Double.MAX_VALUE;
        for (int i : idx) {
            double ratio = (double) wage[i] / quality[i];
            maxHeap.offer(quality[i]);
            qualitySum += quality[i];
            if (maxHeap.size() > k) {
                qualitySum -= maxHeap.poll();          // remove the largest quality
            }
            if (maxHeap.size() == k) {
                best = Math.min(best, ratio * qualitySum);
            }
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double minCostToHireWorkers(vector<int>& quality, vector<int>& wage, int k) {
    int n = quality.size();
    vector<int> idx(n);
    iota(idx.begin(), idx.end(), 0);
    sort(idx.begin(), idx.end(), [&](int a, int b) {
        return (double)wage[a] / quality[a] < (double)wage[b] / quality[b];
    });

    priority_queue<int> maxHeap;
    long long qualitySum = 0;
    double best = 1e18;
    for (int i : idx) {
        double ratio = (double)wage[i] / quality[i];
        maxHeap.push(quality[i]);
        qualitySum += quality[i];
        if ((int)maxHeap.size() > k) {
            qualitySum -= maxHeap.top(); maxHeap.pop();      // remove the largest quality
        }
        if ((int)maxHeap.size() == k) {
            best = min(best, ratio * (double)qualitySum);
        }
    }
    return best;
}
```

### Why This Works

Sweeping workers in increasing ratio order guarantees that when a given worker is processed, every worker considered so far has a ratio at most the current one, exactly the eligibility rule. The capped max-heap always holds the k smallest qualities among those eligible workers, since any quality larger than the k smallest is popped out the moment the cap is exceeded, so the running quality sum is always exactly the minimum possible total quality for a valid group at the current ratio.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), sorting once by ratio, then one heap push and at most one pop per worker.  
> **Space:** O(n) for the heap and sorted order.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (re-sort eligible workers each time) | O(n squared log n) | O(n) | Correct, but repeats sorting work for every candidate. |
| Optimized (capped max-heap swept in ratio order) | O(n log n) | O(n) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

This problem combines two ideas: fixing a group's "most demanding" ratio by sweeping candidates in sorted order, and maintaining the cheapest possible quality total for that ratio with a capped max-heap, rather than repeatedly re-sorting from scratch.

### Common Mistakes

- Forgetting that the group's pay ratio must be at least the HIGHEST ratio among its own members, not an average or arbitrary choice.
- Using a min-heap instead of a max-heap, which would keep the largest qualities instead of discarding them.
- Computing a candidate cost before the heap has reached exactly size k.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals the total number of workers | Only one valid group exists, all workers, at the highest ratio among them. |
| All workers have the same ratio | Any k of them can be chosen; the k with smallest quality is optimal. |

### Interview Tips

Explaining upfront why a group must be paid at its most demanding member's ratio, and why sweeping in ratio order combined with a capped heap finds the optimal group for every possible "most demanding" choice, shows the full reasoning clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do you handle the shared-ratio constraint"**, think: sweep candidates in increasing ratio order, fixing each in turn as the group's most demanding member.  
> If the interviewer says **"can you avoid re-sorting for every candidate"**, think: a max-heap capped at size k tracks the smallest-quality eligible workers incrementally.

### Interview Follow-up Questions

- How would this change if workers could be hired in fractional amounts (i.e., partial workers)?
- How does this problem relate to other "fix one dimension, optimize the other with a heap" problems?

### Pattern Connections

- Any "sweep in sorted order of one dimension, maintain a capped heap for the other" optimization pattern.
- IPO and similar greedy-plus-heap scheduling problems.

> **Complexity Summary**
> 
> The brute force runs in O(n squared log n) time; the optimized capped-heap sweep runs in O(n log n) time. Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** sweep in sorted order of one dimension (ratio), maintaining a capped max-heap for the other (quality).
- **Core Idea:** for each candidate "most demanding" ratio, the optimal group takes the k smallest-quality eligible workers, tracked incrementally with a size-k max-heap instead of re-sorting.
- **Time:** O(n squared log n) for the brute force, O(n log n) for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** a group's pay ratio is always fixed by its most demanding member, letting every possible ratio be checked by a single sweep in sorted order.
- **Interview Difficulty:** requires recognizing both the ratio-sweep framing and the capped-heap technique together.
- **One line memory trick:** sweep by ratio, keep the k smallest qualities in a capped max-heap.

---

# Practice in the code editor

## Problem

There are n workers. You are given two integer arrays quality and wage where quality[i] is the quality of the ith worker and wage[i] is the minimum wage expectation for the ith worker.

We want to hire exactly k workers to form a paid group. To hire a group of k workers, we must pay them according to the following rules:
- Every worker in the paid group must be paid at least their minimum wage expectation.
- In the group, each worker's pay must be directly proportional to their quality. This means if a worker's quality is double that of another worker in the group, then they must be paid twice as much as the other worker.

Given the integer k, return the least amount of money needed to form a paid group satisfying the above conditions.

Pay does not have to be a whole number. In a group everyone is paid the same rate per unit of quality, and that rate must be at least wage[i] / quality[i] for every hired worker.

Input format: the first line contains two integers n and k. The second line contains the n integers of quality. The third line contains the n integers of wage.

Output format: print the minimum total pay rounded to exactly 5 digits after the decimal point, for example 105.00000.

## Examples

**Example 1**

```
Input:  quality = [10,20,5], wage = [70,50,30], k = 2
Output: 105.00000
```

We pay 70 to 0th worker and 35 to 2nd worker. Worker 0 needs a rate of 70 / 10 = 7 per unit of quality, and at that rate worker 2 gets 7 * 5 = 35, which covers their minimum of 30. The total is 70 + 35 = 105.
**Example 2**

```
Input:  quality = [3,1,10,10,1], wage = [4,8,2,2,7], k = 3
Output: 30.66667
```

We pay 4 to 0th worker, 13.33333 to 2nd and 3rd workers separately. The rate is 4 / 3 per unit of quality, so workers 2 and 3 each get 10 * 4 / 3 = 13.33333. The total is 4 + 13.33333 + 13.33333 = 30.66667.

## Constraints

- `n == quality.length == wage.length`
- `1 <= k <= n <= 10^4`
- `1 <= quality[i], wage[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

A hired group must be paid at the highest wage-to-quality ratio among its own members.

</details>

<details><summary>Hint 2</summary>

Sort workers by their own ratio, and sweep through them treating each in turn as the group's most demanding member.

</details>

<details><summary>Hint 3</summary>

Maintain a max-heap of quality capped at size k, popping the largest quality whenever it overflows, to track the cheapest valid group for each candidate ratio.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> quality(n), wage(n);
    for (int i = 0; i < n; i++) cin >> quality[i];
    for (int i = 0; i < n; i++) cin >> wage[i];

    // Write your solution here.
    // Print the minimum total cost, with exactly 5 decimal places.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        int[] quality = new int[n], wage = new int[n];
        for (int i = 0; i < n; i++) quality[i] = sc.nextInt();
        for (int i = 0; i < n; i++) wage[i] = sc.nextInt();

        // Write your solution here.
        // Print the minimum total cost, with exactly 5 decimal places.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    quality = list(map(int, input().split()))
    wage = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum total cost, with exactly 5 decimal places.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const quality = data[1].split(/\s+/).map(Number);
const wage = data[2].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum total cost, with exactly 5 decimal places.

```

## Sample test cases

**Test 1**

Input:

```
3 2
10 20 5
70 50 30
```

Expected output:

```
105.00000
```
**Test 2**

Input:

```
5 3
3 1 10 10 1
4 8 2 2 7
```

Expected output:

```
30.66667
```

