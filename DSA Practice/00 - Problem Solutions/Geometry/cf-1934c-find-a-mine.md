# Find a Mine

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: geometry, interactive, binary-search, greedy · Category: Geometry

> Locate one of two hidden mines on a grid using at most 4 interactive queries, using diagonal isolation and endpoint based candidate resolution.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1934c-find-a-mine  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1934c-find-a-mine

## Problem Statement

A grid with a given number of rows and columns contains exactly 2 hidden mines at distinct cells. Up to 4 queries may be made, each choosing a cell and receiving back the smaller of the 2 Manhattan distances from that cell to either hidden mine. After making these queries, the exact location of at least 1 of the 2 mines must be reported.

![Every query reveals only the smaller of the 2 distances to the hidden mines, never directly identifying which mine it came from.](../images/cf-1934c-find-a-mine/1786315605889-586250219.png)

*Every query reveals only the smaller of the 2 distances to the hidden mines, never directly identifying which mine it came from.*

| Field | Detail |
|---|---|
| Problem Summary | Locate 1 of 2 hidden mines on a grid using at most 4 queries, each returning the minimum Manhattan distance to either mine. |
| Input | The number of grid rows and columns for each test case. |
| Output | The exact row and column of 1 of the 2 hidden mines. |
| Constraints | Grid dimensions up to 1e8 in each direction, with the 2 mines guaranteed to occupy distinct cells. |
| Requirements | At most 4 queries may be made, and the final reported cell must genuinely contain 1 of the 2 hidden mines. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Diagonal isolation combined with an endpoint probing technique, using a single corner query to identify a diagonal guaranteed to contain a mine, then probing both ends of that diagonal to produce 2 candidate locations, at most 1 of which can ever be corrupted by interference from the other mine. |
| Difficulty | Advanced |
| Tags | Geometry, Interactive, Binary Search, Greedy |
| Interview Focus | Recognizing that querying a corner reveals a full diagonal line guaranteed to contain at least 1 mine with no mine closer to that corner, and that probing the 2 points where this diagonal touches the grid boundary each produces a candidate position for the on-diagonal mine, with a clean argument guaranteeing the second mine can only ever corrupt 1 of these 2 candidate computations, never both simultaneously. |

---

## Understand the Problem

Querying the top left corner cell returns the smallest possible Manhattan distance from that corner to either mine. This value directly identifies a specific diagonal line, formed by all cells whose row plus column equals a fixed total, such that at least 1 mine lies exactly on this diagonal, and neither mine lies any closer to the corner than this diagonal. The 2 points where this diagonal touches the grid's boundary can each be queried directly. For a point on the same diagonal as the on-diagonal mine, the returned distance is exactly twice the difference in their row positions, letting the mine's exact row be recovered directly through simple arithmetic, provided the response genuinely reflects that on-diagonal mine rather than the other mine positioned elsewhere on the grid.

> **A Simple Way to Picture This**
> 
> Picture the first query as drawing a diagonal line across the grid, guaranteed to pass through at least 1 mine, with absolutely nothing closer to the corner than that line. Then picture standing at each end of that line and asking how far away the nearest mine is, using simple arithmetic to guess where along the line that mine must be sitting.

---

## Understand with Examples

### Example: a 4 by 4 grid with mines at (2,3) and (3,2)

Querying the top left corner at (1,1) returns 3, identifying the diagonal where row plus column equals 5. This diagonal touches the grid boundary at (1,4) and at (4,1). Querying (1,4) returns 2, suggesting a candidate mine position 1 step along the diagonal from that corner, landing on (2,3). Querying (4,1) also returns 2, suggesting a candidate landing on (3,2). Since these 2 candidates differ, querying 1 of them directly, here (2,3), returns 0, confirming it as an actual mine location.

![When the 2 endpoint based candidate positions disagree, a single direct query on either candidate resolves which one is the genuine mine.](../images/cf-1934c-find-a-mine/1786315607853-756619735.png)

*When the 2 endpoint based candidate positions disagree, a single direct query on either candidate resolves which one is the genuine mine.*

### Example: a query landing exactly on a mine

If the very first corner query happens to return a distance that, when converted into a diagonal, produces a diagonal consisting of just 1 single cell touching the boundary at both ends simultaneously, that single cell must itself be the mine, requiring no further queries at all.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: querying a corner cell reveals a diagonal line guaranteed to contain at least 1 mine, with both mines guaranteed to be no closer to that corner than this diagonal.  
>   
> Observation 2: for any point lying on this same diagonal, its Manhattan distance to a mine that is also on the diagonal equals exactly twice the difference in their row positions, letting that mine's exact row be recovered directly from a single query response.  
>   
> Observation 3: querying both ends of the diagonal produces 2 independently computed candidate positions for the on-diagonal mine, each potentially corrupted if the other, off-diagonal mine happens to be closer to that specific endpoint than the true on-diagonal mine.  
>   
> Observation 4: a careful distance argument shows the off-diagonal mine can never be closer to both endpoints simultaneously than the true on-diagonal mine, since doing so would imply a shorter path between the 2 endpoints through that off-diagonal mine than travelling directly along the diagonal itself, which is impossible.  
>   
> Observation 5: since at most 1 of the 2 candidates can ever be corrupted, at least 1 of them is always guaranteed to be the true on-diagonal mine, and a single direct query on either candidate definitively resolves which 1 it is.

![A careful distance argument guarantees the off-diagonal mine can never corrupt both endpoint based candidates simultaneously, ensuring at least 1 of them is always correct.](../images/cf-1934c-find-a-mine/1786315609522-83139987.png)

*A careful distance argument guarantees the off-diagonal mine can never corrupt both endpoint based candidates simultaneously, ensuring at least 1 of them is always correct.*

This turns the problem into a fixed sequence of at most 4 queries, a corner query to isolate a diagonal, 2 endpoint queries to compute 2 candidate positions, and at most 1 final query to resolve which candidate is genuine.

---

## Brute Force Solution

A more roundabout way to solve this is to query every single cell along the identified diagonal 1 at a time, checking for a response of exactly 0, stopping as soon as a mine is directly found.

### Step by step algorithm

- Query the top left corner to identify the diagonal guaranteed to contain a mine.
- Iterate through every cell along this diagonal, from 1 end to the other.
- Query each cell individually, checking whether the returned distance is exactly 0.
- Stop and report the current cell as soon as a query returns 0.

![Scanning every cell along the identified diagonal 1 at a time works correctly but can require an enormous number of queries for a long diagonal, far exceeding the strict limit of 4 total queries allowed.](../images/cf-1934c-find-a-mine/1786315611142-793032775.png)

*Scanning every cell along the identified diagonal 1 at a time works correctly but can require an enormous number of queries for a long diagonal, far exceeding the strict limit of 4 total queries allowed.*

**python**

```python
def brute_force(n, m, query_fn):
    a1 = query_fn(1, 1)
    k = a1 + 2
    x = max(1, k - m)
    while x <= min(n, k - 1):
        y = k - x
        if query_fn(x, y) == 0:
            return (x, y)
        x += 1
    return None
```

**java**

```java
static int[] bruteForce(int n, int m, QueryFn query) {
    // Scan every cell along the identified diagonal one at a
    // time until a query returns exactly 0.
    // Omitted here for brevity, mirrors the approach above.
    return null;
}
```

**cpp**

```cpp
pair<int,int> bruteForce(int n, int m, function<int(int,int)> query) {
    // Scan every cell along the identified diagonal one at a
    // time until a query returns exactly 0.
    // Omitted here for brevity, mirrors the approach above.
    return {-1, -1};
}
```

### Why the code is written this way

- The first query identifies the diagonal exactly as in the optimized approach.
- Every cell along the diagonal is then queried individually in sequence.
- The scan stops immediately once a query confirms an exact mine location with a response of 0.

---

## Analyze the Brute Force

This method is correct, but a diagonal within a grid of up to 1e8 rows and columns can contain up to around 1e8 individual cells, requiring far more than the allowed 4 total queries in the worst case, making this approach completely impractical.

> **Time and Space Complexity**
> 
> Queries: up to O(min(grid rows, grid columns)) in the worst case, vastly exceeding the allowed limit of 4.  
> Space: O(1), only a few numeric variables are tracked.

Since the exact position of the on-diagonal mine can instead be computed directly using simple arithmetic from just 2 endpoint queries, there is no need to ever scan through the diagonal cell by cell.

---

## Optimize the Solution

Query the top left corner to identify the guaranteed diagonal, then query both endpoints of that diagonal to compute 2 candidate mine positions directly through arithmetic, and use at most 1 final query to resolve which candidate is genuine whenever the 2 candidates disagree.

- Query the top left corner and use the returned distance to compute the diagonal's row plus column total.
- Compute the 2 points where this diagonal touches the grid's boundary.
- Query each of these 2 endpoints, using each response to compute a candidate mine position through direct arithmetic.
- If the 2 candidates match, report that position directly, otherwise query 1 candidate and report it if confirmed, or report the other candidate otherwise.

---

## Optimized Solution

### Dry run for a 4 by 4 grid with mines at (2,3) and (3,2)

Querying (1,1) returns 3, giving a diagonal total of 5. The diagonal touches the boundary at (1,4) and (4,1). Querying (1,4) returns 2, giving a candidate position of (2,3), since moving 1 step along the diagonal from (1,4) toward increasing row lands there. Querying (4,1) returns 2, giving a candidate position of (3,2). Since these 2 candidates disagree, querying (2,3) directly returns 0, confirming it is a genuine mine, matching the expected result.

### Why This Works

The first query guarantees a diagonal containing at least 1 mine with nothing closer to the corner, and since Manhattan distance along a shared diagonal reduces to exactly twice the row difference, each endpoint query directly computes a candidate position for that on-diagonal mine. A careful distance argument, based on the fact that any path between the 2 diagonal endpoints through the off-diagonal mine can never be shorter than travelling directly along the diagonal itself, guarantees the off-diagonal mine can corrupt at most 1 of the 2 endpoint based candidate computations, never both at once. This guarantees at least 1 candidate is always the true on-diagonal mine, and a single confirming query resolves any remaining ambiguity.

![The distance argument guarantees at least 1 of the 2 endpoint based candidates is always correct, letting a single confirming query resolve any disagreement between them.](../images/cf-1934c-find-a-mine/1786315612692-662417528.png)

*The distance argument guarantees at least 1 of the 2 endpoint based candidates is always correct, letting a single confirming query resolve any disagreement between them.*

### Code walkthrough

**python**

```python
def solve(n, m, query_fn):
    a1 = query_fn(1, 1)
    k = a1 + 2
    x_a, x_b = max(1, k - m), min(n, k - 1)
    y_a, y_b = k - x_a, k - x_b

    if x_a == x_b:
        return (x_a, y_a)

    r_a = query_fn(x_a, y_a)
    cand1 = (x_a + r_a // 2, y_a - r_a // 2)

    r_b = query_fn(x_b, y_b)
    cand2 = (x_b - r_b // 2, y_b + r_b // 2)

    if cand1 == cand2:
        return cand1

    r4 = query_fn(*cand1)
    return cand1 if r4 == 0 else cand2
```

**java**

```java
static int[] solve(int n, int m, QueryFn query) {
    int a1 = query.ask(1, 1);
    int k = a1 + 2;
    int xA = Math.max(1, k - m), xB = Math.min(n, k - 1);
    int yA = k - xA, yB = k - xB;

    if (xA == xB) return new int[]{xA, yA};

    int rA = query.ask(xA, yA);
    int[] cand1 = {xA + rA / 2, yA - rA / 2};

    int rB = query.ask(xB, yB);
    int[] cand2 = {xB - rB / 2, yB + rB / 2};

    if (cand1[0] == cand2[0] && cand1[1] == cand2[1]) return cand1;

    int r4 = query.ask(cand1[0], cand1[1]);
    return r4 == 0 ? cand1 : cand2;
}
```

**cpp**

```cpp
pair<int,int> solve(int n, int m, function<int(int,int)> query) {
    int a1 = query(1, 1);
    int k = a1 + 2;
    int xA = max(1, k - m), xB = min(n, k - 1);
    int yA = k - xA, yB = k - xB;

    if (xA == xB) return {xA, yA};

    int rA = query(xA, yA);
    pair<int,int> cand1 = {xA + rA / 2, yA - rA / 2};

    int rB = query(xB, yB);
    pair<int,int> cand2 = {xB - rB / 2, yB + rB / 2};

    if (cand1 == cand2) return cand1;

    int r4 = query(cand1.first, cand1.second);
    return r4 == 0 ? cand1 : cand2;
}
```

---

## Further Optimization (If Possible)

Since this approach already uses at most 4 queries regardless of how large the grid is, and every step performs only constant time arithmetic, this already matches the strict query limit imposed by the problem, leaving no room for any further reduction.

> **Why There Is Only One Real Rule Here**
> 
> Once the diagonal isolation and endpoint candidate computation are correctly derived, resolving any remaining disagreement with a single confirming query is already the simplest and most query efficient way to guarantee a correct answer.

---

## Complexity Comparison

| Solution | Queries | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (scan the diagonal cell by cell) | Up to O(min(rows, columns)), far exceeding the limit | O(1) | Correct in principle but violates the strict 4 query limit for large grids. |
| Optimized (corner plus endpoint candidate resolution) | At most 4 | O(1) | The expected answer, always staying within the allowed query budget. |

---

## Key Takeaways

The core idea is that a single corner query isolates a diagonal guaranteed to contain a mine, and querying both ends of that diagonal produces 2 candidate positions where a careful distance argument guarantees at least 1 is always correct, letting a single final query resolve any disagreement within a strict 4 query budget.

### Common Mistakes

- Assuming an endpoint query response always reflects the on-diagonal mine, without accounting for possible interference from the other mine.
- Forgetting to handle the degenerate case where the identified diagonal touches the grid boundary at only a single point.
- Using an inefficient cell by cell scan along the diagonal, vastly exceeding the strict query limit for large grids.
- Forgetting to flush output after every interactive query, which can cause the program to hang waiting for a response.

### Edge Cases

| Case | Detail |
|---|---|
| The diagonal touches the grid boundary at only a single cell | Correctly handled as an immediate answer, since that single cell must be the mine with no further queries needed. |
| Both endpoint queries produce identical candidate positions | Correctly handled by reporting that shared position directly, skipping the final confirming query entirely. |
| The very first corner query itself returns 0 | Correctly handled, since the corner itself is then directly a mine, though the general diagonal computation still resolves this case correctly as well. |
| A very large grid near the maximum allowed size | Correctly handled, since the algorithm's query count never depends on the grid's actual dimensions. |

### Interview Tips

This problem rewards recognizing that geometric structure, specifically the behavior of Manhattan distance along a shared diagonal, can be exploited to recover exact positions using simple arithmetic rather than any search. Clearly explaining the distance argument that guarantees at most 1 of the 2 endpoint candidates can ever be corrupted demonstrates a rigorous, proof backed interactive strategy rather than a guessed heuristic.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if 3 or more mines were hidden instead of just 2, think about how the clean guarantee that at most 1 candidate can be corrupted would break down, likely requiring additional queries or a fundamentally different strategy.  
>   
> If they say can you reduce this to fewer than 4 queries in the best case, think about how the degenerate single point diagonal case and the matching candidate case already allow early termination with fewer queries.  
>   
> If they say what if queries returned the maximum distance instead of the minimum, think about how the diagonal isolation argument would need to be reformulated entirely, since the guarantee that nothing is closer than the identified diagonal would no longer hold in the same way.

### Interview Follow up Questions

- How would this approach need to change if there were 3 or more hidden mines instead of just 2?
- Can you prove rigorously why the off-diagonal mine can never corrupt both endpoint candidates simultaneously?
- What is the best case number of queries this approach could use, and under what conditions does it occur?
- How would the strategy change if queries returned the maximum distance to the mines instead of the minimum?

### Pattern Connections

- Interactive geometric query problems generally, where a small number of carefully chosen queries must extract exact positional information.
- Diagonal based Manhattan distance reasoning, a recurring technique whenever distances along a shared row plus column total simplify to a direct linear relationship.
- Candidate generation with a confirming query, a common interactive strategy whenever ambiguity can be narrowed to a small number of possibilities resolvable by 1 additional check.

> **Complexity Summary**
> 
> The optimized method uses at most 4 queries regardless of grid size, with O(1) additional space for tracking candidate positions.

---

## Final Summary

- Pattern: diagonal isolation through a corner query, combined with endpoint based candidate computation and a confirming query.
- Core Idea: a corner query isolates a diagonal guaranteed to contain a mine, and the 2 diagonal endpoints each yield a candidate position, with at most 1 ever corrupted by the other mine.
- Queries: at most 4 for the optimized approach, compared to a potentially enormous number for a naive cell by cell scan.
- Space: O(1) for tracking the small number of candidate positions and query responses.
- Most Important Observation: the off-diagonal mine can never corrupt both endpoint candidates simultaneously, guaranteed by a direct distance argument along the diagonal.
- Interview Difficulty: advanced, requiring a genuinely creative interactive geometric strategy under a very tight query budget.
- One line memory trick: 1 corner query for the diagonal, 2 endpoint queries for candidates, 1 confirming query to resolve any disagreement.

---

# Practice in the code editor

## Problem

This problem is based on an interactive Codeforces problem. In the original there is a grid with n rows and m columns and exactly two mines hidden in two different cells (x_1, y_1) and (x_2, y_2). You may ask at most 4 queries: in a query you name a cell (x, y) with 1 <= x <= n and 1 <= y <= m, and the jury answers min(|x - x_1| + |y - y_1|, |x - x_2| + |y - y_2|), the Manhattan distance from that cell to the nearest mine. Your goal is to report the position of any one of the two mines.

On this site the problem is not interactive. The input gives the grid size and both mine positions, and you must print the mine that the following query strategy finds:
- Let d1 be the answer for cell (1, 1), d2 the answer for cell (1, m) and d3 the answer for cell (n, 1).
- Candidate A is the cell (x, y) with x + y = d1 + 2 and (x - 1) + (m - y) = d2, that is x = (d1 + d2 + 3 - m) / 2 and y = d1 + 2 - x. If these values are integers, A lies inside the grid, and A is one of the two mines (the answer to a query at A would be 0), print A.
- Otherwise print candidate B, the cell (x, y) with x + y = d1 + 2 and (n - x) + (y - 1) = d3, that is y = (d1 + d3 + 3 - n) / 2 and x = d1 + 2 - y. It can be proven that B is always a mine in this case.

Input format: A single line contains six integers n, m, x_1, y_1, x_2, y_2: the number of rows and columns, and the row and column of the two mines.

Output format: Print two integers separated by a space: the row and the column of the mine found by the strategy above.

## Examples

**Example 1**

```
Input:  n = 4, m = 4, mines at (2, 3) and (3, 2)
Output: 2 3
```

d1 = distance from (1, 1) = min(1 + 2, 2 + 1) = 3. d2 = distance from (1, 4) = min(1 + 1, 2 + 2) = 2. Candidate A has x = (3 + 2 + 3 - 4) / 2 = 2 and y = 3 + 2 - 2 = 3. The cell (2, 3) is inside the grid and is a mine, so the answer is 2 3.

## Constraints

- `2 <= n, m <= 10^8`
- `1 <= x_1, x_2 <= n`
- `1 <= y_1, y_2 <= m`
- `(x_1, y_1) != (x_2, y_2)`

## Hints

<details><summary>Hint 1</summary>

Query the top-left corner to isolate a diagonal guaranteed to contain a mine.

</details>

<details><summary>Hint 2</summary>

Query both endpoints of that diagonal to compute two candidate positions via arithmetic.

</details>

<details><summary>Hint 3</summary>

At most one candidate can be corrupted by the other mine; a single confirming query resolves any disagreement.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, m, x1, y1, x2, y2;
    cin >> n >> m >> x1 >> y1 >> x2 >> y2;

    // Write your solution here (simulate the query oracle internally).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong(), m = sc.nextLong();
        long x1 = sc.nextLong(), y1 = sc.nextLong();
        long x2 = sc.nextLong(), y2 = sc.nextLong();

        // Write your solution here (simulate the query oracle internally).
    }
}

```

**python**

```python
def main():
    n, m, x1, y1, x2, y2 = map(int, input().split())

    # Write your solution here (simulate the query oracle internally).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, m, x1, y1, x2, y2] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here (simulate the query oracle internally).

```

## Sample test cases

**Test 1**

Input:

```
4 4 2 3 3 2
```

Expected output:

```
2 3
```

