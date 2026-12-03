# Neighbor Grid

Difficulty: **Intermediate** · Level 2 · 15 min read · Tags: Constructive Algorithms, Implementation, Codeforces · Category: Strings

> A constructive grid problem solved by generously activating every neighbor of a fixed cell and checking whether that maximum ever falls short.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1375b-neighbor-grid  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1375b-neighbor-grid

## Problem Statement

## Problem Statement

You have an n by m grid of non-negative integers. The grid is good if every cell holding a value k greater than 0 has exactly k side neighbors that also hold a value greater than 0. Cells holding 0 have no restriction at all.

You may increase any cell's value by 1, any number of times, on any cells you like. Make the grid good using only increases, or report that it is impossible.

| Constraint | Value |
|---|---|
| Grid dimensions n, m | 2 to 300 each |
| Starting cell values | 0 to 10^9 |
| Sum of n times m over all test cases | up to 10^5 |

> **Note**
> 
> Since values can only go up, a cell that starts above 0 can never be brought back down to 0, so it must remain active and satisfy the exact matching rule in the final grid.

## Pattern Detection

## Pattern Detection

A rule that only allows one direction of change, here only increases, is a strong signal to identify which parts of the input are locked in from the very start. Anything that starts above 0 can never be undone, which narrows down exactly what the final grid is forced to contain.

![The one directional constraint that shapes the whole problem](../images/cf-1375b-neighbor-grid/1786229596484-562559184.png)

*Every originally positive cell is permanently committed to staying active.*

- Cells that already violate an achievable requirement, like a corner cell needing more active neighbors than it physically has, immediately signal an impossible case.
- A rule phrased as an exact match, here a value equal to a neighbor count, is often easier to satisfy by deliberately activating extra cells rather than trying to reduce requirements that cannot be reduced.

## Understand the Problem

## Understand the Problem

![The good grid rule](../images/cf-1375b-neighbor-grid/1786229598720-59415048.png)

*A positive cell has an exact requirement, a zero cell has none at all.*

Every cell that starts positive must end up with a final value equal to exactly how many of its side neighbors are also positive in the final grid. Cells that start at 0 are never required to become positive, but nothing stops you from activating one if it helps.

The core difficulty is that a cell's required count depends on which of its neighbors end up active, and those neighbors' own requirements depend on their neighbors in turn, so the whole grid's active set has to be chosen consistently.

> **Note**
> 
> Once a set of cells is decided to be the final active set, every one of their values is completely determined, just count how many of a cell's neighbors are also in that active set.

## Understand with Examples

## Understand with Examples

Take the first official example, a 3 by 4 grid with a single 1 sitting in the middle, surrounded by four zero neighbors.

![Fixing a cell with no active neighbors yet](../images/cf-1375b-neighbor-grid/1786229600696-541606530.png)

*Turning on one neighbor gives the original cell exactly the single active neighbor it needs.*

- The cell holding 1 currently has zero active neighbors, short of the one it needs.
- Activating a single neighboring cell, setting it to 1 as well, gives the original cell exactly 1 active neighbor.
- The newly activated cell now also needs exactly 1 active neighbor itself, and its only active neighbor is the original cell, so its own requirement is satisfied too.

Now take the second example, a corner cell holding 3 with only 2 possible neighbors in a 2 by 2 grid. No matter which cells get activated, that corner can never have more than 2 active neighbors, so 3 is unreachable and the answer is NO.

## How Should We Think?

## How Should We Think?

Rather than carefully picking the minimum extra cells to activate, activate generously: for every originally positive cell, turn on all of its side neighbors too, whether or not they started at 0.

![The generous activation trick](../images/cf-1375b-neighbor-grid/1786229602678-214787774.png)

*Generously activating every neighbor of a positive cell guarantees it never falls short of active neighbors it could possibly have.*

> 💡 **Think about it**
> 
> Once every originally positive cell has all of its neighbors activated, every originally positive cell ends up with exactly as many active neighbors as it has neighbors in total, its full degree. If a cell's original requirement is larger than its own degree, is there any way that generous activation, or any other strategy, could ever satisfy it?

- After activating every originally positive cell and all of its neighbors, compute each active cell's final value directly, as the count of its active neighbors.
- Check every originally positive cell: is its new value at least its original value? If every one of them passes, this construction works. If even one fails, no valid grid exists at all.

> **Note**
> 
> This generous activation either meets a cell's requirement or proves it was never meetable in the first place, since it hands every originally positive cell the maximum active neighbor count it could ever have.

## Brute Force Solution

## Brute Force Solution

Try every possible subset of the originally zero cells as additional activations, alongside the originally positive cells, and check whether any of these choices produces a valid grid.

![Searching over activation subsets](../images/cf-1375b-neighbor-grid/1786229604802-124327863.png)

*Search over every possible extra set of activated cells until one satisfies every original requirement.*

**python**

```python
from itertools import combinations

def brute_force(n, m, grid):
    orig_positive = [(i, j) for i in range(n) for j in range(m) if grid[i][j] > 0]
    free_cells = [(i, j) for i in range(n) for j in range(m) if grid[i][j] == 0]

    for r in range(len(free_cells) + 1):
        for extra in combinations(free_cells, r):
            active = set(orig_positive) | set(extra)
            ok = True
            for (i, j) in orig_positive:
                cnt = sum(
                    1 for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1))
                    if (i + di, j + dj) in active
                )
                if cnt < grid[i][j]:
                    ok = False
                    break
            if ok:
                return True
    return False
```

This checks every conceivable extra activation directly, and it is exactly what confirmed the generous activation trick always finds a working construction whenever one exists.

## Analyze the Brute Force

## Analyze the Brute Force

| Piece of the cost | Size |
|---|---|
| Zero cells that could be activated | up to n times m |
| Subsets of those cells to try | 2 raised to that count |
| Total time | exponential in the grid size |

> **Why this fails at scale**
> 
> With n and m up to 300, this is only ever usable on tiny hand crafted grids. It served its purpose confirming correctness, not as something to run on the real input.

## Optimize the Solution

## Optimize the Solution

Skip searching over subsets entirely. Build one specific, generous activation directly: every originally positive cell plus every one of its neighbors, then compute values and check feasibility in a single pass.

- Mark every originally positive cell as active.
- For each of those cells, mark all of its up to 4 side neighbors as active too, regardless of their original value.
- For every active cell, count how many of its neighbors are active, and that count is its final value.
- Check every originally positive cell: does its final value meet or exceed its original value? If all pass, print YES with the constructed grid. Otherwise print NO.

## Optimized Solution

## Optimized Solution

![The direct O(n times m) construction](../images/cf-1375b-neighbor-grid/1786229607287-115376709.png)

*Build the generous activation once, compute values, and check feasibility in linear time.*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    scanf("%d", &t);
    while (t--) {
        int n, m;
        scanf("%d %d", &n, &m);
        vector<vector<long long>> a(n, vector<long long>(m));
        for (auto &row : a)
            for (auto &v : row)
                scanf("%lld", &v);

        vector<vector<bool>> active(n, vector<bool>(m, false));
        int dr[] = {1, -1, 0, 0};
        int dc[] = {0, 0, 1, -1};

        for (int i = 0; i < n; i++) {
            for (int j = 0; j < m; j++) {
                if (a[i][j] > 0) {
                    active[i][j] = true;
                    for (int d = 0; d < 4; d++) {
                        int ni = i + dr[d], nj = j + dc[d];
                        if (ni >= 0 && ni < n && nj >= 0 && nj < m) active[ni][nj] = true;
                    }
                }
            }
        }

        vector<vector<long long>> final_val(n, vector<long long>(m, 0));
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < m; j++) {
                if (!active[i][j]) continue;
                int cnt = 0;
                for (int d = 0; d < 4; d++) {
                    int ni = i + dr[d], nj = j + dc[d];
                    if (ni >= 0 && ni < n && nj >= 0 && nj < m && active[ni][nj]) cnt++;
                }
                final_val[i][j] = cnt;
            }
        }

        bool ok = true;
        for (int i = 0; i < n && ok; i++)
            for (int j = 0; j < m && ok; j++)
                if (a[i][j] > 0 && final_val[i][j] < a[i][j]) ok = false;

        if (!ok) {
            printf("NO\n");
        } else {
            printf("YES\n");
            for (int i = 0; i < n; i++) {
                for (int j = 0; j < m; j++) {
                    printf("%lld ", final_val[i][j]);
                }
                printf("\n");
            }
        }
    }
    return 0;
}
```

**java**

```java
import java.util.*;
import java.io.*;

public class Main {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        int t = Integer.parseInt(br.readLine().trim());
        StringBuilder out = new StringBuilder();
        int[] dr = {1, -1, 0, 0};
        int[] dc = {0, 0, 1, -1};

        while (t-- > 0) {
            StringTokenizer st = new StringTokenizer(br.readLine());
            int n = Integer.parseInt(st.nextToken());
            int m = Integer.parseInt(st.nextToken());
            long[][] a = new long[n][m];
            for (int i = 0; i < n; i++) {
                st = new StringTokenizer(br.readLine());
                for (int j = 0; j < m; j++) a[i][j] = Long.parseLong(st.nextToken());
            }

            boolean[][] active = new boolean[n][m];
            for (int i = 0; i < n; i++) {
                for (int j = 0; j < m; j++) {
                    if (a[i][j] > 0) {
                        active[i][j] = true;
                        for (int d = 0; d < 4; d++) {
                            int ni = i + dr[d], nj = j + dc[d];
                            if (ni >= 0 && ni < n && nj >= 0 && nj < m) active[ni][nj] = true;
                        }
                    }
                }
            }

            long[][] finalVal = new long[n][m];
            for (int i = 0; i < n; i++) {
                for (int j = 0; j < m; j++) {
                    if (!active[i][j]) continue;
                    int cnt = 0;
                    for (int d = 0; d < 4; d++) {
                        int ni = i + dr[d], nj = j + dc[d];
                        if (ni >= 0 && ni < n && nj >= 0 && nj < m && active[ni][nj]) cnt++;
                    }
                    finalVal[i][j] = cnt;
                }
            }

            boolean ok = true;
            outer:
            for (int i = 0; i < n; i++) {
                for (int j = 0; j < m; j++) {
                    if (a[i][j] > 0 && finalVal[i][j] < a[i][j]) {
                        ok = false;
                        break outer;
                    }
                }
            }

            if (!ok) {
                out.append("NO\n");
            } else {
                out.append("YES\n");
                for (int i = 0; i < n; i++) {
                    for (int j = 0; j < m; j++) {
                        out.append(finalVal[i][j]).append(j + 1 < m ? " " : "");
                    }
                    out.append("\n");
                }
            }
        }
        System.out.print(out);
    }
}
```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n, m = int(data[idx]), int(data[idx + 1])
        idx += 2
        a = []
        for i in range(n):
            a.append([int(x) for x in data[idx:idx + m]])
            idx += m

        active = [[False] * m for _ in range(n)]
        dirs = ((1, 0), (-1, 0), (0, 1), (0, -1))
        for i in range(n):
            for j in range(m):
                if a[i][j] > 0:
                    active[i][j] = True
                    for di, dj in dirs:
                        ni, nj = i + di, j + dj
                        if 0 <= ni < n and 0 <= nj < m:
                            active[ni][nj] = True

        final_val = [[0] * m for _ in range(n)]
        for i in range(n):
            for j in range(m):
                if not active[i][j]:
                    continue
                cnt = 0
                for di, dj in dirs:
                    ni, nj = i + di, j + dj
                    if 0 <= ni < n and 0 <= nj < m and active[ni][nj]:
                        cnt += 1
                final_val[i][j] = cnt

        ok = all(
            final_val[i][j] >= a[i][j]
            for i in range(n) for j in range(m) if a[i][j] > 0
        )

        if not ok:
            out.append("NO")
        else:
            out.append("YES")
            for row in final_val:
                out.append(" ".join(map(str, row)))

    print("\n".join(out))

main()
```

Every cell is touched a constant number of times, giving O(n times m) total work per test case.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

Reading the grid already costs O(n times m), and the construction, value computation, and feasibility check each touch every cell a small constant number of times, so this is already linear in the input size and cannot be meaningfully improved.

With the sum of n times m capped at 10^5, this comfortably fits within the time limit, and the only real implementation care needed is using a wide enough integer type for the original values, which can reach 10^9.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for n, m up to 300? |
|---|---|---|---|
| Search over activation subsets | exponential | O(n times m) | No, only tiny grids |
| Generous activation, one pass | O(n times m) | O(n times m) | Yes, comfortably |

The speedup comes from replacing an open ended search with a single, provably sufficient construction: give every originally positive cell the maximum active neighbor count it could ever reach, and check if that is enough.

## Key Takeaways

## Key Takeaways

- When only increases are allowed, identify exactly what the input locks in permanently before designing a construction.
- For an exact matching requirement, like a value equal to a neighbor count, activating generously and checking feasibility afterward is often simpler and just as correct as trying to activate minimally.
- A construction that hands every constrained cell the maximum resource it could possibly have is a clean way to test true impossibility: if the maximum still falls short, nothing else could have worked either.
- Confirm a greedy or generous construction against a small brute force search over the same feasibility question before trusting it fully.

## Final Summary

## Final Summary

Since values can only increase, every originally positive cell must remain active and match its neighbor count exactly. Activating every originally positive cell and all of its neighbors gives each such cell the largest possible active neighbor count it could ever reach.

Computing every active cell's value directly from this construction and checking that each originally positive cell's new value meets or exceeds its original value decides feasibility in a single O(n times m) pass, with no search required.

---

The habit worth keeping is recognizing when a one directional operation, like only increasing, permanently fixes part of a structure, and using a generous, maximal construction to both build an answer and prove impossibility in the same pass.

---

# Practice in the code editor

## Problem

You are given a grid with n rows and m columns, where each cell holds a non negative integer. Two cells are neighbors if they share a side.

The grid is good if for each cell the following holds: if it holds a number k > 0, then exactly k of its neighboring cells hold a number greater than 0. If a cell holds 0 there is no condition on its neighbors.

You may take any number in the grid and increase it by 1, as many times as you want and on any cells you want. Numbers can never be decreased. Make the grid good, or report that it is impossible.

A cell has 2, 3 or 4 neighbors (corner, edge or inner cell), so if some cell holds a number larger than its number of neighbors the answer is NO.

Codeforces accepts any good grid. The tests here expect one specific grid, built by this rule: let S be the set of cells that are positive in the input together with all of their neighbors. Every cell in S gets the value equal to the number of its neighbors that are in S, and every cell outside S stays 0. This grid is good and only increases values. If the input has no positive cell, the grid is printed unchanged.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains two integers n and m. Each of the next n lines contains m integers, the numbers in the grid.

Output format:
For each test case print NO if it is impossible. Otherwise print YES on one line followed by n lines of m space separated integers, the grid built by the rule above.

## Examples

**Example 1**

```
Input:  grid = [[1,0],[0,0]]
Output: YES
2 1
1 0
```

The positive cell (1,1) and its neighbors (1,2) and (2,1) form S. Cell (1,1) has 2 neighbors in S, while (1,2) and (2,1) each have 1 (only (1,1)). Cell (2,2) is outside S and stays 0. Each positive cell now has exactly that many positive neighbors.
**Example 2**

```
Input:  grid = [[0,0,0],[0,3,0],[0,0,0]]
Output: YES
0 1 0
1 4 1
0 1 0
```

S is the center and its four neighbors. The center gets 4 and each of the four side cells gets 1, while the corners stay 0. The center now has 4 positive neighbors and each side cell has exactly 1.
**Example 3**

```
Input:  grid = [[4,0],[0,0]]
Output: NO
```

A corner cell has only 2 neighbors, so it can never have 4 positive neighbors. Numbers cannot be decreased, so the answer is NO.

## Constraints

- `1 <= t <= 5000`
- `2 <= n, m <= 300`
- `0 <= a_(i,j) <= 10^9`
- `The sum of n * m over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

Since values can only increase, any cell that starts above 0 can never become 0 again, so it must satisfy the exact matching rule in the end.

</details>

<details><summary>Hint 2</summary>

Try activating every originally positive cell's neighbors too, regardless of their starting value.

</details>

<details><summary>Hint 3</summary>

Once a set of active cells is fixed, every cell's final value is forced, just count its active neighbors.

</details>

<details><summary>Hint 4</summary>

Check whether this generous activation gives every originally positive cell at least its required value. If it does not, nothing else could have worked either.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n, m;
        cin >> n >> m;
        vector<vector<long long>> a(n, vector<long long>(m));
        for (auto &row : a) for (auto &v : row) cin >> v;
        // TODO: activate every originally positive cell and all of its
        // neighbors, set each active cell to its active neighbor count,
        // and check every originally positive cell's requirement is met.
        cout << "NO" << "\n";
    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt(), m = sc.nextInt();
            long[][] a = new long[n][m];
            for (int i = 0; i < n; i++) for (int j = 0; j < m; j++) a[i][j] = sc.nextLong();
            // TODO: activate every originally positive cell and all of its
            // neighbors, set each active cell to its active neighbor count,
            // and check every originally positive cell's requirement is met.
            System.out.println("NO");
        }
    }
}

```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n, m = int(data[idx]), int(data[idx+1])
        idx += 2
        a = []
        for i in range(n):
            a.append([int(x) for x in data[idx:idx+m]])
            idx += m
        # TODO: activate every originally positive cell and all of its
        # neighbors, set each active cell to its active neighbor count,
        # and check every originally positive cell's requirement is met.
        out.append("NO")
    print("\n".join(out))

main()

```

**javascript**

```javascript
const lines = require("fs").readFileSync("/dev/stdin", "utf8").split(/\s+/).map(Number);
let idx = 0;
const t = lines[idx++];
const out = [];
for (let tc = 0; tc < t; tc++) {
  const n = lines[idx++], m = lines[idx++];
  const a = [];
  for (let i = 0; i < n; i++) {
    a.push(lines.slice(idx, idx + m));
    idx += m;
  }
  // TODO: activate every originally positive cell and all of its
  // neighbors, set each active cell to its active neighbor count, and
  // check every originally positive cell's requirement is met.
  out.push("NO");
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
5
3 4
0 0 0 0
0 1 0 0
0 0 0 0
2 2
3 0
0 0
2 2
0 0
0 0
2 3
0 0 0
0 4 0
4 4
0 0 0 0
0 2 0 1
0 0 0 0
0 0 0 0
```

Expected output:

```
YES
0 1 0 0
1 4 1 0
0 1 0 0
NO
YES
0 0
0 0
NO
YES
0 1 0 1
1 4 2 3
0 1 0 1
0 0 0 0
```

