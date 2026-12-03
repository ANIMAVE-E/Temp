# Anti-Sudoku

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: two-pointers, constructive-algorithms, implementation · Category: Two Pointers And Prefix Sum

> Change at most 9 cells of a valid sudoku so every row, column, and block gets a repeated digit, by exploiting the guaranteed single occurrence of each digit and replacing every 2 with a 1.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1335d-anti-sudoku  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1335d-anti-sudoku

## Problem Statement

Given a valid 9 by 9 sudoku solution, where every row, every column, and every 3 by 3 block already contains each digit from 1 to 9 exactly once, change at most 9 cells so that the resulting grid instead has at least 1 repeated digit in every single row, every single column, and every single 3 by 3 block simultaneously. Every cell's new value must still be a digit from 1 to 9.

![Turning a valid sudoku into a grid where every row, column, and block contains a repeated digit, using at most 9 cell changes, is the goal here.](../images/cf-1335d-anti-sudoku/1786442915576-404383727.png)

*Turning a valid sudoku into a grid where every row, column, and block contains a repeated digit, using at most 9 cell changes, is the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | Change at most 9 cells of a valid sudoku so every row, column, and 3 by 3 block ends up with a repeated digit. |
| Input | A valid 9 by 9 sudoku solution grid. |
| Output | A modified grid satisfying the repeated digit requirement in every row, column, and block. |
| Constraints | The number of changed cells must not exceed 9, and every cell's value must remain a valid digit from 1 to 9. |
| Requirements | The repeated digit requirement must hold for every single row, every single column, and every single block, all at once. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Exploiting a guaranteed structural property, recognizing that a valid sudoku already guarantees exactly 1 occurrence of any given digit in every row, column, and block simultaneously, letting a single global substitution satisfy every requirement at once. |
| Difficulty | Beginner |
| Tags | Two Pointers, Constructive Algorithms, Implementation |
| Interview Focus | Recognizing that a strong existing guarantee, here the sudoku property itself, can sometimes be exploited directly with a remarkably simple global operation, rather than reasoning about rows, columns, and blocks separately. |

---

## Understand the Problem

Since the input grid is guaranteed to already be a valid sudoku, every row, every column, and every 3 by 3 block is guaranteed to contain exactly 1 copy of the digit 1, and exactly 1 copy of the digit 2, simultaneously and everywhere. This shared guarantee across every row, column, and block at once is exactly what makes a single, uniform change applicable everywhere in the grid capable of satisfying every 1 of the required conditions together.

> **A Simple Way to Picture This**
> 
> Picture every row, column, and block already secretly holding a matched pair of digits, 1 of value 1 and 1 of value 2, waiting to become identical twins the moment 1 of them changes to match the other.

---

## Understand with Examples

### Example: a single row from a valid sudoku

Any single row from a valid sudoku contains every digit from 1 to 9 exactly once, meaning it holds exactly 1 cell equal to 1 and exactly 1 cell equal to 2, somewhere among its 9 positions. Overwriting whichever cell holds the 2 with a 1 instead immediately creates 2 matching 1s within that same row.

![Every row, column, and block of a valid sudoku already contains exactly 1 occurrence of the digit 1 and exactly 1 occurrence of the digit 2, guaranteed simultaneously.](../images/cf-1335d-anti-sudoku/1786442918109-127684123.png)

*Every row, column, and block of a valid sudoku already contains exactly 1 occurrence of the digit 1 and exactly 1 occurrence of the digit 2, guaranteed simultaneously.*

### Example: why 1 substitution rule covers everything at once

Since this exact same guarantee, exactly 1 occurrence of digit 1 and exactly 1 occurrence of digit 2, holds independently for every row, every column, and every block throughout the entire grid, applying the very same substitution rule everywhere automatically satisfies the repeated digit requirement in all of them together, without ever needing to treat rows, columns, or blocks differently.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a valid sudoku guarantees that every row, column, and block contains each digit from 1 to 9 exactly once.  
>   
> Observation 2: this means every row, column, and block contains exactly 1 cell equal to the digit 1, and exactly 1 cell equal to the digit 2.  
>   
> Observation 3: changing any 1 cell holding the digit 2 into the digit 1 creates a duplicate 1 within that cell's own row, column, and block all at once.  
>   
> Observation 4: applying this same substitution rule to every cell holding a 2 anywhere in the grid guarantees this duplication happens simultaneously in every row, every column, and every block.  
>   
> Observation 5: since exactly 1 cell per row holds the digit 2 in a valid sudoku, the total number of cells changed across the whole grid never exceeds 9.

![Applying the same substitution rule everywhere in the grid, replacing every 2 with a 1, satisfies every row, column, and block's requirement simultaneously.](../images/cf-1335d-anti-sudoku/1786442920466-158399372.png)

*Applying the same substitution rule everywhere in the grid, replacing every 2 with a 1, satisfies every row, column, and block's requirement simultaneously.*

This turns the problem into 1 scan through the grid, applying a single, uniform substitution rule.

---

## Brute Force Solution

A brute force approach might search separately for a valid pair of cells to duplicate within every individual row, every individual column, and every individual block, carefully coordinating these choices so that no single change accidentally conflicts with the requirements elsewhere in the grid.

### Step by step algorithm

- For each row, find 2 distinct cells and identify a shared value that could make them equal.
- For each column, separately find 2 distinct cells that could be made equal.
- For each block, separately find 2 distinct cells that could be made equal.
- Carefully coordinate these choices across rows, columns, and blocks to avoid exceeding the total allowed number of changed cells.
- Apply the coordinated set of changes and verify that every requirement is satisfied together.

![Coordinating separate choices for every row, column, and block individually repeats reasoning that a single global substitution rule would avoid entirely.](../images/cf-1335d-anti-sudoku/1786442922185-394227460.png)

*Coordinating separate choices for every row, column, and block individually repeats reasoning that a single global substitution rule would avoid entirely.*

**python**

```python
def brute_force(grid):
    # Attempt to separately find and coordinate a duplicate pair
    # for every row, column, and block, carefully avoiding
    # exceeding the total allowed number of changes.
    # Omitted here for brevity, since coordinating this directly
    # is far more complex than the situation actually requires.
    return grid
```

**java**

```java
static char[][] bruteForce(char[][] grid) {
    // Attempt to separately coordinate a duplicate pair for
    // every row, column, and block, far more bookkeeping than
    // the situation actually requires.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return grid;
}
```

**cpp**

```cpp
vector<string> bruteForce(vector<string>& grid) {
    // Attempt to separately coordinate a duplicate pair for
    // every row, column, and block, far more bookkeeping than
    // the situation actually requires.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return grid;
}
```

### Why the code is written this way

- Every row, column, and block is reasoned about separately, matching the problem's requirements individually.
- Coordinating changes across all 3 dimensions at once avoids exceeding the allowed change budget.
- This approach could work in principle, but requires significant careful bookkeeping to avoid conflicts, work that a single uniform substitution rule sidesteps entirely.

---

## Analyze the Brute Force

Coordinating separate choices across every row, every column, and every block means carefully tracking how each individual change affects multiple requirements at once, which becomes unnecessarily complex, especially since the sudoku property itself already guarantees a shared structural pattern, exactly 1 occurrence of any chosen digit everywhere at once, that a single global rule can exploit directly.

> **Time and Space Complexity**
> 
> Time: proportional to the grid size, but with substantial coordination overhead in the reasoning itself.  
> Space: O(grid size), for tracking the modified grid.

This motivates recognizing the shared structural guarantee and exploiting it with a single, uniform substitution instead.

---

## Optimize the Solution

Scan through the entire grid once, and replace every cell holding the digit 2 with the digit 1. Since a valid sudoku guarantees exactly 1 occurrence of each digit in every row, column, and block, this single substitution creates a duplicate 1 everywhere at once.

![Scanning the grid once and replacing every 2 with a 1 replaces coordinating separate changes for every row, column, and block individually.](../images/cf-1335d-anti-sudoku/1786442923922-969657557.png)

*Scanning the grid once and replacing every 2 with a 1 replaces coordinating separate changes for every row, column, and block individually.*

- Read the entire 9 by 9 grid.
- Scan through every cell in the grid, 1 at a time.
- Whenever a cell's value is the digit 2, change it to the digit 1.
- Leave every other cell completely unchanged.
- Output the resulting grid as the final answer.

---

## Optimized Solution

### Dry run for a small portion of a valid sudoku

Within any given row of a valid sudoku, the digit 2 appears in exactly 1 position, and the digit 1 appears in exactly 1 other position. Replacing the cell holding 2 with 1 leaves that row holding 2 copies of the digit 1, satisfying the row's own requirement, while the exact same substitution, applied wherever else a 2 happens to sit in that column and that block, satisfies their requirements too.

### Why This Works

Since a valid sudoku guarantees that every row, every column, and every block contains each digit from 1 to 9 exactly once, every 1 of them independently contains exactly 1 cell holding the digit 1 and exactly 1 cell holding the digit 2, so replacing every occurrence of the digit 2 in the entire grid with the digit 1 simultaneously creates a matching pair of 1s within every row, every column, and every block, exactly satisfying the requirement everywhere at once, using exactly 1 changed cell per row, and therefore never more than 9 changed cells across the whole grid.

### Code walkthrough

**python**

```python
def solve(grid):
    new_grid = []
    for row in grid:
        new_row = row.replace('2', '1')
        new_grid.append(new_row)
    return new_grid
```

**java**

```java
static char[][] solve(char[][] grid) {
    for (int i = 0; i < grid.length; i++) {
        for (int j = 0; j < grid[i].length; j++) {
            if (grid[i][j] == '2') {
                grid[i][j] = '1';
            }
        }
    }
    return grid;
}
```

**cpp**

```cpp
vector<string> solve(vector<string> grid) {
    for (auto& row : grid) {
        for (char& c : row) {
            if (c == '2') c = '1';
        }
    }
    return grid;
}
```

---

## Further Optimization (If Possible)

Since the entire grid only ever needs to be scanned once, with a constant amount of work performed at each cell, this approach already runs as fast as physically reading the input allows, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every cell must be examined at least once to determine whether it holds the digit needing replacement, so no approach can skip fewer than 1 full pass over the grid.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (coordinate every row, column, block separately) | Proportional to grid size, with significant coordination overhead | O(grid size) | Workable in principle, but far more complex than necessary. |
| Global substitution of 2 with 1 | O(grid size) | O(grid size), for the modified grid | The expected and correct approach, exploiting the sudoku property directly. |

---

## Key Takeaways

The core idea is that a strong existing structural guarantee, here every row, column, and block containing each digit exactly once, can sometimes be exploited directly with a remarkably simple global operation, entirely avoiding the need to reason about separate structures individually.

### Common Mistakes

- Overcomplicating the solution by trying to coordinate separate changes for rows, columns, and blocks individually, instead of recognizing the shared global pattern.
- Choosing a substitution rule that only guarantees duplicates in rows, forgetting to verify it also works for columns and blocks simultaneously.
- Forgetting that the input is guaranteed to already be a valid sudoku, and unnecessarily validating this guarantee before applying the substitution.
- Changing more than 1 digit value throughout the grid, when a single consistent substitution rule already suffices.

### Edge Cases

| Case | Detail |
|---|---|
| The digit 2 appearing in the very corner of a block | Correctly handled, since the substitution rule applies identically regardless of a cell's position. |
| Multiple test cases sharing the same digit substitution rule | Correctly handled, since the rule itself is entirely independent of any specific grid's layout. |
| A grid where 1 and 2 happen to sit close together already | Correctly handled, since the substitution still creates a valid duplicate regardless of their original positions. |
| The exact change count reaching precisely 9 | Correctly handled, since exactly 1 cell per row holds the digit 2 in any valid sudoku, keeping the total always at most 9. |

### Interview Tips

This problem rewards recognizing that a given guarantee, here the sudoku property itself, might already contain the key to a remarkably simple solution, rather than assuming a complex construction is required. Clearly explaining why every row, column, and block simultaneously guarantees exactly 1 occurrence of any chosen digit demonstrates a strong grasp of exploiting given structure directly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the grid size were different, not a standard 9 by 9 sudoku, think about how the same substitution idea would still work as long as the grid's own structural guarantees hold analogously.  
>   
> If they say what if you needed to use the smallest possible number of changes, not just stay within a fixed budget, think about whether this specific substitution rule is already provably minimal.  
>   
> If they say can you verify your output is correct before submitting it, think about how directly checking every row, column, and block for a duplicate would confirm it.

### Interview Follow up Questions

- How would this approach generalize to a differently sized sudoku variant, if the grid dimensions changed?
- How would you prove that this substitution rule always changes at most 9 cells for any valid input?
- What would change if you needed to guarantee the minimum possible number of changed cells, not just stay within a fixed budget?
- How would you write a checker to verify that a given grid truly satisfies the anti-sudoku requirement?

### Pattern Connections

- Exploiting a guaranteed structural property, a recurring technique whenever a problem's input carries a strong existing invariant that can be leveraged directly.
- Global substitution rules, a widely applicable strategy whenever the very same simple operation, applied uniformly, satisfies many separate requirements at once.
- Constructive problem solving through insight rather than search, a common theme whenever a problem's difficulty lies in spotting the right idea rather than implementing something complex.

> **Complexity Summary**
> 
> The global substitution of 2 with 1 approach runs in O(grid size) time, using O(grid size) space for the modified grid.

---

## Final Summary

- Pattern: exploiting a guaranteed structural property with a single global substitution.
- Core Idea: a valid sudoku guarantees exactly 1 occurrence of the digit 1 and exactly 1 occurrence of the digit 2 in every row, column, and block simultaneously.
- Time: O(grid size), from 1 scan through the entire grid.
- Space: O(grid size), for the modified grid.
- Most Important Observation: this guarantee holds independently and identically across every row, column, and block at once.
- Interview Difficulty: beginner, a clean introduction to exploiting given structural guarantees directly.
- One line memory trick: replace every 2 in the grid with a 1.

---

# Practice in the code editor

## Problem

You are given a correct solution of a sudoku puzzle: a 9 x 9 field where every row, every column and every 3 x 3 block contains each digit from 1 to 9 exactly once. The blocks are the nine non-overlapping 3 x 3 squares the field is split into.

You want to change at most 9 elements of this field (each element must stay a digit from 1 to 9) so that it becomes an anti-sudoku. An anti-sudoku is a 9 x 9 field in which:
- every row contains at least two equal elements;
- every column contains at least two equal elements;
- every 3 x 3 block contains at least two equal elements.

Codeforces accepts any valid anti-sudoku. This judge expects one fixed answer: replace every digit 2 in the field with the digit 1 and leave all other cells unchanged. In a correct sudoku every row, column and block contains exactly one 2 and exactly one 1, so this makes exactly 9 changes and afterwards every row, column and block contains the digit 1 twice.

Input format: the input contains exactly one field: 9 lines, each a string of 9 digits from 1 to 9 without spaces. The field is a correct sudoku solution.

Output format: print the changed field as 9 lines of 9 digits each.

## Examples

**Example 1**

```
Input:  field = ["534678912","672195348","198342567","859761423","426853791","713924856","961537284","287419635","345286179"]
Output: 534678911
671195348
198341567
859761413
416853791
713914856
961537184
187419635
345186179
```

Each row has exactly one 2, which becomes 1: for example 534678912 becomes 534678911 and 672195348 becomes 671195348. After the 9 changes every row, column and block contains two 1s.

## Constraints

- `The input field is a correct sudoku solution`
- `Each cell contains a digit from 1 to 9`
- `At most 9 cells may be changed`

## Hints

<details><summary>Hint 1</summary>

A valid sudoku has exactly 1 occurrence of digit 1 and exactly 1 occurrence of digit 2 in every row, column, and block.

</details>

<details><summary>Hint 2</summary>

Replacing every 2 with a 1 creates a duplicate 1 everywhere at once.

</details>

<details><summary>Hint 3</summary>

This never changes more than 1 cell per row, so the total stays at most 9.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    vector<string> grid(9);
    for (auto &row : grid) cin >> row;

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
        String[] grid = new String[9];
        for (int i = 0; i < 9; i++) grid[i] = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    grid = [input().strip() for _ in range(9)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const grid = lines.slice(0, 9);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
534678912
672195348
198342567
859761423
426853791
713924856
961537284
287419635
345286179
```

Expected output:

```
534678911
671195348
198341567
859761413
416853791
713914856
961537184
187419635
345186179
```

