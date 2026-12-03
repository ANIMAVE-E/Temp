# Snow Walking Robot

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: sorting, greedy, simulation · Category: Sorting And Searching

> Choose and reorder a subset of left, right, up, and down moves so a robot returns to the origin without repeating any other cell, using as many moves as possible, by tracing a rectangle outline from matched direction pairs.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1272b-snow-walking-robot  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1272b-snow-walking-robot

## Problem Statement

A robot starts at the origin of an infinite grid and is given a sequence of moves, each 1 of left, right, up, or down. Some moves may be removed, and the remaining moves may be freely reordered, to produce a path that starts and ends at the origin, never visits any other cell more than once, and is as long as possible. Find such a path.

![Choosing and reordering a subset of the given moves so the robot traces a path back to the origin without ever repeating a cell along the way.](../images/cf-1272b-snow-walking-robot/1786388759497-180039246.png)

*Choosing and reordering a subset of the given moves so the robot traces a path back to the origin without ever repeating a cell along the way.*

| Field | Detail |
|---|---|
| Problem Summary | Choose and reorder a subset of the given moves so the robot returns to the origin without repeating any other cell, using as many moves as possible. |
| Input | The sequence of left, right, up, and down moves. |
| Output | The longest valid reordered subsequence of moves achieving this. |
| Constraints | The number of moves stays large enough that trying every possible subset and ordering directly is far too slow. |
| Requirements | The path must start and end at the origin, and every other cell visited along the way must be visited at most once. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Rectangle perimeter tracing, recognizing that returning to the origin without repeating cells is only ever cleanly achievable by tracing the outline of a rectangle, using matched pairs of opposite direction moves together. |
| Difficulty | Beginner |
| Tags | Sorting, Greedy, Simulation |
| Interview Focus | Recognizing that returning to the origin requires equal counts of left and right moves and equal counts of up and down moves, and that combining both direction pairs into a rectangle avoids ever retracing the same cell, while using only 1 pair alone cannot. |

---

## Understand the Problem

For the robot to return to the origin, the number of left moves used must equal the number of right moves used, and the number of up moves used must equal the number of down moves used. If both a horizontal pair and a vertical pair are available, arranging the moves to trace the outline of a rectangle, going right, then up, then left, then down, visits every cell along that rectangle's edge exactly once before returning home. If only 1 of the 2 pairs is available, any attempt to use more than a single trip out and back in that 1 direction forces the robot to retrace the exact same straight line, immediately repeating a cell.

> **A Simple Way to Picture This**
> 
> Picture drawing the outline of a rectangle with a pen without ever lifting it or crossing over a line already drawn, which works perfectly as long as the rectangle has both a width and a height, but collapses to a single back and forth stroke if 1 of those is missing.

---

## Understand with Examples

### Example: moves include 3 right and 2 up available as matching pairs

Using all 3 right moves, followed by both up moves, followed by all 3 left moves, followed by both down moves, traces the complete outline of a rectangle 3 wide and 2 tall, visiting every distinct cell along that outline exactly once and returning to the origin at the very end.

![Tracing right, then up, then left, then down completes a full rectangle outline, using every available move in both matched pairs.](../images/cf-1272b-snow-walking-robot/1786388762118-836296680.png)

*Tracing right, then up, then left, then down completes a full rectangle outline, using every available move in both matched pairs.*

### Example: moves include only left and right moves, no up or down moves available

Without any vertical moves to form a rectangle, using more than 1 right move followed by more than 1 left move would retrace the same straight line back through already visited cells. The best achievable path uses just 1 right move followed by 1 left move, a valid path of length 2 that returns to the origin without repeating any other cell.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: returning to the origin requires exactly matching counts of left with right moves, and exactly matching counts of up with down moves.  
>   
> Observation 2: the number of usable left and right moves together is limited by whichever of the 2 is smaller, and the same holds for up and down.  
>   
> Observation 3: when both a horizontal pair and a vertical pair are available, arranging them as a rectangle outline avoids ever repeating a cell.  
>   
> Observation 4: when only 1 of the 2 pairs is available, using more than a single instance of that pair always forces a repeated cell, since there is no perpendicular direction to avoid retracing.  
>   
> Observation 5: this means the best achievable path is either a full rectangle outline, or, if only 1 direction pair exists, just that single pair, or nothing at all if no matching pair exists in either direction.

![Combining a horizontal pair with a vertical pair into a rectangle is what allows using every available matched move without ever repeating a cell.](../images/cf-1272b-snow-walking-robot/1786388764565-19189504.png)

*Combining a horizontal pair with a vertical pair into a rectangle is what allows using every available matched move without ever repeating a cell.*

This turns the problem into counting matched move pairs in each direction, then constructing either a rectangle or a minimal fallback path directly.

---

## Brute Force Solution

A brute force approach might try every possible subset of the given moves, and for each subset, try every possible reordering, checking whether the resulting path returns to the origin without repeating any other cell.

### Step by step algorithm

- Try every possible subset of the given sequence of moves.
- For each subset, try every possible ordering of those moves.
- Simulate the robot's path for that ordering, tracking every cell visited.
- Check whether the path returns to the origin without repeating any other cell.
- Track the longest valid path found across every subset and ordering tried.

![Trying every possible subset and reordering of the moves directly repeats far more work than reasoning about matched direction pairs.](../images/cf-1272b-snow-walking-robot/1786388766281-240863042.png)

*Trying every possible subset and reordering of the moves directly repeats far more work than reasoning about matched direction pairs.*

**python**

```python
from itertools import permutations, combinations

def brute_force(moves):
    n = len(moves)
    best = ""

    for size in range(n, -1, -1):
        found = False
        for subset in combinations(moves, size):
            for perm in set(permutations(subset)):
                x, y = 0, 0
                visited = {(0, 0)}
                valid = True
                for c in perm:
                    if c == "L": x -= 1
                    elif c == "R": x += 1
                    elif c == "U": y += 1
                    elif c == "D": y -= 1
                    if (x, y) in visited:
                        valid = False
                        break
                    visited.add((x, y))
                if valid and (x, y) == (0, 0):
                    best = "".join(perm)
                    found = True
                    break
            if found:
                break
        if found:
            break

    return best
```

**java**

```java
static String bruteForce(char[] moves) {
    // Try every possible subset and reordering of the moves directly,
    // simulating each path and checking for repeated cells.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "";
}
```

**cpp**

```cpp
string bruteForce(vector<char>& moves) {
    // Try every possible subset and reordering of the moves directly,
    // simulating each path and checking for repeated cells.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "";
}
```

### Why the code is written this way

- Every possible subset and ordering is checked directly, guaranteeing correctness by exhaustive search.
- The simulation tracks visited cells explicitly, matching the problem's own validity requirement exactly.
- This approach works correctly on tiny inputs, but the number of subsets and orderings grows explosively, far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Trying every possible subset of moves, and every possible ordering of each subset, means the total work grows explosively with the number of moves, which becomes completely impractical once the sequence length approaches the actual problem's guaranteed scale.

> **Time and Space Complexity**
> 
> Time: grows explosively, combining subset selection with full permutation generation.  
> Space: proportional to the sequence length for tracking visited cells during each simulated path.

This motivates counting matched direction pairs directly, and constructing either a rectangle outline or a minimal fallback path without any search at all.

---

## Optimize the Solution

Count how many left and right moves can be paired together, and separately how many up and down moves can be paired together, then construct the answer directly, either as a full rectangle outline using both pairs, or as a single pair alone if only 1 direction has a match, or as an empty path if neither does.

![Counting matched pairs in each direction, then constructing the answer directly, replaces the entire subset and ordering search.](../images/cf-1272b-snow-walking-robot/1786388768031-547123354.png)

*Counting matched pairs in each direction, then constructing the answer directly, replaces the entire subset and ordering search.*

- Count the total number of left moves and right moves in the given sequence.
- Count the total number of up moves and down moves in the given sequence.
- Take the smaller of the left and right counts as the usable horizontal pair count, and the smaller of the up and down counts as the usable vertical pair count.
- If both pair counts are positive, construct a rectangle outline using every usable move in both directions.
- Otherwise, use just a single matched pair from whichever direction has 1 available, or report an empty path if neither direction has any matched pair.

---

## Optimized Solution

### Dry run for moves including 3 right, 3 left, 2 up, and 3 down

The usable horizontal pair count is the smaller of 3 right and 3 left, which is 3. The usable vertical pair count is the smaller of 2 up and 3 down, which is 2. Since both counts are positive, the answer traces a rectangle outline using all 3 right moves, both up moves, all 3 left moves, and both down moves, in that order, giving a path of length 10 that returns to the origin without repeating any other cell.

### Why This Works

Since a rectangle outline visits every distinct cell along its 4 edges exactly once before returning to its starting corner, arranging every usable move as right, then up, then left, then down always produces a valid path whenever both a horizontal and a vertical matched pair exist, and this uses the maximum possible number of moves from each pair. When only 1 direction has a matched pair, no arrangement using more than a single instance of that pair can avoid retracing the same straight line, so the best achievable path in that case is exactly 1 matched pair, and when neither direction has any matched pair, no valid non trivial path exists at all.

### Code walkthrough

**python**

```python
def solve(moves):
    cnt_l = moves.count("L")
    cnt_r = moves.count("R")
    cnt_u = moves.count("U")
    cnt_d = moves.count("D")

    m = min(cnt_l, cnt_r)
    k = min(cnt_u, cnt_d)

    if m > 0 and k > 0:
        return "R" * m + "U" * k + "L" * m + "D" * k
    elif m > 0:
        return "RL"
    elif k > 0:
        return "UD"
    else:
        return ""
```

**java**

```java
static String solve(String moves) {
    int cntL = 0, cntR = 0, cntU = 0, cntD = 0;
    for (char c : moves.toCharArray()) {
        if (c == 'L') cntL++;
        else if (c == 'R') cntR++;
        else if (c == 'U') cntU++;
        else if (c == 'D') cntD++;
    }

    int m = Math.min(cntL, cntR);
    int k = Math.min(cntU, cntD);

    StringBuilder sb = new StringBuilder();
    if (m > 0 && k > 0) {
        for (int i = 0; i < m; i++) sb.append('R');
        for (int i = 0; i < k; i++) sb.append('U');
        for (int i = 0; i < m; i++) sb.append('L');
        for (int i = 0; i < k; i++) sb.append('D');
    } else if (m > 0) {
        sb.append("RL");
    } else if (k > 0) {
        sb.append("UD");
    }
    return sb.toString();
}
```

**cpp**

```cpp
string solve(string moves) {
    int cntL = 0, cntR = 0, cntU = 0, cntD = 0;
    for (char c : moves) {
        if (c == 'L') cntL++;
        else if (c == 'R') cntR++;
        else if (c == 'U') cntU++;
        else if (c == 'D') cntD++;
    }

    int m = min(cntL, cntR);
    int k = min(cntU, cntD);

    string result;
    if (m > 0 && k > 0) {
        result += string(m, 'R') + string(k, 'U') + string(m, 'L') + string(k, 'D');
    } else if (m > 0) {
        result = "RL";
    } else if (k > 0) {
        result = "UD";
    }
    return result;
}
```

---

## Further Optimization (If Possible)

Since every move is examined exactly once to build the direction counts, and the final path is constructed in a single pass proportional to its own length, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every move must be examined at least once to know the direction counts, which is already achieved in a single pass, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subset and ordering) | Grows explosively with the sequence length | Proportional to the sequence length per simulated path | Correct on tiny cases only, completely impractical at the actual problem's scale. |
| Direction pair counting with direct rectangle construction | O(sequence length) | O(the length of the constructed path) | The expected and correct approach, built directly from matched direction pair counts. |

---

## Key Takeaways

The core idea is that returning to the origin without repeating a cell is only cleanly achievable by tracing a full rectangle outline using both a horizontal and a vertical matched pair together, with only a single matched pair usable when the other direction has none at all.

### Common Mistakes

- Using more than 1 matched pair from a single direction when no perpendicular pair is available, accidentally retracing a straight line.
- Forgetting to take the smaller of the 2 opposite direction counts when determining how many moves are actually usable as a pair.
- Arranging the rectangle outline in the wrong order, accidentally crossing back over an edge already drawn.
- Forgetting the case where neither direction has any matched pair, requiring an empty path.

### Edge Cases

| Case | Detail |
|---|---|
| No moves at all in the given sequence | Correctly results in an empty path, since the robot never needs to move. |
| Every move in the same single direction | Correctly results in an empty path, since no matching opposite direction exists to return home. |
| Exactly 1 matched pair in each direction | Correctly traces the smallest possible full rectangle, a single unit square outline. |
| A large surplus of moves in 1 direction with a small matched count in the other | Correctly uses only as many moves as the smaller matched count allows in each direction. |

### Interview Tips

This problem rewards recognizing that avoiding repeated cells while returning to a starting point strongly favors tracing a simple closed shape, like a rectangle, over any more complicated path. Clearly explaining why a single direction pair alone can never be extended beyond 1 use without retracing demonstrates solid geometric and combinatorial reasoning together.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if diagonal moves were also allowed, think about how additional shapes beyond a simple rectangle might become achievable without repeating cells.  
>   
> If they say what if the robot did not need to return to the origin, think about how the matched pair requirement would be relaxed entirely, changing the whole approach.  
>   
> If they say can you prove a rectangle outline is truly optimal whenever both pairs exist, think about how every move used contributes to a distinct new cell along the rectangle's edge, wasting nothing.

### Interview Follow up Questions

- How would this approach change if diagonal moves were also allowed alongside the 4 cardinal directions?
- What would change if the robot did not need to return to the origin at the end?
- Can you prove that a rectangle outline uses the maximum possible number of moves whenever both direction pairs are available?
- How would you adapt this approach if certain cells on the grid were blocked and could not be visited at all?

### Pattern Connections

- Rectangle perimeter tracing, a pattern that recurs whenever a closed, non self intersecting path needs to be constructed from directional moves.
- Matched pair counting, a widely useful technique whenever a balance condition, like returning to a starting point, constrains how many operations of each type can be used.
- Recognizing when a simple closed shape is optimal, a valuable general geometric insight for construction problems.

> **Complexity Summary**
> 
> The direction pair counting with direct rectangle construction approach runs in O(sequence length) time, from counting directions and building the final path, using space proportional to the constructed path's own length.

---

## Final Summary

- Pattern: rectangle perimeter tracing using matched direction pairs.
- Core Idea: combining a horizontal matched pair with a vertical matched pair into a rectangle outline avoids ever repeating a cell, while a single direction pair alone can only be used once.
- Time: O(sequence length), from counting directions and constructing the final path.
- Space: O(the length of the constructed path).
- Most Important Observation: returning to the origin requires exactly matching counts of opposite direction moves in each axis.
- Interview Difficulty: beginner, once the rectangle outline insight is recognized.
- One line memory trick: pair up left with right and up with down, and trace a rectangle whenever both pairs exist.

---

# Practice in the code editor

## Problem

You have a snow walking robot that starts in the cell (0, 0) of an infinite grid. Its program is a string s of instructions 'L', 'R', 'U' and 'D'. From the cell (x, y), 'L' moves the robot to (x - 1, y), 'R' to (x + 1, y), 'U' to (x, y + 1) and 'D' to (x, y - 1).

The robot breaks if it visits any cell other than (0, 0) twice. A sequence of instructions is valid if the robot starts at (0, 0), visits no cell other than (0, 0) more than once, and ends at (0, 0). The cell (0, 0) may be visited at most twice: at the start and at the end (an empty path visits it only once). For example, "UD", "RL" and "UUURULLDDDDLDDRRUU" are valid, while "U" (it does not end at (0, 0)) and "UUDD" (the cell (0, 1) is visited twice) are not.

You may remove some (possibly none or all) instructions from s and then rearrange the remaining ones in any order. Remove as few instructions as possible so that the result is valid.

On Codeforces any valid sequence of maximum length is accepted; here one specific sequence is expected. Let h = min(count of 'L', count of 'R') and v = min(count of 'U', count of 'D'). If h = 0 and v = 0, the answer is the empty sequence. If h = 0 but v > 0, the answer is "UD". If v = 0 but h > 0, the answer is "RL". Otherwise the answer is h letters 'R', then v letters 'U', then h letters 'L', then v letters 'D'.

Input format: a single line containing the string s.

Output format: print the valid sequence of maximum length described above. If it is empty, print an empty line.

## Examples

**Example 1**

```
Input:  s = "RRRUULLLDD"
Output: RRRUULLLDD
```

h = 3 and v = 2. The robot goes 3 right, 2 up, 3 left and 2 down, walking around a rectangle and returning to (0, 0) without repeating a cell, so all 10 instructions are kept.
**Example 2**

```
Input:  s = "RURD"
Output: UD
```

There is no 'L', so h = 0 and moving right can never be undone. With v = 1, only one 'U' and one 'D' can be kept, giving "UD".
**Example 3**

```
Input:  s = "LLLL"
Output: 
```

There is no 'R', 'U' or 'D', so no instruction can be kept and the answer is the empty sequence (an empty line).

## Constraints

- `1 <= |s| <= 10^5`
- `s consists only of the characters 'L', 'R', 'U' and 'D'`

## Hints

<details><summary>Hint 1</summary>

Returning to the origin needs equal counts of left with right, and equal counts of up with down.

</details>

<details><summary>Hint 2</summary>

If both a horizontal and a vertical matched pair exist, trace a rectangle outline using all of them.

</details>

<details><summary>Hint 3</summary>

If only 1 direction has a matched pair, using more than 1 instance of it retraces the same line.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;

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
        String s = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
RRRUULLLDD
```

Expected output:

```
RRRUULLLDD
```

