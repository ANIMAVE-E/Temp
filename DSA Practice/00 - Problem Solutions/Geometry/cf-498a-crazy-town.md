# Crazy Town

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: geometry, math, simulation · Category: Geometry

> Find the minimum number of block crossings between two points separated by several line roads, by counting roads that place the points on opposite sides.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-498a-crazy-town  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-498a-crazy-town

## Problem Statement

A plane contains several infinite straight line roads, dividing it into connected regions called blocks. Moving from one block to an adjacent block is allowed only when they share a border segment of nonzero length, not merely a single touching point. Given a home location and a university location, neither lying exactly on any road, find the minimum number of block to block moves needed to travel from home to the university.

![Each line road divides the plane into 2 sides, and crossing that specific road exactly once is required whenever the home and university lie on opposite sides of it.](../images/cf-498a-crazy-town/1786316330055-818884041.png)

*Each line road divides the plane into 2 sides, and crossing that specific road exactly once is required whenever the home and university lie on opposite sides of it.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of block crossings needed to travel between 2 points separated by several infinite line roads. |
| Input | The home coordinates, the university coordinates, and the coefficients of every line road. |
| Output | A single integer, the minimum number of moves required. |
| Constraints | Up to 300 line roads, with integer coefficients bounded by 1e6, and neither endpoint lying exactly on any road. |
| Requirements | A move between 2 blocks is only valid if they share a border of nonzero length, not just a single intersection point. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Line side classification using the sign of a linear equation, counting exactly how many of the given lines have the home and university located on opposite sides. |
| Difficulty | Beginner |
| Tags | Geometry, Math, Simulation |
| Interview Focus | Recognizing that crossing from one block to an adjacent one always corresponds to crossing exactly 1 line road, and that the minimum number of crossings needed to travel between 2 points equals precisely the number of lines that have those 2 points on opposite sides, since a straight path between them can be arranged to cross each separating line exactly once and every non separating line zero times. |

---

## Understand the Problem

Every individual line road divides the entire plane into exactly 2 open half planes. Substituting a point's coordinates into a line's equation produces a positive or negative value depending on which half plane that point lies in, since neither the home nor the university lies exactly on any line, this value is guaranteed to be nonzero for every line. A straight line segment connecting the home directly to the university crosses a specific road exactly once whenever the 2 endpoints lie on opposite sides of that road, and never crosses it at all when both endpoints lie on the same side. Since crossing a single road always corresponds to moving into an adjacent block, the total number of road crossings required along this direct path equals the minimum possible number of block to block moves needed.

> **A Simple Way to Picture This**
> 
> Picture walking in a perfectly straight line from home to the university. Every single road that has home and the university on opposite sides must be crossed exactly once along this straight path, while every road that has both points on the same side is never crossed at all, giving the minimum possible number of block changes.

---

## Understand with Examples

### Example: home at (1,1), university at (-1,-1), roads y equals 0 and x equals 0

Substituting the home coordinates into the road y equals 0 gives a positive value, while substituting the university coordinates gives a negative value, meaning these 2 points lie on opposite sides of this road. The same check for the road x equals 0 also shows opposite signs. Since both roads separate the 2 points, exactly 2 crossings are required, matching the expected answer.

![Counting how many roads produce opposite signed values when the home and university coordinates are substituted directly gives the minimum number of required crossings.](../images/cf-498a-crazy-town/1786316331925-723075345.png)

*Counting how many roads produce opposite signed values when the home and university coordinates are substituted directly gives the minimum number of required crossings.*

### Example: home at (1,1), university at (-1,-1), roads x equals 0, y equals 0, and x plus y minus 3 equals 0

The road x plus y minus 3 equals 0 gives a negative value for both the home and the university, meaning this road does not separate them and requires no crossing. The remaining 2 roads, x equals 0 and y equals 0, each separate the 2 points as before, giving a total of 2 required crossings, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every line road splits the plane into exactly 2 sides, and the sign of the substituted linear expression directly reveals which side a given point lies on.  
>   
> Observation 2: a straight line segment between 2 points crosses a given road exactly once if the 2 points have opposite signs for that road, and crosses it 0 times if they share the same sign.  
>   
> Observation 3: since every single crossing corresponds to exactly 1 move between adjacent blocks, the total number of crossings along a straight path directly gives a valid sequence of moves from the home block to the university block.  
>   
> Observation 4: no shorter path could possibly avoid crossing a road that genuinely separates the 2 endpoints, since any continuous path between 2 points on opposite sides of a line must cross that line at least once.  
>   
> Observation 5: therefore counting the number of roads with opposite signed values for the home and the university directly gives the true minimum number of required moves.

![A straight path between the 2 points crosses exactly the roads that separate them, giving both an achievable path and a proof that no shorter path is possible.](../images/cf-498a-crazy-town/1786316333678-790355599.png)

*A straight path between the 2 points crosses exactly the roads that separate them, giving both an achievable path and a proof that no shorter path is possible.*

This turns the problem into a simple counting task, substituting both points into every road's equation and counting how many produce opposite signed results.

---

## Brute Force Solution

A more roundabout way to solve this is to explicitly model every block as a node in a graph, determine which blocks are adjacent by checking shared border segments, and run a shortest path search between the home's block and the university's block.

### Step by step algorithm

- Compute the full arrangement of all the given lines, identifying every distinct block region formed.
- Determine which pairs of blocks share a border segment of nonzero length, forming an adjacency graph.
- Identify which block contains the home and which contains the university.
- Run a shortest path search, such as breadth first search, over the block adjacency graph to find the minimum number of moves.

![Explicitly constructing the full block adjacency graph and running a shortest path search works correctly but requires significant computational geometry effort that is unnecessary given the much simpler counting insight.](../images/cf-498a-crazy-town/1786316335244-148208339.png)

*Explicitly constructing the full block adjacency graph and running a shortest path search works correctly but requires significant computational geometry effort that is unnecessary given the much simpler counting insight.*

**python**

```python
def brute_force(home, university, lines):
    # Construct the full line arrangement, identify every block,
    # build the block adjacency graph, and run a shortest path
    # search between the home's block and the university's block.
    # Omitted here for brevity, mirrors the approach described above.
    pass
```

**java**

```java
static int bruteForce(int[] home, int[] university, int[][] lines) {
    // Construct the full line arrangement, identify every block,
    // build the block adjacency graph, and run a shortest path
    // search between the home's block and the university's block.
    // Omitted here for brevity, mirrors the approach described above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& home, vector<int>& university, vector<vector<int>>& lines) {
    // Construct the full line arrangement, identify every block,
    // build the block adjacency graph, and run a shortest path
    // search between the home's block and the university's block.
    // Omitted here for brevity, mirrors the approach described above.
    return 0;
}
```

### Why the code is written this way

- The full geometric arrangement of every line must be computed to identify the exact block boundaries.
- A proper adjacency graph requires carefully checking for shared border segments, not just shared intersection points.
- A standard shortest path search then finds the minimum number of moves once the graph is fully constructed.

---

## Analyze the Brute Force

This method is correct, but constructing the full line arrangement and its block adjacency graph is a significant computational geometry undertaking, requiring far more implementation effort and running time than necessary given this problem's much simpler underlying structure.

> **Time and Space Complexity**
> 
> Time: O(line count squared) or worse just to construct the full arrangement, before even running the shortest path search.  
> Space: O(line count squared) for storing the resulting blocks and their adjacency relationships.

Since the minimum number of crossings can be determined directly through a simple sign comparison for every line, there is no need to ever construct the full block arrangement explicitly.

---

## Optimize the Solution

For every given road, substitute both the home and the university coordinates into its equation, and count how many roads produce results with opposite signs.

- For every road, compute the value of its linear expression at the home's coordinates.
- Compute the value of the same linear expression at the university's coordinates.
- Check whether these 2 values have opposite signs, indicating the road separates the 2 points.
- Count the total number of roads that separate the 2 points, and report this count as the final answer.

---

## Optimized Solution

### Dry run for home (1,1), university (-1,-1), roads x=0, y=0, x+y-3=0

For the road x equals 0, the home gives a value of 1, positive, and the university gives negative 1, negative, so these signs differ and this road counts as separating. For the road y equals 0, the same pattern holds, also separating. For the road x plus y minus 3 equals 0, the home gives negative 1 and the university gives negative 5, both negative, so this road does not separate the 2 points. Counting the separating roads gives a total of 2, matching the expected answer.

### Why This Works

Since a straight line segment between 2 points crosses a given road exactly once whenever the 2 points have opposite signs for that road's equation, and never crosses it when the signs match, the total count of separating roads directly equals the number of crossings along a straight path between the 2 points. Because moving between adjacent blocks always corresponds to exactly 1 road crossing, and no path between 2 points on opposite sides of any given line can avoid crossing that line at least once, this count is guaranteed to be the true minimum number of required moves.

![Counting the number of roads with opposite signed values for the 2 given points directly gives the minimum number of block crossings, with no need for any further geometric construction.](../images/cf-498a-crazy-town/1786316336929-111933307.png)

*Counting the number of roads with opposite signed values for the 2 given points directly gives the minimum number of block crossings, with no need for any further geometric construction.*

### Code walkthrough

**python**

```python
def solve(x1, y1, x2, y2, lines):
    count = 0
    for a, b, c in lines:
        v1 = a * x1 + b * y1 + c
        v2 = a * x2 + b * y2 + c
        if (v1 > 0) != (v2 > 0):
            count += 1
    return count
```

**java**

```java
static int solve(long x1, long y1, long x2, long y2, long[][] lines) {
    int count = 0;
    for (long[] line : lines) {
        long a = line[0], b = line[1], c = line[2];
        long v1 = a * x1 + b * y1 + c;
        long v2 = a * x2 + b * y2 + c;
        if ((v1 > 0) != (v2 > 0)) count++;
    }
    return count;
}
```

**cpp**

```cpp
int solve(long long x1, long long y1, long long x2, long long y2, vector<array<long long,3>>& lines) {
    int count = 0;
    for (auto& [a, b, c] : lines) {
        long long v1 = a * x1 + b * y1 + c;
        long long v2 = a * x2 + b * y2 + c;
        if ((v1 > 0) != (v2 > 0)) count++;
    }
    return count;
}
```

---

## Further Optimization (If Possible)

Since every road only requires a constant amount of arithmetic to check, this approach already runs in time directly proportional to the number of roads, matching the theoretical lower bound since every road's equation must be evaluated at least once against both points.

> **Why There Is Only One Real Rule Here**
> 
> Once every road's separating status is correctly determined through a simple sign comparison, counting the total is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (construct the full block adjacency graph) | O(line count squared) or worse | O(line count squared) | Correct but requires unnecessary computational geometry effort. |
| Optimized (count separating lines by sign comparison) | O(line count) | O(1) beyond reading input | The expected answer, using a direct and simple sign based count. |

---

## Key Takeaways

The core idea is that the minimum number of block crossings between 2 points equals exactly the number of given roads that have those 2 points on opposite sides, found directly by comparing the sign of each road's linear equation evaluated at both points.

### Common Mistakes

- Attempting to construct the full geometric arrangement of blocks when a simple sign comparison already gives the correct answer directly.
- Using floating point comparisons instead of exact integer arithmetic, risking precision issues near a line.
- Forgetting that the problem guarantees neither point lies exactly on any road, which is what makes the sign comparison always well defined.
- Miscounting by checking equality of the computed values instead of comparing their signs.

### Edge Cases

| Case | Detail |
|---|---|
| Only a single road given | Correctly handled, giving either 0 or 1 depending on whether that single road separates the 2 points. |
| The home and university positioned very close together | Still correctly handled, since the sign comparison depends only on which side of each road the points fall, not their distance. |
| Many roads all passing through a single common intersection point | Still correctly handled, since each road is checked independently using its own equation. |
| A road oriented exactly horizontally or vertically | Correctly handled by the same general linear equation check, requiring no special casing. |

### Interview Tips

This problem rewards recognizing that a seemingly complex block traversal question reduces to a simple, direct counting argument once the geometric structure of line separated half planes is properly understood. Clearly explaining why a straight path achieves the true minimum, using the fact that any path between 2 separated points must cross the separating line at least once, demonstrates solid geometric reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if a point could lie exactly on 1 of the roads, think about how the sign comparison would then become ambiguous, requiring a specific tie breaking rule or a guarantee like the one given in this problem.  
>   
> If they say can you prove a straight path always achieves the true minimum, think about how any continuous path between 2 points on opposite sides of a line must cross that line at least once, by the intermediate value property of a continuous function.  
>   
> If they say what if the roads were curves instead of straight lines, think about how the simple sign based separation argument would no longer directly apply, since a single curve could potentially be crossed multiple times unavoidably.

### Interview Follow up Questions

- Can you prove that a straight path between the 2 points always achieves the true minimum number of crossings?
- What would need to change if a given point could lie exactly on one of the roads?
- How would this approach need to change if the roads were curves instead of straight lines?
- Why is it sufficient to only compare the sign of each road's equation, rather than computing anything more detailed?

### Pattern Connections

- Line side classification using the sign of a linear equation, a foundational technique across many computational geometry problems.
- Minimum crossings between 2 regions separated by lines, a recurring theme in planar subdivision problems.
- Straight path optimality arguments, a common proof technique whenever crossing count directly corresponds to a separating condition.

> **Complexity Summary**
> 
> The optimized method runs in O(line count) time using simple integer arithmetic, with O(1) additional space beyond reading the input.

---

## Final Summary

- Pattern: line side classification through sign comparison, counting roads that separate 2 given points.
- Core Idea: the minimum number of block crossings equals the number of roads with the home and university on opposite sides.
- Time: O(line count) for the optimized direct sign comparison, compared to a much more involved full arrangement construction.
- Space: O(1) additional space beyond reading the input roads.
- Most Important Observation: a straight path between the 2 points crosses exactly the separating roads, giving both an achievable path and a proof of minimality.
- Interview Difficulty: beginner, a clean introduction to line based half plane separation reasoning.
- One line memory trick: count the roads where the home and university give opposite signed values in the road's equation.

---

# Practice in the code editor

## Problem

Crazy Town is a plane with n infinite straight roads. Each road is given by the equation a_i * x + b_i * y + c_i = 0, where a_i and b_i are not both zero. The roads divide the plane into connected regions, possibly of infinite area, called blocks. An intersection is a point where at least two different roads cross.

Your home is in one block and the university is in some block. In one step you can move from one block to another only if their common border has a nonzero length. If two blocks touch only at an intersection point, you cannot move between them in one step.

Determine the minimum number of steps needed to get from the block with your home to the block with the university. Neither your home nor the university lies on a road.

Every road that separates the two points (home on one side, university on the other) has to be crossed at least once, and each step crosses exactly one road. Crossing only those roads is always possible, so the answer is the number of roads for which a_i * x1 + b_i * y1 + c_i and a_i * x2 + b_i * y2 + c_i have different signs.

Input format: the first line contains two integers x1 and y1, the coordinates of your home. The second line contains two integers x2 and y2, the coordinates of the university. The third line contains an integer n, the number of roads. Each of the next n lines contains three integers a_i, b_i and c_i describing one road.

Output format: print one integer, the minimum number of steps.

## Examples

**Example 1**

```
Input:  home = (1,1), university = (-1,-1), roads = [[0,1,0],[1,0,0]]
Output: 2
```

The roads are the lines y = 0 and x = 0. The home and the university are on opposite sides of both lines, so both roads have to be crossed: 2 steps.
**Example 2**

```
Input:  home = (1,1), university = (-1,-1), roads = [[1,0,0],[0,1,0],[1,1,-3]]
Output: 2
```

The lines x = 0 and y = 0 separate the points. The line x + y = 3 does not: the home gives 1 + 1 - 3 = -1 and the university gives -1 - 1 - 3 = -5, both negative. So 2 steps.

## Constraints

- `-10^6 <= x1, y1, x2, y2 <= 10^6`
- `1 <= n <= 300`
- `-10^6 <= a_i, b_i, c_i <= 10^6`
- `|a_i| + |b_i| > 0`
- `no two roads coincide`
- `neither the home nor the university lies on a road`

## Hints

<details><summary>Hint 1</summary>

A straight path between the two points crosses exactly the roads that separate them.

</details>

<details><summary>Hint 2</summary>

A road separates the two points when their substituted equation values have opposite signs.

</details>

<details><summary>Hint 3</summary>

Count the number of such separating roads directly.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long x1, y1, x2, y2;
    cin >> x1 >> y1;
    cin >> x2 >> y2;
    int n;
    cin >> n;
    vector<array<long long,3>> lines(n);
    for (auto &l : lines) cin >> l[0] >> l[1] >> l[2];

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
        long x1 = sc.nextLong(), y1 = sc.nextLong();
        long x2 = sc.nextLong(), y2 = sc.nextLong();
        int n = sc.nextInt();
        long[][] lines = new long[n][3];
        for (int i = 0; i < n; i++) {
            lines[i][0] = sc.nextLong();
            lines[i][1] = sc.nextLong();
            lines[i][2] = sc.nextLong();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    x1, y1 = map(int, input().split())
    x2, y2 = map(int, input().split())
    n = int(input())
    lines = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines_ = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [x1, y1] = lines_[idx++].split(' ').map(Number);
const [x2, y2] = lines_[idx++].split(' ').map(Number);
const n = parseInt(lines_[idx++]);
const lines = [];
for (let i = 0; i < n; i++) lines.push(lines_[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1 1
-1 -1
2
0 1 0
1 0 0
```

Expected output:

```
2
```
**Test 2**

Input:

```
1 1
-1 -1
3
1 0 0
0 1 0
1 1 -3
```

Expected output:

```
2
```

