# Collecting Packages

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: sorting, greedy, simulation · Category: Sorting And Searching

> Find the shortest, alphabetically smallest sequence of right and up moves visiting every given package location from the origin, or report impossibility, using a coordinate sort and feasibility check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1294b-collecting-packages  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1294b-collecting-packages

## Problem Statement

A robot starts at the origin of a grid and wants to visit every 1 of n given package locations, in any order, moving only right or up 1 step at a time. Find the shortest possible sequence of moves achieving this, and among every shortest sequence, the 1 that comes first alphabetically, or determine that no such sequence exists.

![A robot restricted to moving only right or up must visit every package location, and the goal is the shortest, alphabetically smallest such path.](../images/cf-1294b-collecting-packages/1786388996400-655259556.png)

*A robot restricted to moving only right or up must visit every package location, and the goal is the shortest, alphabetically smallest such path.*

| Field | Detail |
|---|---|
| Problem Summary | Find the shortest, alphabetically smallest sequence of right and up moves visiting every given package location from the origin, or report impossibility. |
| Input | The list of package coordinates. |
| Output | Whether a valid path exists, and if so, that shortest, alphabetically smallest path. |
| Constraints | The number of packages stays large enough that trying every possible visiting order directly is far too slow. |
| Requirements | Every move is either 1 step right or 1 step up, and every package location must be visited at some point along the path. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Coordinate sorting feasibility check, recognizing that since the robot's position can only ever move right or up, both coordinates must be simultaneously non decreasing across any valid visiting order. |
| Difficulty | Beginner |
| Tags | Sorting, Greedy, Simulation |
| Interview Focus | Recognizing that a visiting order is only feasible if sorting the packages by position never requires either coordinate to decrease, and that moving right before up within each segment keeps the resulting path alphabetically smallest. |

---

## Understand the Problem

Since the robot can only move right or up, both its horizontal and vertical position only ever increase as it travels. This means any valid order of visiting the packages must have both coordinates simultaneously non decreasing from 1 package to the next. Sorting the packages by their coordinates directly reveals whether such an order exists, and if it does, the total path length is always the same regardless of order, fixed by the final destination's coordinates alone.

> **A Simple Way to Picture This**
> 
> Picture laying out every package on the grid and asking whether they can be strung together into a staircase that only ever climbs up and to the right, never doubling back in either direction.

---

## Understand with Examples

### Example: packages at 1, 1 and 3, 2

Sorting these by position gives the order 1, 1 first, then 3, 2, and both coordinates increase from 1 package to the next, so this order is achievable. The path moves right once and up once to reach 1, 1, then right twice more and up once more to reach 3, 2, giving the full path R U R R U.

![Sorting the packages by position and checking both coordinates only ever increase confirms a valid visiting order exists.](../images/cf-1294b-collecting-packages/1786388999224-578624369.png)

*Sorting the packages by position and checking both coordinates only ever increase confirms a valid visiting order exists.*

### Example: packages at 2, 1 and 1, 2

Sorting these by position places 1, 2 before 2, 1, but the y coordinate would then decrease from 2 down to 1 when moving to the second package, which the robot can never do. No valid order exists, so the answer is that this is impossible.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since the robot only ever moves right or up, both its coordinates are non decreasing throughout the entire path.  
>   
> Observation 2: any valid visiting order of the packages must therefore also have both coordinates non decreasing from 1 stop to the next.  
>   
> Observation 3: sorting the packages by their coordinates and checking that neither coordinate ever decreases directly reveals whether a valid order exists.  
>   
> Observation 4: when a valid order exists, the total path length is always fixed, determined only by the final package's coordinates, since every right and up move is required regardless of order.  
>   
> Observation 5: within each segment between consecutive stops, moving right before moving up keeps the resulting path alphabetically as small as possible.

![Sorting by coordinates both confirms feasibility and directly constructs the required visiting order.](../images/cf-1294b-collecting-packages/1786389002419-884079038.png)

*Sorting by coordinates both confirms feasibility and directly constructs the required visiting order.*

This turns the problem into a single sort, a single feasibility check, and a direct construction of the path segment by segment.

---

## Brute Force Solution

A brute force approach might try every possible order of visiting the packages directly, checking for each order whether it is achievable using only right and up moves, and comparing the resulting paths to find the shortest, alphabetically smallest 1.

### Step by step algorithm

- Generate every possible order of visiting the given packages.
- For each order, check whether both coordinates are non decreasing from the origin through every package in that order.
- For every order that is achievable, construct the resulting path of right and up moves.
- Compare every achievable path, keeping the shortest 1, and among ties, the alphabetically smallest.
- Report the best path found, or that no valid order exists if none were achievable.

![Trying every possible visiting order directly repeats far more work than a single sort and feasibility check.](../images/cf-1294b-collecting-packages/1786389006489-479981705.png)

*Trying every possible visiting order directly repeats far more work than a single sort and feasibility check.*

**python**

```python
from itertools import permutations

def brute_force(points):
    best = None

    for perm in permutations(points):
        cx, cy = 0, 0
        segments = []
        valid = True
        for x, y in perm:
            if x < cx or y < cy:
                valid = False
                break
            segments.append("R" * (x - cx) + "U" * (y - cy))
            cx, cy = x, y
        if valid:
            path = "".join(segments)
            if best is None or len(path) < len(best) or (len(path) == len(best) and path < best):
                best = path

    return best
```

**java**

```java
static String bruteForce(int[][] points) {
    // Try every possible visiting order directly, checking feasibility
    // and comparing resulting paths for the shortest, smallest 1.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return null;
}
```

**cpp**

```cpp
string bruteForce(vector<pair<int,int>>& points) {
    // Try every possible visiting order directly, checking feasibility
    // and comparing resulting paths for the shortest, smallest 1.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "";
}
```

### Why the code is written this way

- Every possible visiting order is checked directly, guaranteeing correctness by exhaustive comparison.
- The feasibility check mirrors the robot's own movement restriction exactly.
- This approach works correctly on a small number of packages, but the number of possible orders grows factorially, far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Trying every possible order of visiting the packages means the number of orders to check grows factorially with the number of packages, which becomes completely impractical once the number of packages approaches the actual problem's guaranteed scale.

> **Time and Space Complexity**
> 
> Time: factorial in the number of packages, from trying every possible visiting order.  
> Space: proportional to the number of packages for each candidate path.

This motivates sorting the packages directly by their coordinates, replacing the factorial search with a single sort and a linear feasibility check.

---

## Optimize the Solution

Sort every package by its coordinates, then walk through them in that order, checking that neither coordinate ever decreases from 1 stop to the next, and building the path 1 segment at a time by moving right for every needed step before moving up for every needed step.

![Sorting once and walking through the packages in order replaces checking every possible visiting order entirely.](../images/cf-1294b-collecting-packages/1786389010992-135332433.png)

*Sorting once and walking through the packages in order replaces checking every possible visiting order entirely.*

- Sort every package by its coordinates, comparing the horizontal position first and the vertical position second.
- Starting from the origin, walk through the sorted packages 1 at a time.
- At each step, check that both coordinates of the next package are at least as large as the current position, reporting impossibility immediately if not.
- Append the required number of right moves, followed by the required number of up moves, to reach the next package.
- Repeat until every package has been visited, then report the completed path.

---

## Optimized Solution

### Dry run for packages at 1, 1 and 3, 2

Sorting places 1, 1 before 3, 2. From the origin, reaching 1, 1 needs 1 right move and 1 up move, giving R U. From 1, 1 to 3, 2 needs 2 more right moves and 1 more up move, giving R U. Combining these segments gives the full path R U R U, which is both feasible, since neither coordinate ever decreases, and alphabetically smallest, since every segment moves right before up.

### Why This Works

Since the robot's coordinates can only ever increase, sorting the packages by position and checking that neither coordinate decreases from 1 sorted package to the next exactly matches the only order in which the robot could possibly visit them. Whenever this check passes, the total path length is fixed by the final destination, so the only remaining choice is how the right and up moves are interleaved within each segment, and moving every right step before every up step in a segment always produces the alphabetically smallest possible arrangement for that segment.

![Placing every right move before every up move within a segment is what keeps the constructed path alphabetically smallest.](../images/cf-1294b-collecting-packages/1786389018717-419025152.png)

*Placing every right move before every up move within a segment is what keeps the constructed path alphabetically smallest.*

### Code walkthrough

**python**

```python
def solve(points):
    points = sorted(points)
    cx, cy = 0, 0
    path = []

    for x, y in points:
        if x < cx or y < cy:
            return None
        path.append("R" * (x - cx))
        path.append("U" * (y - cy))
        cx, cy = x, y

    return "".join(path)
```

**java**

```java
static String solve(int[][] points) {
    Arrays.sort(points, (a, b) -> a[0] != b[0] ? a[0] - b[0] : a[1] - b[1]);
    int cx = 0, cy = 0;
    StringBuilder sb = new StringBuilder();

    for (int[] p : points) {
        int x = p[0], y = p[1];
        if (x < cx || y < cy) return null;
        for (int i = 0; i < x - cx; i++) sb.append('R');
        for (int i = 0; i < y - cy; i++) sb.append('U');
        cx = x;
        cy = y;
    }
    return sb.toString();
}
```

**cpp**

```cpp
string solve(vector<pair<int,int>> points) {
    sort(points.begin(), points.end());
    int cx = 0, cy = 0;
    string path;

    for (auto& [x, y] : points) {
        if (x < cx || y < cy) return "";
        path += string(x - cx, 'R');
        path += string(y - cy, 'U');
        cx = x;
        cy = y;
    }
    return path;
}
```

---

## Further Optimization (If Possible)

Since sorting the packages takes the standard time for comparison based sorting, and the feasibility check and path construction each take time proportional to the number of packages and the final path length, this approach is already close to optimal, limited mainly by the unavoidable cost of sorting.

> **Why There Is Only One Real Rule Here**
> 
> Every package must be examined at least once, and sorting them is the fastest general way to establish a valid visiting order, so no further meaningful optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every visiting order) | Factorial in the number of packages | Proportional to the number of packages per candidate | Correct on tiny cases only, completely impractical at the actual problem's scale. |
| Sort and walk through feasibility check | O(number of packages times its logarithm) | O(the final path length) | The expected and correct approach, built directly from sorting. |

---

## Key Takeaways

The core idea is that a robot restricted to right and up moves can only visit packages in an order where both coordinates are simultaneously non decreasing, and sorting the packages directly reveals and constructs this order, with right moves placed before up moves in each segment for the alphabetically smallest result.

### Common Mistakes

- Forgetting to check both coordinates for the non decreasing requirement, only checking 1 of them.
- Interleaving right and up moves within a segment instead of placing every right move before every up move.
- Sorting by the wrong coordinate first, breaking ties incorrectly.
- Forgetting to handle the case where no valid order exists at all.

### Edge Cases

| Case | Detail |
|---|---|
| A single package | Correctly handled, with the path moving directly to that 1 location. |
| 2 packages sharing the same horizontal or vertical position | Correctly handled by the tie breaking order used during sorting. |
| Packages that cannot be reconciled into 1 order | Correctly reported as impossible. |
| Packages already given in a valid increasing order | Correctly handled the same way, regardless of the original input order. |

### Interview Tips

This problem rewards recognizing that a movement restriction directly translates into an ordering constraint on the points to visit, turning a seemingly combinatorial routing problem into a simple sort and check. Clearly explaining why right moves should come before up moves within each segment for the smallest alphabetical result demonstrates careful attention to secondary optimization criteria.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the robot could also move left or down, think about how the ordering constraint would disappear entirely, since any order would become reachable.  
>   
> If they say what if you needed the alphabetically largest path instead of the smallest, think about how moving up before right in each segment would achieve that instead.  
>   
> If they say can you prove sorting by position is both necessary and sufficient for feasibility, think about how any valid path's visited points must already appear in coordinate sorted order by construction.

### Interview Follow up Questions

- How would this approach change if the robot could also move left or down?
- How would you modify this approach to find the alphabetically largest valid path instead of the smallest?
- Can you prove that sorting the packages by coordinates is both necessary and sufficient for a valid order to exist?
- How would you adapt this approach if some grid cells were blocked and could not be passed through?

### Pattern Connections

- Coordinate sorting feasibility checks, a pattern that recurs whenever a movement restriction imposes an ordering constraint on a set of targets.
- Greedy alphabetical tie breaking, a widely useful technique whenever multiple shortest solutions exist and 1 specific 1 must be selected.
- Reducing a routing problem into a sort and linear scan, a valuable general technique for problems with monotonic movement constraints.

> **Complexity Summary**
> 
> The sort and walk through feasibility check approach runs in O(number of packages times its logarithm) time, from sorting, using space proportional to the final constructed path.

---

## Final Summary

- Pattern: coordinate sorting feasibility check for monotonic movement.
- Core Idea: a robot restricted to right and up moves can only visit points in an order where both coordinates are non decreasing, revealed directly by sorting.
- Time: O(number of packages times its logarithm), from sorting.
- Space: O(the final constructed path length).
- Most Important Observation: any valid visiting order must match the order obtained by sorting the packages by coordinates.
- Interview Difficulty: beginner, once the ordering constraint from the movement restriction is recognized.
- One line memory trick: sort by position, check nothing ever decreases, and move right before up within each stretch.

---

# Practice in the code editor

## Problem

There is a robot in a warehouse and n packages it wants to collect. The warehouse is a coordinate grid. The robot starts at the point (0, 0), and the i-th package is at the point (x_i, y_i). No two packages are at the same point, and there is no package at (0, 0).

The robot is semi-broken and can only move up ('U') and right ('R'). In one move it goes from (x, y) to (x + 1, y) with 'R' or to (x, y + 1) with 'U'.

The robot wants to collect all n packages, in any order, with the minimum possible number of moves. Among all such paths it wants the lexicographically smallest one, written as a string of 'R' and 'U' characters. A string s of length m is lexicographically smaller than a string t of length m if at the first index where they differ, s has the smaller character; note that 'R' < 'U'.

If it is impossible to collect all packages, report it.

Input format: the first line contains an integer n, the number of packages. Each of the next n lines contains two integers x_i and y_i, the coordinates of a package.

Output format: if the robot cannot collect all packages, print NO. Otherwise print YES on the first line and the lexicographically smallest shortest path on the second line.

## Examples

**Example 1**

```
Input:  packages = [[2,2]]
Output: YES
RRUU
```

The shortest path to (2, 2) has 2 R moves and 2 U moves, and putting all R moves first gives the lexicographically smallest string.
**Example 2**

```
Input:  packages = [[2,1],[1,2]]
Output: NO
```

To collect both packages the robot would need to visit one of them before the other, but (2, 1) is to the right of (1, 2) and (1, 2) is above (2, 1), so neither can be reached from the other using only R and U moves.

## Constraints

- `1 <= n <= 1000`
- `0 <= x_i, y_i <= 1000`
- `All package points are distinct`
- `No package is at (0, 0)`

## Hints

<details><summary>Hint 1</summary>

The robot's coordinates only ever increase, so visiting order must match sorted coordinate order.

</details>

<details><summary>Hint 2</summary>

Sort the packages and check that neither coordinate ever decreases from 1 to the next.

</details>

<details><summary>Hint 3</summary>

Within each segment, move right before moving up for the alphabetically smallest path.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> pts(n);
    for (auto &p : pts) cin >> p.first >> p.second;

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
        int n = sc.nextInt();
        int[][] pts = new int[n][2];
        for (int i = 0; i < n; i++) {
            pts[i][0] = sc.nextInt();
            pts[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    points = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const points = [];
for (let i = 1; i <= n; i++) {
  const [x, y] = lines[i].split(' ').map(Number);
  points.push([x, y]);
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2
1 1
3 2
```

Expected output:

```
YES
RURRU
```

