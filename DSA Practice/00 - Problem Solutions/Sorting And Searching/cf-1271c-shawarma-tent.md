# Shawarma Tent

Difficulty: **Beginner** · Level 2 · 7 min read · Tags: greedy, math, grid-geometry · Category: Sorting And Searching

> Place a tent at 1 grid point so the maximum number of students can pass through it on some shortest walk home, using a single pass tallying 4 direction counts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1271c-shawarma-tent  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1271c-shawarma-tent

## Problem Statement

A school sits at a fixed point on an integer grid, and every street forms a grid line, so the shortest walking distance between any 2 points is the Manhattan distance. Each of n students lives at a distinct grid point, different from the school's own point, and walks home along some shortest possible route. Choose 1 integer grid point, different from the school's own point, to place a shawarma tent, so that the largest possible number of students have at least 1 shortest route from the school passing through that tent. Report that largest count along with a valid tent location.

![Placing the tent at 1 well chosen grid point lets as many students as possible walk past it on their own shortest route home.](../images/cf-1271c-shawarma-tent/1786390358445-175486671.png)

*Placing the tent at 1 well chosen grid point lets as many students as possible walk past it on their own shortest route home.*

| Field | Detail |
|---|---|
| Problem Summary | Choose 1 grid point for a tent so that the maximum number of students can pass through it on some shortest walk from the school to their home. |
| Input | The school's coordinates, followed by every student's home coordinates. |
| Output | The maximum number of students servable, followed by 1 valid tent location achieving that maximum. |
| Constraints | The number of students stays large enough that checking every possible tent location directly is far too slow. |
| Requirements | A shortest route only needs to pass through the tent for at least 1 possible choice of route, not every possible route. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy counting by direction, recognizing that every shortest grid walk from the school must leave through exactly 1 of its 4 neighboring points, reducing the entire search to 4 simple counts. |
| Difficulty | Beginner |
| Tags | Greedy, Math, Grid Geometry |
| Interview Focus | Recognizing a hidden structural constraint, here that every shortest path leaves the start through 1 of only 4 neighboring points, that collapses an apparently huge search space down to a handful of candidates. |

---

## Understand the Problem

Since every shortest walk only ever moves closer to its destination, never further away, the very first step of any student's walk must move toward wherever that student actually lives, meaning it leaves the school through exactly 1 of the school's 4 grid neighbors, to the right, to the left, above, or below. Because the tent must sit on the route, and every route begins with exactly 1 of these 4 first steps, the best possible tent location is always 1 of these 4 neighboring points.

> **A Simple Way to Picture This**
> 
> Picture the school as a crossroads with exactly 4 exits, and every student's walk home must start by heading out through 1 specific exit that leads toward their home.

---

## Understand with Examples

### Example: school at 3, 2 with 4 students

With students living at 1,3 and 4,2 and 5,1 and 4,1, checking each student against the school's position shows that 3 of them live further right than the school, more than in any other single direction, so placing the tent at the school's right neighbor serves those 3 students, the best possible outcome here.

![Counting how many students live further right, left, above, or below the school directly identifies which neighboring point serves the most students.](../images/cf-1271c-shawarma-tent/1786390360531-53652567.png)

*Counting how many students live further right, left, above, or below the school directly identifies which neighboring point serves the most students.*

### Example: a student living further right and further up

A student whose home lies both further right and further up than the school has multiple valid shortest routes, some starting by moving right and some starting by moving up, so this single student is able to contribute toward either the right count or the up count, whichever ends up being chosen as the tent's location.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a shortest grid walk never moves away from its destination in either the horizontal or the vertical direction.  
>   
> Observation 2: this means every shortest walk's very first step must be through 1 of the school's 4 immediate grid neighbors.  
>   
> Observation 3: a student living further right than the school always has some shortest walk starting by moving right, regardless of how their vertical position compares.  
>   
> Observation 4: the same reasoning applies independently and simultaneously to the left, up, and down directions.  
>   
> Observation 5: since the tent must lie on the walk, the best possible tent location is always whichever of these 4 neighboring points serves the most students.

![Every shortest walk leaving the school through 1 of exactly 4 neighboring points is what narrows the entire search down to comparing just 4 counts.](../images/cf-1271c-shawarma-tent/1786390362241-978790585.png)

*Every shortest walk leaving the school through 1 of exactly 4 neighboring points is what narrows the entire search down to comparing just 4 counts.*

This turns the problem into 1 single pass over the students, tallying 4 simple counts.

---

## Brute Force Solution

A brute force approach might consider every possible subset of students together, testing whether some shared grid point exists that lies on a shortest route for every student in that subset, then keeping track of the largest such subset found.

### Step by step algorithm

- Consider every possible subset of the given students.
- For each subset, search for a single grid point that lies on some shortest route for every student in that subset simultaneously.
- Keep track of the largest subset for which such a shared point was found.
- Report that largest subset's size, along with 1 shared point achieving it.

![Testing every possible subset of students against every possible shared grid point repeats work that a single pass over directions would avoid entirely.](../images/cf-1271c-shawarma-tent/1786390363877-57857069.png)

*Testing every possible subset of students against every possible shared grid point repeats work that a single pass over directions would avoid entirely.*

**python**

```python
def brute_force(sx, sy, students):
    best_count = 0
    best_point = (sx + 1, sy)

    for mask in range(1, 1 << len(students)):
        subset = [students[i] for i in range(len(students)) if mask & (1 << i)]
        point = find_shared_point(sx, sy, subset)
        if point is not None and len(subset) > best_count:
            best_count = len(subset)
            best_point = point

    return best_count, best_point
```

**java**

```java
static int[] bruteForce(int sx, int sy, int[][] students) {
    // Try every subset of students, searching for a shared point
    // on a shortest route for the whole subset.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new int[]{0, sx, sy};
}
```

**cpp**

```cpp
pair<int, pair<int,int>> bruteForce(int sx, int sy, vector<pair<int,int>>& students) {
    // Try every subset of students, searching for a shared point
    // on a shortest route for the whole subset.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {0, {sx, sy}};
}
```

### Why the code is written this way

- Every subset of students is considered directly, guaranteeing correctness by exhaustive search.
- A shared point search per subset matches the problem's own requirement exactly.
- This approach works correctly on tiny inputs, but the number of subsets grows explosively as the number of students grows.

---

## Analyze the Brute Force

Considering every possible subset of students means the total work grows exponentially with the number of students, which becomes utterly impractical well before the given limits are reached, especially since almost all of that exponential search turns out to be unnecessary once the underlying 4 neighbor structure is recognized.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of the number of students, times the cost of a shared point search).  
> Space: O(number of students), for tracking a subset.

This motivates recognizing that only 4 candidate tent locations ever need to be considered at all.

---

## Optimize the Solution

Since every shortest walk leaves the school through exactly 1 of its 4 grid neighbors, tally, in a single pass over the students, how many of them live further right, further left, further above, or further below the school, then place the tent at whichever of these 4 directions has the highest tally.

![Tallying right, left, up, and down counts in 1 pass replaces searching over every possible subset of students.](../images/cf-1271c-shawarma-tent/1786390365459-951641980.png)

*Tallying right, left, up, and down counts in 1 pass replaces searching over every possible subset of students.*

- Start 4 separate counts at 0, 1 each for right, left, up, and down.
- For each student, compare their horizontal position to the school's, increasing the right or left count accordingly.
- For the same student, compare their vertical position to the school's, increasing the up or down count accordingly.
- After every student has been checked, find whichever of the 4 counts is largest.
- Report that largest count, along with the school's neighboring point in that winning direction.

---

## Optimized Solution

### Dry run for school 3, 2 with 4 students

Checking each student against the school's position, 1 student lives further left, 3 students live further right, 1 student lives further up, and 2 students live further down, so the right count of 3 is the largest, giving a final answer of 3 students served by placing the tent at the school's right neighbor, matching the earlier walkthrough exactly.

### Why This Works

Since a shortest grid walk can never move away from its destination in either direction, a student living further right always has some shortest walk beginning by moving right, entirely independent of that student's vertical position, and the same independence holds for left, up, and down, so counting each direction separately and taking the largest count correctly identifies the single best tent location without ever needing to consider the students in combination.

![Tallying right, left, up, and down in 1 pass and taking the largest count gives the final answer directly, with no further search needed.](../images/cf-1271c-shawarma-tent/1786390367027-724905348.png)

*Tallying right, left, up, and down in 1 pass and taking the largest count gives the final answer directly, with no further search needed.*

### Code walkthrough

**python**

```python
def solve(sx, sy, students):
    left = right = up = down = 0

    for x, y in students:
        if x > sx:
            right += 1
        if x < sx:
            left += 1
        if y > sy:
            up += 1
        if y < sy:
            down += 1

    best = max(left, right, up, down)
    if best == right:
        return best, (sx + 1, sy)
    if best == left:
        return best, (sx - 1, sy)
    if best == up:
        return best, (sx, sy + 1)
    return best, (sx, sy - 1)
```

**java**

```java
static int[] solve(int sx, int sy, int[][] students) {
    int left = 0, right = 0, up = 0, down = 0;

    for (int[] s : students) {
        if (s[0] > sx) right++;
        if (s[0] < sx) left++;
        if (s[1] > sy) up++;
        if (s[1] < sy) down++;
    }

    int best = Math.max(Math.max(left, right), Math.max(up, down));
    if (best == right) return new int[]{best, sx + 1, sy};
    if (best == left) return new int[]{best, sx - 1, sy};
    if (best == up) return new int[]{best, sx, sy + 1};
    return new int[]{best, sx, sy - 1};
}
```

**cpp**

```cpp
pair<int, pair<int,int>> solve(int sx, int sy, vector<pair<int,int>>& students) {
    int left = 0, right = 0, up = 0, down = 0;

    for (auto& [x, y] : students) {
        if (x > sx) right++;
        if (x < sx) left++;
        if (y > sy) up++;
        if (y < sy) down++;
    }

    int best = max({left, right, up, down});
    if (best == right) return {best, {sx + 1, sy}};
    if (best == left) return {best, {sx - 1, sy}};
    if (best == up) return {best, {sx, sy + 1}};
    return {best, {sx, sy - 1}};
}
```

---

## Further Optimization (If Possible)

Since only 4 candidate directions ever need to be considered, and each student is checked in constant time, this approach already runs in a single linear pass over the students, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every student must be examined at least once to determine which directions they contribute to, so no approach can do better than a single linear pass.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every subset) | O(2 to the power of the number of students) | O(number of students) | Correct only on tiny inputs, hopelessly slow otherwise. |
| Tally 4 directions in 1 pass | O(number of students) | O(1) additional space | The expected and correct approach, exploiting the 4 neighbor structure directly. |

---

## Key Takeaways

The core idea is that every shortest grid walk is forced to leave its starting point through exactly 1 of 4 neighboring points, collapsing an apparently enormous search over subsets and locations into a single pass tallying just 4 counts.

### Common Mistakes

- Assuming each student can only contribute to 1 of the 4 direction counts, when in fact a student differing from the school in both coordinates contributes to 2 of them.
- Forgetting that a student sharing the school's exact horizontal or vertical position contributes to neither of that axis's 2 counts.
- Placing the tent at the student's own home rather than at the school's neighboring point.
- Searching over subsets of students instead of recognizing the 4 candidate locations directly.

### Edge Cases

| Case | Detail |
|---|---|
| Every student sharing the school's exact row | Correctly handled, since only the left and right counts can then be nonzero. |
| Every student living in exactly the same direction | Correctly results in every student being served by that 1 direction's tent. |
| A tie between 2 or more direction counts | Correctly handled, since any 1 of the tied directions is an equally valid answer. |
| Only a single student given | Correctly results in that 1 student always being served. |

### Interview Tips

This problem rewards noticing a hidden structural constraint, here that shortest grid walks are forced through exactly 4 possible first steps, before reaching for a more general but far slower search. Clearly explaining why a student can independently contribute to both a horizontal and a vertical count demonstrates a careful, precise understanding of the underlying geometry.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the tent could be placed anywhere, not just adjacent to the school, think about why moving it any further away could only ever reduce, never increase, how many students it still serves.  
>   
> If they say what if multiple tents could be placed, think about how the same 4 direction counts could be combined to cover complementary groups of students.  
>   
> If they say what if walks were not required to be strictly shortest, think about how that would remove the constraint that made only 4 candidate locations relevant in the first place.

### Interview Follow up Questions

- How would this approach change if 2 tents could be placed instead of just 1?
- How would you prove that moving the tent further from the school can never serve more students?
- What would change if students needed the tent to lie on every one of their shortest routes, not just some route?
- How would you extend this idea to a 3 dimensional grid instead of a 2 dimensional one?

### Pattern Connections

- Exploiting a small fixed set of candidate answers, a recurring technique whenever an unbounded search space can be shown to collapse to a handful of structurally forced options.
- Greedy counting by category, a widely applicable pattern whenever each item can be scored independently against a small number of buckets.
- Manhattan distance geometry, a foundational idea across many grid based routing and coverage problems.

> **Complexity Summary**
> 
> The tally 4 directions in 1 pass approach runs in O(number of students) time, using O(1) additional space beyond the input.

---

## Final Summary

- Pattern: exploiting a small fixed set of structurally forced candidate answers.
- Core Idea: every shortest grid walk leaves its start through exactly 1 of 4 neighboring points, so only those 4 points ever need to be compared.
- Time: O(number of students), from a single tallying pass.
- Space: O(1) additional space beyond the input.
- Most Important Observation: a student can independently contribute to both a horizontal and a vertical direction count at once.
- Interview Difficulty: beginner, a clean introduction to spotting hidden structural constraints.
- One line memory trick: tally right, left, up, and down in 1 pass, then place the tent at the winning direction.

---

# Practice in the code editor

## Problem

The map of the capital of Berland is an infinite coordinate plane. Each point with integer coordinates contains a building, and streets connect every building to its four neighbours, so movement is only along the axes.

The main school is located at (s_x, s_y). There are n students attending this school, and the i-th of them lives in the house at (x_i, y_i). Several students may live in the same house, but no student lives at (s_x, s_y).

After classes, each student walks from the school to his house along one of the shortest paths, so the distance the i-th student walks is |s_x - x_i| + |s_y - y_i|.

A shawarma tent will be opened at some point with integer coordinates. The i-th student buys shawarma if at least one of the shortest paths from the school to his house passes through the tent. The tent cannot be placed at the school itself, but it may coincide with the house of one or more students. Find the maximum possible number of students buying shawarma and a location for the tent.

On Codeforces any optimal location is accepted; here one specific location is expected. An optimal location is always one of the four points next to the school. Count the students for each of them in this order: (s_x + 1, s_y), (s_x - 1, s_y), (s_x, s_y + 1), (s_x, s_y - 1), and print the first point that reaches the maximum count.

Input format: the first line contains three integers n, s_x and s_y. Each of the next n lines contains two integers x_i and y_i, the house of the i-th student.

Output format: print the maximum number of students c on the first line, and the coordinates p_x p_y of the tent on the second line.

## Examples

**Example 1**

```
Input:  n = 4, school = (3,2), houses = [[1,3],[4,2],[5,1],[4,1]]
Output: 3
4 2
```

The point (4,2) lies on a shortest path to the houses (4,2), (5,1) and (4,1), so 3 students buy shawarma. The student at (1,3) lives to the left of the school while the other three live to the right of it, so no tent location can serve all four.
**Example 2**

```
Input:  n = 1, school = (0,0), houses = [[5,5]]
Output: 1
1 0
```

Both (1,0) and (0,1) lie on a shortest path to (5,5) and serve 1 student. (1,0) comes first in the checking order, so it is printed.
**Example 3**

```
Input:  n = 3, school = (2,2), houses = [[2,5],[2,6],[2,1]]
Output: 2
2 3
```

Two students live above the school and one below. The point (2,3) is on the path of both students above, so the answer is 2.

## Constraints

- `1 <= n <= 200000`
- `0 <= s_x, s_y <= 10^9`
- `0 <= x_i, y_i <= 10^9`
- `(x_i, y_i) != (s_x, s_y) for every student`
- `The tent must satisfy 0 <= p_x, p_y <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A shortest grid walk never moves away from its destination in either direction.

</details>

<details><summary>Hint 2</summary>

This forces every walk to leave the school through 1 of exactly 4 neighboring points.

</details>

<details><summary>Hint 3</summary>

Tally how many students favor each of the 4 directions, then pick the largest tally.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long sx, sy;
    cin >> n >> sx >> sy;
    vector<long long> x(n), y(n);
    for (int i = 0; i < n; i++) cin >> x[i] >> y[i];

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
        long sx = sc.nextLong(), sy = sc.nextLong();
        long[] x = new long[n], y = new long[n];
        for (int i = 0; i < n; i++) { x[i] = sc.nextLong(); y[i] = sc.nextLong(); }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, sx, sy = map(int, input().split())
    students = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, sx, sy] = lines[0].split(' ').map(Number);
const students = lines.slice(1, n + 1).map(l => l.split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 3 2
1 3
4 2
5 1
4 1
```

Expected output:

```
3
4 2
```

