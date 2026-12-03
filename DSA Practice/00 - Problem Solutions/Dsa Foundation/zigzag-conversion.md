# Zigzag Conversion

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: strings, simulation · Category: Dsa Foundation

> Brute force to optimized: full grid simulation versus direct row buffers versus closed form index arithmetic.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/zigzag-conversion  
Code editor: https://algorithmxlr8.io/solve-dsa/zigzag-conversion

## 1. Problem Statement

**Problem Summary:** Given a string s and a number of rows numRows, write the characters of s in a zigzag pattern across numRows rows, moving straight down one row at a time and then diagonally back up once the bottom row is reached. Read the result row by row, left to right, and return it as a single string.

![](../images/zigzag-conversion/1784794524132-656416391.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given s and numRows, arrange the characters of s in a zigzag across numRows rows, then read the rows back top to bottom to produce the answer. |
| Input | s, a string; numRows, a positive integer. |
| Output | A single string, s rearranged into its zigzag row order. |
| Constraints | 1 <= s.length <= 1000, 1 <= numRows <= 1000, s consists of English letters, commas, and periods. |
| Requirements | This is a rearrangement problem with a single string output, there is no in place mutation of an array; the exact character order within the returned string is the entire correctness requirement. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Simulation of a perfectly periodic bouncing process, which can be tracked with per-row buffers in one pass, or reduced further to a direct closed form index formula since the bounce repeats with a fixed cycle length. |
| Difficulty | Intermediate |
| Tags | Strings, Simulation |
| Interview Focus | Recognizing that a grid is only ever used here to group characters by row, and that once the bounce is seen to repeat with a fixed period, the row-membership of every index can be computed directly instead of simulated. |

---

## 3. Understand the Problem

Given a string **s** and a number of rows **numRows**, write the characters of **s** in a zigzag pattern across **numRows** rows, moving straight down one row at a time and then diagonally back up once the bottom row is reached. Read the result row by row, left to right, and return it as a single string.

> **Analogy: A Ball Bouncing Between Two Walls**
> 
> Picture dropping the characters of the string onto a ball that bounces between the top row and the bottom row as it travels rightward: it falls straight down to the bottom, then bounces back up to the top, over and over. The final answer is simply what has landed in each row, read top row first.

![](../images/zigzag-conversion/1784663284429-102469946.png)

*Characters bounce between rows while being written in zigzag order*

---

## 4. Understand with Examples

### Example: s = "PAYPALISHIRING", numRows = 3

| Row | Characters collected in order | Row string |
|---|---|---|
| Row 0 | P (index 0), A (index 4), H (index 8), N (index 12) | PAHN |
| Row 1 | A (index 1), P (index 3), L (index 5), S (index 7), I (index 9), I (index 11), G (index 13) | APLSIIG |
| Row 2 | Y (index 2), I (index 6), R (index 10) | YIR |
| Concatenate rows top to bottom | PAHN + APLSIIG + YIR | PAHNAPLSIIGYIR |

### Example: s = "PAYPALISHIRING", numRows = 4

| Row | Characters collected in order | Row string |
|---|---|---|
| Row 0 | P (index 0), I (index 6), N (index 12) | PIN |
| Row 1 | A (index 1), L (index 5), S (index 7), I (index 11), G (index 13) | ALSIG |
| Row 2 | Y (index 2), A (index 4), H (index 8), R (index 10) | YAHR |
| Row 3 | P (index 3), I (index 9) | PI |
| Concatenate rows top to bottom | PIN + ALSIG + YAHR + PI | PINALSIGYAHRPI |

### Edge case: numRows = 1

With only one row available, every character already sits in that single row in its original order, so the zigzag pattern has no effect at all and the output equals the input unchanged.

---

## 5. How Should We Think?

Before writing any code, it is worth asking what a grid actually contributes here, and whether the bounce itself has a structure that could be described directly rather than walked step by step.

> 💡 **How Should We Think?**
> 
> Observation 1: A literal two dimensional grid mirroring the visual zigzag shape is mostly empty, since in every column except the first of each cycle, only a single row actually holds a real character.  
>   
> Observation 2: The grid's only real job is to group characters by which row they belong to, and that grouping can be tracked directly with one growable buffer per row, filled in a single left to right pass, without ever allocating the wasted empty space between rows.  
>   
> Observation 3: Testing a small example confirms that a simple current-row pointer, bouncing direction only at the very top row and the very bottom row, reproduces the exact same row placement the full grid would have produced.  
>   
> Observation 4: Since the bounce is perfectly periodic, repeating with a fixed cycle length of two times numRows minus two, exactly which original indices belong to each row can be computed directly with arithmetic, without simulating the bounce character by character at all.

That last observation, a periodic process can be described by a formula instead of walked step by step, is what turns a simulation problem into a direct index calculation.

---

## 6. Brute Force Solution

Allocate an actual two dimensional grid large enough to hold every character at its real zigzag coordinate, walk the string once while computing each character's (row, column) position and placing it in the grid, then read the grid back row by row, skipping the many empty cells that a zigzag pattern always leaves behind.

### Step by step algorithm

- Compute how many columns the grid needs so every cycle of the zigzag fits.
- Allocate a numRows by numCols grid, initially empty.
- Walk through the string once, tracking the current row and column, moving down until the bottom row and then diagonally up until the top row.
- Place each character at its computed grid position.
- Read the grid row by row, left to right, appending every non empty cell to the answer.

![](../images/zigzag-conversion/1784663286257-153406024.png)

*Brute force: place every character in a full grid, then scan it to collect the answer*

**python**

```python
def convert(s, num_rows):
    if num_rows == 1:                                      # a single row means no zigzag happens at all
        return s
    cycle = 2 * num_rows - 2                               # length of one full down then up cycle
    num_cols = (len(s) // cycle + 1) * (num_rows - 1)      # enough columns to fit every cycle plus the diagonals
    grid = [['' for _ in range(num_cols)] for _ in range(num_rows)]  # allocate the full, mostly empty grid
    row, col = 0, 0
    going_down = True
    for ch in s:
        grid[row][col] = ch                                 # place this character at its real zigzag coordinate
        if row == 0:
            going_down = True
        elif row == num_rows - 1:
            going_down = False
        if going_down:
            row += 1
        else:
            row -= 1
            col += 1
    result = []
    for r in range(num_rows):                               # read the grid back row by row
        for c in range(num_cols):
            if grid[r][c] != '':
                result.append(grid[r][c])
    return ''.join(result)


if __name__ == "__main__":
    s = "PAYPALISHIRING"
    num_rows = 3
    print(convert(s, num_rows))
```

**java**

```java
import java.util.*;

public class Main {
    String convert(String s, int numRows) {
        if (numRows == 1) return s;                              // a single row means no zigzag happens at all
        int cycle = 2 * numRows - 2;                              // length of one full down then up cycle
        int numCols = (s.length() / cycle + 1) * (numRows - 1);   // enough columns to fit every cycle plus the diagonals
        char[][] grid = new char[numRows][numCols];               // allocate the full, mostly empty grid
        int row = 0, col = 0;
        boolean goingDown = true;
        for (char ch : s.toCharArray()) {
            grid[row][col] = ch;                                    // place this character at its real zigzag coordinate
            if (row == 0) goingDown = true;
            else if (row == numRows - 1) goingDown = false;
            if (goingDown) row++;
            else { row--; col++; }
        }
        StringBuilder result = new StringBuilder();
        for (int r = 0; r < numRows; r++) {                        // read the grid back row by row
            for (int c = 0; c < numCols; c++) {
                if (grid[r][c] != '\0') result.append(grid[r][c]);
            }
        }
        return result.toString();
    }

    public static void main(String[] args) {
        String s = "PAYPALISHIRING";
        int numRows = 3;
        Main solution = new Main();
        System.out.println(solution.convert(s, numRows));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string convert(string s, int numRows) {
    if (numRows == 1) return s;                                // a single row means no zigzag happens at all
    int cycle = 2 * numRows - 2;                                // length of one full down then up cycle
    int numCols = ((int)s.size() / cycle + 1) * (numRows - 1);  // enough columns to fit every cycle plus the diagonals
    vector<vector<char>> grid(numRows, vector<char>(numCols, 0)); // allocate the full, mostly empty grid
    int row = 0, col = 0;
    bool goingDown = true;
    for (char ch : s) {
        grid[row][col] = ch;                                      // place this character at its real zigzag coordinate
        if (row == 0) goingDown = true;
        else if (row == numRows - 1) goingDown = false;
        if (goingDown) row++;
        else { row--; col++; }
    }
    string result;
    for (int r = 0; r < numRows; r++) {                          // read the grid back row by row
        for (int c = 0; c < numCols; c++) {
            if (grid[r][c] != 0) result += grid[r][c];
        }
    }
    return result;
}

int main() {
    string s = "PAYPALISHIRING";
    int numRows = 3;
    cout << convert(s, numRows) << endl;
    return 0;
}
```

### Why the code is written this way

- numCols is sized generously enough to fit every full down-then-up cycle the string could need, so no character is ever placed outside the allocated grid.
- A single boolean direction flag flips exactly at the top row and the bottom row, mirroring the physical bounce described in the analogy directly in code.
- The grid is read back in a separate, second pass, row by row, since the fill order and the required read order are different from each other.

---

## 7. Analyze the Brute Force

This is correct, since every character is placed at the exact grid coordinate the zigzag pattern actually assigns it, and reading the grid back row by row reproduces the required order.

> **Time and Space Complexity**
> 
> **Time:** O(n), where n is the length of the string, for the fill pass and the read pass.  
> **Space:** O(numRows times numCols), the full grid, which is noticeably larger than the n characters it actually needs to hold since most cells stay empty.

**Limitation:** allocating a full two dimensional grid wastes memory on cells that are never filled, and the algorithm needs two separate passes, one to fill the grid and another to read it back.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the full grid works but is wasteful: it allocates space for every column position in every row, even though a zigzag pattern only ever places one real character in most of those columns.  
>   
> What the grid is actually needed for: nothing more than grouping characters by which row they land in, in the order they are encountered.  
>   
> Can that grouping happen without the wasted grid cells: yes, one growable string buffer per row accomplishes exactly the same grouping, using only as much memory as there are characters.  
>   
> Can the fill and read steps be merged into one pass: yes, appending each character straight into its own row buffer as it is read means the buffers are already in their final, readable order the moment the pass finishes.  
>   
> The core idea: keep one buffer per row, bounce a current-row pointer between the top and bottom rows, and append each character directly into its own row's buffer as it is encountered.

The grid's only real job is to group characters by which row they belong to. That grouping can be tracked directly with one growable string buffer per row, updated in a single pass, without ever allocating the unused space between rows. As each character is read from the input, it is appended straight to its own row's buffer, and a simple current row pointer bounces between the top and bottom row exactly the way the ball analogy describes. Once the pass finishes, concatenating the row buffers in order produces the final answer directly, with no separate read step needed.

---

## 9. Optimized Solution

Keep numRows separate string buffers. Walk through the input once, appending the current character to the current row's buffer, and flip a direction flag whenever the current row hits the top or the bottom, moving the row pointer up or down accordingly. Join all row buffers together at the end.

### Dry run for s = "PAYPALISHIRING", numRows = 3

| Character | Current row before append | Direction after this row | Why |
|---|---|---|---|
| P | 0 | down | The pass starts at row 0, and hitting the top row sets the direction to move down next. |
| A | 1 | down | Row 1 is not a boundary row, so the direction stays unchanged, still moving down. |
| Y | 2 | up (bounced at bottom) | Row 2 is the bottom row, numRows minus 1, so the direction flips to move up next. |
| P | 1 | up | Row 1 again, not a boundary, direction stays up. |
| A | 0 | down (bounced at top) | Back at the top row, so the direction flips to move down again. |
| L | 1 | down | Row 1 again, not a boundary, direction stays down. |
| I | 2 | up (bounced at bottom) | The bottom row again, so the direction flips to move up once more. |

![](../images/zigzag-conversion/1784663287795-650919272.png)

*Optimized: one pass, appending straight into the current row's own buffer*

**python**

```python
def convert(s, num_rows):
    if num_rows == 1:
        return s
    rows = ['' for _ in range(num_rows)]                    # one growable buffer per row, no wasted grid cells
    cur_row = 0
    going_down = False
    for ch in s:
        rows[cur_row] += ch                                  # append straight into this row's own buffer
        if cur_row == 0 or cur_row == num_rows - 1:
            going_down = not going_down                        # bounce direction at the top or bottom row
        cur_row += 1 if going_down else -1
    return ''.join(rows)


if __name__ == "__main__":
    s = "PAYPALISHIRING"
    num_rows = 3
    print(convert(s, num_rows))
```

**java**

```java
import java.util.*;

public class Main {
    String convert(String s, int numRows) {
        if (numRows == 1) return s;
        StringBuilder[] rows = new StringBuilder[numRows];       // one growable buffer per row, no wasted grid cells
        for (int i = 0; i < numRows; i++) rows[i] = new StringBuilder();
        int curRow = 0;
        boolean goingDown = false;
        for (char ch : s.toCharArray()) {
            rows[curRow].append(ch);                                // append straight into this row's own buffer
            if (curRow == 0 || curRow == numRows - 1) goingDown = !goingDown; // bounce at the top or bottom row
            curRow += goingDown ? 1 : -1;
        }
        StringBuilder result = new StringBuilder();
        for (StringBuilder r : rows) result.append(r);
        return result.toString();
    }

    public static void main(String[] args) {
        String s = "PAYPALISHIRING";
        int numRows = 3;
        Main solution = new Main();
        System.out.println(solution.convert(s, numRows));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string convert(string s, int numRows) {
    if (numRows == 1) return s;
    vector<string> rows(numRows);                             // one growable buffer per row, no wasted grid cells
    int curRow = 0;
    bool goingDown = false;
    for (char ch : s) {
        rows[curRow] += ch;                                      // append straight into this row's own buffer
        if (curRow == 0 || curRow == numRows - 1) goingDown = !goingDown; // bounce at the top or bottom row
        curRow += goingDown ? 1 : -1;
    }
    string result;
    for (auto &r : rows) result += r;
    return result;
}

int main() {
    string s = "PAYPALISHIRING";
    int numRows = 3;
    cout << convert(s, numRows) << endl;
    return 0;
}
```

### Why This Works

This works because every character is still assigned to exactly the row the physical bounce would place it in, the direction flag only ever changes at the top row or the bottom row, matching the zigzag definition exactly, and appending straight into each row's own buffer preserves the left to right order within that row automatically, since characters are read from the input in that same left to right order.

| Case | What Happens | Result |
|---|---|---|
| The current row is the top row or the bottom row | The direction flag flips before the row pointer moves | The bounce correctly reverses at exactly the two boundary rows |
| The current row is any interior row | The direction flag stays unchanged | The pointer keeps moving the same way it was already moving, either further down or further up |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass over the string with constant work per character.  
> **Space:** O(n), only the row buffers, which together hold exactly the n input characters and nothing more.

---

## 10. Further Optimization: Direct Index Math

The row buffer approach still checks a direction flag on every single character, bouncing it between two branches each time. Since the zigzag pattern is perfectly periodic, with a fixed cycle length equal to two times numRows minus two, exactly which original indices belong to each row can be computed directly with arithmetic, without simulating the bounce character by character at all.

### Dry run for row = 1, numRows = 3, s = "PAYPALISHIRING"

| Start index (row + k times cycle) | Vertical character | Diagonal offset (start + cycle, minus two times row) | Diagonal character |
|---|---|---|---|
| 1 | A | 3 | P |
| 5 | L | 7 | S |
| 9 | I | 11 | I |
| 13 | G | 15 (out of range) | none |

**python**

```python
def convert(s, num_rows):
    if num_rows == 1:
        return s
    n = len(s)
    cycle = 2 * num_rows - 2                                # length of one full down then up cycle
    result = []
    for row in range(num_rows):
        for start in range(row, n, cycle):                   # every "vertical" character belonging to this row
            result.append(s[start])
            if 0 < row < num_rows - 1:                        # interior rows also get one "diagonal" character
                diagonal = start + cycle - 2 * row
                if diagonal < n:
                    result.append(s[diagonal])
    return ''.join(result)


if __name__ == "__main__":
    s = "PAYPALISHIRING"
    num_rows = 3
    print(convert(s, num_rows))
```

**java**

```java
import java.util.*;

public class Main {
    String convert(String s, int numRows) {
        if (numRows == 1) return s;
        int n = s.length();
        int cycle = 2 * numRows - 2;                              // length of one full down then up cycle
        StringBuilder result = new StringBuilder();
        for (int row = 0; row < numRows; row++) {
            for (int start = row; start < n; start += cycle) {     // every "vertical" character belonging to this row
                result.append(s.charAt(start));
                if (row > 0 && row < numRows - 1) {                   // interior rows also get one "diagonal" character
                    int diagonal = start + cycle - 2 * row;
                    if (diagonal < n) result.append(s.charAt(diagonal));
                }
            }
        }
        return result.toString();
    }

    public static void main(String[] args) {
        String s = "PAYPALISHIRING";
        int numRows = 3;
        Main solution = new Main();
        System.out.println(solution.convert(s, numRows));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string convert(string s, int numRows) {
    if (numRows == 1) return s;
    int n = (int)s.size();
    int cycle = 2 * numRows - 2;                               // length of one full down then up cycle
    string result;
    for (int row = 0; row < numRows; row++) {
        for (int start = row; start < n; start += cycle) {      // every "vertical" character belonging to this row
            result += s[start];
            if (row > 0 && row < numRows - 1) {                    // interior rows also get one "diagonal" character
                int diagonal = start + cycle - 2 * row;
                if (diagonal < n) result += s[diagonal];
            }
        }
    }
    return result;
}

int main() {
    string s = "PAYPALISHIRING";
    int numRows = 3;
    cout << convert(s, numRows) << endl;
    return 0;
}
```

### Code walkthrough

- For each row, every "vertical" character it collects sits at index row, row plus cycle, row plus 2 times cycle, and so on, since the down pass of every cycle visits each row exactly once at a fixed offset.
- Only interior rows, strictly between the top and bottom, also collect a "diagonal" character partway through each cycle, since the top and bottom rows are only ever touched by the vertical part of the bounce.
- The diagonal offset formula, start plus cycle minus two times row, is derived directly from the fixed cycle length and how far a given interior row sits from the top, and is skipped entirely whenever it would fall past the end of the string.

> **Time and Space Complexity**
> 
> **Time:** O(n), every index is visited exactly once across all rows, now with a direct formula instead of a per-character branch.  
> **Space:** O(n), for the resulting string.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (full grid simulation) | O(n) | O(numRows times numCols), mostly wasted | Rows top to bottom, left to right within each row | Correct, but wastes memory on cells that are never filled. |
| Optimized (per-row buffers, bounce in one pass) | O(n) | O(n), row buffers only | Rows top to bottom, left to right within each row | Good default answer, simple to reason about and easy to explain via the bouncing ball analogy. |
| Further optimized (direct index arithmetic) | O(n) | O(n), for the result | Rows top to bottom, left to right within each row | Strongest answer, shows understanding of the pattern's fixed periodic structure, no per character branching at all. |

---

## 12. Key Takeaways

This is a simulation problem where the real insight is recognizing the fixed, periodic structure of the zigzag pattern: once the cycle length is known, every character's destination row can be described directly instead of walked step by step.

### Common Mistakes

- Forgetting the numRows equals 1 edge case, which has no zigzag at all and should return the input unchanged.
- Getting the bounce condition backwards, flipping direction on the wrong row instead of exactly at the top and bottom rows.
- Mixing up the diagonal offset formula and applying it to the top or bottom row, where no diagonal character actually exists.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| numRows = 1 | The output always equals the input, unchanged. |
| numRows >= length of the string | Every character ends up in its own row. |
| A string of length 1 | Trivially returns itself regardless of numRows. |

### Interview Tips

Draw the zigzag by hand for a small example first, the row buffer idea becomes obvious once the bounce pattern is visible; mentioning the cycle length insight, two times numRows minus two, even if implementing the simpler row buffer version, shows a deeper understanding of the pattern's structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid the wasted grid space"**, think: track only per-row buffers, since that is all the grid was ever really used for.  
> If the interviewer says **"can you avoid simulating the bounce"**, think: the pattern is periodic, derive which indices belong to each row directly from the fixed cycle length.  
> If the interviewer says **"what happens with numRows equal to 1"**, think: there is no zigzag at all, return the input unchanged.

### Interview Follow-up Questions

- Why does recognizing a process as periodic let you replace simulation with a direct formula?
- How would you adapt this approach if the zigzag needed to bounce between three or more boundary levels instead of just a top and a bottom?
- Can you compute, without building the full answer, which row and position a specific original character ends up at?
- How would this problem change if characters needed to be read back column by column instead of row by row?
- How would you extend the direct index formula to work for numRows equal to 1 without a special case at the very start?

### Pattern Connections

- Any simulation problem where the underlying process turns out to be periodic, letting a fixed cycle length replace a step by step walk with direct arithmetic.
- Spiral Matrix and similar boundary-bouncing traversal problems, which share this same track-a-direction-and-flip-at-a-boundary structure.
- String rearrangement problems in general, where the real question is often just how to group characters by a destination, not how to move them one at a time.
- Excel Sheet Column Number and Reverse Integer, which reuse the general idea of finding a closed-form arithmetic relationship instead of simulating a process character by character.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(numRows times numCols) space, with wasted grid cells. Optimized: O(n) time, O(n) space, row buffers only. Further optimized: O(n) time, O(n) space, the same buffers computed via direct index arithmetic instead of a per-character direction check.

---

## 13. Final Summary

- **Pattern:** simulation of a perfectly periodic bouncing process, which can be tracked with per-row buffers in one pass, or reduced further to a direct closed form index formula since the bounce repeats with a fixed cycle length.
- **Core Idea:** a grid is only ever needed here to group characters by row, so per-row buffers filled in one pass replace it directly, and since the bounce is periodic with cycle length two times numRows minus two, every row's membership can instead be computed with a direct formula.
- **Time:** O(n) for all three versions.
- **Space:** O(numRows times numCols), mostly wasted, for the brute force; O(n) for both the row-buffer and direct-index versions.
- **Most Important Observation:** a process that bounces or repeats with a fixed period can usually be described by a direct formula instead of simulated step by step.
- **Interview Difficulty:** easy to picture with the bouncing ball analogy; deriving the direct index formula from the cycle length is what shows real understanding of the pattern's structure.
- **One line memory trick:** bounce between row 0 and row numRows minus 1, or skip the bounce entirely using the fixed cycle length, two times numRows minus two.

---

# Practice in the code editor

## Problem

The string "PAYPALISHIRING" is written in a zigzag pattern on a given number of rows, and then read line by line: "PAHNAPLSIIGYIR".

Write the code that will take a string and make this conversion given a number of rows.

The zigzag is built by placing the characters of s one by one: start in row 0 and move down one row per character until the bottom row (numRows - 1) is reached, then move up one row per character until row 0 is reached, and repeat. For numRows = 3 the characters of "PAYPALISHIRING" go to rows 0, 1, 2, 1, 0, 1, 2, 1, ... so row 0 collects P, A, H, N, row 1 collects A, P, L, S, I, I, G and row 2 collects Y, I, R. The answer is the concatenation of the rows from top to bottom, each read from left to right.

If numRows is 1, or numRows is at least the length of s, the string is unchanged.

Input format: the first line contains the string s. The second line contains the integer numRows.

Output format: print the converted string.

## Examples

**Example 1**

```
Input:  s = "PAYPALISHIRING", numRows = 3
Output: PAHNAPLSIIGYIR
```

Row 0 is PAHN, row 1 is APLSIIG and row 2 is YIR. Reading them in order gives PAHNAPLSIIGYIR.
**Example 2**

```
Input:  s = "PAYPALISHIRING", numRows = 4
Output: PINALSIGYAHRPI
```

The rows visited are 0, 1, 2, 3, 2, 1, 0, ... so row 0 is PIN, row 1 is ALSIG, row 2 is YAHR and row 3 is PI. Reading them in order gives PINALSIGYAHRPI.
**Example 3**

```
Input:  s = "ABCDE", numRows = 4
Output: ABCED
```

A, B, C and D go to rows 0 to 3, then E moves back up to row 2. The rows are A, B, CE and D, which give ABCED.

## Constraints

- `1 <= s.length <= 1000`
- `s consists of English letters (lower-case and upper-case), ',' and '.'`
- `1 <= numRows <= 1000`

## Hints

<details><summary>Hint 1</summary>

Instead of literally simulating a 2D grid, notice that each character just needs to be assigned to the correct row, in order, as you scan through the string once.

</details>

<details><summary>Hint 2</summary>

Track which row the current character belongs to, along with a direction (moving down or moving up the rows), and flip that direction whenever you hit the top row or the bottom row.

</details>

<details><summary>Hint 3</summary>

Once every character has been appended to its assigned row's own string, the answer is simply all of those row strings concatenated together, top row first.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    int numRows;
    cin >> s >> numRows;

    // Write your solution here.
    // Print s written in a zigzag pattern across numRows rows, then read
    // back row by row.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();
        int numRows = sc.nextInt();

        // Write your solution here.
        // Print s written in a zigzag pattern across numRows rows, then read
        // back row by row.
    }
}

```

**python**

```python
def main():
    s = input().strip()
    num_rows = int(input())

    # Write your solution here.
    # Print s written in a zigzag pattern across num_rows rows, then read
    # back row by row.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const numRows = parseInt(data[1]);

// Write your solution here.
// Print s written in a zigzag pattern across numRows rows, then read
// back row by row.

```

## Sample test cases

**Test 1**

Input:

```
PAYPALISHIRING
3
```

Expected output:

```
PAHNAPLSIIGYIR
```
**Test 2**

Input:

```
PAYPALISHIRING
4
```

Expected output:

```
PINALSIGYAHRPI
```
**Test 3**

Input:

```
A
1
```

Expected output:

```
A
```

