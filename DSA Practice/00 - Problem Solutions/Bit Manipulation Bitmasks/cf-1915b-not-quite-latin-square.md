# Not Quite Latin Square

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: bitmasks, brute-force, implementation · Category: Bit Manipulation Bitmasks

> Find the letter replaced by a question mark in a 3 by 3 Latin square, using a small bitmask to track which letters have already been seen.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1915b-not-quite-latin-square  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1915b-not-quite-latin-square

## Problem Statement

A Latin square is a 3 by 3 grid of the letters A, B, and C, where each row contains all three letters exactly once, and each column also contains all three letters exactly once. You are given such a Latin square, except one of its letters has been replaced with a question mark. Find the letter that was replaced.

![Every row and every column of a Latin square must contain A, B, and C exactly once.](../images/cf-1915b-not-quite-latin-square/1786228264998-513965072.png)

*Every row and every column of a Latin square must contain A, B, and C exactly once.*

| Field | Detail |
|---|---|
| Problem Summary | Given a 3 by 3 Latin square with one letter replaced by a question mark, find the missing letter. |
| Input | Several test cases, each a 3 by 3 grid of characters, one of which is a question mark. |
| Output | For each test case, the letter that was replaced. |
| Constraints | Every grid is guaranteed to be a valid Latin square with exactly one letter replaced. |
| Requirements | None beyond identifying the single missing letter. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Missing element detection using a small bitmask of seen values. |
| Difficulty | Beginner |
| Tags | Bitmasks, Brute Force, Implementation |
| Interview Focus | Recognizing that the row, or equivalently the column, containing the question mark already reveals exactly two of the three letters, making the missing one immediately identifiable. |

---

## Understand the Problem

Since every row of a valid Latin square must contain each of A, B, and C exactly once, the row that holds the question mark already shows two of those three letters directly. Whichever of the three letters is not among those two visible ones must be the one hidden behind the question mark.

> **A Simple Way to Picture This**
> 
> Picture three labeled boxes, one for A, one for B, and one for C, that must all be checked off exactly once in every row. Looking at the row with the blank spot, two of the three boxes are already checked off by the visible letters, and the one box still unchecked tells you exactly what belongs in the blank.

---

## Understand with Examples

### Example: row C?B

This row already shows the letters C and B. Since a valid row must contain A, B, and C exactly once each, and B and C are already present, the missing letter must be A, matching the expected answer.

![The row containing the question mark already reveals two of the three letters directly.](../images/cf-1915b-not-quite-latin-square/1786228267006-974270337.png)

*The row containing the question mark already reveals two of the three letters directly.*

### Example: row ?AB

This row already shows the letters A and B. Since a valid row must contain all three letters, the missing one must be C, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: locate the row that contains the question mark, since that row alone contains all the information needed.  
>   
> Observation 2: the two other characters in that row must be two of A, B, and C, since the row is otherwise valid.  
>   
> Observation 3: representing which letters have been seen in that row as a small set, or equivalently a bitmask with one bit per letter, makes it trivial to check which single letter from A, B, and C is still missing.  
>   
> Observation 4: since a Latin square row always contains exactly three distinct letters, finding the one letter not yet seen in that row directly and uniquely answers the question.

![Tracking which letters have appeared in the row as a small bitmask instantly reveals the one missing letter.](../images/cf-1915b-not-quite-latin-square/1786228268682-977172358.png)

*Tracking which letters have appeared in the row as a small bitmask instantly reveals the one missing letter.*

This turns the whole problem into scanning the row containing the question mark, marking which of A, B, and C have been seen, and reporting whichever one has not.

---

## Brute Force Solution

A direct way to solve this is to scan each row for the question mark, collect the two visible letters into a small set, and check each of A, B, and C to see which one is missing from that set.

### Step by step algorithm

- Scan the grid to find the row containing the question mark.
- Collect the other two characters in that row into a set of seen letters.
- Check each of A, B, and C in turn, and report the first one not found in the set of seen letters.

![Checking each of the three possible letters against the two already seen in the row finds the missing one directly.](../images/cf-1915b-not-quite-latin-square/1786228270237-981759776.png)

*Checking each of the three possible letters against the two already seen in the row finds the missing one directly.*

**python**

```python
def brute_force(grid):
    for row in grid:
        if "?" in row:
            seen = set(row) - {"?"}
            for letter in "ABC":
                if letter not in seen:
                    return letter
```

**java**

```java
static char bruteForce(String[] grid) {
    for (String row : grid) {
        if (row.contains("?")) {
            Set<Character> seen = new HashSet<>();
            for (char c : row.toCharArray()) if (c != '?') seen.add(c);
            for (char letter : new char[]{'A', 'B', 'C'}) {
                if (!seen.contains(letter)) return letter;
            }
        }
    }
    return '?';
}
```

**cpp**

```cpp
char bruteForce(vector<string>& grid) {
    for (string& row : grid) {
        if (row.find('?') != string::npos) {
            set<char> seen;
            for (char c : row) if (c != '?') seen.insert(c);
            for (char letter : {'A', 'B', 'C'}) {
                if (!seen.count(letter)) return letter;
            }
        }
    }
    return '?';
}
```

### Why the code is written this way

- Only the row containing the question mark is ever examined, since it alone holds enough information to answer the question.
- A set collects exactly which letters have already appeared, making the missing check simple.
- Checking A, B, and C in a fixed, small order guarantees the missing letter is found quickly.

---

## Analyze the Brute Force

This method is correct and already extremely fast, since the grid is a fixed 3 by 3 size and only one row ever needs to be examined. There is no meaningful performance concern here, given how small and fixed the input size is.

> **Time and Space Complexity**
> 
> Time: O(1), since the grid size is fixed at 3 by 3 regardless of the number of test cases.  
> Space: O(1) extra, for the small set of seen letters.

Even though this approach is already fast, using a bitmask instead of a general set makes the seen-letter tracking even more compact and immediate, matching the spirit of representing a tiny fixed set of possibilities with individual bits.

---

## Optimize the Solution

Represent which letters have been seen in the row using a small bitmask with one bit per letter, then find the single unset bit among the three possible letter positions.

- Assign each letter, A, B, and C, a fixed bit position, for example bit 0, bit 1, and bit 2.
- Scan the row containing the question mark, setting the corresponding bit for every letter encountered.
- Compare the resulting bitmask against the full mask representing all three letters present.
- The single bit that differs between the two masks identifies exactly which letter is missing.

---

## Optimized Solution

### Dry run for row ?AB

Scanning this row, encountering A sets bit 0, and encountering B sets bit 1, giving a bitmask of binary 011. The full mask representing all three letters present is binary 111. Comparing the two, exactly bit 2 differs, corresponding to letter C, matching the expected answer directly.

### Why This Works

Since a valid Latin square row must contain exactly one of each letter, marking which letters have been seen with a bitmask, and comparing that against the mask representing all three letters, always leaves exactly one bit differing, corresponding precisely to the missing letter. This is a natural fit for representing a small, fixed set of possibilities, since only three letters ever need tracking.

![Comparing the seen-letters bitmask against the full three-letter mask isolates the single missing letter.](../images/cf-1915b-not-quite-latin-square/1786228271765-57305325.png)

*Comparing the seen-letters bitmask against the full three-letter mask isolates the single missing letter.*

### Code walkthrough

**python**

```python
def solve(grid):
    letters = "ABC"
    for row in grid:
        if "?" in row:
            mask = 0
            for c in row:
                if c in letters:
                    mask |= 1 << letters.index(c)
            missing_bit = (mask ^ 0b111).bit_length() - 1
            return letters[missing_bit]
```

**java**

```java
static char solve(String[] grid) {
    String letters = "ABC";
    for (String row : grid) {
        if (row.contains("?")) {
            int mask = 0;
            for (char c : row.toCharArray()) {
                int idx = letters.indexOf(c);
                if (idx != -1) mask |= (1 << idx);
            }
            int missingBit = Integer.numberOfTrailingZeros(mask ^ 0b111);
            return letters.charAt(missingBit);
        }
    }
    return '?';
}
```

**cpp**

```cpp
char solve(vector<string>& grid) {
    string letters = "ABC";
    for (string& row : grid) {
        if (row.find('?') != string::npos) {
            int mask = 0;
            for (char c : row) {
                size_t idx = letters.find(c);
                if (idx != string::npos) mask |= (1 << idx);
            }
            int missingBit = __builtin_ctz(mask ^ 0b111);
            return letters[missingBit];
        }
    }
    return '?';
}
```

---

## Further Optimization (If Possible)

Since the grid is always exactly 3 by 3, and only one row ever needs scanning, this problem already runs in strictly constant time no matter how many test cases are given. There is no meaningful way to make this any faster.

> **Why There Is Only One Real Rule Here**
> 
> The fixed, tiny size of a Latin square row means the entire computation is already as fast as any algorithm could possibly be. There is nothing left to optimize.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check each letter against a seen set) | O(1) | O(1) | Correct and perfectly reasonable for this fixed-size problem. |
| Optimized (bitmask comparison) | O(1) | O(1) | A slightly more compact way to express the same idea using bit operations. |

---

## Key Takeaways

The core idea is that the row containing the question mark already reveals two of the three required letters, so tracking which letters have been seen, whether with a set or a small bitmask, immediately identifies the missing one.

### Common Mistakes

- Scanning the wrong row or forgetting to locate the row that actually contains the question mark.
- Checking the column instead of the row, which also works but requires extra care in how the grid is indexed.
- Mixing up which bit position corresponds to which letter when using the bitmask approach.
- Assuming a fixed answer pattern instead of actually checking the specific row's contents.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The question mark is in the first row | The same scanning approach applies regardless of which row it appears in. |
| The question mark is in the last column of a row | Only the row matters for this approach, not which column position holds the mark. |
| The missing letter is A | The approach correctly identifies A just as easily as B or C. |
| Very many test cases | Since each case is a fixed, tiny 3 by 3 grid, performance remains instant regardless of test case count. |

### Interview Tips

This problem is a gentle introduction to using a bitmask to track a small, fixed set of possibilities, a pattern that scales up naturally to problems with more categories or larger fixed alphabets. Explaining why only the row, and not the entire grid, needs to be examined shows a clear understanding of exactly how much information is actually necessary to answer the question.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the grid used more than three letters, think about how the bitmask approach extends naturally by simply using more bits, one per letter.  
>   
> If they say can you verify the entire grid is a valid Latin square instead of just finding the missing letter, think about checking every row and column's bitmask equals the full mask.  
>   
> If they say what if multiple letters could be missing at once, think about how the single bit difference trick would need to generalize to multiple differing bits.

### Interview Follow up Questions

- How would this approach change if the Latin square used more than three letters?
- Can you verify that an entire grid is a valid Latin square, not just find one missing letter?
- What if more than one letter had been replaced with question marks?
- How would you find the missing letter using the column instead of the row?

### Pattern Connections

- Missing element detection problems, where tracking seen values with a small bitmask instantly reveals what is absent.
- Fixed alphabet bitmask problems, where a small, known set of possibilities is naturally represented with individual bits.
- Latin square and grid validity problems, where row and column constraints provide redundant, cross checkable information.

> **Complexity Summary**
> 
> Both approaches run in O(1) time and space, since the grid size is always fixed at 3 by 3.

---

## Final Summary

- Pattern: missing element detection using a small bitmask of seen values.
- Core Idea: the row containing the question mark already reveals two of the three required letters, so the missing one can be found directly by comparing against the full set.
- Time: O(1) for both the brute force and bitmask approaches.
- Space: O(1) for both approaches.
- Most Important Observation: only the single row containing the question mark ever needs to be examined.
- Interview Difficulty: easy, a simple first example of representing a small fixed set with a bitmask.
- One line memory trick: find the row with the question mark, and the missing letter is whichever of A, B, C is not already there.

---

# Practice in the code editor

## Problem

A Latin square is a 3 by 3 grid made up of the letters A, B and C such that:
- in each row, the letters A, B and C each appear once;
- in each column, the letters A, B and C each appear once.

For example, one possible Latin square is shown below.
ABC
CAB
BCA

You are given a Latin square, but one of the letters was replaced with a question mark ?. Find the letter that was replaced.

Because every row contains each letter exactly once, the replaced letter is the one missing from the row that contains the question mark.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of three lines, each containing three characters. Every character is A, B, C or ?, and exactly one character in the grid is ?. The grid is a Latin square with one letter replaced.

Output format: For each test case print one line with a single character: the letter that was replaced by the question mark.

## Examples

**Example 1**

```
Input:  t = 3
grid 1 = ["ABC", "C?B", "BCA"]
grid 2 = ["BCA", "CA?", "ABC"]
grid 3 = ["?AB", "BCA", "ABC"]
Output: A
B
C
```

Grid 1: the row C?B is missing A, so the replaced letter is A.
Grid 2: the row CA? is missing B.
Grid 3: the row ?AB is missing C.

## Constraints

- `1 <= t <= 108`
- `Each grid is a Latin square of A, B and C with exactly one letter replaced by ?`

## Hints

<details><summary>Hint 1</summary>

Only the row containing the question mark needs to be examined.

</details>

<details><summary>Hint 2</summary>

That row already shows two of the three letters A, B, C.

</details>

<details><summary>Hint 3</summary>

Track which letters have been seen with a small bitmask, one bit per letter, and find the single missing bit.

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
        vector<string> grid(3);
        for (auto &row : grid) cin >> row;

        // Write your solution here.
        // Find the row with '?', build a bitmask of seen letters, find the missing one.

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
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            String[] grid = new String[3];
            for (int i = 0; i < 3; i++) grid[i] = sc.nextLine().trim();

            // Write your solution here.
            // Find the row with '?', build a bitmask of seen letters, find the missing one.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        grid = [input().strip() for _ in range(3)]

        # Write your solution here.
        # Find the row with '?', build a bitmask of seen letters, find the missing one.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const grid = [lines[idx++], lines[idx++], lines[idx++]];

  // Write your solution here.
  // Find the row with '?', build a bitmask of seen letters, find the missing one.
}

```

## Sample test cases

**Test 1**

Input:

```
3
ABC
C?B
BCA
BCA
CA?
ABC
?AB
BCA
ABC
```

Expected output:

```
A
B
C
```

