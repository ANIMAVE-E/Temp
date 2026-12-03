# Filling the Grid

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: combinatorics, dynamic-programming, constraint-satisfaction · Category: Dynamic Programming

> Count the number of ways to fill a grid matching given row and column consecutive full cell counts, using per cell constraint checking and a power of 2 count over the free cells.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1228b-filling-the-grid  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1228b-filling-the-grid

## Problem Statement

Given a grid with h rows and w columns, every row has a value describing how many consecutive full cells it starts with from the left, and every column has a value describing how many consecutive full cells it starts with from the top. Find the number of ways to fill the grid with full and empty cells so that every row and column value is satisfied exactly, printing the answer modulo 1000000007.

![Every cell in the grid is either forced full, forced empty, or left completely free to choose, depending entirely on how its row and column requirements interact at that specific position.](../images/cf-1228b-filling-the-grid/1786309147952-358931811.png)

*Every cell in the grid is either forced full, forced empty, or left completely free to choose, depending entirely on how its row and column requirements interact at that specific position.*

| Field | Detail |
|---|---|
| Problem Summary | Count the number of valid grid fillings that exactly match every given row and column consecutive full cell count. |
| Input | The grid dimensions, followed by every row's value and every column's value. |
| Output | The count of valid grid fillings, printed modulo 1000000007. |
| Constraints | Both dimensions up to 1000, with row and column values bounded appropriately by the grid size. |
| Requirements | Every row and column value must describe the exact length of its starting run of full cells, no more and no less. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constraint propagation over the grid, determining for every cell whether it is forced full, forced empty, or entirely free, then counting valid fillings as a power of 2 raised to the number of free cells. |
| Difficulty | Advanced |
| Tags | Combinatorics, Dynamic Programming, Constraint Satisfaction |
| Interview Focus | Recognizing that each row and column value only ever directly constrains 2 specific things, which cells must be full and which single cell must be empty right after the run ends, and that checking every cell for a conflict between its row and column requirements reduces the entire counting problem to a simple power of 2. |

---

## Understand the Problem

Every row's value directly forces every cell within its starting run to be full, and if the run does not extend the entire width of the row, it also forces the single cell immediately after that run to be empty. The same logic applies independently to every column's value, forcing cells within its starting run to be full and the cell immediately after to be empty. Every single cell in the grid is therefore either forced full by its row, forced full by its column, forced empty by its row, forced empty by its column, forced consistently by both, forced inconsistently by both, or left completely unconstrained by either, and counting the number of valid grid fillings comes down to checking every cell for a conflict and counting how many cells remain genuinely free to choose.

> **A Simple Way to Picture This**
> 
> Picture painting a grid where every row and column comes with its own strict instructions about exactly how far a streak of paint should extend from its starting edge before stopping. Wherever a row's instruction and a column's instruction happen to disagree about the very same square, the entire painting becomes impossible, but wherever they agree or one of them simply has no opinion, that square either follows the agreed instruction or remains free to paint however 1 likes.

---

## Understand with Examples

### Example: a 1 by 1 grid with row value 0 and column value 1

The single row value of 0 means the only cell in this row must immediately be empty, since the starting run has length 0. The single column value of 1 means that same only cell must instead be full, since the starting run has length 1, covering the entire single row column grid. Since these 2 requirements directly contradict each other at the very same cell, no valid grid filling exists at all, matching the expected output of 0.

![A direct contradiction between a row's requirement and a column's requirement at the same cell immediately makes the entire grid impossible to fill validly.](../images/cf-1228b-filling-the-grid/1786309150036-259925526.png)

*A direct contradiction between a row's requirement and a column's requirement at the same cell immediately makes the entire grid impossible to fill validly.*

### Example: a 3 by 4 grid with specific row and column values

Working through every cell in this small grid, checking each one against both its row's requirement and its column's requirement, reveals no contradictions anywhere, and exactly 1 specific cell ends up with no requirement from either its row or its column, making it completely free to choose. Since exactly 1 cell is free, the total number of valid grid fillings is 2 raised to the power of 1, giving exactly 2, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every row's value only ever directly constrains 2 kinds of cells, forcing full status for cells within its starting run, and forcing empty status for the single cell immediately following that run, if such a cell exists within the row.  
>   
> Observation 2: the exact same logic applies independently to every column's value, constraining cells based on its own starting run length.  
>   
> Observation 3: checking every single cell in the grid against both its row's requirement and its column's requirement, whenever both happen to apply, immediately reveals whether a contradiction exists anywhere, making the entire grid impossible.  
>   
> Observation 4: every cell that ends up with no requirement from either its row or its column is completely free to be chosen full or empty independently, and the total valid filling count is simply 2 raised to the power of however many such free cells exist.

![Checking every cell against both its row and column requirements directly reveals any contradiction, while counting the truly free cells gives the final answer as a simple power of 2.](../images/cf-1228b-filling-the-grid/1786309152208-93065701.png)

*Checking every cell against both its row and column requirements directly reveals any contradiction, while counting the truly free cells gives the final answer as a simple power of 2.*

This turns the whole problem into a single pass over every cell in the grid, determining its forced status from both its row and column values, checking for contradictions, and counting free cells for the final power of 2 calculation.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try every possible way of filling the entire grid with full and empty cells, checking each complete filling against every row and column value to see whether it satisfies all of them simultaneously.

### Step by step algorithm

- Generate every possible way of assigning full or empty status to every single cell in the grid.
- For each generated grid filling, compute the actual resulting starting run length for every row.
- Similarly compute the actual resulting starting run length for every column.
- Count this filling as valid only if every computed row and column value exactly matches the given requirements, then track the total count of valid fillings found.

![Directly trying every possible complete grid filling works correctly but the number of possible fillings grows explosively with the grid's total cell count.](../images/cf-1228b-filling-the-grid/1786309153903-430656082.png)

*Directly trying every possible complete grid filling works correctly but the number of possible fillings grows explosively with the grid's total cell count.*

**python**

```python
from itertools import product

def brute_force(h, w, r, c):
    count = 0
    for filling in product([0, 1], repeat=h * w):
        grid = [filling[i * w:(i + 1) * w] for i in range(h)]
        ok = True
        for i in range(h):
            run = 0
            while run < w and grid[i][run] == 1:
                run += 1
            if run != r[i]:
                ok = False
                break
        if ok:
            for j in range(w):
                run = 0
                while run < h and grid[run][j] == 1:
                    run += 1
                if run != c[j]:
                    ok = False
                    break
        if ok:
            count += 1
    return count
```

**java**

```java
static long bruteForce(int h, int w, int[] r, int[] c) {
    // Try every possible complete grid filling, checking each one
    // against every row and column requirement directly.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int h, int w, vector<int>& r, vector<int>& c) {
    // Try every possible complete grid filling, checking each one
    // against every row and column requirement directly.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 0;
}
```

### Why the code is written this way

- Every possible complete assignment of full and empty status to the entire grid is directly generated and considered.
- Each candidate filling is checked against every single row and column requirement independently.
- The total count of fillings that satisfy every single requirement simultaneously becomes the final answer.

---

## Analyze the Brute Force

This method is correct but entirely impractical, since the number of possible complete grid fillings grows exponentially with the total number of cells, making direct enumeration completely infeasible beyond only the tiniest possible grids, far short of this problem's allowed dimensions of up to 1000 by 1000.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of h times w), entirely impractical for any real grid size.  
> Space: O(h times w) for storing each candidate grid filling.

The exhaustive generation of every possible complete filling is the clear bottleneck, and recognizing that most cells are actually directly forced by their row or column requirement, leaving only a small number of genuinely free cells, avoids this exponential explosion entirely.

---

## Optimize the Solution

Check every cell in the grid against both its row's requirement and its column's requirement, immediately reporting an impossible configuration upon any contradiction, and counting every cell left without any requirement from either side as a free choice contributing a factor of 2 to the final answer.

- For every cell, determine whether its row's value forces it to be full, forces it to be empty, or places no requirement on it at all.
- Similarly determine whether its column's value forces it to be full, forces it to be empty, or places no requirement on it.
- If both the row and column place a requirement on this cell and they disagree, immediately report that no valid filling exists.
- If neither the row nor the column places any requirement on this cell, count it as a free cell, then compute the final answer as 2 raised to the power of the total free cell count, modulo the given prime.

---

## Optimized Solution

### Dry run for a 1 by 1 grid with row value 0 and column value 1

Checking the single cell in this grid, the row's value of 0 means this cell falls exactly at the boundary right after a starting run of length 0, forcing it to be empty. The column's value of 1 means this same cell falls entirely within a starting run of length 1, forcing it to be full. Since these 2 forced statuses directly contradict each other, the configuration is immediately reported as impossible, giving an answer of exactly 0, matching the expected output.

### Why This Works

Since every row and column value only ever directly forces a specific, well defined set of cells, checking every single cell against both its row's and its column's implied requirement correctly and completely determines the true status of every forced cell in the grid, immediately catching any genuine contradiction. Every cell left without any forced status from either side is guaranteed to be entirely free, since neither its row nor its column places any constraint on it whatsoever, meaning both choices, full or empty, always remain equally valid, correctly justifying the final power of 2 calculation.

![Checking every cell against both its row and column requirements correctly determines every forced status and every genuinely free choice in the entire grid.](../images/cf-1228b-filling-the-grid/1786309155743-27081192.png)

*Checking every cell against both its row and column requirements correctly determines every forced status and every genuinely free choice in the entire grid.*

### Code walkthrough

**python**

```python
MOD = 1_000_000_007

def solve(h, w, r, c):
    free_count = 0
    for i in range(h):
        for j in range(w):
            if j < r[i]:
                row_say = 'F'
            elif j == r[i] and r[i] < w:
                row_say = 'E'
            else:
                row_say = None

            if i < c[j]:
                col_say = 'F'
            elif i == c[j] and c[j] < h:
                col_say = 'E'
            else:
                col_say = None

            if row_say is None and col_say is None:
                free_count += 1
            elif row_say is not None and col_say is not None and row_say != col_say:
                return 0

    return pow(2, free_count, MOD)
```

**java**

```java
static long solve(int h, int w, int[] r, int[] c) {
    // Check every cell against both its row and column requirement,
    // reporting 0 on any conflict, and counting free cells for the
    // final power of 2 calculation.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(int h, int w, vector<int>& r, vector<int>& c) {
    // Check every cell against both its row and column requirement,
    // reporting 0 on any conflict, and counting free cells for the
    // final power of 2 calculation.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since every cell in the grid is examined exactly once during a single pass, and computing its forced status from both its row and column values only requires a constant amount of work per cell, this approach already runs in time directly proportional to the total number of cells, matching the theoretical lower bound since every cell must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every cell's forced status is correctly determined and checked for consistency, computing 2 raised to the power of the free cell count is already the simplest possible way to arrive at the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible complete grid filling) | O(2 to the power of h times w) | O(h times w) | Correct but entirely infeasible for any real grid size. |
| Optimized (per cell constraint checking with a power of 2 count) | O(h times w) | O(1) beyond reading the input | The expected answer, cleanly reducing the problem to simple per cell constraint checking. |

---

## Key Takeaways

The core idea is that every row and column value only ever directly forces a small, well defined set of cells, and checking every cell in the grid for a contradiction between its row and column requirements, while counting the genuinely free remaining cells, reduces the entire counting problem to a simple power of 2 calculation.

### Common Mistakes

- Forgetting the special case where a row or column value equals the full dimension, meaning there is no boundary cell to force empty at all.
- Confusing which specific cell should be forced empty, the one immediately after the starting run, not any other position.
- Not correctly detecting a contradiction when a row forces a cell full while the column simultaneously forces the very same cell empty, or vice versa.
- Forgetting to apply the modulo operation when computing the final power of 2, especially for grids with a large number of free cells.

### Edge Cases

| Case | Detail |
|---|---|
| A row or column value equal to the full grid dimension | Every cell in that entire row or column is forced full, with no boundary empty cell required. |
| A row or column value of exactly 0 | The very first cell of that row or column is immediately forced empty. |
| No cells in the entire grid end up free | The final answer becomes exactly 1, since there is only 1 way to fill an entirely forced grid, provided no contradiction exists. |
| A grid where every single cell ends up genuinely free | The final answer becomes 2 raised to the power of the total cell count, modulo the given prime. |

### Interview Tips

This problem rewards recognizing that seemingly complex row and column constraints actually only ever affect a small, precisely defined set of cells each, transforming what might look like a complicated combinatorial search into a simple, direct per cell checking pass. Clearly explaining why unconstrained cells always contribute an independent factor of 2 demonstrates solid combinatorial counting reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the grid used 3 or more states per cell instead of just full and empty, think about how the free cell counting would need to multiply by that larger number of states instead of simply doubling.  
>   
> If they say can you also construct 1 valid grid filling explicitly, not just count them, think about directly assigning every forced cell its required status and choosing any consistent value for every free cell.  
>   
> If they say what if row and column values could be updated after an initial count, think about how efficiently each individual cell's status could be rechecked without needing to reprocess the entire grid from scratch.

### Interview Follow up Questions

- How would you explicitly construct 1 actual valid grid filling, not just count the total number of them?
- What if the grid allowed 3 or more possible states per cell instead of just full and empty?
- Can you explain precisely why an unconstrained cell always contributes exactly a factor of 2 to the total count?
- How would you efficiently recheck the answer if a single row or column value were updated afterward?

### Pattern Connections

- Constraint propagation problems generally, where local requirements from multiple directions must be checked for global consistency.
- Combinatorial counting through independent free choices, a common technique whenever unconstrained elements each contribute their own multiplicative factor.
- Grid based consistency checking, a recurring pattern across many problems combining row and column based requirements simultaneously.

> **Complexity Summary**
> 
> The optimized method runs in O(h times w) time for the single pass over every cell, using O(1) additional space beyond the input arrays.

---

## Final Summary

- Pattern: constraint propagation over the grid, checking every cell against both its row and column requirements, then counting free cells.
- Core Idea: every row and column value only ever directly forces a small, precisely defined set of cells.
- Time: O(h times w) for the optimized method, compared to an exponentially impractical brute force.
- Space: O(1) for the optimized method beyond the input storage.
- Most Important Observation: any cell left unconstrained by both its row and column contributes an independent factor of 2 to the final count.
- Interview Difficulty: advanced, requiring careful and complete per cell constraint checking logic.
- One line memory trick: check every cell for a row versus column conflict, count the free cells, answer is 2 to that power.

---

# Practice in the code editor

## Problem

Consider an h x w grid in which every cell is either empty or full. Define:
- r_i, the number of consecutive full cells touching the left side in the i-th row (1 <= i <= h). In particular r_i = 0 if the leftmost cell of the i-th row is empty.
- c_j, the number of consecutive full cells touching the top side in the j-th column (1 <= j <= w). In particular c_j = 0 if the topmost cell of the j-th column is empty.

In other words, the i-th row starts with exactly r_i full cells (followed by an empty cell, unless r_i = w), and the j-th column starts with exactly c_j full cells (followed by an empty cell, unless c_j = h).

You are given the values r and c. Find the number of ways to fill the grid so that all these values are satisfied. Cells not fixed by any condition may be either empty or full. If the conditions contradict each other the answer is 0. Since the answer can be very large, print it modulo 1000000007 (10^9 + 7).

Input format: The first line contains two integers h and w. The second line contains h integers r_1, ..., r_h. The third line contains w integers c_1, ..., c_w.

Output format: Print a single integer, the number of valid fillings modulo 1000000007.

## Examples

**Example 1**

```
Input:  h = 3, w = 4, r = [0,3,1], c = [0,2,3,0]
Output: 2
```

The conditions fix every cell except cell (3,4): row 3 only fixes (3,1) full and (3,2) empty, column 3 fixes (3,3) full, and column 4 only fixes (1,4) empty while row 2 fixes (2,4) empty. All fixed cells agree with each other, and the free cell can be empty or full, so there are 2 fillings.
**Example 2**

```
Input:  h = 1, w = 1, r = [0], c = [1]
Output: 0
```

r_1 = 0 says the only cell is empty, but c_1 = 1 says it is full. This is a contradiction, so there are no valid fillings.

## Constraints

- `1 <= h, w <= 10^3`
- `0 <= r_i <= w`
- `0 <= c_j <= h`

## Hints

<details><summary>Hint 1</summary>

Each row/column value forces its starting run full and (if not at the edge) the next cell empty.

</details>

<details><summary>Hint 2</summary>

Check every cell against both its row's and column's implied status for a conflict.

</details>

<details><summary>Hint 3</summary>

The answer is 2 raised to the count of cells left unconstrained by both.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const long long MOD = 1000000007;

int main() {
    int h, w;
    cin >> h >> w;
    vector<int> r(h), c(w);
    for (auto &x : r) cin >> x;
    for (auto &x : c) cin >> x;

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static final long MOD = 1000000007;
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int h = sc.nextInt(), w = sc.nextInt();
        int[] r = new int[h], c = new int[w];
        for (int i = 0; i < h; i++) r[i] = sc.nextInt();
        for (int i = 0; i < w; i++) c[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
MOD = 1_000_000_007

def main():
    h, w = map(int, input().split())
    r = list(map(int, input().split()))
    c = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const MOD = 1000000007n;
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [h, w] = lines[0].split(' ').map(Number);
const r = lines[1].split(' ').map(Number);
const c = lines[2].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 4
0 3 1
0 2 3 0
```

Expected output:

```
2
```
**Test 2**

Input:

```
1 1
0
1
```

Expected output:

```
0
```

