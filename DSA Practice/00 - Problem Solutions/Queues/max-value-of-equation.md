# Max Value of Equation

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: arrays, sliding window, monotonic queue, heap · Category: Queues

> Brute force to optimized: checking every pair of points versus a monotonic deque that tracks the best earlier point inside a sliding window.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/max-value-of-equation  
Code editor: https://algorithmxlr8.io/solve-dsa/max-value-of-equation

## 1. Problem Statement

**Problem Summary:** Points are sorted by x. Among all pairs i < j whose x distance is at most k, find the largest value of yi + yj + |xi - xj|.

| Aspect | Detail |
|---|---|
| Input | Points sorted by strictly increasing x, and an integer k |
| Output | The maximum of yi + yj + \|xi - xj\| over pairs with \|xi - xj\| <= k |
| Key Insight | For i < j the value splits into (yj + xj) + (yi - xi), so we need the max of yi - xi in a window |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Points sorted by x with a distance limit k | Sliding window over x |
| Maximise a sum that splits into a part for i and a part for j | Keep the best earlier part, then add the current part |
| Best value inside a moving window | Monotonic deque (or a max heap with lazy removal) |

---

## 3. Understand the Problem

Since x is strictly increasing, for i = xj - k. As j moves right, this window of allowed i also moves right, so the problem becomes a sliding window maximum.

> **Analogy: The Best Partner Still in Range**
> 
> Imagine walking along a line of people and pairing yourself with someone behind you. Each person has a score of yi - xi, and your own contribution is yj + xj. People more than k steps behind can no longer hear you. You want a list of candidates, best first, from which people who are out of range or clearly worse than someone newer are crossed off.

---

## 4. Understand with Examples

### Example: points = [[1,3],[2,0],[5,10],[6,-10]], k = 1

At j = 1, the point (1,3) is in range and has yi - xi = 2, so the value is 2 + (0 + 2) = 4. At j = 3 only (5,10) is in range, giving 5 + (-10 + 6) = 1. The answer is 4.

### Example: points = [[0,0],[3,0],[9,2]], k = 3

At j = 1, (0,0) is exactly 3 away and gives 0 + 3 = 3. At j = 2 nothing is within 3, so the answer is 3.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: With sorted x, |xi - xj| = xj - xi, so the value is (yj + xj) + (yi - xi).  
>   
> Observation 2: The allowed i for point j are those with xi >= xj - k, a window that only moves to the right.  
>   
> Observation 3: An older point with a smaller or equal yi - xi than a newer point can never be the best again, because it also leaves the window first.

So the task is a sliding window maximum on the values yi - xi, which a monotonic deque answers in O(1) amortised per point.

---

## 6. Brute Force Solution

Try every pair i < j. Because x is sorted, once xj - xi exceeds k for some j, every later j is even further away, so the inner loop can stop. Keep the largest value seen.

**python**

```python
def find_max_value_of_equation(points, k):
    best = float("-inf")
    n = len(points)
    for i in range(n):
        for j in range(i + 1, n):
            if points[j][0] - points[i][0] > k:
                break
            value = points[i][1] + points[j][1] + points[j][0] - points[i][0]
            best = max(best, value)
    return best
```

**java**

```java
class Solution {
    public int findMaxValueOfEquation(int[][] points, int k) {
        int best = Integer.MIN_VALUE;
        int n = points.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if (points[j][0] - points[i][0] > k) break;
                int value = points[i][1] + points[j][1] + points[j][0] - points[i][0];
                best = Math.max(best, value);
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

class Solution {
public:
    int findMaxValueOfEquation(vector<vector<int>>& points, int k) {
        int best = INT_MIN;
        int n = points.size();
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                if (points[j][0] - points[i][0] > k) break;
                int value = points[i][1] + points[j][1] + points[j][0] - points[i][0];
                best = max(best, value);
            }
        }
        return best;
    }
};
```

### Why the code is written this way

- Sorted x means |xi - xj| = xj - xi for i < j, so no abs call is needed.
- The early break is valid because x keeps growing, so the distance only gets larger.
- All values stay within about 4 * 10^8, which fits in a 32 bit int.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, when k is large and every pair is within range.  
> **Space:** O(1).

**Limitation:** with 10^5 points and k = 2 * 10^8 every pair is in range, which is about 5 * 10^9 pair checks.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Rewrite the value as (yj + xj) + (yi - xi). For each j we need the maximum yi - xi over earlier points with xj - xi <= k. A max heap of (yi - xi, xi) works: pop the top while it is out of range, then use it, giving O(n log n). We can do better with a deque. Keep earlier points in increasing x order with strictly decreasing yi - xi. For point j, first drop points from the front whose x is more than k behind xj. The front is now the best partner, so update the answer. Then, before pushing point j, drop points from the back whose yi - xi is not larger than yj - xj, because point j is newer, stays in range longer and is at least as good. Each point enters and leaves the deque once.

Split the equation, then answer "best earlier yi - xi in range" with a monotonic deque, giving linear time.

---

## 9. Optimized Solution

### Dry run for points = [[1,3],[2,0],[5,10],[6,-10]], k = 1

| Point (x, y) | Removed from front | Front used | Candidate | best | Deque after push (y - x, x) |
|---|---|---|---|---|---|
| (1, 3) | none | deque empty | none | -inf | [(2, 1)] |
| (2, 0) | none | (2, 1) | 2 + 0 + 2 = 4 | 4 | [(2, 1), (-2, 2)] |
| (5, 10) | (2, 1) and (-2, 2) | deque empty | none | 4 | [(5, 5)] |
| (6, -10) | none | (5, 5) | 5 + (-10) + 6 = 1 | 4 | [(5, 5), (-16, 6)] |

**python**

```python
from collections import deque


def find_max_value_of_equation(points, k):
    dq = deque()
    best = float("-inf")
    for x, y in points:
        while dq and x - dq[0][1] > k:
            dq.popleft()
        if dq:
            best = max(best, dq[0][0] + y + x)
        while dq and dq[-1][0] <= y - x:
            dq.pop()
        dq.append((y - x, x))
    return best
```

**java**

```java
import java.util.*;

class Solution {
    public int findMaxValueOfEquation(int[][] points, int k) {
        Deque<int[]> dq = new ArrayDeque<>();
        int best = Integer.MIN_VALUE;
        for (int[] p : points) {
            int x = p[0], y = p[1];
            while (!dq.isEmpty() && x - dq.peekFirst()[1] > k) dq.pollFirst();
            if (!dq.isEmpty()) best = Math.max(best, dq.peekFirst()[0] + y + x);
            while (!dq.isEmpty() && dq.peekLast()[0] <= y - x) dq.pollLast();
            dq.offerLast(new int[]{y - x, x});
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int findMaxValueOfEquation(vector<vector<int>>& points, int k) {
        deque<pair<int, int>> dq;
        int best = INT_MIN;
        for (auto& p : points) {
            int x = p[0], y = p[1];
            while (!dq.empty() && x - dq.front().second > k) dq.pop_front();
            if (!dq.empty()) best = max(best, dq.front().first + y + x);
            while (!dq.empty() && dq.back().first <= y - x) dq.pop_back();
            dq.push_back({y - x, x});
        }
        return best;
    }
};
```

### Why This Works

The deque always holds earlier points in increasing x order with strictly decreasing y - x. Points removed from the front are more than k behind the current x, and since x only grows they are out of range for every later point too. Points removed from the back have y - x no larger than the new point's, and they leave the window before it, so they can never be a strictly better partner. Therefore, after the front cleanup, the front is the earlier in range point with the largest yi - xi, and adding yj + xj gives the best value that ends at j. Taking the maximum over all j gives the answer.

> **Time and Space Complexity**
> 
> **Time:** O(n), each point is added to and removed from the deque at most once.  
> **Space:** O(n) for the deque in the worst case.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every pair | O(n^2) | O(1) | Good starting point, too slow for 10^5. |
| Max heap with lazy removal | O(n log n) | O(n) | Accepted and easy to reason about. |
| Monotonic deque | O(n) | O(n) | Recommended: the optimal sliding window maximum. |

---

## 11. Key Takeaways

When a pair objective splits into f(i) + g(j) and i must stay within a window behind j, the problem becomes "maximum of f in a sliding window". A monotonic deque answers that in amortised O(1) per step.

### Common Mistakes

- Computing the candidate after pushing the current point, which pairs a point with itself.
- Forgetting to remove out of range points from the front before reading the maximum.
- Storing only y - x in the deque and losing the x needed to check the window.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Exactly one valid pair | Its value is the answer, even if negative. |
| k large enough to cover all points | The window is the whole prefix, so it becomes "best earlier y - x". |
| Extreme coordinates, k = 2 * 10^8 | Values reach 4 * 10^8, which still fits in a 32 bit int. |

### Interview Tips

Start by writing the algebra on the board: yi + yj + xj - xi = (yj + xj) + (yi - xi). Once the interviewer sees the split, the sliding window maximum idea follows naturally and is easy to justify.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the points are not sorted by x"**, think: sort them by x first. The algorithm then works on the sorted order with an extra O(n log n) for sorting.

### Interview Follow-up Questions

- How would you solve it with a priority queue instead of a deque?
- What changes if the condition were |xi - xj| >= k instead?
- How would you return the pair of indices that achieves the maximum?

### Pattern Connections

- Sliding Window Maximum (monotonic deque).
- Constrained Subsequence Sum (deque over a dp window).
- Shortest Subarray with Sum at Least K (monotonic deque on prefix sums).

> **Complexity Summary**
> 
> Checking every pair is O(n^2); a heap gives O(n log n); a monotonic deque gives O(n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** sliding window maximum with a monotonic deque.
- **Split:** value = (yj + xj) + (yi - xi).
- **Deque:** drop out of range points at the front, weaker points at the back.
- **Time:** O(n); **Space:** O(n).

---

# Practice in the code editor

## Problem

You are given an array points containing the coordinates of points on a 2D plane, sorted by the x-values, where points[i] = [xi, yi] such that xi < xj for all 1 <= i < j <= points.length. You are also given an integer k.

Return the maximum value of the equation yi + yj + |xi - xj| where |xi - xj| <= k and 1 <= i < j <= points.length.

It is guaranteed that there exists at least one pair of points that satisfy the constraint |xi - xj| <= k.

Input format: the first line is n. Each of the next n lines has two integers xi and yi, in increasing order of xi. The last line is k.

Output format: a single integer, the maximum value of the equation.

## Examples

**Example 1**

```
Input:  points = [[1,3],[2,0],[5,10],[6,-10]], k = 1
Output: 4
```

The first two points satisfy the condition |xi - xj| <= 1 and if we calculate the equation we get 3 + 0 + |1 - 2| = 4. Third and fourth points also satisfy the condition and give a value of 10 + -10 + |5 - 6| = 1. No other pairs satisfy the condition, so we return the max of 4 and 1.
**Example 2**

```
Input:  points = [[0,0],[3,0],[9,2]], k = 3
Output: 3
```

Only the first two points have an absolute difference of 3 or less in the x-values, and give the value of 0 + 0 + |0 - 3| = 3.

## Constraints

- `2 <= points.length <= 10^5`
- `points[i].length == 2`
- `-10^8 <= xi, yi <= 10^8`
- `0 <= k <= 2 * 10^8`
- `xi < xj for all 1 <= i < j <= points.length`
- `xi form a strictly increasing sequence.`

## Hints

<details><summary>Hint 1</summary>

Because x is sorted, for i < j the equation is (yj + xj) + (yi - xi).

</details>

<details><summary>Hint 2</summary>

For a fixed j, you need the largest yi - xi among earlier points with xj - xi <= k. That is a sliding window maximum.

</details>

<details><summary>Hint 3</summary>

Keep a deque of earlier points with decreasing yi - xi; drop points from the front when they fall out of range.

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
1 3
2 0
5 10
6 -10
1
```

Expected output:

```
4
```
**Test 2**

Input:

```
3
0 0
3 0
9 2
3
```

Expected output:

```
3
```

