# New Theatre Square

Difficulty: **Beginner** · Level 2 · 13 min read · Tags: Greedy, Strings, Implementation, Codeforces · Category: Strings

> A tiling cost problem that collapses into independent per-run pricing once black cells are recognized as hard boundaries.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1359b-new-theatre-square  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1359b-new-theatre-square

## Problem Statement

## Problem Statement

You are given an n by m grid where each cell is either black, already paved, or white, still needing pavement. Two kinds of tiles are available: a 1 by 1 tile costing x, and a 1 by 2 tile costing y that covers two adjacent white cells in the same row. The 1 by 2 tile can never be rotated to cover cells in the same column, and no tile may cover a black cell or overlap another tile.

Find the minimum total cost to cover every white cell.

| Constraint | Value |
|---|---|
| Grid dimensions n, m | 1 to 100, 1 to 1000 |
| Tile prices x, y | 1 to 1000 |
| Sum of n times m over all test cases | up to 10^5 |

> **Note**
> 
> A 1 by 2 tile only ever covers two cells that sit next to each other within the same row, never across rows and never with a black cell in between.

## Pattern Detection

## Pattern Detection

Since a 1 by 2 tile can only ever join two same row neighbors, a black cell acts as a hard wall no tile can cross. That immediately breaks each row into independent stretches of white cells, and covering one stretch never affects the cost of covering any other.

![Why the grid splits into independent runs](../images/cf-1359b-new-theatre-square/1786229509219-124749764.png)

*A black cell walls off the row, so every run of white cells can be priced completely on its own.*

- A hard boundary that no operation can cross is a strong sign to split the problem into independent pieces and solve each one separately.
- Within one run of white cells, only its length matters, not its exact position or which row it belongs to, so the same small formula applies everywhere.

## Understand the Problem

## Understand the Problem

![What a 1x2 tile can and cannot do](../images/cf-1359b-new-theatre-square/1786229511778-161959047.png)

*A 1x2 tile only ever bridges two same row neighbors, and it can never be rotated or split.*

Scan each row and identify every maximal run of consecutive white cells, a stretch with black cells or the row's edges on both sides. Every run can be covered on its own, using any mix of 1 by 1 and 1 by 2 tiles that fits inside it.

For one run of length L, a 1 by 2 tile always covers exactly 2 of its cells, so at most L over 2, rounded down, such tiles fit, and whatever is left over, at most 1 cell, needs a 1 by 1 tile.

> **Note**
> 
> The total answer is just the sum of the cheapest cost for every run, across every row, since runs never interact with each other.

## Understand with Examples

## Understand with Examples

Take the fourth official example: a 3 by 3 grid with x = 3, y = 7, and rows ..*, *.., .*.

![Breaking the grid into its runs](../images/cf-1359b-new-theatre-square/1786229514281-247523103.png)

*Two runs of length 2 cost 6 each, and two runs of length 1 cost 3 each, for a total of 18.*

- Row ..* has one run of length 2. Since y is 7 and 2 times x is 6, a 1x2 tile is not cheaper here, so two 1x1 tiles cost 2 times 3, which is 6.
- Row *.. also has one run of length 2, again costing 6 with two 1x1 tiles.
- Row .*. has two separate runs, each of length 1, so each needs one 1x1 tile costing 3, for 6 total across the row.

Adding 6 plus 6 plus 6 gives 18, matching the official answer.

Compare with the second example, a single row of 2 white cells with x = 10 and y = 1. Here y is far cheaper than 2 times x, so a single 1x2 tile costing 1 beats two 1x1 tiles costing 20, giving the official answer of 1.

## How Should We Think?

## How Should We Think?

For a run of length L, decide once and for all whether 1x2 tiles are ever worth using, by comparing y against 2 times x, the cost of covering the same 2 cells with a pair of 1x1 tiles.

![The per-run decision rule](../images/cf-1359b-new-theatre-square/1786229516019-790683342.png)

*One comparison decides the strategy for every run of every row.*

> 💡 **Think about it**
> 
> If y is cheaper than 2 times x, using as many 1x2 tiles as possible clearly helps, and any single leftover cell, when L is odd, still needs a 1x1 tile regardless. If y is not cheaper, is there ever a reason to use a 1x2 tile at all?

- If y is less than 2 times x, use L over 2, rounded down, tiles of size 1x2, plus one 1x1 tile if L is odd.
- Otherwise, 1x1 tiles are at least as cheap per cell, so use L of them and skip 1x2 tiles entirely.

## Brute Force Solution

## Brute Force Solution

For a run of length L, try every possible number of 1x2 tiles from 0 up to L over 2, filling the remaining cells with 1x1 tiles each time, and keep the cheapest total.

![Trying every mix of tile counts for one run](../images/cf-1359b-new-theatre-square/1786229517906-980588878.png)

*Sweep every split between 1x2 tiles and 1x1 tiles for a run, keeping the best one found.*

**python**

```python
def run_cost_brute(L, x, y):
    best = None
    for pairs in range(L // 2 + 1):
        remaining = L - 2 * pairs
        cost = pairs * y + remaining * x
        if best is None or cost < best:
            best = cost
    return best
```

This checks every reasonable split for a single run directly, and comparing its output against the direct formula for many runs is what confirmed the formula is correct.

## Analyze the Brute Force

## Analyze the Brute Force

| Piece of the cost | Size |
|---|---|
| Splits tried per run | O(L) |
| Runs across the whole grid | up to n times m |
| Total work | up to O(n times m) in the worst case, but with real constant factor overhead |

> **Why the direct formula is still worth using**
> 
> This brute force is not actually slow here, since checking every split of a run is linear in that run's length, but it does more work than necessary since the best split within a run is always one of exactly two extremes.

## Optimize the Solution

## Optimize the Solution

Since the cost of a run only depends on its length, and the two extreme strategies, all 1x2 where possible or all 1x1, are the only ones that ever need comparing, skip the search over splits entirely.

- Scan each row once, tracking the length of the current run of white cells.
- Whenever the run ends, either at a black cell or the row's edge, price it directly: (L divided by 2, rounded down) times the smaller of y and 2 times x, plus x if L is odd.
- Add every run's cost into a running total.

> **Note**
> 
> Replacing 2 times x with min(y, 2 times x) inside the per-pair cost naturally captures both cases in one formula, no branching needed inside the loop.

## Optimized Solution

## Optimized Solution

![The single pass construction](../images/cf-1359b-new-theatre-square/1786229519555-877939065.png)

*One pass per row, closing off and pricing each run as soon as it ends.*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    scanf("%d", &t);
    while (t--) {
        int n, m, x, y;
        scanf("%d %d %d %d", &n, &m, &x, &y);
        int pairCost = min(y, 2 * x);

        long long total = 0;
        for (int i = 0; i < n; i++) {
            char buf[1005];
            scanf("%s", buf);
            int run = 0;
            for (int j = 0; j <= m; j++) {
                if (j < m && buf[j] == '.') {
                    run++;
                } else {
                    total += (long long)(run / 2) * pairCost + (run % 2) * x;
                    run = 0;
                }
            }
        }

        printf("%lld\n", total);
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
        while (t-- > 0) {
            StringTokenizer st = new StringTokenizer(br.readLine());
            int n = Integer.parseInt(st.nextToken());
            int m = Integer.parseInt(st.nextToken());
            int x = Integer.parseInt(st.nextToken());
            int y = Integer.parseInt(st.nextToken());
            int pairCost = Math.min(y, 2 * x);

            long total = 0;
            for (int i = 0; i < n; i++) {
                String row = br.readLine();
                int run = 0;
                for (int j = 0; j <= m; j++) {
                    if (j < m && row.charAt(j) == '.') {
                        run++;
                    } else {
                        total += (long) (run / 2) * pairCost + (run % 2) * x;
                        run = 0;
                    }
                }
            }

            out.append(total).append("\n");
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
        n, m, x, y = int(data[idx]), int(data[idx+1]), int(data[idx+2]), int(data[idx+3])
        idx += 4
        pair_cost = min(y, 2 * x)

        total = 0
        for _ in range(n):
            row = data[idx]; idx += 1
            run = 0
            for ch in row:
                if ch == '.':
                    run += 1
                else:
                    total += (run // 2) * pair_cost + (run % 2) * x
                    run = 0
            total += (run // 2) * pair_cost + (run % 2) * x

        out.append(str(total))

    print("\n".join(out))

main()
```

Each row is scanned once, and every run is priced in constant time as soon as it closes, giving linear time overall in the size of the grid.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

Reading the grid already costs O(n times m), and every cell is touched exactly once by the run scanning logic, so this solution cannot get faster than the size of the input itself.

With the sum of n times m capped at 10^5 across all test cases, this is already comfortably fast, and there is no meaningful constant factor left to trim beyond avoiding unnecessary allocations while reading each row.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for the given limits? |
|---|---|---|---|
| Try every split within each run | O(n times m) | O(m) | Yes, but more work per run than needed |
| Direct per-run formula | O(n times m) | O(m) | Yes, minimal work per run |

Both land at the same asymptotic complexity here, but the direct formula replaces a small search inside every run with one constant time calculation, which is the cleaner habit to carry into problems with larger per-run search spaces.

## Key Takeaways

## Key Takeaways

- A cell or boundary that no operation can cross splits a problem into independent pieces, solvable one at a time and summed together.
- When an operation covers a fixed number of units at a fixed price, compare its per-unit cost against the alternative before assuming it should always be used.
- A greedy choice between two competing strategies is often decided by a single upfront comparison, with no need to search across every possible mix.
- Confirm a direct formula against a small brute force search over the same local decision before trusting it as the final approach.

## Final Summary

## Final Summary

Black cells split every row into independent runs of white cells, and each run's cheapest cost depends only on its length: use as many 1x2 tiles as fit when y beats 2 times x, otherwise use 1x1 tiles throughout, with a single leftover cell always needing one 1x1 tile.

Scanning each row once, closing off runs as they end and pricing them with this direct formula, solves the whole grid in time linear in its size.

---

The habit worth keeping is spotting the hard boundary, here a black cell, that limits how far any single operation can reach, and using it to break a grid or sequence problem into independent, separately solvable pieces.

---

# Practice in the code editor

## Problem

The Theatre square has a rectangular shape of n x m meters and is about to be repaved. Let a_(i,j) be the j-th square in the i-th row of the pavement. You are given the picture of the squares:
- if a_(i,j) = *, the square is black and is already paved;
- if a_(i,j) = ., the square is white and has to be paved.

There are two options for pavement tiles:
- 1 x 1 tiles: each costs x burles and covers exactly 1 square;
- 1 x 2 tiles: each costs y burles and covers exactly 2 adjacent squares of the same row. These tiles cannot be rotated or cut into 1 x 1 tiles.

You should cover all the white squares, no two tiles may overlap and no black square may be covered by a tile. What is the smallest total price of the tiles needed to cover all the white squares?

Input format: the first line contains an integer t, the number of test cases. Each test case starts with a line containing four integers n, m, x and y, followed by n lines, each a string of m characters . or *.

Output format: for each test case print one line with the smallest total price.

## Examples

**Example 1**

```
Input:  t = 4, cases = [(1,1,10,1,["."]), (1,2,10,1,[".."]), (2,1,10,1,[".","."]), (3,3,3,7,["..*","*..",".*."])]
Output: 10
1
20
18
```

Test 1: a single white square needs a 1 x 1 tile, 10 burles. Test 2: one 1 x 2 tile covers both squares for 1 burle. Test 3: the two squares are in different rows, so two 1 x 1 tiles are needed, 20 burles. Test 4: 1 x 2 tiles cost more than two 1 x 1 tiles, so all 6 white squares are covered with 1 x 1 tiles, 6 * 3 = 18 burles.
**Example 2**

```
Input:  t = 1, cases = [(1,5,2,3,["....."])]
Output: 8
```

Two 1 x 2 tiles cost 6 and one 1 x 1 tile costs 2, for a total of 8, which is cheaper than five 1 x 1 tiles (10).

## Constraints

- `1 <= t <= 500`
- `1 <= n <= 100`
- `1 <= m <= 1000`
- `1 <= x, y <= 1000`
- `The sum of n * m over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

A 1x2 tile only ever covers two same row neighbors and can never cross a black cell, so black cells split each row into independent runs of white cells.

</details>

<details><summary>Hint 2</summary>

Only the length of a run matters for its cheapest cost, not its position.

</details>

<details><summary>Hint 3</summary>

Compare y against 2 times x once, to decide whether 1x2 tiles are ever worth using at all.

</details>

<details><summary>Hint 4</summary>

A run of odd length always needs exactly one 1x1 tile for its leftover cell, regardless of which strategy is used for the rest.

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
        int n, m, x, y;
        cin >> n >> m >> x >> y;
        vector<string> grid(n);
        for (auto &row : grid) cin >> row;
        // TODO: for each row, split into maximal runs of '.', and price
        // each run using pairCost = min(y, 2 * x) per 2 cells, plus x for
        // a leftover single cell.
        cout << 0 << "\n";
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
            int n = sc.nextInt(), m = sc.nextInt(), x = sc.nextInt(), y = sc.nextInt();
            String[] grid = new String[n];
            for (int i = 0; i < n; i++) grid[i] = sc.next();
            // TODO: for each row, split into maximal runs of '.', and price
            // each run using pairCost = Math.min(y, 2 * x) per 2 cells, plus x
            // for a leftover single cell.
            System.out.println(0);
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
        n, m, x, y = int(data[idx]), int(data[idx+1]), int(data[idx+2]), int(data[idx+3])
        idx += 4
        grid = data[idx:idx+n]
        idx += n
        # TODO: for each row, split into maximal runs of '.', and price each
        # run using pair_cost = min(y, 2 * x) per 2 cells, plus x for a
        # leftover single cell.
        out.append("0")
    print("\n".join(out))

main()

```

**javascript**

```javascript
const lines = require("fs").readFileSync("/dev/stdin", "utf8").split(/\s+/);
let idx = 0;
const t = Number(lines[idx++]);
const out = [];
for (let tc = 0; tc < t; tc++) {
  const n = Number(lines[idx++]), m = Number(lines[idx++]), x = Number(lines[idx++]), y = Number(lines[idx++]);
  const grid = [];
  for (let i = 0; i < n; i++) grid.push(lines[idx++]);
  // TODO: for each row, split into maximal runs of '.', and price each run
  // using pairCost = Math.min(y, 2 * x) per 2 cells, plus x for a leftover
  // single cell.
  out.push("0");
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
4
1 1 10 1
.
1 2 10 1
..
2 1 10 1
.
.
3 3 3 7
..*
*..
.*.
```

Expected output:

```
10
1
20
18
```

