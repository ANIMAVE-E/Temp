# IPO

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: greedy, heap, sorting · Category: Greedy

> Brute force to optimized: recursively exploring every project sequence versus a two-heap greedy (sorted eligibility, max-heap for best profit).

Solution page: https://algorithmxlr8.io/dsa-topic/problem/ipo  
Code editor: https://algorithmxlr8.io/solve-dsa/ipo

## 1. Problem Statement

**Problem Summary:** You have w capital and can select at most k distinct projects to maximize your final capital. Project i requires at least capital[i] to start and yields profits[i] upon completion (added to your capital). Return the maximum final capital after choosing at most k projects.

![](../images/ipo/1785426619718-642482312.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | k (max projects), w (starting capital), profits, capital (per project requirements) |
| Output | Maximum final capital after selecting at most k projects |
| Goal | Greedily pick the most profitable AFFORDABLE project each round, using two heaps |
| Constraints | 1 <= k <= 10^5, 0 <= w <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "At each step, choose the best AFFORDABLE option, capital grows over time" | A greedy two-heap approach: a min-heap for capital requirements, a max-heap for profit among currently affordable projects |
| "Repeat k times, choosing optimally each round" | Greedily taking the most profitable currently-affordable project is optimal at every step |

---

## 3. Understand the Problem

At each of the k rounds, the best choice is always the highest-profit project that is currently affordable (its required capital is at or below current capital). As capital grows from completed projects, more projects may become affordable, so the set of "currently affordable" projects needs to be efficiently maintained and queried for its maximum profit at every round.

> **Analogy: Reinvesting Profits into the Best Available Business Venture**
> 
> Picture having a limited amount of startup capital and the opportunity to invest in up to k business ventures, each requiring a minimum capital to enter and yielding a specific profit. At each opportunity, the SMARTEST move is always to enter whichever affordable venture offers the highest profit, since that maximizes capital for future rounds too.

![](../images/ipo/1785426622140-950326579.png)

*A min-heap tracks capital requirements to find newly affordable projects; a max-heap tracks profit to pick the best one each round*

---

## 4. Understand with Examples

### Example: k = 2, w = 0, profits = [1, 2, 3], capital = [0, 1, 1]

Result: 4. Start with w=0: only project 0 (capital 0) is affordable, take it (+1 profit, capital=1). Now projects 1 and 2 are affordable (capital 1); take project 2 (+3 profit, capital=4). Total after 2 picks: 4.

---

## 5. How Should We Think?

Before trying every possible sequence of project choices, notice that at each round, greedily choosing the highest-profit AFFORDABLE project is always optimal, since profit only ever helps future rounds too, and there is no reason to ever pick a lower-profit affordable project when a higher-profit one is available.

> 💡 **Building the Intuition**
> 
> Observation 1: At any point, only projects whose required capital is at or below the current capital are eligible; among these, picking the highest-profit one is always at least as good as any other choice, since capital only grows from taking projects (never shrinks), so a higher profit now can only help, never hurt, future eligibility.  
>   
> Observation 2: Sorting all projects by required capital lets a pointer sweep through them, "unlocking" (making eligible) projects one at a time as capital grows.  
>   
> Observation 3: Maintaining all currently-unlocked-but-not-yet-taken projects in a max-heap keyed by profit lets the best available choice be found in O(log n) at each round.  
>   
> Observation 4: Repeating "unlock all newly affordable projects, take the best available one" exactly k times (or until no projects remain affordable) gives the maximum final capital.

This leads to sorting projects by required capital, then k rounds: unlock all newly affordable projects into a max-heap by profit, take the top (highest profit) one, and add its profit to capital.

---

## 6. Brute Force Solution

Recursively try every possible sequence of up to k distinct project choices, tracking the maximum final capital achieved across all valid sequences.

### Step by step algorithm

- At each of up to k rounds, try every currently-affordable, not-yet-used project as the next pick.
- Recursively explore the resulting capital after taking each choice.
- Track the maximum final capital across all explored sequences.

**python**

```python
def find_maximized_capital_brute(k, w, profits, capital):
    n = len(profits)
    best = [w]

    def helper(remaining_k, cur_w, used):
        best[0] = max(best[0], cur_w)
        if remaining_k == 0:
            return
        for i in range(n):                                     # try every not-yet-used project
            if i not in used and capital[i] <= cur_w:
                helper(remaining_k - 1, cur_w + profits[i], used | {i})

    helper(k, w, frozenset())
    return best[0]
```

**java**

```java
// Conceptually: recursively try every currently-affordable, not-yet-used
// project as the next pick, exploring all possible sequences of up to k
// picks, tracking the maximum final capital. Correct, but explores an
// exponential number of project orderings.
```

### Why the code is written this way

- Trying every possible sequence of picks directly explores every strategy, guaranteed correct.
- This costs exponential time (roughly n choices at each of k rounds), infeasible beyond tiny inputs.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential, O(n^k) roughly.  
> **Space:** O(k) recursion depth plus O(n) for tracking used projects.

**Limitation:** since always taking the highest-profit affordable project is provably optimal (an exchange argument: swapping in a higher-profit affordable choice never hurts), a two-heap greedy approach achieves O(n log n + k log n) instead of exponential exploration.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why exploring every sequence is unnecessary: an exchange argument shows that if a suboptimal (lower-profit) affordable project is chosen when a higher-profit one was available, swapping them (or reordering to take the higher-profit one first) never decreases, and can only increase, final capital.  
>   
> The two-heap greedy structure: sort projects by required capital once; maintain a pointer into this sorted list, and a max-heap (by profit) of all projects "unlocked" (capital requirement met) but not yet taken.  
>   
> Each round: advance the pointer to unlock all newly affordable projects into the max-heap; pop the highest-profit one (if any) and add its profit to capital; repeat for k rounds or until the heap is empty.  
>   
> The core idea: sort once, then greedily take the best currently-affordable project each round, using a max-heap for O(log n) selection.

Sort projects by required capital. For each of k rounds: unlock all newly affordable projects (capital <= current w) into a max-heap by profit; if the heap is empty, stop; otherwise pop the highest-profit project and add its profit to w.

---

## 9. Optimized Solution

### Dry run for k=2, w=0, profits=[1, 2, 3], capital=[0, 1, 1]

| Round | Newly unlocked | Heap (by profit) | Taken | w after |
|---|---|---|---|---|
| 1 | project 0 (capital 0) | [1] | profit 1 | 1 |
| 2 | projects 1,2 (capital 1) | [2,3] | profit 3 | 4 |

![](../images/ipo/1785426624958-259917207.png)

*Sort by capital requirement once; each round, unlock new projects and take the highest-profit affordable one*

**python**

```python
import heapq

def find_maximized_capital(k, w, profits, capital):
    projects = sorted(zip(capital, profits))               # sort by required capital
    max_heap = []                                            # max-heap by profit (negated for min-heap)
    idx = 0
    n = len(projects)
    for _ in range(k):
        while idx < n and projects[idx][0] <= w:              # unlock newly affordable projects
            heapq.heappush(max_heap, -projects[idx][1])
            idx += 1
        if not max_heap:
            break
        w += -heapq.heappop(max_heap)                          # take the highest-profit affordable project
    return w
```

**java**

```java
import java.util.*;

public class Main {
    static int findMaximizedCapital(int k, int w, int[] profits, int[] capital) {
        int n = profits.length;
        int[][] projects = new int[n][2];
        for (int i = 0; i < n; i++) projects[i] = new int[]{capital[i], profits[i]};
        Arrays.sort(projects, (a, b) -> a[0] - b[0]);              // sort by required capital
        PriorityQueue<Integer> maxHeap = new PriorityQueue<>(Collections.reverseOrder());
        int idx = 0;
        for (int round = 0; round < k; round++) {
            while (idx < n && projects[idx][0] <= w) {                // unlock newly affordable projects
                maxHeap.offer(projects[idx][1]);
                idx++;
            }
            if (maxHeap.isEmpty()) break;
            w += maxHeap.poll();                                       // take the highest-profit affordable project
        }
        return w;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findMaximizedCapital(int k, int w, vector<int>& profits, vector<int>& capital) {
    int n = profits.size();
    vector<pair<int,int>> projects(n);
    for (int i = 0; i < n; i++) projects[i] = {capital[i], profits[i]};
    sort(projects.begin(), projects.end());                          // sort by required capital
    priority_queue<int> maxHeap;
    int idx = 0;
    for (int round = 0; round < k; round++) {
        while (idx < n && projects[idx].first <= w) {                  // unlock newly affordable projects
            maxHeap.push(projects[idx].second);
            idx++;
        }
        if (maxHeap.empty()) break;
        w += maxHeap.top();                                              // take the highest-profit affordable project
        maxHeap.pop();
    }
    return w;
}
```

### Why This Works

Since capital only ever grows from completing projects (never shrinks), any project affordable now remains affordable later, so there is no downside to delaying a lower-profit project in favor of a higher-profit one available NOW; taking the highest-profit affordable project at each round is therefore always at least as good as any other valid choice at that point, an exchange argument confirming the greedy strategy's optimality. Sorting once and unlocking newly affordable projects incrementally (rather than rescanning all projects every round) keeps the total unlocking work to O(n log n) across the entire process.

> **Time and Space Complexity**
> 
> **Time:** O(n log n + k log n), for the sort plus up to k heap operations.  
> **Space:** O(n) for the heap and sorted list.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive sequence exploration | O(n^k) | O(k) recursion depth | Correct, but utterly infeasible for k, n up to 10^5. |
| Two-heap greedy (sort + max-heap) | O(n log n + k log n) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

IPO is a strong example of the "greedy with two heaps" pattern: one structure (sorted list or min-heap) to determine ELIGIBILITY, another (max-heap) to determine the BEST choice among eligible options at each step.

### Common Mistakes

- Rescanning all projects for affordability every round instead of using a sorted pointer sweep, degrading efficiency.
- Forgetting to stop early once the max-heap is empty (no affordable projects remain), potentially trying to process more rounds than possible.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No project is ever affordable given the starting capital | The final capital equals the starting capital w, since no projects can be taken. |
| k exceeds the number of profitable opportunities available | The loop simply stops early once the max-heap becomes empty. |

### Interview Tips

Explicitly stating the exchange argument ("since capital never decreases, taking the best AFFORDABLE option now is never worse than saving it for later") justifies the greedy approach rigorously, not just by intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"repeatedly pick the best available option as eligibility grows over time"**, think: two-heap greedy, one for eligibility, one for best-choice selection.

### Interview Follow-up Questions

- How would you also report WHICH projects were chosen, not just the final capital?
- How would this change if projects could be taken multiple times?

### Pattern Connections

- Any "greedy with two heaps: one for eligibility, one for best-choice" problem, a broadly reusable technique.
- Task Scheduler and similar problems using a max-heap to always pick the currently-best option.

> **Complexity Summary**
> 
> Recursive sequence exploration costs O(n^k) time, utterly infeasible at scale; the two-heap greedy approach costs O(n log n + k log n) time and O(n) space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** greedy with two heaps: a sorted list (or min-heap) for eligibility by capital requirement, a max-heap for choosing the best profit among eligible projects.
- **Core Idea:** each round, unlock all newly affordable projects into the max-heap, then take the highest-profit one, adding it to capital.
- **Time:** O(n^k) for recursive exploration, O(n log n + k log n) for the optimized two-heap greedy.
- **Space:** O(k) recursion depth versus O(n) for the heap.
- **Most Important Observation:** since capital never decreases, taking the best affordable project now is always at least as good as any alternative strategy.
- **Interview Difficulty:** a well-known, moderately hard greedy problem combining sorting with a max-heap.
- **One line memory trick:** sort by capital needed; unlock and pick the highest-profit affordable project, k times.

---

# Practice in the code editor

## Problem

Suppose a company will start its IPO soon. In order to sell a good price of its shares to Venture Capital, the company would like to work on some projects to increase its capital before the IPO. Since it has limited resources, it can only finish at most k distinct projects before the IPO. Help the company design the best way to maximize its total capital after finishing at most k distinct projects.

You are given n projects where the ith project has a pure profit profits[i] and a minimum capital of capital[i] is needed to start it.

Initially, you have w capital. When you finish a project, you will obtain its pure profit and the profit will be added to your total capital.

Pick a list of at most k distinct projects from given projects to maximize your final capital, and return the final maximized capital.

Notes:
- A project can be started only when your current capital is at least capital[i]. Starting a project does not spend any capital; finishing it adds profits[i].
- Each project can be done at most once, and you may stop before doing k projects.
- The answer is guaranteed to fit in a 32-bit signed integer.

Input format: the first line contains three integers n, k and w. The second line contains n integers profits[0], ..., profits[n - 1]. The third line contains n integers capital[0], ..., capital[n - 1].

Output format: print a single integer, the maximum final capital.

## Examples

**Example 1**

```
Input:  k = 2, w = 0, profits = [1,2,3], capital = [0,1,1]
Output: 4
```

Since your initial capital is 0, you can only start the project indexed 0.
After finishing it you will obtain profit 1 and your capital becomes 1.
With capital 1, you can either start the project indexed 1 or the project indexed 2.
Since you can choose at most 2 projects, you need to finish the project indexed 2 to get the maximum capital.
Therefore, output the final maximized capital, which is 0 + 1 + 3 = 4.
**Example 2**

```
Input:  k = 3, w = 0, profits = [1,2,3], capital = [0,1,2]
Output: 6
```

Project 0 needs 0 capital: capital becomes 1. Project 1 needs 1: capital becomes 3. Project 2 needs 2: capital becomes 6.

## Constraints

- `1 <= k <= 10^5`
- `0 <= w <= 10^9`
- `n == profits.length`
- `n == capital.length`
- `1 <= n <= 10^5`
- `0 <= profits[i] <= 10^4`
- `0 <= capital[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Sort projects by required capital.

</details>

<details><summary>Hint 2</summary>

Each round, unlock all newly affordable projects into a max-heap keyed by profit.

</details>

<details><summary>Hint 3</summary>

Take the highest-profit affordable project, adding it to capital; repeat k times or until no projects are affordable.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k, w;
    cin >> n >> k >> w;
    vector<int> profits(n), capital(n);
    for (int i = 0; i < n; i++) cin >> profits[i];
    for (int i = 0; i < n; i++) cin >> capital[i];

    // Write your solution here.
    // Print the maximum final capital.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt(), w = sc.nextInt();
        int[] profits = new int[n], capital = new int[n];
        for (int i = 0; i < n; i++) profits[i] = sc.nextInt();
        for (int i = 0; i < n; i++) capital[i] = sc.nextInt();

        // Write your solution here.
        // Print the maximum final capital.
    }
}

```

**python**

```python
def main():
    n, k, w = map(int, input().split())
    profits = list(map(int, input().split()))
    capital = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum final capital.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k, w] = data[0].split(' ').map(Number);
const profits = data[1].split(/\s+/).map(Number);
const capital = data[2].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum final capital.

```

## Sample test cases

**Test 1**

Input:

```
3 2 0
1 2 3
0 1 1
```

Expected output:

```
4
```

