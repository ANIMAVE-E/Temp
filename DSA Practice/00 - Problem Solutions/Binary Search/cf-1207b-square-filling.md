# Square Filling

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: greedy, constructive-algorithms, implementation · Category: Binary Search

> Decide whether matrix A can be built by stamping 2 by 2 all-ones blocks onto an all-zero matrix, using the fact that every safe stamp can always be applied.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1207b-square-filling  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1207b-square-filling

## Problem Statement

You are given a matrix A with n rows and m columns, where every cell holds either 0 or 1. You also have a matrix B of the same size, starting entirely filled with 0. In one operation, you pick any 2 by 2 block of B and set all four of its cells to 1. Determine whether some sequence of such operations can turn B into an exact copy of A, and if so, output any valid sequence of operations, without needing to minimize how many are used.

![Each operation stamps a solid 2 by 2 block of ones onto matrix B.](../images/cf-1207b-square-filling/1786230057395-42951410.png)

*Each operation stamps a solid 2 by 2 block of ones onto matrix B.*

| Field | Detail |
|---|---|
| Problem Summary | Decide if matrix A can be built by stamping 2 by 2 all-ones blocks onto an all-zero matrix B, and output a valid sequence of stamps if so. |
| Input | Two integers n and m, followed by n rows of m integers each, the matrix A. |
| Output | -1 if impossible, otherwise the number of operations followed by the top-left coordinate of each stamp. |
| Constraints | n and m are both between 2 and 50. |
| Requirements | Every operation must set a full 2 by 2 block to 1, at most 2500 operations may be used. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy constructive grid filling. |
| Difficulty | Beginner |
| Tags | Greedy, Constructive Algorithms, Implementation |
| Interview Focus | Recognizing that a cell can only ever be stamped as part of a block where its three neighbors are also required to be 1, which pins down exactly which stamps are ever usable. |

---

## Understand the Problem

Every stamp forces four cells to become 1 at once, its own position and the three cells beside, below, and diagonally adjacent to it. Since B must end up exactly equal to A, any stamp we use must sit at a position where all four of those cells are already 1 in A, otherwise the stamp would incorrectly turn a required 0 into a 1.

> **A Simple Way to Picture This**
> 
> Picture stamping a 2 by 2 rubber square dipped in ink onto a grid. You can only safely press it down somewhere if the target picture already shows ink in all four of those exact spots. Pressing it anywhere else would leave an ink mark where the picture expects a blank space, ruining the result.

---

## Understand with Examples

### Example: 3x3 grid, 1 1 1 / 1 1 1 / 0 1 1

Checking every possible 2 by 2 top-left position, the block starting at row 1 column 1 covers four 1s, so it is safe to stamp. The block starting at row 1 column 2 also covers four 1s, safe to stamp. The block starting at row 2 column 1 covers a 0 at row 3 column 1, so it is not safe. The block starting at row 2 column 2 covers four 1s, safe to stamp. Stamping all three safe positions reproduces A exactly, so the answer is those 3 operations.

![Three safe stamps, each covering four cells that are all 1 in A, together reproduce the whole grid.](../images/cf-1207b-square-filling/1786230059408-959903179.png)

*Three safe stamps, each covering four cells that are all 1 in A, together reproduce the whole grid.*

### Example: 3x3 grid, 1 0 1 / 1 0 1 / 0 0 0

No 2 by 2 block in this grid consists of four 1s, since every block includes at least one 0 from the middle column. This means none of the four required 1 cells, at row 1 column 1 and row 1 column 3, can ever be stamped, so the answer is -1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a stamp at position (i, j) is only ever safe to use if A at (i,j), (i,j+1), (i+1,j), and (i+1,j+1) are all 1, since using it anywhere else would set an unwanted cell to 1.  
>   
> Observation 2: using more safe stamps never hurts, since every safe stamp only ever writes 1s onto cells that are already required to be 1 in A.  
>   
> Observation 3: this means the best possible matrix B we can ever build is obtained by applying every single safe stamp there is, since skipping a safe stamp can only leave B with fewer 1s, never help.  
>   
> Observation 4: after applying every safe stamp, simply compare the resulting B against A. If they match, that set of stamps is the answer. If they do not match, some 1 in A was never covered by any safe stamp, and no other choice of stamps could have covered it either, so the task is impossible.

![Using every safe stamp produces the maximum possible B, so it is the only candidate worth checking.](../images/cf-1207b-square-filling/1786230061134-236175718.png)

*Using every safe stamp produces the maximum possible B, so it is the only candidate worth checking.*

This turns the entire problem into one clean pass: find every 2 by 2 position where all four cells are 1, stamp all of them, and check whether the result matches A.

---

## Brute Force Solution

A more roundabout way to think about this is to try every possible subset of the available 2 by 2 positions, build the matrix B for each subset, and check whether any subset produces exactly A.

### Step by step algorithm

- List every possible 2 by 2 top-left position in the grid.
- For every subset of these positions, build the resulting matrix B by stamping each chosen position.
- Compare each resulting B against A, and stop at the first subset that matches exactly.
- If no subset ever matches, report -1.

![Testing every possible subset of stamp positions eventually finds a match, if one exists, but wastes enormous effort.](../images/cf-1207b-square-filling/1786230062762-414666767.png)

*Testing every possible subset of stamp positions eventually finds a match, if one exists, but wastes enormous effort.*

**python**

```python
from itertools import combinations


def brute_force(a, n, m):
    positions = [(i, j) for i in range(n - 1) for j in range(m - 1)]
    for r in range(len(positions) + 1):
        for combo in combinations(positions, r):
            b = [[0] * m for _ in range(n)]
            for (i, j) in combo:
                b[i][j] = b[i][j + 1] = b[i + 1][j] = b[i + 1][j + 1] = 1
            if b == a:
                return combo
    return None
```

**java**

```java
import java.util.*;

static List<int[]> bruteForce(int[][] a, int n, int m) {
    List<int[]> positions = new ArrayList<>();
    for (int i = 0; i < n - 1; i++)
        for (int j = 0; j < m - 1; j++)
            positions.add(new int[]{i, j});
    int total = positions.size();
    for (int mask = 0; mask < (1 << total); mask++) {
        int[][] b = new int[n][m];
        for (int k = 0; k < total; k++) {
            if ((mask & (1 << k)) != 0) {
                int i = positions.get(k)[0], j = positions.get(k)[1];
                b[i][j] = b[i][j + 1] = b[i + 1][j] = b[i + 1][j + 1] = 1;
            }
        }
        if (Arrays.deepEquals(b, a)) return positions;
    }
    return null;
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<pair<int,int>> bruteForce(vector<vector<int>>& a, int n, int m) {
    vector<pair<int,int>> positions;
    for (int i = 0; i < n - 1; i++)
        for (int j = 0; j < m - 1; j++)
            positions.push_back({i, j});
    int total = positions.size();
    for (int mask = 0; mask < (1 << total); mask++) {
        vector<vector<int>> b(n, vector<int>(m, 0));
        for (int k = 0; k < total; k++) {
            if (mask & (1 << k)) {
                auto [i, j] = positions[k];
                b[i][j] = b[i][j+1] = b[i+1][j] = b[i+1][j+1] = 1;
            }
        }
        if (b == a) return positions;
    }
    return {};
}
```

### Why the code is written this way

- Every subset of positions is tried, since in principle any combination of stamps could be the intended solution.
- Each candidate B is rebuilt from scratch and compared cell by cell against A.
- The search stops the moment a matching subset is found.

---

## Analyze the Brute Force

This method is correct, since it eventually tries every possible combination of stamps. But the number of subsets grows exponentially with the number of possible stamp positions, which is already up to about 2400 for the largest grids, making this approach hopelessly slow.

> **Time and Space Complexity**
> 
> Time: O(2 raised to the number of positions), completely infeasible for anything but tiny grids.  
> Space: O(n times m) per candidate matrix built.

The brute force wastes effort considering subsets that could never help, since any stamp placed where A is not all 1s immediately ruins that candidate. Restricting attention only to safe positions removes this waste entirely.

---

## Optimize the Solution

Since a stamp is only ever safe when all four of its target cells are 1 in A, and using every safe stamp can only help, we do not need to search subsets at all. Just scan the grid once for every safe position, and use every one you find.

- Scan every possible 2 by 2 top-left position once.
- For each position, check whether all four covered cells are 1 in A. If they are, record it as a stamp to use.
- Apply every recorded stamp to build a fresh matrix B.
- Compare B against A. If they match exactly, output the recorded stamps, otherwise output -1.

---

## Optimized Solution

### Dry run for 1 1 1 / 1 1 1 / 0 1 1

Scanning the three possible top-left positions in this grid, row 1 column 1 covers four 1s, safe. Row 1 column 2 covers four 1s, safe. Row 2 column 1 covers a 0, unsafe. Row 2 column 2 covers four 1s, safe. Stamping the three safe positions and comparing the result to A shows an exact match, so those three stamps are the answer, matching what we found earlier by hand.

### Why This Works

Every stamp that could ever appear in a correct answer must be safe, since an unsafe stamp always writes an unwanted 1 somewhere. Since using every safe stamp only ever adds required 1s and never any unwanted ones, it produces the single best possible B achievable by any combination of stamps. If even this best possible B does not match A, no other combination of stamps ever could, since any other combination only uses a subset of these same safe stamps and can therefore only produce fewer 1s.

![A single scan collects every safe stamp position, replacing the need to search through combinations.](../images/cf-1207b-square-filling/1786230064361-964995034.png)

*A single scan collects every safe stamp position, replacing the need to search through combinations.*

### Code walkthrough

**python**

```python
def solve(a, n, m):
    b = [[0] * m for _ in range(n)]
    ops = []
    for i in range(n - 1):
        for j in range(m - 1):
            if a[i][j] == 1 and a[i][j + 1] == 1 and a[i + 1][j] == 1 and a[i + 1][j + 1] == 1:
                ops.append((i + 1, j + 1))
                b[i][j] = b[i][j + 1] = b[i + 1][j] = b[i + 1][j + 1] = 1
    return ops if b == a else None
```

**java**

```java
static List<int[]> solve(int[][] a, int n, int m) {
    int[][] b = new int[n][m];
    List<int[]> ops = new ArrayList<>();
    for (int i = 0; i < n - 1; i++) {
        for (int j = 0; j < m - 1; j++) {
            if (a[i][j] == 1 && a[i][j + 1] == 1 && a[i + 1][j] == 1 && a[i + 1][j + 1] == 1) {
                ops.add(new int[]{i + 1, j + 1});
                b[i][j] = b[i][j + 1] = b[i + 1][j] = b[i + 1][j + 1] = 1;
            }
        }
    }
    return Arrays.deepEquals(b, a) ? ops : null;
}
```

**cpp**

```cpp
vector<pair<int,int>> solve(vector<vector<int>>& a, int n, int m) {
    vector<vector<int>> b(n, vector<int>(m, 0));
    vector<pair<int,int>> ops;
    for (int i = 0; i < n - 1; i++) {
        for (int j = 0; j < m - 1; j++) {
            if (a[i][j] && a[i][j+1] && a[i+1][j] && a[i+1][j+1]) {
                ops.push_back({i + 1, j + 1});
                b[i][j] = b[i][j+1] = b[i+1][j] = b[i+1][j+1] = 1;
            }
        }
    }
    if (b == a) return ops;
    return {{-1, -1}};
}
```

---

## Further Optimization (If Possible)

The optimized method already looks at each 2 by 2 position exactly once, and building and comparing B also takes time proportional to the grid size. Since the whole grid must be read at least once no matter what, this is already the fastest possible approach.

> **Why There Is Only One Real Rule Here**
> 
> The entire problem reduces to one clean rule, stamp every position where it is safe to do so, then check the result. There is nothing left to simplify further.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset) | O(2 raised to the number of positions) | O(n times m) per candidate | Correct in principle, but completely infeasible even for small grids. |
| Optimized (stamp every safe position) | O(n times m) | O(n times m) | The expected answer, one clean pass to find and apply every safe stamp. |

---

## Key Takeaways

The core idea is that a stamp is only ever safe when all four of its target cells are already 1, and using every safe stamp always produces the best possible result, turning a search over combinations into a single scan.

### Common Mistakes

- Trying to search over combinations of stamps instead of realizing every safe stamp should always be used.
- Forgetting to convert between 0-indexed scanning and the 1-indexed coordinates expected in the output.
- Checking only three of the four cells in a candidate 2 by 2 block instead of all four.
- Not rebuilding and comparing the final B against A before deciding the answer is possible.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A is entirely 0 | No stamps are needed, output 0 operations. |
| A has an isolated 1 with no matching neighbors | That 1 can never be covered, output -1. |
| A is entirely 1 | Every possible position is safe, stamp all of them. |
| Smallest grid, 2 by 2 | Only one possible stamp position exists, check it directly. |

### Interview Tips

This problem rewards recognizing the one-directional safety argument, that every safe stamp can be used without ever causing harm, which removes the need for any search or backtracking. Explaining why using the maximum possible set of stamps is always at least as good as using any smaller set is the key insight that turns this into a simple greedy scan.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if operations could also unset cells back to 0, think about how the safety argument would break, since order would then matter.  
>   
> If they say can you minimize the number of operations instead, think about whether overlapping safe stamps could be merged or reduced.  
>   
> If they say what if the stamp size were 3 by 3 instead of 2 by 2, think about how the same safety condition would extend to nine required cells instead of four.

### Interview Follow up Questions

- How would you adapt this if stamps could also be 1 by 2 or 2 by 1 dominoes instead of only 2 by 2 squares?
- Can you find the minimum number of stamps needed, rather than any valid sequence?
- What changes if B started already partially filled with some 1s instead of all 0s?
- How would you solve this if the grid were far too large to store entirely in memory at once?

### Pattern Connections

- Greedy grid stamping problems, where using every available safe operation is always optimal.
- Constructive algorithm problems, where building the answer directly is easier than searching for it.
- Any problem where a candidate operation's safety can be checked purely from local, fixed information.

> **Complexity Summary**
> 
> The optimized method runs in O(n times m) time and space, one scan to find every safe stamp and one pass to verify the result.

---

## Final Summary

- Pattern: greedy constructive grid filling.
- Core Idea: a stamp is only ever safe when all four of its target cells are already 1, and applying every safe stamp always gives the best possible result.
- Time: O(n times m) for the optimized method. O(2 raised to the number of positions) for the brute force.
- Space: O(n times m) for both methods, to store the grid and the result.
- Most Important Observation: using every safe stamp can never hurt, since it only ever adds required 1s and never any unwanted ones.
- Interview Difficulty: easy, a clear example of a one-directional greedy argument replacing an exponential search.
- One line memory trick: stamp everywhere it is safe, then check if the picture matches.

---

# Practice in the code editor

## Problem

You are given two matrices A and B. Each matrix has exactly n rows and m columns. Each element of A is either 0 or 1; each element of B is initially 0.

You may perform operations on matrix B. During each operation you choose any 2 x 2 submatrix of B and replace every element in it with 1. In other words, you choose two integers x and y such that 1 <= x < n and 1 <= y < m, and then set B_{x,y}, B_{x,y+1}, B_{x+1,y} and B_{x+1,y+1} to 1.

Your goal is to make B equal to A (every element of A equal to the corresponding element of B). Determine whether this is possible, and if it is, give a sequence of at most 2500 operations that does it. You do not have to minimize the number of operations.

Codeforces accepts any valid sequence, but this judge compares your output with one fixed answer, so print exactly this one: perform an operation at every position (x, y) whose 2 x 2 block in A consists only of ones, listed in row-major order (by x, then by y). If the resulting B is not equal to A, the answer is -1. This uses at most 49 * 49 = 2401 operations.

Input format: The first line contains two integers n and m. Each of the next n lines contains m integers (each 0 or 1); the j-th integer of the i-th line is A_{i,j}.

Output format: If it is impossible, print a single integer -1. Otherwise print the number of operations k on the first line, followed by k lines, each containing the two integers x and y of an operation.

## Examples

**Example 1**

```
Input:  n = 3, m = 3, A = [[1,1,1],[1,1,1],[0,1,1]]
Output: 3
1 1
1 2
2 2
```

The blocks with top-left corners (1,1), (1,2) and (2,2) contain only ones, while the block at (2,1) contains A_{3,1} = 0. Applying the three all-one blocks in row-major order sets exactly the cells that are 1 in A.
**Example 2**

```
Input:  n = 3, m = 3, A = [[1,0,1],[1,0,1],[0,0,0]]
Output: -1
```

Cell (1,1) is 1, but the only 2 x 2 block that covers it starts at (1,1) and would also set B_{1,2} = 1, while A_{1,2} = 0. So B can never equal A.
**Example 3**

```
Input:  n = 3, m = 2, A = [[0,0],[0,0],[0,0]]
Output: 0
```

A is all zeroes, so B already equals A and no operation is needed.

## Constraints

- `2 <= n, m <= 50`
- `Each A_{i,j} is 0 or 1`
- `0 <= k <= 2500`

## Hints

<details><summary>Hint 1</summary>

A stamp at a position is only ever safe if all four of its target cells are 1 in A.

</details>

<details><summary>Hint 2</summary>

Using every safe stamp can never hurt, since it only ever writes required 1s.

</details>

<details><summary>Hint 3</summary>

Apply every safe stamp, rebuild the resulting matrix, and compare it against A to decide the final answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<int>> a(n, vector<int>(m));
    for (auto &row : a) for (auto &x : row) cin >> x;

    // Write your solution here.
    // Stamp every 2x2 position where all four cells are 1, then verify the result.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        int[][] a = new int[n][m];
        for (int i = 0; i < n; i++) for (int j = 0; j < m; j++) a[i][j] = sc.nextInt();

        // Write your solution here.
        // Stamp every 2x2 position where all four cells are 1, then verify the result.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    a = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Stamp every 2x2 position where all four cells are 1, then verify the result.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m] = lines[idx++].split(' ').map(Number);
const a = [];
for (let i = 0; i < n; i++) a.push(lines[idx++].split(' ').map(Number));

// Write your solution here.
// Stamp every 2x2 position where all four cells are 1, then verify the result.

```

## Sample test cases

**Test 1**

Input:

```
3 3
1 1 1
1 1 1
0 1 1
```

Expected output:

```
3
1 1
1 2
2 2
```
**Test 2**

Input:

```
3 3
1 0 1
1 0 1
0 0 0
```

Expected output:

```
-1
```
**Test 3**

Input:

```
3 2
0 0
0 0
0 0
```

Expected output:

```
0
```

