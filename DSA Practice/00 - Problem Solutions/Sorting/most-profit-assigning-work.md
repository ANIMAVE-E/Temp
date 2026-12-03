# Most Profit Assigning Work

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Sorting, Two Pointers, Greedy · Category: Sorting

> Maximize total profit assigning workers to jobs they qualify for, using a sort-both-sides two-pointer sweep tracking the best unlocked profit.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/most-profit-assigning-work  
Code editor: https://algorithmxlr8.io/solve-dsa/most-profit-assigning-work

## 1. Problem Statement

Given parallel arrays difficulty and profit describing jobs, and an array worker giving each worker's ability, a worker can do a job if their ability is at least that job's difficulty. Each worker takes at most one job (a job can be done by multiple workers, or none), earning that job's profit. Every worker picks the best job they qualify for. Return the maximum total profit across all workers.

![](../images/most-profit-assigning-work/1785093662616-740957090.png)

*Sorting both jobs and workers lets a single sweep track the best profit unlocked so far.*

| Field | Details |
|---|---|
| Input | difficulty[], profit[] (parallel, one entry per job), worker[] (one ability per worker) |
| Rule | A worker can take any job with difficulty at or below their ability, earning its profit |
| Output | Maximum total profit summed over all workers, each choosing their single best qualifying job |

---

## 2. Pattern Detection

Since a worker with a given ability can take ANY job at or below that difficulty (not just the closest one), what matters is the BEST profit among all jobs unlocked so far, not the profit of the job matching that exact difficulty. Sorting both jobs (by difficulty) and workers (by ability) lets a two-pointer sweep track this running best in a single pass.

> 💡 **Connection**
> 
> This "sort both sides, sweep together tracking a running best" technique reapplies whenever a threshold-based eligibility (here, ability >= difficulty) determines access to a value that should be maximized, not matched exactly.

---

## 3. Understand the Problem

Picture workers lining up from weakest to strongest ability. As weaker workers are processed first, only easier jobs are unlocked; as the line progresses to stronger workers, more (harder) jobs become unlocked too. At each point, every worker in line should take the BEST-PAYING job unlocked so far, not necessarily the hardest one, since an easier job might actually pay more.

![](../images/most-profit-assigning-work/1785093664996-214276176.png)

*Every worker takes the best-paying job unlocked by their ability level so far.*

- Sort jobs by difficulty, and workers by ability.
- Sweep both lists together: as a worker's ability unlocks more jobs (difficulty <= ability), track the running best profit among all unlocked jobs.
- Each worker earns that running best profit; sum across all workers for the total.

---

## 4. Understand with Examples

difficulty = [2,4,6,8,10], profit = [10,20,30,40,50], worker = [4,5,6,7]. Jobs sorted by difficulty (already sorted here), workers sorted: [4,5,6,7].

| Worker ability | Jobs newly unlocked (difficulty <= ability) | Best profit so far | Worker earns |
|---|---|---|---|
| 4 | (2,10), (4,20) | 20 | 20 |
| 5 | none new | 20 | 20 |
| 6 | (6,30) | 30 | 30 |
| 7 | none new | 30 | 30 |

> **Answer**
> 
> Total profit = 20 + 20 + 30 + 30 = 100, matching the expected output. Job (10,50) is never unlocked since no worker has ability 10 or higher.

---

## 5. How Should We Think?

A direct approach checks every worker against every job, tracking the best profit among all jobs that worker qualifies for. This is correct but rechecks all jobs for every worker.

Sorting both jobs and workers lets a two-pointer sweep process everything in a single combined pass: as workers are processed in increasing ability order, the job pointer only ever moves FORWARD, since a stronger worker unlocks a superset of what a weaker worker unlocked, letting the running best-profit-so-far carry over directly.

---

## 6. Brute Force Solution

For each worker, scan all jobs to find the best profit among those they qualify for.

**python**

```python
def max_profit_assignment(difficulty, profit, worker):
    n = len(difficulty)
    total = 0

    for ability in worker:
        best = 0
        for i in range(n):
            if difficulty[i] <= ability:
                best = max(best, profit[i])
        total += best

    return total


if __name__ == "__main__":
    print(max_profit_assignment([2, 4, 6, 8, 10], [10, 20, 30, 40, 50], [4, 5, 6, 7]))
    print(max_profit_assignment([85, 47, 57], [24, 66, 99], [40, 25, 25]))
```

**java**

```java
import java.util.*;

public class Main {
    static int maxProfitAssignment(int[] difficulty, int[] profit, int[] worker) {
        int n = difficulty.length;
        int total = 0;

        for (int ability : worker) {
            int best = 0;
            for (int i = 0; i < n; i++) {
                if (difficulty[i] <= ability) {
                    best = Math.max(best, profit[i]);
                }
            }
            total += best;
        }
        return total;
    }

    public static void main(String[] args) {
        System.out.println(maxProfitAssignment(new int[]{2, 4, 6, 8, 10}, new int[]{10, 20, 30, 40, 50}, new int[]{4, 5, 6, 7}));
        System.out.println(maxProfitAssignment(new int[]{85, 47, 57}, new int[]{24, 66, 99}, new int[]{40, 25, 25}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxProfitAssignment(vector<int>& difficulty, vector<int>& profit, vector<int>& worker) {
    int n = difficulty.size();
    int total = 0;

    for (int ability : worker) {
        int best = 0;
        for (int i = 0; i < n; i++) {
            if (difficulty[i] <= ability) {
                best = max(best, profit[i]);
            }
        }
        total += best;
    }
    return total;
}

int main() {
    vector<int> difficulty1 = {2, 4, 6, 8, 10};
    vector<int> profit1 = {10, 20, 30, 40, 50};
    vector<int> worker1 = {4, 5, 6, 7};
    cout << maxProfitAssignment(difficulty1, profit1, worker1) << endl;
    vector<int> difficulty2 = {85, 47, 57};
    vector<int> profit2 = {24, 66, 99};
    vector<int> worker2 = {40, 25, 25};
    cout << maxProfitAssignment(difficulty2, profit2, worker2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n * m) | n workers, m jobs, every worker scans every job |
| Space | O(1) | No extra storage beyond the running total |

> **Bottleneck**
> 
> Rescanning all jobs for every worker is unnecessary once sorting lets the "best unlocked profit so far" carry forward between workers.

---

## 8. Optimize the Solution

Sort jobs by difficulty and workers by ability. Sweep workers in increasing ability order; for each worker, advance the job pointer through all jobs now unlocked (difficulty <= this worker's ability), updating the running best profit. Add that running best to the total for each worker.

- Sort jobs by difficulty and workers by ability, O(n log n + m log m).
- Two-pointer sweep: advance the job pointer only forward, updating the running best profit as new jobs unlock.
- Sum the running best profit once per worker.

---

## 9. Optimized Solution

**python**

```python
def max_profit_assignment(difficulty, profit, worker):
    jobs = sorted(zip(difficulty, profit))
    sorted_workers = sorted(worker)

    i = 0
    best = 0
    total = 0
    n = len(jobs)

    for ability in sorted_workers:
        while i < n and jobs[i][0] <= ability:
            best = max(best, jobs[i][1])
            i += 1
        total += best

    return total


if __name__ == "__main__":
    print(max_profit_assignment([2, 4, 6, 8, 10], [10, 20, 30, 40, 50], [4, 5, 6, 7]))
    print(max_profit_assignment([85, 47, 57], [24, 66, 99], [40, 25, 25]))
```

**java**

```java
import java.util.*;

public class Main {
    static int maxProfitAssignment(int[] difficulty, int[] profit, int[] worker) {
        int n = difficulty.length;
        Integer[] idx = new Integer[n];
        for (int i = 0; i < n; i++) idx[i] = i;
        Arrays.sort(idx, (a, b) -> difficulty[a] - difficulty[b]);

        int[] sortedWorker = worker.clone();
        Arrays.sort(sortedWorker);

        int i = 0, best = 0, total = 0;
        for (int ability : sortedWorker) {
            while (i < n && difficulty[idx[i]] <= ability) {
                best = Math.max(best, profit[idx[i]]);
                i++;
            }
            total += best;
        }
        return total;
    }

    public static void main(String[] args) {
        System.out.println(maxProfitAssignment(new int[]{2, 4, 6, 8, 10}, new int[]{10, 20, 30, 40, 50}, new int[]{4, 5, 6, 7}));
        System.out.println(maxProfitAssignment(new int[]{85, 47, 57}, new int[]{24, 66, 99}, new int[]{40, 25, 25}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxProfitAssignment(vector<int>& difficulty, vector<int>& profit, vector<int>& worker) {
    int n = difficulty.size();
    vector<pair<int,int>> jobs;
    for (int i = 0; i < n; i++) jobs.push_back({difficulty[i], profit[i]});
    sort(jobs.begin(), jobs.end());

    vector<int> sortedWorker = worker;
    sort(sortedWorker.begin(), sortedWorker.end());

    int i = 0, best = 0, total = 0;
    for (int ability : sortedWorker) {
        while (i < n && jobs[i].first <= ability) {
            best = max(best, jobs[i].second);
            i++;
        }
        total += best;
    }
    return total;
}

int main() {
    vector<int> difficulty1 = {2, 4, 6, 8, 10};
    vector<int> profit1 = {10, 20, 30, 40, 50};
    vector<int> worker1 = {4, 5, 6, 7};
    cout << maxProfitAssignment(difficulty1, profit1, worker1) << endl;
    vector<int> difficulty2 = {85, 47, 57};
    vector<int> profit2 = {24, 66, 99};
    vector<int> worker2 = {40, 25, 25};
    cout << maxProfitAssignment(difficulty2, profit2, worker2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, scan all jobs per worker | O(n * m) | O(1) |
| Optimized, sort + two-pointer sweep | O(n log n + m log m) | O(n + m) |

---

## 11. Key Takeaways

- When eligibility is threshold-based (ability >= difficulty) and the goal is the BEST value unlocked (not the matching one), track a running maximum as the threshold advances.
- Sorting both sides of a threshold relationship lets a two-pointer sweep process everything in one combined linear pass after the sort.
- The running best-so-far never needs to decrease as the threshold advances, since anything unlocked earlier remains unlocked later.

---

## 12. Final Summary

Most Profit Assigning Work is solved by sorting jobs by difficulty and workers by ability, then sweeping both together with a running "best profit unlocked so far" that only ever grows as more jobs become accessible. Each worker earns that running best, giving an O(n log n + m log m) solution instead of checking every worker against every job.

---

# Practice in the code editor

## Problem

You have n jobs and m workers. You are given three arrays: difficulty, profit, and worker where:
- difficulty[i] and profit[i] are the difficulty and the profit of the ith job, and
- worker[j] is the ability of the jth worker (i.e., the jth worker can only complete a job with difficulty at most worker[j]).

Every worker can be assigned at most one job, but one job can be completed multiple times.

For example, if three workers attempt the same job that pays $1, then the total profit will be $3. If a worker cannot complete any job, their profit is $0.

Return the maximum profit we can achieve after assigning the workers to the jobs.

A harder job does not necessarily pay more, so each worker should take the most profitable job among all jobs whose difficulty is at most that worker's ability. Since workers never compete for a job, the answer is the sum of these best profits over all workers.

Input format: The first line contains an integer n, the number of jobs. The second line contains n space-separated integers, difficulty[0] to difficulty[n - 1]. The third line contains n space-separated integers, profit[0] to profit[n - 1]. The fourth line contains an integer m, the number of workers. The fifth line contains m space-separated integers, the worker abilities.

Output format: Print a single integer: the maximum total profit.

## Examples

**Example 1**

```
Input:  difficulty = [2,4,6,8,10], profit = [10,20,30,40,50], worker = [4,5,6,7]
Output: 100
```

Workers are assigned jobs of difficulty [4,4,6,6] and they get a profit of [20,20,30,30] separately, for a total of 100.
**Example 2**

```
Input:  difficulty = [85,47,57], profit = [24,66,99], worker = [40,25,25]
Output: 0
```

The easiest job has difficulty 47, but the strongest worker only has ability 40. Nobody can complete any job, so the total profit is 0.

## Constraints

- `n == difficulty.length`
- `n == profit.length`
- `m == worker.length`
- `1 <= n, m <= 10^4`
- `1 <= difficulty[i], profit[i], worker[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Sort jobs by difficulty and workers by ability.

</details>

<details><summary>Hint 2</summary>

Sweep workers in increasing ability order, advancing a job pointer through jobs newly unlocked at each ability level.

</details>

<details><summary>Hint 3</summary>

Track a running best profit among all unlocked jobs; each worker earns that running best, since it never needs to decrease as more jobs unlock.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> difficulty(n), profit(n);
    for (int i = 0; i < n; i++) cin >> difficulty[i];
    for (int i = 0; i < n; i++) cin >> profit[i];
    int m;
    cin >> m;
    vector<int> worker(m);
    for (int i = 0; i < m; i++) cin >> worker[i];

    // Write your solution here.
    // Sort jobs by difficulty and workers by ability. Sweep workers in
    // increasing order, advancing a job pointer through newly unlocked
    // jobs and tracking the running best profit. Add that best to the
    // total for each worker. Print the total.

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
        int[] difficulty = new int[n];
        for (int i = 0; i < n; i++) difficulty[i] = sc.nextInt();
        int[] profit = new int[n];
        for (int i = 0; i < n; i++) profit[i] = sc.nextInt();
        int m = sc.nextInt();
        int[] worker = new int[m];
        for (int i = 0; i < m; i++) worker[i] = sc.nextInt();

        // Write your solution here.
        // Sort jobs by difficulty and workers by ability. Sweep workers in
        // increasing order, advancing a job pointer through newly unlocked
        // jobs and tracking the running best profit. Add that best to the
        // total for each worker. Print the total.
    }
}

```

**python**

```python
def main():
    n = int(input())
    difficulty = list(map(int, input().split()))
    profit = list(map(int, input().split()))
    m = int(input())
    worker = list(map(int, input().split()))

    # Write your solution here.
    # Sort jobs by difficulty and workers by ability. Sweep workers in
    # increasing order, advancing a job pointer through newly unlocked
    # jobs and tracking the running best profit. Add that best to the
    # total for each worker. Print the total.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(data[idx++]);
const difficulty = data[idx++].split(' ').map(Number);
const profit = data[idx++].split(' ').map(Number);
const m = parseInt(data[idx++]);
const worker = data[idx++].split(' ').map(Number);

// Write your solution here.
// Sort jobs by difficulty and workers by ability. Sweep workers in
// increasing order, advancing a job pointer through newly unlocked
// jobs and tracking the running best profit. Add that best to the
// total for each worker. Print the total.

```

## Sample test cases

**Test 1**

Input:

```
5
2 4 6 8 10
10 20 30 40 50
4
4 5 6 7
```

Expected output:

```
100
```
**Test 2**

Input:

```
3
85 47 57
24 66 99
3
40 25 25
```

Expected output:

```
0
```

