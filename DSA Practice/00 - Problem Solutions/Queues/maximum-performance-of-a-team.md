# Maximum Performance of a Team

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: Queue, Heap, Greedy, Sorting · Category: Queues

> Maximize speed-sum times minimum-efficiency for a team of at most k engineers, using an efficiency-descending sweep with a size-capped min-heap.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-performance-of-a-team  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-performance-of-a-team

## 1. Problem Statement

There are n engineers, each with a speed[i] and efficiency[i]. Choose at most k engineers to form a team maximizing the team's performance, defined as (sum of the chosen engineers' speeds) multiplied by (the minimum efficiency among the chosen engineers). Return the maximum performance modulo 10^9 + 7.

![](../images/maximum-performance-of-a-team/1785058865307-573072527.png)

*Processing engineers from highest to lowest efficiency lets a min-heap of speeds evaluate every possible minimum-efficiency team.*

| Field | Details |
|---|---|
| Input | speed[] and efficiency[] (both length n), k (max team size) |
| Performance formula | (sum of chosen speeds) * (minimum chosen efficiency) |
| Team size | At most k engineers, at least 1 |
| Output | Maximum achievable performance, modulo 10^9 + 7 |

---

## 2. Pattern Detection

The performance formula multiplies a SUM (speeds) by a MIN (efficiency). Whenever the minimum of a chosen set is one of the two factors, sorting by that quantity and processing in order lets each element take a turn being "the minimum," since a team's effective efficiency is always the last (smallest efficiency) member added when processing in descending efficiency order.

> 💡 **Connection**
> 
> A min-heap that evicts the smallest speed once the team exceeds k members is the natural tool for maintaining "the k fastest engineers seen so far," a queue-like priority structure.

---

## 3. Understand the Problem

Picture a team captain assembling a roster of at most k players. Each player has a speed rating and a skill rating; the team's overall score is total speed times the WEAKEST skill rating on the team, since the team is only as strong as its weakest link. The captain wants to try every possible "weakest link" and, for that choice, keep only the fastest players whose skill is at least that strong.

![](../images/maximum-performance-of-a-team/1785058866999-219089602.png)

*Each engineer, processed in efficiency order, gets a turn as the team's bottleneck skill.*

- If engineers are processed from highest to lowest efficiency, the current engineer is always the lowest-efficiency member of any team formed from itself plus previously processed engineers.
- For that fixed minimum efficiency, the best team includes the current engineer plus the (k-1) fastest OTHER previously-seen engineers.
- A min-heap of size at most k, keyed by speed, naturally maintains "the k fastest engineers with efficiency at least the current one."

---

## 4. Understand with Examples

n = 6, speed = [2,10,3,1,5,8], efficiency = [5,4,3,9,7,2], k = 2. Sorted by efficiency descending: (eff=9,spd=1), (eff=7,spd=5), (eff=5,spd=2), (eff=4,spd=10), (eff=3,spd=3), (eff=2,spd=8).

| Efficiency processed | Speed | Heap after insert/evict | Speed sum | Performance | Best so far |
|---|---|---|---|---|---|
| 9 | 1 | [1] | 1 | 9 | 9 |
| 7 | 5 | [1, 5] | 6 | 42 | 42 |
| 5 | 2 | [2, 5] (evicted 1) | 7 | 35 | 42 |
| 4 | 10 | [5, 10] (evicted 2) | 15 | 60 | 60 |
| 3 | 3 | [5, 10] (evicted 3) | 15 | 45 | 60 |
| 2 | 8 | [8, 10] (evicted 5) | 18 | 36 | 60 |

> **Answer**
> 
> The maximum performance is 60, achieved at efficiency 4 with the team of engineers having speeds 5 and 10 (total speed 15, times minimum efficiency 4 = 60), matching the expected output.

---

## 5. How Should We Think?

A brute-force approach tries every possible subset of size up to k, computing each subset's speed sum and minimum efficiency directly. This is correct but exponential, far too slow for realistic n.

Sorting by efficiency descending and processing one engineer at a time fixes the minimum-efficiency-so-far to exactly the current engineer's efficiency, since every LATER engineer processed will have equal or lower efficiency. This turns "try every possible minimum efficiency" into a single linear pass, with a min-heap efficiently maintaining the best (fastest) k-or-fewer engineers eligible at each step.

---

## 6. Brute Force Solution

Recursively enumerate every subset of size at most k, computing speed sum and minimum efficiency for each, tracking the best performance found.

**python**

```python
def max_performance(n, speed, efficiency, k):
    MOD = 10 ** 9 + 7
    best = 0

    def backtrack(start, chosen):
        nonlocal best
        if chosen:
            total_speed = sum(speed[i] for i in chosen)
            min_eff = min(efficiency[i] for i in chosen)
            best = max(best, total_speed * min_eff)
        if len(chosen) == k or start == n:
            return
        for i in range(start, n):
            backtrack(i + 1, chosen + [i])

    backtrack(0, [])
    return best % MOD


if __name__ == "__main__":
    print(max_performance(6, [2, 10, 3, 1, 5, 8], [5, 4, 3, 9, 7, 2], 2))
    print(max_performance(6, [2, 10, 3, 1, 5, 8], [5, 4, 3, 9, 7, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    static int n, k;
    static int[] speed, efficiency;
    static long best;
    static final long MOD = 1000000007L;

    static int maxPerformance(int nEng, int[] spd, int[] eff, int kLimit) {
        n = nEng; speed = spd; efficiency = eff; k = kLimit; best = 0;
        backtrack(0, new ArrayList<>());
        return (int) (best % MOD);
    }

    static void backtrack(int start, List<Integer> chosen) {
        if (!chosen.isEmpty()) {
            long totalSpeed = 0;
            int minEff = Integer.MAX_VALUE;
            for (int i : chosen) {
                totalSpeed += speed[i];
                minEff = Math.min(minEff, efficiency[i]);
            }
            best = Math.max(best, totalSpeed * minEff);
        }
        if (chosen.size() == k || start == n) return;
        for (int i = start; i < n; i++) {
            chosen.add(i);
            backtrack(i + 1, chosen);
            chosen.remove(chosen.size() - 1);
        }
    }

    public static void main(String[] args) {
        System.out.println(maxPerformance(6, new int[]{2, 10, 3, 1, 5, 8}, new int[]{5, 4, 3, 9, 7, 2}, 2));
        System.out.println(maxPerformance(6, new int[]{2, 10, 3, 1, 5, 8}, new int[]{5, 4, 3, 9, 7, 2}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long best;
int n, k;
vector<int> speedArr, effArr;

void backtrack(int start, vector<int>& chosen) {
    if (!chosen.empty()) {
        long long totalSpeed = 0;
        int minEff = INT_MAX;
        for (int i : chosen) {
            totalSpeed += speedArr[i];
            minEff = min(minEff, effArr[i]);
        }
        best = max(best, totalSpeed * minEff);
    }
    if ((int)chosen.size() == k || start == n) return;
    for (int i = start; i < n; i++) {
        chosen.push_back(i);
        backtrack(i + 1, chosen);
        chosen.pop_back();
    }
}

int maxPerformance(int nEng, vector<int>& speed, vector<int>& efficiency, int kLimit) {
    n = nEng; speedArr = speed; effArr = efficiency; k = kLimit; best = 0;
    vector<int> chosen;
    backtrack(0, chosen);
    const long long MOD = 1000000007LL;
    return (int)(best % MOD);
}

int main() {
    vector<int> speed1 = {2, 10, 3, 1, 5, 8};
    vector<int> eff1 = {5, 4, 3, 9, 7, 2};
    cout << maxPerformance(6, speed1, eff1, 2) << endl;
    vector<int> speed2 = {2, 10, 3, 1, 5, 8};
    vector<int> eff2 = {5, 4, 3, 9, 7, 2};
    cout << maxPerformance(6, speed2, eff2, 3) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(C(n, k) * k) | Enumerates every subset of size up to k, each costing O(k) to evaluate |
| Space | O(k) | Recursion depth and the chosen list |

> **Bottleneck**
> 
> The number of subsets grows combinatorially, making this infeasible for n up to 10^5 as in the actual constraints.

---

## 8. Optimize the Solution

Sort engineers by efficiency descending. Maintain a min-heap of speeds with at most k elements. For each engineer in order, add their speed to the heap and to a running speed sum; if the heap now exceeds k elements, evict the smallest speed (subtracting it from the running sum), since that engineer is no longer among the k fastest available at this efficiency level. After each insertion/eviction, compute speedSum * currentEfficiency and update the best answer.

- Sort by efficiency descending, O(n log n).
- Maintain a min-heap of speeds capped at size k, each insertion/eviction O(log k).
- The current engineer's efficiency is always the true minimum for any team formed from the heap's current contents, since all later engineers have equal or lower efficiency.

---

## 9. Optimized Solution

**python**

```python
import heapq


def max_performance(n, speed, efficiency, k):
    MOD = 10 ** 9 + 7
    engineers = sorted(zip(efficiency, speed), reverse=True)

    heap = []
    speed_sum = 0
    best = 0

    for eff, spd in engineers:
        heapq.heappush(heap, spd)
        speed_sum += spd
        if len(heap) > k:
            speed_sum -= heapq.heappop(heap)
        best = max(best, speed_sum * eff)

    return best % MOD


if __name__ == "__main__":
    print(max_performance(6, [2, 10, 3, 1, 5, 8], [5, 4, 3, 9, 7, 2], 2))
    print(max_performance(6, [2, 10, 3, 1, 5, 8], [5, 4, 3, 9, 7, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    static int maxPerformance(int n, int[] speed, int[] efficiency, int k) {
        Integer[] idx = new Integer[n];
        for (int i = 0; i < n; i++) idx[i] = i;
        Arrays.sort(idx, (a, b) -> efficiency[b] - efficiency[a]);

        PriorityQueue<Integer> heap = new PriorityQueue<>();
        long speedSum = 0;
        long best = 0;
        final long MOD = 1000000007L;

        for (int i : idx) {
            heap.add(speed[i]);
            speedSum += speed[i];
            if (heap.size() > k) {
                speedSum -= heap.poll();
            }
            best = Math.max(best, speedSum * efficiency[i]);
        }
        return (int) (best % MOD);
    }

    public static void main(String[] args) {
        System.out.println(maxPerformance(6, new int[]{2, 10, 3, 1, 5, 8}, new int[]{5, 4, 3, 9, 7, 2}, 2));
        System.out.println(maxPerformance(6, new int[]{2, 10, 3, 1, 5, 8}, new int[]{5, 4, 3, 9, 7, 2}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxPerformance(int n, vector<int>& speed, vector<int>& efficiency, int k) {
    vector<int> idx(n);
    for (int i = 0; i < n; i++) idx[i] = i;
    sort(idx.begin(), idx.end(), [&](int a, int b) { return efficiency[a] > efficiency[b]; });

    priority_queue<int, vector<int>, greater<int>> heap;
    long long speedSum = 0;
    long long best = 0;
    const long long MOD = 1000000007LL;

    for (int i : idx) {
        heap.push(speed[i]);
        speedSum += speed[i];
        if ((int)heap.size() > k) {
            speedSum -= heap.top();
            heap.pop();
        }
        best = max(best, speedSum * efficiency[i]);
    }
    return (int)(best % MOD);
}

int main() {
    vector<int> speed1 = {2, 10, 3, 1, 5, 8};
    vector<int> eff1 = {5, 4, 3, 9, 7, 2};
    cout << maxPerformance(6, speed1, eff1, 2) << endl;
    vector<int> speed2 = {2, 10, 3, 1, 5, 8};
    vector<int> eff2 = {5, 4, 3, 9, 7, 2};
    cout << maxPerformance(6, speed2, eff2, 3) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, subset enumeration | O(C(n, k) * k) | O(k) |
| Optimized, sort + min-heap | O(n log n) | O(n) |

---

## 11. Key Takeaways

- When a formula multiplies a sum by a minimum, sort by the "minimum" quantity descending so each element takes exactly one turn as the effective minimum.
- A min-heap capped at size k is the standard way to maintain "the k best (here, fastest) eligible items seen so far."
- This sort-then-heap pattern generalizes to any "maximize sum times bottleneck" optimization problem.

---

## 12. Final Summary

Maximum Performance of a Team is solved by sorting engineers by efficiency descending, so each engineer in turn represents the true minimum efficiency of any team formed so far, then maintaining a size-k min-heap of speeds to always keep the fastest eligible engineers. This turns an exponential subset search into an O(n log n) sort-and-heap sweep.

---

# Practice in the code editor

## Problem

You are given two integers n and k and two integer arrays speed and efficiency both of length n. There are n engineers numbered from 1 to n. speed[i] and efficiency[i] represent the speed and efficiency of the ith engineer respectively.

Choose at most k different engineers out of the n engineers to form a team with the maximum performance.

The performance of a team is the sum of its engineers' speeds multiplied by the minimum efficiency among its engineers.

Return the maximum performance of this team. Since the answer can be a huge number, return it modulo 10^9 + 7.

The team must contain at least one engineer. Maximize the real performance first and only then take the remainder modulo 10^9 + 7; do not compare values after the modulo.

Input format: The first line contains two integers n and k. The second line contains the n integers of speed. The third line contains the n integers of efficiency.

Output format: Print a single integer, the maximum performance modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  n = 6, speed = [2,10,3,1,5,8], efficiency = [5,4,3,9,7,2], k = 2
Output: 60
```

We have the maximum performance of the team by selecting engineer 2 (with speed=10 and efficiency=4) and engineer 5 (with speed=5 and efficiency=7). That is, performance = (10 + 5) * min(4, 7) = 60.
**Example 2**

```
Input:  n = 6, speed = [2,10,3,1,5,8], efficiency = [5,4,3,9,7,2], k = 3
Output: 68
```

This is the same example as the first but k = 3. We can select engineer 1, engineer 2 and engineer 5 to get the maximum performance of the team. That is, performance = (2 + 10 + 5) * min(5, 4, 7) = 68.
**Example 3**

```
Input:  n = 6, speed = [2,10,3,1,5,8], efficiency = [5,4,3,9,7,2], k = 4
Output: 72
```

Select engineers 1, 2, 4 and 5. The performance is (2 + 10 + 1 + 5) * min(5, 4, 9, 7) = 18 * 4 = 72.

## Constraints

- `1 <= k <= n <= 10^5`
- `speed.length == n`
- `efficiency.length == n`
- `1 <= speed[i] <= 10^5`
- `1 <= efficiency[i] <= 10^8`

## Hints

<details><summary>Hint 1</summary>

Sort engineers by efficiency descending; processing in this order, the current engineer is always the true minimum efficiency of any team formed from itself plus already-processed engineers.

</details>

<details><summary>Hint 2</summary>

Maintain a min-heap of speeds capped at size k, representing the fastest eligible engineers seen so far.

</details>

<details><summary>Hint 3</summary>

At each engineer, after updating the heap, compute (sum of speeds in heap) * (current engineer's efficiency) and track the running maximum.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> speed(n), efficiency(n);
    for (int i = 0; i < n; i++) cin >> speed[i];
    for (int i = 0; i < n; i++) cin >> efficiency[i];

    // Write your solution here.
    // Sort engineer indices by efficiency descending. Maintain a
    // min-heap of speeds capped at size k; each step, add the current
    // speed, evict the smallest if size exceeds k, then track
    // speedSum * currentEfficiency. Print the max, mod 1e9+7.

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
        int[] speed = new int[n];
        for (int i = 0; i < n; i++) speed[i] = sc.nextInt();
        int[] efficiency = new int[n];
        for (int i = 0; i < n; i++) efficiency[i] = sc.nextInt();

        // Write your solution here.
        // Sort engineer indices by efficiency descending. Maintain a
        // min-heap of speeds capped at size k; each step, add the current
        // speed, evict the smallest if size exceeds k, then track
        // speedSum * currentEfficiency. Print the max, mod 1e9+7.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    speed = list(map(int, input().split()))
    efficiency = list(map(int, input().split()))

    # Write your solution here.
    # Sort engineer indices by efficiency descending. Maintain a
    # min-heap of speeds capped at size k; each step, add the current
    # speed, evict the smallest if size exceeds k, then track
    # speed_sum * current_efficiency. Print the max, mod 1e9+7.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const speed = data[1].split(' ').map(Number);
const efficiency = data[2].split(' ').map(Number);

// Write your solution here.
// Sort engineer indices by efficiency descending. Maintain a
// min-heap of speeds capped at size k; each step, add the current
// speed, evict the smallest if size exceeds k, then track
// speedSum * currentEfficiency. Print the max, mod 1e9+7.

```

## Sample test cases

**Test 1**

Input:

```
6 2
2 10 3 1 5 8
5 4 3 9 7 2
```

Expected output:

```
60
```
**Test 2**

Input:

```
6 3
2 10 3 1 5 8
5 4 3 9 7 2
```

Expected output:

```
68
```
**Test 3**

Input:

```
6 4
2 10 3 1 5 8
5 4 3 9 7 2
```

Expected output:

```
72
```

