# Cover in Water

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: constructive algorithms, greedy · Category: Constructive Algorithms

> Find the minimum direct water placements needed to fill every empty cell in a row, exploiting that a run of empty cells at least three long becomes a free renewable water source once its ends are seeded.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1900a-water-cells  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1900a-water-cells

## Problem Statement

A row of n cells is given, where each cell is either blocked or empty. Two actions are available: place water directly into an empty cell, or remove water from a cell that currently has it and place that water into any other empty cell anywhere in the row. Additionally, whenever an empty cell has water in both of its immediate neighbors at the same time, it automatically becomes filled with water for free. Find the minimum number of direct placements needed so that every empty cell ends up holding water.

![Water can be placed directly, moved anywhere, or gained for free whenever a cell sits directly between two water filled neighbors.](../images/cf-1900a-water-cells/1786264983169-332766298.png)

*Water can be placed directly, moved anywhere, or gained for free whenever a cell sits directly between two water filled neighbors.*

| Field | Detail |
|---|---|
| Problem Summary | Fill every empty cell of a row with water using the minimum number of direct placements, given that water can also be freely moved anywhere and automatically spreads between two water filled neighbors. |
| Input | A number of test cases, each giving n and a string of length n made of the characters . for empty and # for blocked. |
| Output | For each test case, the minimum number of direct placement actions needed. |
| Constraints | n is at most 100, and the total number of test cases is at most 100. |
| Requirements | Every empty cell must end up holding water simultaneously at the end, while blocked cells never hold water and are never a target. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive reasoning about maximal runs of empty cells, exploiting free automatic propagation as an infinite water source. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Greedy |
| Interview Focus | Recognizing that a long enough run of empty cells can act as an infinite renewable water source once its two ends are seeded, letting free water reach every other cell in the entire row through unlimited relocation. |

---

## Understand the Problem

The row breaks naturally into maximal runs of consecutive empty cells, separated by blocked cells. A cell adjacent to a blocked cell, or at the very edge of the row, can never gain water automatically, since automatic filling strictly requires both immediate neighbors to already hold water, and a blocked cell can never hold water. Such cells must always receive water through a direct placement or a relocation that traces back to one. The key subtlety is that relocating water away from a cell that gained its water automatically does not actually lose that cell's water permanently, since the automatic filling condition can trigger again immediately using the very same two neighbors, effectively creating an unlimited free source of water that can be relocated anywhere in the entire row.

> **A Simple Way to Picture This**
> 
> Picture seeding the two ends of a run at least three cells long. The single cell caught between them fills automatically. Draining that middle cell's water elsewhere does not actually cost anything, since its two neighbors are still holding water and immediately refill it again, turning that one middle cell into a bottomless well that can top up every other empty cell in the entire row for free.

---

## Understand with Examples

### Example: s = ...

Placing water directly in cells 1 and 3 leaves cell 2 sitting between two water filled neighbors, so it fills automatically. All three cells end up with water using exactly 2 direct placements, matching the expected output.

![Seeding both ends of a run of exactly three empty cells fills the single middle cell automatically.](../images/cf-1900a-water-cells/1786264985576-741547178.png)

*Seeding both ends of a run of exactly three empty cells fills the single middle cell automatically.*

### Example: s = ##....#

The single run of four empty cells spans positions 3 through 6. Placing water directly in positions 3 and 5 fills position 4 automatically, since it sits between two water filled neighbors. Then the water at position 5 is relocated to position 6, and position 5 refills automatically since positions 4 and 6 now both hold water. All four cells end up filled using exactly 2 direct placements.

### Example: s = #...#..#.#

This row has three separate runs of empty cells, of lengths 3, 2, and 1. The run of length 3 alone can be fully filled using 2 direct placements at its two ends, which also creates a free renewable water source at its single middle cell. That renewable water can then be relocated one cell at a time to fill the length 2 run and the length 1 run as well, without needing any further direct placements, since each relocation immediately regenerates the source. The total remains just 2 direct placements, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any cell directly adjacent to a blocked cell, or at the very edge of the row, can never gain water automatically, since automatic filling needs both neighbors to already hold water, and a blocked cell never holds water. Such a cell always needs water traced back to a direct placement.  
>   
> Observation 2: within a run of exactly length 1 or length 2, every cell in that run is adjacent to a blocked side, so both cells, or the one cell, must be directly filled, with no possibility of automatic filling inside that run.  
>   
> Observation 3: within a run of length 3 or more, seeding the two ends of that run creates at least one interior cell that fills automatically, and relocating that interior cell's water elsewhere does not lose it, since its two neighbors remain water filled and immediately refill it again.  
>   
> Observation 4: since relocation has no direct placement cost and can target any empty cell anywhere in the row, a single such renewable source is enough to eventually fill every other empty cell in the entire row for free, regardless of how many other separate runs exist.

![A run of length three or more, once its two ends are seeded, becomes a permanent renewable source that can top up every other empty cell in the row for free.](../images/cf-1900a-water-cells/1786264987631-989695026.png)

*A run of length three or more, once its two ends are seeded, becomes a permanent renewable source that can top up every other empty cell in the row for free.*

This turns the whole problem into checking whether any run of empty cells has length 3 or more. If one exists, the answer is always exactly 2, since a single such run can supply the entire row for free. Otherwise, since no renewable source is possible anywhere, every run of length 1 or 2 must be filled independently, using 1 or 2 direct placements respectively.

---

## Brute Force Solution

A more roundabout way to approach this is to treat every empty cell independently and assume it always needs its own direct placement, without considering whether automatic filling or renewable relocation could reduce that count.

### Step by step algorithm

- Scan through the row and identify every empty cell.
- Assume each empty cell requires its own separate direct placement, ignoring any possibility of automatic filling between two water filled neighbors.
- Sum up the total count of empty cells as the answer.

![Treating every empty cell as independently requiring its own placement ignores the free automatic filling and renewable relocation that can drastically reduce the true answer.](../images/cf-1900a-water-cells/1786264989561-455399269.png)

*Treating every empty cell as independently requiring its own placement ignores the free automatic filling and renewable relocation that can drastically reduce the true answer.*

**python**

```python
def naive(s):
    return s.count(".")
```

**java**

```java
static int naive(String s) {
    int count = 0;
    for (char c : s.toCharArray()) {
        if (c == '.') count++;
    }
    return count;
}
```

**cpp**

```cpp
int naive(string s) {
    int count = 0;
    for (char c : s) {
        if (c == '.') count++;
    }
    return count;
}
```

### Why the code is written this way

- Every character of the string is checked, and each empty cell is counted toward the total.
- No distinction is made between cells that could be filled automatically and cells that structurally require a direct placement.

---

## Analyze the Brute Force

This naive counting is correct only in the special case where no automatic filling or renewable relocation is ever possible, but it drastically overcounts whenever a run of empty cells is long enough to benefit from automatic filling, and especially whenever a run of length 3 or more exists anywhere, since that alone reduces the true answer to just 2 regardless of how many total empty cells exist.

> **Time and Space Complexity**
> 
> Time: O(n) to count the empty cells.  
> Space: O(1).

Tracing through the third example, s = #...#..#.#, this naive approach counts 6 total empty cells and reports 6, far more than the true answer of 2, since it completely ignores that the length 3 run alone can supply the entire row for free through automatic filling and unlimited relocation.

---

## Optimize the Solution

Break the row into its maximal runs of consecutive empty cells, and check whether any run has length 3 or more.

- Scan the row and identify every maximal run of consecutive empty cells, separated by blocked cells.
- If any run has length 3 or more, a single renewable source can supply the entire row, so the answer is exactly 2.
- Otherwise, since no renewable source is possible, sum up the independent cost of every run, using 1 for a run of length 1 and 2 for a run of length 2.
- If there are no empty cells at all, the answer is 0.

---

## Optimized Solution

### Dry run for s = #...#..#.#

Scanning the row identifies three runs of empty cells, with lengths 3, 2, and 1. Since the first run has length 3, which is at least 3, the answer is immediately determined to be 2, without needing to add anything for the other two runs, since the length 3 run's renewable source covers them for free. This matches the expected output exactly.

### Why This Works

A run of length 3 or more, once its two ends are seeded with exactly 2 direct placements, produces at least one interior cell that fills automatically and can be drained and refilled without limit, since its two neighbors permanently hold water and are never disturbed. Because relocation can target any empty cell anywhere in the row, this single renewable source is enough to eventually fill every other empty cell in the entire row, regardless of how many separate runs exist elsewhere or how far away they are. When no run reaches length 3, no renewable source can ever exist, so every run of length 1 or 2 must be filled independently using its own direct placements.

![Checking whether any run reaches length three determines whether the entire row can be filled using just two direct placements.](../images/cf-1900a-water-cells/1786264991352-926554978.png)

*Checking whether any run reaches length three determines whether the entire row can be filled using just two direct placements.*

### Code walkthrough

**python**

```python
def solve(s):
    n = len(s)
    runs = []
    i = 0
    while i < n:
        if s[i] == ".":
            j = i
            while j < n and s[j] == ".":
                j += 1
            runs.append(j - i)
            i = j
        else:
            i += 1
    if not runs:
        return 0
    if any(r >= 3 for r in runs):
        return 2
    return sum(1 if r == 1 else 2 for r in runs)
```

**java**

```java
static int solve(String s) {
    int n = s.length();
    List<Integer> runs = new ArrayList<>();
    int i = 0;
    while (i < n) {
        if (s.charAt(i) == '.') {
            int j = i;
            while (j < n && s.charAt(j) == '.') j++;
            runs.add(j - i);
            i = j;
        } else {
            i++;
        }
    }
    if (runs.isEmpty()) return 0;
    for (int r : runs) if (r >= 3) return 2;
    int total = 0;
    for (int r : runs) total += (r == 1) ? 1 : 2;
    return total;
}
```

**cpp**

```cpp
int solve(string s) {
    int n = s.size();
    vector<int> runs;
    int i = 0;
    while (i < n) {
        if (s[i] == '.') {
            int j = i;
            while (j < n && s[j] == '.') j++;
            runs.push_back(j - i);
            i = j;
        } else {
            i++;
        }
    }
    if (runs.empty()) return 0;
    for (int r : runs) if (r >= 3) return 2;
    int total = 0;
    for (int r : runs) total += (r == 1) ? 1 : 2;
    return total;
}
```

---

## Further Optimization (If Possible)

Since n is capped at just 100 and there are at most 100 test cases, the run scanning approach already runs in a small fraction of the time limit. There is no meaningful further optimization to pursue, since correctly identifying whether any run reaches length 3 is already the entire crux of the problem.

> **Why There Is Only One Real Rule Here**
> 
> Once the presence or absence of a length 3 or longer run is determined, the answer follows immediately, either as a flat 2 or as a direct sum over the remaining short runs.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Naive (count every empty cell) | O(n) | O(1) | Fast but badly incorrect, ignoring both automatic filling and renewable relocation entirely. |
| Optimized (run length analysis) | O(n) | O(number of runs) | The expected answer, correctly exploiting the renewable source insight. |

---

## Key Takeaways

The core idea is that a run of empty cells at least three long, once its two ends are seeded, becomes an infinite renewable water source that can be freely relocated to cover the entire row, collapsing the answer to just 2 regardless of the rest of the row, while rows without any such run require summing the independent cost of every short run directly.

### Common Mistakes

- Counting every empty cell independently, ignoring both automatic filling and the possibility of a renewable source.
- Assuming automatic filling alone, without relocation, is enough to reduce the cost, missing that relocation is what lets one run's free water reach every other separate run.
- Forgetting that a run of exactly length 2 has no interior cell at all, and can never produce a renewable source on its own.
- Forgetting to handle a row with no empty cells at all, which requires 0 placements.

### Edge Cases

| Case | Detail |
|---|---|
| No empty cells anywhere | The answer is 0, since there is nothing to fill. |
| Every run has length 1 or 2, none reaching 3 | The answer is the direct sum of 1 per length 1 run and 2 per length 2 run. |
| Exactly one very long run and nothing else | The answer is still just 2, since seeding its two ends alone fills the entire run through automatic propagation. |
| Many separate short runs alongside one run of length 3 or more | The answer remains exactly 2, since the single renewable source covers every other run for free. |

### Interview Tips

This problem rewards recognizing the surprising insight that relocating water away from an automatically filled cell does not actually cost anything, since it can regenerate instantly from its still water filled neighbors. Explaining this renewable source idea clearly, and why it lets a single seeded run supply the entire row, demonstrates strong constructive reasoning skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if relocation required the destination to be adjacent to the source, think about how the renewable source trick would then only help nearby cells, no longer supplying the entire row for free.  
>   
> If they say what if automatic filling required three water filled neighbors instead of two, think about how much longer a run would need to be before it could ever produce a renewable interior cell.  
>   
> If they say can you prove that two placements are always sufficient whenever a length three run exists, think about explaining the seed-then-drain-and-refill argument precisely.

### Interview Follow up Questions

- How would the answer change if relocation required the source and destination to be adjacent?
- Can you prove rigorously why a run of length 3 always makes 2 placements sufficient for the entire row?
- What is the minimum run length needed to create a renewable source if automatic filling instead required a gap of two empty cells between two water filled neighbors?
- How would you extend this reasoning to a two dimensional grid instead of a single row?

### Pattern Connections

- Constructive reasoning problems, where recognizing a single powerful special case collapses the entire answer to a small constant.
- Resource relocation problems, where a renewable or infinitely reusable resource fundamentally changes the cost analysis compared to a fixed, non-renewable one.
- Run length analysis problems generally, where breaking a string into maximal runs of a repeated character is the natural first step.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(number of runs) space, comfortably fast given the small cap on n.

---

## Final Summary

- Pattern: constructive reasoning about maximal runs of empty cells, exploiting free automatic propagation as an infinite water source.
- Core Idea: a run of length 3 or more, once its two ends are seeded, becomes a renewable water source that can supply the entire row for free through unlimited relocation.
- Time: O(n) for the optimized method, identical for the naive but incorrect counting approach.
- Space: O(number of runs) for the optimized method.
- Most Important Observation: draining a cell that filled automatically does not lose it, since it regenerates instantly from its still water filled neighbors.
- Interview Difficulty: hard, a genuinely tricky insight about renewable resources hidden inside a simulation style problem.
- One line memory trick: any run of length three or more means the answer is always just two.

---

# Practice in the code editor

## Problem

Filip has a row of n cells, some of which are blocked, and some are empty. He wants all empty cells to have water in them. He has two actions at his disposal:
- action 1: place water in an empty cell;
- action 2: remove water from a cell and place it in any other empty cell.

If at some moment cell i (2 <= i <= n - 1) is empty and both cells i - 1 and i + 1 contain water, then it becomes filled with water.

Find the minimum number of times he needs to perform action 1 in order to fill all empty cells with water.

Note that you do not need to minimize the use of action 2. Note also that blocked cells neither contain water nor can Filip place water in them. A cell that is filled with water counts as filled, and a cell from which water is removed by action 2 becomes empty again (and may be refilled automatically if both its neighbours hold water).

The row is given as a string s of length n, where the character . marks an empty cell and the character # marks a blocked cell.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the number of cells. The second line contains the string s of length n.

Output format: For each test case print one line with a single integer: the minimum number of times action 1 must be performed.

## Examples

**Example 1**

```
Input:  t = 5, rows = ["...", "##....#", "..#.#..", "####", "#...#..#.#"]
Output: 2
2
5
0
2
```

Row 1: place water in cells 1 and 3; cell 2 then fills by itself, so 2 placements are enough.
Row 2: place water in cells 3 and 5; cell 4 fills by itself. Moving the water from cell 4 to cell 6 empties cell 4, which immediately refills because cells 3 and 5 still hold water. So 2 placements suffice.
Row 3: no three empty cells are consecutive, so no cell can ever be filled automatically and each of the 5 empty cells needs its own placement.
Row 4: there are no empty cells, so the answer is 0.
Row 5: cells 2 to 4 form a block of three empty cells, which works as an endless water source as in row 2, so 2 placements are enough.

## Constraints

- `1 <= t <= 100`
- `1 <= n <= 100`
- `s consists only of the characters . and #`

## Hints

<details><summary>Hint 1</summary>

Break the row into maximal runs of consecutive empty cells.

</details>

<details><summary>Hint 2</summary>

A run of length 3 or more, once its ends are seeded, produces an interior cell that regenerates for free after every relocation.

</details>

<details><summary>Hint 3</summary>

If any run reaches length 3, the answer is always 2. Otherwise sum 1 per length one run and 2 per length two run.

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
        string s;
        cin >> n >> s;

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
            String s = sc.next();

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
        s = input().strip()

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
  const s = lines[idx++].trim();

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
5
3
...
7
##....#
7
..#.#..
4
####
10
#...#..#.#
```

Expected output:

```
2
2
5
0
2
```

