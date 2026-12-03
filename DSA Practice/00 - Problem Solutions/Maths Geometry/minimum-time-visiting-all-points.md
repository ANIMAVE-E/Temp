# Minimum Time Visiting All Points

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: math, geometry, arrays · Category: Maths Geometry

> Brute force to optimized: simulating every one second step versus the Chebyshev distance formula.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-time-visiting-all-points  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-time-visiting-all-points

## 1. Problem Statement

**Problem Summary:** Visit points in order where each second you can move one unit horizontally, vertically or diagonally. Return the minimum total time.

| Aspect | Detail |
|---|---|
| Input | A list of points to visit in order |
| Output | Minimum number of seconds |
| Key Insight | The time between two points is max(\|dx\|, \|dy\|), the Chebyshev distance |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Moves in 8 directions with equal cost | Chebyshev distance |
| Points must be visited in order | Sum the cost of each consecutive pair |
| Small coordinates | Even simulation works, but a formula is simpler |

---

## 3. Understand the Problem

Between two consecutive points we need to cover |dx| horizontal units and |dy| vertical units. A diagonal move covers one of each in a single second, so we move diagonally min(|dx|, |dy|) times and then straight for the remaining |dx| - |dy| or |dy| - |dx| units. In total that is max(|dx|, |dy|) seconds, and we can never do better because each second reduces each of |dx| and |dy| by at most one.

> **Analogy: The King on a Chessboard**
> 
> A chess king moves one square in any direction, including diagonals. The number of moves it needs to reach a square is the larger of the row distance and the column distance. Here you are the king.

---

## 4. Understand with Examples

### Example: [1,1] to [3,4]

dx = 2, dy = 3. max = 3 seconds: two diagonal moves and one vertical move.

### Example: [3,4] to [-1,0]

dx = 4, dy = 4. max = 4 seconds, all diagonal. Total 7.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Each second changes x by at most 1 and y by at most 1.  
>   
> Observation 2: So at least max(|dx|, |dy|) seconds are needed.  
>   
> Observation 3: Diagonals first, then straight moves, achieves exactly that.

The answer is the sum of max(|dx|, |dy|) over consecutive pairs.

---

## 6. Brute Force Solution

Simulate the walk. From the current position, step one unit towards the next point on each axis that still differs (a diagonal step when both differ), count one second per step, and continue until all points are visited.

**python**

```python
def min_time_to_visit_all_points(points):
    t = 0
    x, y = points[0]
    for tx, ty in points[1:]:
        while (x, y) != (tx, ty):
            if x < tx:
                x += 1
            elif x > tx:
                x -= 1
            if y < ty:
                y += 1
            elif y > ty:
                y -= 1
            t += 1
    return t
```

**java**

```java
class Solution {
    public int minTimeToVisitAllPoints(int[][] points) {
        int t = 0, x = points[0][0], y = points[0][1];
        for (int i = 1; i < points.length; i++) {
            int tx = points[i][0], ty = points[i][1];
            while (x != tx || y != ty) {
                x += Integer.compare(tx, x);
                y += Integer.compare(ty, y);
                t++;
            }
        }
        return t;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minTimeToVisitAllPoints(vector<vector<int>>& points) {
        int t = 0, x = points[0][0], y = points[0][1];
        for (int i = 1; i < (int)points.size(); i++) {
            int tx = points[i][0], ty = points[i][1];
            while (x != tx || y != ty) {
                x += (tx > x) - (tx < x);
                y += (ty > y) - (ty < y);
                t++;
            }
        }
        return t;
    }
};
```

### Why the code is written this way

- Moving on both axes at once is a diagonal step and is never worse.
- Each loop iteration is exactly one second.
- The walk follows the required visiting order.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(total distance), up to about 2000 steps per pair.  
> **Space:** O(1).

**Limitation:** it walks every single step even though we can compute how many steps the greedy walk takes directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The greedy walk takes min(|dx|, |dy|) diagonal steps plus ||dx| - |dy|| straight steps, which adds up to max(|dx|, |dy|). So we add that value for every consecutive pair instead of simulating.

Sum of Chebyshev distances between consecutive points.

---

## 9. Optimized Solution

### Dry run for points = [[1,1],[3,4],[-1,0]]

| Pair | \|dx\| | \|dy\| | max | Total |
|---|---|---|---|---|
| [1,1] -> [3,4] | 2 | 3 | 3 | 3 |
| [3,4] -> [-1,0] | 4 | 4 | 4 | 7 |

**python**

```python
def min_time_to_visit_all_points(points):
    total = 0
    for (x1, y1), (x2, y2) in zip(points, points[1:]):
        total += max(abs(x2 - x1), abs(y2 - y1))
    return total
```

**java**

```java
class Solution {
    public int minTimeToVisitAllPoints(int[][] points) {
        int total = 0;
        for (int i = 1; i < points.length; i++) {
            total += Math.max(Math.abs(points[i][0] - points[i - 1][0]), Math.abs(points[i][1] - points[i - 1][1]));
        }
        return total;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minTimeToVisitAllPoints(vector<vector<int>>& points) {
        int total = 0;
        for (int i = 1; i < (int)points.size(); i++) {
            total += max(abs(points[i][0] - points[i - 1][0]), abs(points[i][1] - points[i - 1][1]));
        }
        return total;
    }
};
```

### Why This Works

Each second reduces |dx| by at most 1 and |dy| by at most 1, so at least max(|dx|, |dy|) seconds are needed between two points. Moving diagonally while both differ and then straight achieves exactly that many seconds. The visiting order is fixed, so the total is the sum over consecutive pairs.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Step by step simulation | O(total distance) | O(1) | Shows the greedy idea. |
| Chebyshev distance sum | O(n) | O(1) | Recommended. |

---

## 11. Key Takeaways

Know the three grid distances: Manhattan (4 directions), Chebyshev (8 directions, diagonals cost 1) and Euclidean. Matching the movement rules to the right distance often solves the problem instantly.

### Common Mistakes

- Using Manhattan distance |dx| + |dy|, which ignores diagonal moves.
- Using Euclidean distance with square roots.
- Summing distances from the first point instead of between consecutive points.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single point | 0 seconds. |
| Repeated consecutive points | 0 seconds for that pair. |
| Pure horizontal or vertical moves | max reduces to \|dx\| or \|dy\|. |

### Interview Tips

Mention the chess king. It instantly communicates why the answer is max(|dx|, |dy|).

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"diagonal moves cost 2 seconds"**, think: then diagonals give no benefit and the answer becomes the Manhattan distance |dx| + |dy|.

### Interview Follow-up Questions

- What if you could visit the points in any order?
- What if some cells were blocked?
- How would you compute the answer if diagonal moves cost 1.5 seconds?

### Pattern Connections

- Minimum Knight Moves (grid distance with other moves).
- Shortest Path in Binary Matrix (8 direction BFS).
- Escape The Ghosts (Manhattan distance).

> **Complexity Summary**
> 
> Simulation is proportional to the distance covered; the formula is O(n).

---

## 12. Final Summary

- **Pattern:** Chebyshev distance.
- **Pair cost:** max(|dx|, |dy|).
- **Answer:** sum over consecutive pairs.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

On a 2D plane, there are n points with integer coordinates points[i] = [xi, yi]. Return the minimum time in seconds to visit all the points in the order given by points.

You can move according to these rules:
- In 1 second, you can either move vertically by one unit, move horizontally by one unit, or move diagonally sqrt(2) units (in other words, move one unit vertically then one unit horizontally in 1 second).
- You have to visit the points in the same order as they appear in the array.
- You are allowed to pass through points that appear later in the order, but these do not count as visits.

Input format: the first line is n. Each of the next n lines has two integers x and y.

Output format: a single integer, the minimum number of seconds.

## Examples

**Example 1**

```
Input:  points = [[1,1],[3,4],[-1,0]]
Output: 7
```

One optimal path is [1,1] -> [2,2] -> [3,3] -> [3,4] -> [2,3] -> [1,2] -> [0,1] -> [-1,0]. Time from [1,1] to [3,4] = 3 seconds, and from [3,4] to [-1,0] = 4 seconds. Total time = 7 seconds.
**Example 2**

```
Input:  points = [[3,2],[-2,2]]
Output: 5
```

The points are on the same row, so we move 5 units left.

## Constraints

- `points.length == n`
- `1 <= n <= 100`
- `points[i].length == 2`
- `-1000 <= points[i][0], points[i][1] <= 1000`

## Hints

<details><summary>Hint 1</summary>

Look at one pair of consecutive points at a time.

</details>

<details><summary>Hint 2</summary>

Diagonal moves reduce both dx and dy by 1 in a single second.

</details>

<details><summary>Hint 3</summary>

The time between two points is max(|dx|, |dy|).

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
3
1 1
3 4
-1 0
```

Expected output:

```
7
```
**Test 2**

Input:

```
2
3 2
-2 2
```

Expected output:

```
5
```

