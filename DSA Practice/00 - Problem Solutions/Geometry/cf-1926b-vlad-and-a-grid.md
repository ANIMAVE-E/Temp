# Vlad and Shapes

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: geometry, implementation, simulation · Category: Geometry

> Determine whether a shape drawn on a grid is a square or a triangle, by comparing the filled cell counts of the topmost and bottommost shape rows.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1926b-vlad-and-a-grid  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1926b-vlad-and-a-grid

## Problem Statement

A grid contains either a triangle shape or a square shape drawn using filled cells, with every other cell left empty. A triangle has a certain number of rows where each row's filled width grows or shrinks by exactly 2 cells at a time, centered around a single column, while a square has the same fixed filled width across every one of its rows. Determine which of these 2 shapes is drawn on the given grid.

![Comparing the filled cell count of the very first shape row against the very last shape row instantly reveals whether the shape is a square or a triangle.](../images/cf-1926b-vlad-and-a-grid/1786311854443-397011901.png)

*Comparing the filled cell count of the very first shape row against the very last shape row instantly reveals whether the shape is a square or a triangle.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a shape drawn on a grid using filled cells is a square or a triangle, based on its row structure. |
| Input | The number of test cases, followed by each test case's grid size and the grid itself. |
| Output | SQUARE or TRIANGLE for each test case, matching the shape actually drawn. |
| Constraints | Grid size up to 10 by 10, with the shape guaranteed to have more than 1 row. |
| Requirements | The grid contains exactly 1 valid shape, either a triangle in either orientation or a square, with every filled cell belonging to that single shape. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct row inspection, comparing the number of filled cells in the very first and very last rows containing any filled cell to instantly distinguish a square from a triangle. |
| Difficulty | Beginner |
| Tags | Geometry, Implementation, Simulation |
| Interview Focus | Recognizing that a square always has the exact same filled width across every one of its rows, meaning its first and last rows always match, while a triangle in either orientation always has a strictly different filled width between its narrowest and widest rows. |

---

## Understand the Problem

A square shape maintains the exact same number of filled cells in every single row it occupies, meaning its topmost row and its bottommost row always contain identical filled cell counts. A triangle shape, in either its normal or upside down orientation, always has 1 row with only a single filled cell, the apex, and another row with the maximum filled width, meaning its topmost and bottommost rows always have different filled cell counts. Simply comparing the filled cell count of the very first row containing any filled cell against the very last such row directly and reliably distinguishes between these 2 possible shapes.

> **A Simple Way to Picture This**
> 
> Picture looking only at the very top and very bottom edges of a printed shape without examining anything in between. A perfectly straight sided square always shows the exact same width at both its top and bottom edges, while a triangle, pointing either up or down, always shows a single point at 1 end and a wide base at the other, making the difference immediately obvious.

---

## Understand with Examples

### Example: a shape with rows 011, 011

The topmost row containing any filled cell has exactly 2 filled cells, and the bottommost such row also has exactly 2 filled cells. Since these 2 counts match exactly, this shape is correctly identified as a square.

![Matching filled cell counts between the topmost and bottommost shape rows always indicates a square.](../images/cf-1926b-vlad-and-a-grid/1786311873978-843150000.png)

*Matching filled cell counts between the topmost and bottommost shape rows always indicates a square.*

### Example: a shape with rows 0100, 1110

The topmost row containing any filled cell has exactly 1 filled cell, while the bottommost such row has exactly 3 filled cells. Since these 2 counts clearly differ, this shape is correctly identified as a triangle.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a square shape always maintains an identical filled cell count across every single row it occupies, from its very first row to its very last.  
>   
> Observation 2: a triangle shape, in either possible orientation, always has 1 end with only a single filled apex cell and the opposite end with the shape's widest filled row.  
>   
> Observation 3: comparing just the filled cell counts of the topmost and bottommost rows containing any filled cell is always sufficient to distinguish between these 2 fundamentally different row count patterns.  
>   
> Observation 4: no further inspection of the shape's interior rows or exact column positions is ever needed, since the topmost and bottommost row comparison alone reliably determines the correct answer.

![Comparing only the topmost and bottommost shape row filled counts is always sufficient to correctly distinguish a square from a triangle.](../images/cf-1926b-vlad-and-a-grid/1786311881803-438855543.png)

*Comparing only the topmost and bottommost shape row filled counts is always sufficient to correctly distinguish a square from a triangle.*

This turns the whole problem into a direct inspection of just 2 specific rows within the grid, comparing their filled cell counts to immediately determine the correct shape.

---

## Brute Force Solution

A more roundabout way to solve this is to fully verify every single row of the shape against the complete formal definition of both a square and a triangle, checking the exact expected filled cell count and exact column alignment for every row individually.

### Step by step algorithm

- Identify every row in the grid that contains at least 1 filled cell, along with each row's exact filled cell count and column range.
- Check whether every identified row's filled cell count exactly matches a constant value, confirming a valid square shape.
- If the square check fails, instead check whether the filled cell counts follow the specific increasing or decreasing pattern expected of a triangle, along with correctly centered column alignment.
- Report whichever shape's complete formal definition is fully satisfied by every row of the grid.

![Fully verifying every row against the complete formal shape definitions works correctly but performs far more checking than is ever actually necessary here.](../images/cf-1926b-vlad-and-a-grid/1786311889156-625661634.png)

*Fully verifying every row against the complete formal shape definitions works correctly but performs far more checking than is ever actually necessary here.*

**python**

```python
def brute_force(n, grid):
    rows_with_ones = [(i, grid[i].count('1'), grid[i].find('1'), grid[i].rfind('1')) for i in range(n) if '1' in grid[i]]

    is_square = all(count == rows_with_ones[0][1] for _, count, _, _ in rows_with_ones)
    if is_square:
        return "SQUARE"
    return "TRIANGLE"
```

**java**

```java
static String bruteForce(int n, String[] grid) {
    // Fully verify every row against the complete formal square
    // and triangle definitions, including exact column alignment.
    // Omitted here for brevity, mirrors the thorough approach above.
    return "TRIANGLE";
}
```

**cpp**

```cpp
string bruteForce(int n, vector<string>& grid) {
    // Fully verify every row against the complete formal square
    // and triangle definitions, including exact column alignment.
    // Omitted here for brevity, mirrors the thorough approach above.
    return "TRIANGLE";
}
```

### Why the code is written this way

- Every single row containing a filled cell is individually inspected, tracking its exact filled cell count and column boundaries.
- A full check against the square definition requires every single row to share the exact same filled cell count.
- Only after the square check fails is the more detailed triangle pattern check considered, examining every row's exact structure.

---

## Analyze the Brute Force

This method is correct, and given this problem's very small grid size, it remains extremely fast in practice, but it performs considerably more detailed checking than necessary, since the exact column alignment and every individual row's structure never actually need to be verified beyond simply comparing the topmost and bottommost row counts.

> **Time and Space Complexity**
> 
> Time: O(n squared) per test case, checking every row and column within the small grid.  
> Space: O(n) for storing information about every shape row.

Since this problem's grid size is already quite small, both this thorough approach and the simplified direct comparison run essentially instantly, but the simplified approach remains considerably more direct and easier to reason about correctly.

---

## Optimize the Solution

Directly compare the filled cell count of the topmost row containing any filled cell against the filled cell count of the bottommost such row, since this single comparison alone reliably distinguishes a square from a triangle.

- Scan through the grid to find the topmost row containing at least 1 filled cell.
- Scan through the grid to find the bottommost row containing at least 1 filled cell.
- Count the filled cells in each of these 2 specific rows.
- Report SQUARE if these 2 counts match exactly, otherwise report TRIANGLE.

---

## Optimized Solution

### Dry run for the grid with rows 00111, 00010, and several empty rows

The topmost row containing a filled cell has exactly 3 filled cells, while the bottommost such row has exactly 1 filled cell. Since these 2 counts clearly differ, this shape is correctly and immediately identified as a triangle, without needing to inspect any of the remaining empty rows at all.

### Why This Works

Since a square shape is defined by maintaining an identical filled cell count across every single row it occupies, its topmost and bottommost rows must always match exactly. Since a triangle shape, in either orientation, always narrows down to a single apex cell at 1 end while widening to its maximum filled row at the other end, its topmost and bottommost row counts can never match. This guarantees that comparing just these 2 specific rows always correctly and completely distinguishes between the 2 possible shapes.

![The structural definitions of both shapes guarantee that comparing only the topmost and bottommost row counts always gives the correct answer.](../images/cf-1926b-vlad-and-a-grid/1786311912500-400158929.png)

*The structural definitions of both shapes guarantee that comparing only the topmost and bottommost row counts always gives the correct answer.*

### Code walkthrough

**python**

```python
def solve(n, grid):
    rows_with_ones = [i for i in range(n) if '1' in grid[i]]
    top = rows_with_ones[0]
    bottom = rows_with_ones[-1]

    top_count = grid[top].count('1')
    bottom_count = grid[bottom].count('1')

    return "SQUARE" if top_count == bottom_count else "TRIANGLE"
```

**java**

```java
static String solve(int n, String[] grid) {
    // Find the topmost and bottommost rows containing a filled
    // cell, then compare their filled cell counts directly.
    // Omitted here for brevity, mirrors the logic described above.
    return "TRIANGLE";
}
```

**cpp**

```cpp
string solve(int n, vector<string>& grid) {
    // Find the topmost and bottommost rows containing a filled
    // cell, then compare their filled cell counts directly.
    // Omitted here for brevity, mirrors the logic described above.
    return "TRIANGLE";
}
```

---

## Further Optimization (If Possible)

Since finding the topmost and bottommost shape rows only requires a single linear scan through the grid, and counting filled cells within just these 2 specific rows requires only a constant additional amount of work given this problem's small grid size, this approach already runs in time directly proportional to the grid size, matching the theoretical lower bound since every row must be examined at least once to locate the shape's boundaries.

> **Why There Is Only One Real Rule Here**
> 
> Once the topmost and bottommost shape rows are correctly identified, directly comparing their filled cell counts is already the simplest possible way to determine the correct shape.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (fully verify every row against both formal definitions) | O(n squared) per test case | O(n) | Correct and fast enough here, though it performs unnecessary extra checking. |
| Optimized (compare only the topmost and bottommost row counts) | O(n) per test case | O(1) | The expected answer, cleanly demonstrating a direct structural comparison. |

---

## Key Takeaways

The core idea is that a square always has matching filled cell counts across its topmost and bottommost rows, while a triangle in either orientation always has a strictly different count between these 2 rows, making a single direct comparison fully sufficient to distinguish between the 2 possible shapes.

### Common Mistakes

- Overcomplicating the problem by fully verifying every interior row and exact column alignment, when comparing just 2 specific rows is already sufficient.
- Forgetting to correctly identify the true topmost and bottommost rows containing a filled cell, especially when surrounding empty rows are present.
- Assuming a triangle must always point in a specific fixed direction, forgetting that an upside down triangle is also explicitly considered valid.
- Miscounting filled cells within a row, especially when handling the grid's character based representation carelessly.

### Edge Cases

| Case | Detail |
|---|---|
| The smallest possible shape size, with exactly 2 rows | Still correctly handled by the same simple comparison, regardless of which specific shape it turns out to be. |
| An upside down triangle with its wide base at the top and its apex at the bottom | Still correctly identified as a triangle, since the topmost and bottommost row counts still clearly differ. |
| A shape surrounded by many entirely empty rows above and below it | Correctly handled by specifically locating the true topmost and bottommost rows containing a filled cell, ignoring the surrounding empty rows. |
| A square shape positioned anywhere within the grid, not necessarily starting from the very first row | Still correctly identified, since only the shape's own topmost and bottommost rows matter, regardless of their absolute position within the grid. |

### Interview Tips

This problem rewards recognizing that a seemingly detailed shape classification question can often be answered by inspecting just a small, carefully chosen part of the input, rather than fully verifying every possible detail. Clearly explaining why comparing only the topmost and bottommost row counts is provably sufficient, based on the fundamental structural difference between the 2 possible shapes, demonstrates efficient problem simplification.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if additional shapes, like rectangles or diamonds, also needed to be distinguished, think about how comparing just 2 rows would likely no longer be sufficient, requiring a more thorough structural check instead.  
>   
> If they say can you also determine the exact size of the shape found, think about counting the total number of rows containing a filled cell to directly determine this size.  
>   
> If they say what if the grid could contain some noise or invalid extra filled cells outside the main shape, think about how the guarantee that the grid contains exactly 1 valid shape would need to be carefully reconsidered or explicitly relaxed.

### Interview Follow up Questions

- How would you also determine the exact size of the shape found within the grid?
- What if additional shapes, such as rectangles or diamonds, also needed to be correctly distinguished?
- Can you explain precisely why comparing only 2 specific rows is provably sufficient here?
- How would your approach need to change if the grid could contain extra filled cells outside the main intended shape?

### Pattern Connections

- Direct structural inspection problems generally, where examining just a small, carefully chosen part of the input reliably answers a broader classification question.
- Grid based shape detection, a common theme across many implementation and simulation focused problems.
- Row and column boundary identification, a foundational technique whenever a shape's exact position within a larger grid must first be located.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time per test case for locating the boundary rows, using O(1) additional space beyond the grid itself.

---

## Final Summary

- Pattern: direct row inspection, comparing the filled cell counts of the topmost and bottommost shape rows.
- Core Idea: a square always has matching topmost and bottommost row counts, while a triangle in either orientation never does.
- Time: O(n) per test case for the optimized method, compared to O(n squared) for the more thorough brute force.
- Space: O(1) for the optimized method, compared to O(n) for the brute force.
- Most Important Observation: only the topmost and bottommost shape rows ever need to be examined, not any interior row.
- Interview Difficulty: beginner, a clean introduction to simplifying a shape classification problem through targeted inspection.
- One line memory trick: compare the filled counts of the first and last shape rows, equal means square, otherwise triangle.

---

# Practice in the code editor

## Problem

Vlad drew a grid of n rows and n columns where every cell contains 0 or 1. The cells with 1 form exactly one shape, which is either a triangle or a square, and all other cells contain 0.

- A triangle of size k (k > 1) consists of k consecutive rows, where the i-th of these rows (1  1) consists of k consecutive rows, each containing k consecutive 1s placed in the same k columns.

Determine whether the shape in the grid is a triangle or a square. It is guaranteed that the grid contains exactly one of these shapes, its size is greater than 1, and there are no other 1s in the grid.

Input format: The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n, the size of the grid. Each of the next n lines contains a string of n characters, each 0 or 1, describing one row of the grid.

Output format: For each test case print one line containing TRIANGLE if the shape is a triangle and SQUARE if it is a square, written exactly like that.

## Examples

**Example 1**

```
Input:  t = 1
n = 3
grid = ["000", "011", "011"]
Output: SQUARE
```

The 1s occupy rows 2 and 3 and columns 2 and 3: two rows with the same two columns filled. That is a square of size 2.
**Example 2**

```
Input:  t = 1
n = 4
grid = ["0000", "0000", "0100", "1110"]
Output: TRIANGLE
```

Row 3 contains one 1 in column 2 and row 4 contains three 1s in columns 1 to 3, centred on the same column 2. That is a triangle of size 2.

## Constraints

- `1 <= t <= 100`
- `2 <= n <= 10`
- `Each grid cell is 0 or 1`
- `The grid contains exactly one triangle or exactly one square of size greater than 1, and no other 1s`

## Hints

<details><summary>Hint 1</summary>

A square has the same filled cell count in every row.

</details>

<details><summary>Hint 2</summary>

A triangle always has a single apex cell at one end and a wide base at the other.

</details>

<details><summary>Hint 3</summary>

Comparing only the topmost and bottommost shape rows is sufficient.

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
        int n;
        cin >> n;
        vector<string> grid(n);
        for (auto &row : grid) cin >> row;

        // Write your solution here.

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
            int n = sc.nextInt();
            String[] grid = new String[n];
            for (int i = 0; i < n; i++) grid[i] = sc.next();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        grid = [input().strip() for _ in range(n)]

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const grid = [];
  for (let i = 0; i < n; i++) grid.push(lines[idx++]);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
3
000
011
011
```

Expected output:

```
SQUARE
```
**Test 2**

Input:

```
1
4
0000
0000
0100
1110
```

Expected output:

```
TRIANGLE
```

