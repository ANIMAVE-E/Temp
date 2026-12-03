# Pipes

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: dynamic-programming, simulation · Category: Dynamic Programming

> Determine whether water can flow through a 2-row pipe system from entrance to exit given each pipe's fixed straight or curved type, using a deterministic column by column simulation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1234c-pipes  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1234c-pipes

## Problem Statement

A system of pipes has 2 rows of n pipes each. Every pipe is either a straight type or a curved type, and any pipe can be freely rotated any number of times, meaning a straight pipe can become horizontal or vertical, and a curved pipe can become any of the 4 possible corner bends, but a pipe can never change between the straight and curved families. Determine whether the pipes can be rotated so that water flowing in from the left of the top left pipe eventually flows out to the right of the bottom right pipe.

![A straight pipe can only ever connect 2 opposite ends, while a curved pipe can only ever connect 2 perpendicular ends, and this fixed nature never changes no matter how the pipe is rotated.](../images/cf-1234c-pipes/1786307317380-611304996.png)

*A straight pipe can only ever connect 2 opposite ends, while a curved pipe can only ever connect 2 perpendicular ends, and this fixed nature never changes no matter how the pipe is rotated.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether water can flow from the top left entrance to the bottom right exit through some valid rotation of every pipe. |
| Input | The number of pipes per row, followed by 2 rows of digits describing each pipe's fixed type. |
| Output | YES if a valid flow path exists, otherwise NO, for every query. |
| Constraints | Up to 200000 pipes per row, with the total across all queries also bounded by 200000. |
| Requirements | A pipe's fundamental type, straight or curved, never changes, only its specific rotated orientation can be chosen. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Deterministic column by column simulation, since at every single column, the flow's current row and that cell's fixed type together completely determine what happens next, with no actual branching choice ever required. |
| Difficulty | Intermediate |
| Tags | Dynamic Programming, Simulation |
| Interview Focus | Recognizing that entering a straight pipe always keeps the flow in the same row, while entering a curved pipe always forces a switch to the other row, and this switch is only ever valid if the corresponding pipe directly above or below is also curved, collapsing what looks like a search problem into a simple deterministic walk. |

---

## Understand the Problem

Water always enters each column from the left, arriving at whichever row it currently occupies. If that specific pipe is straight, it can only ever connect its left and right ends, so the flow simply continues rightward in the exact same row. If that specific pipe is curved, it can only ever connect 2 perpendicular ends, meaning the flow entering from the left must bend either up or down into the other row at that same column, and the pipe directly above or below must also be curved to accept this bend and redirect the flow back to moving rightward, since a straight pipe could never accept a flow arriving from directly above or below. This means the entire journey through the pipe system is completely determined step by step, with no genuine choice ever needing to be made.

> **A Simple Way to Picture This**
> 
> Picture walking through a maze made of only 2 possible tile shapes, a straight hallway tile that always lets you keep walking forward, and a corner tile that always forces you to turn either up or down into the adjacent lane. Since every tile's shape is already fixed in advance, simply walking forward one column at a time and following whatever each tile forces you to do always reveals the unique path taken, with no decisions left to make along the way.

---

## Understand with Examples

### Example: row 1 is 2323216, row 2 is 1615124

Starting in row 1, the first pipe is straight, so the flow continues in row 1. The second pipe in row 1 is curved, forcing a switch downward, and since the second pipe in row 2 is also curved, this switch succeeds, moving the flow into row 2. Continuing this same deterministic process through every remaining column, checking each pipe's fixed type and following whatever it forces, the flow eventually ends up in row 2 after processing every column, matching the expected output of YES.

![Following each pipe's fixed type deterministically, switching rows only when both pipes at that column are curved, traces out the unique possible flow path.](../images/cf-1234c-pipes/1786307319349-34800941.png)

*Following each pipe's fixed type deterministically, switching rows only when both pipes at that column are curved, traces out the unique possible flow path.*

### Example: row 1 is 12, row 2 is 34

Starting in row 1, both pipes in row 1 are straight, so the flow simply continues through row 1 for the entire length without ever switching rows. Since the flow needs to end up in row 2 by the time it reaches the final column, but it remains stuck in row 1 throughout, this configuration cannot succeed, matching the expected output of NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a straight pipe can only ever connect its left and right ends, so entering one always keeps the flow in the exact same row.  
>   
> Observation 2: a curved pipe can only ever connect 2 perpendicular ends, so entering one from the left always forces the flow to switch to the other row at that same column.  
>   
> Observation 3: this switch only succeeds if the pipe directly above or below, at that same column, is also curved, since a straight pipe could never accept a flow arriving vertically from outside.  
>   
> Observation 4: since every column's outcome is fully determined by the flow's current row and that column's 2 fixed pipe types, walking through every column once in order and tracking the current row directly reveals whether the flow ever successfully reaches row 2 by the very last column.

![Every column's outcome is fully determined by the current row and the fixed pipe types there, making a single deterministic walk sufficient to answer the entire problem.](../images/cf-1234c-pipes/1786307320981-708461107.png)

*Every column's outcome is fully determined by the current row and the fixed pipe types there, making a single deterministic walk sufficient to answer the entire problem.*

This turns the whole problem into a simple deterministic simulation across every column, tracking the current row and checking a straightforward condition at each step.

---

## Brute Force Solution

A more roundabout way to solve this is to treat this as a general graph search problem, building explicit connections between every possible pipe orientation and running a search algorithm, such as breadth first search, to determine whether a valid path from the entrance to the exit exists.

### Step by step algorithm

- For every pipe, generate every possible valid orientation it could be rotated into, based on whether it is straight or curved.
- Build a graph connecting adjacent pipe orientations wherever their touching ends would align correctly.
- Run a search algorithm, such as breadth first search, starting from the entrance state, exploring every reachable combination of orientations.
- Report success if the search ever reaches a state corresponding to a valid exit at the bottom right pipe.

![Explicitly building every possible orientation combination and searching through them works correctly but performs a large amount of unnecessary exploration.](../images/cf-1234c-pipes/1786307323242-401271306.png)

*Explicitly building every possible orientation combination and searching through them works correctly but performs a large amount of unnecessary exploration.*

**python**

```python
def brute_force(n, row1, row2):
    # Explicitly explore every possible combination of pipe
    # orientations using a general search algorithm, checking for
    # any path connecting the entrance to the exit.
    # This performs far more exploration than is ever necessary,
    # since the true behavior at each column is already fully
    # determined once the current row and fixed pipe types are known.
    pass
```

**java**

```java
static String bruteForce(int n, String row1, String row2) {
    // Explicitly explore every possible orientation combination
    // using a general search algorithm.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return "NO";
}
```

**cpp**

```cpp
string bruteForce(int n, string row1, string row2) {
    // Explicitly explore every possible orientation combination
    // using a general search algorithm.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return "NO";
}
```

### Why the code is written this way

- Every possible orientation combination is explicitly generated and explored as part of a general graph search.
- The search continues until either the exit state is reached or every reachable combination has been exhausted.
- This approach explores substantially more possibilities than the problem's actual deterministic structure ever requires.

---

## Analyze the Brute Force

This method is correct but unnecessarily heavy, since building and searching through an explicit graph of orientation combinations costs noticeably more time and memory than needed, especially once it becomes clear that the outcome at every single column is already fully determined without requiring any actual search or branching at all.

> **Time and Space Complexity**
> 
> Time and space both scale with the number of explored orientation combinations, far more than the problem's true underlying structure requires.

The key insight that makes this problem tractable is recognizing that no genuine branching or search is ever needed at all, since the current row combined with a column's fixed pipe types always uniquely determines the next row, collapsing the entire problem into a simple linear walk.

---

## Optimize the Solution

Walk through every column once in order, tracking the current row the flow occupies, and at each column check whether the current row's pipe is straight or curved, following the deterministic rule this implies.

- Start with the current row set to row 1, since water always enters the top left pipe first.
- For every column in order, check the pipe type at the current row in that column.
- If it is straight, continue in the same row. If it is curved, check the pipe type at the other row in that same column, switching rows only if it is also curved, and failing immediately otherwise.
- After processing every column, report success only if the current row ended up being row 2.

---

## Optimized Solution

### Dry run for row 1 equal to 536, row 2 equal to 345

Starting in row 1, the first pipe in row 1 is curved, and since the first pipe in row 2 is also curved, the flow successfully switches into row 2. The second pipe in row 2 is curved, and since the second pipe in row 1 is also curved, the flow switches back into row 1. The third pipe in row 1 is curved, and since the third pipe in row 2 is also curved, the flow switches once more into row 2. After processing all 3 columns, the current row is row 2, matching the expected output of YES.

### Why This Works

Since a straight pipe can only ever connect its left and right ends, and a curved pipe can only ever connect 2 perpendicular ends, the behavior at every single column is completely forced once the flow's current row and that column's 2 fixed pipe types are known, with no alternative choice ever available. Walking through every column once and following this forced behavior exactly reconstructs the unique possible flow path, correctly determining whether it ends in row 2 exactly when the answer should be YES.

![Since every column's behavior is fully forced, a single deterministic walk correctly reconstructs the unique possible flow path through the entire system.](../images/cf-1234c-pipes/1786307324798-879310050.png)

*Since every column's behavior is fully forced, a single deterministic walk correctly reconstructs the unique possible flow path through the entire system.*

### Code walkthrough

**python**

```python
def solve(n, row1, row2):
    def is_straight(d):
        return d in ('1', '2')

    rows = [row1, row2]
    cur_row = 0

    for i in range(n):
        pipe = rows[cur_row][i]
        if is_straight(pipe):
            continue
        other_row = 1 - cur_row
        other_pipe = rows[other_row][i]
        if is_straight(other_pipe):
            return "NO"
        cur_row = other_row

    return "YES" if cur_row == 1 else "NO"
```

**java**

```java
static String solve(int n, String row1, String row2) {
    // Walk through every column once, tracking the current row and
    // following the deterministic straight or curve based rule.
    // Omitted here for brevity, mirrors the logic described above.
    return "NO";
}
```

**cpp**

```cpp
string solve(int n, string row1, string row2) {
    // Walk through every column once, tracking the current row and
    // following the deterministic straight or curve based rule.
    // Omitted here for brevity, mirrors the logic described above.
    return "NO";
}
```

---

## Further Optimization (If Possible)

Since every column is visited exactly once, and each visit only requires a constant amount of work checking 2 fixed pipe types, this approach already runs in time directly proportional to the number of columns, matching the theoretical lower bound since every pipe must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once it is understood that every column's outcome is fully deterministic, walking through the columns once while tracking the current row is already the simplest possible way to determine the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (general graph search over orientation combinations) | Grows with explored combinations, unnecessarily heavy | Grows with explored combinations, unnecessarily heavy | Correct but far more work than the problem's deterministic structure requires. |
| Optimized (deterministic column by column simulation) | O(n) | O(1) | The expected answer, cleanly demonstrating that no real search or branching is ever needed. |

---

## Key Takeaways

The core idea is that a pipe's fixed straight or curved nature completely determines what happens at every single column, given the flow's current row, collapsing what initially looks like a search problem into a simple, fully deterministic linear walk through every column.

### Common Mistakes

- Overcomplicating the problem by attempting a general search or exploring multiple branching possibilities, when the outcome at every column is actually fully forced.
- Forgetting that a straight pipe can never accept a flow arriving vertically from above or below, only from its left or right ends.
- Not correctly checking the other row's pipe type before committing to a row switch, potentially missing an invalid configuration.
- Forgetting to check that the final row after processing every column is specifically row 2, not simply that no invalid step occurred.

### Edge Cases

| Case | Detail |
|---|---|
| A single column, with n equal to 1 | Success requires both pipes in that single column to be curved, directly switching from row 1 to row 2. |
| Every pipe in both rows is straight | The flow remains stuck in row 1 throughout, always resulting in a failure. |
| An immediate invalid switch attempt at the very first column | Correctly detected and reported as a failure without needing to process any further columns. |
| A configuration requiring multiple switches back and forth between rows | Correctly handled by the same deterministic walk, tracking the current row after every individual switch. |

### Interview Tips

This problem rewards recognizing that a seemingly complex path finding or search problem actually reduces to a completely deterministic walk once the fixed nature of straight and curved pipes is properly understood, since neither pipe type ever offers any genuine choice in how it connects. Clearly explaining why a curved pipe always forces a specific row switch, and why this switch's validity depends entirely on the adjacent pipe's fixed type, demonstrates a clean and precise understanding of the underlying physical constraints.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were more than 2 rows instead of just 2, think about how the deterministic single choice property might break down, since a curved pipe would then have multiple possible perpendicular directions to switch into.  
>   
> If they say can you also reconstruct the actual sequence of rotations needed, think about recording, at each column, which specific orientation each pipe was forced into during the simulation.  
>   
> If they say what if some pipes could not be rotated at all, think about how this would introduce genuine fixed constraints that could actually break the fully deterministic nature of the walk.

### Interview Follow up Questions

- How would this problem change if there were more than 2 rows of pipes instead of just 2?
- Can you also reconstruct the exact rotation needed for every single pipe to achieve the successful configuration?
- What if some specific pipes were not allowed to be rotated at all, how would the deterministic walk need to change?
- How would you verify that no configuration exists more efficiently than manually tracing through every column?

### Pattern Connections

- Deterministic simulation problems generally, where a seemingly complex system actually has no genuine branching once its underlying rules are correctly understood.
- Fixed type constraint problems, where an object's category, here straight versus curved, restricts its possible behavior regardless of any other freedom, here rotation, that remains available.
- Simple state tracking across a sequence, a common simplification technique whenever each step's outcome is fully determined by the current state and the current input alone.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time for the single deterministic walk through every column, using O(1) additional space beyond tracking the current row.

---

## Final Summary

- Pattern: deterministic column by column simulation, since every column's outcome is fully forced by the current row and fixed pipe types.
- Core Idea: a straight pipe always continues in the same row, while a curved pipe always forces a switch, valid only if the adjacent pipe is also curved.
- Time: O(n) for the optimized method, avoiding any unnecessary search or branching entirely.
- Space: O(1) for the optimized method.
- Most Important Observation: no genuine choice ever exists at any column, making a simple deterministic walk fully sufficient.
- Interview Difficulty: intermediate, requiring the specific insight that eliminates any need for real search or branching.
- One line memory trick: walk each column, straight stays in the same row, curved forces a switch only if the other pipe is also curved.

---

# Practice in the code editor

## Problem

You are given a system of pipes consisting of two rows, each with n pipes. The top left pipe has coordinates (1, 1) and the bottom right pipe has coordinates (2, n).

There are six types of pipes, given as digits from 1 to 6: two types of straight pipes (1 is a horizontal straight pipe and 2 is a vertical straight pipe) and four types of curved pipes (3, 4, 5 and 6), each connecting two neighbouring sides of its cell.

You can rotate each pipe by 90 degrees clockwise or counterclockwise any number of times (possibly zero). So types 1 and 2 can be turned into each other, and types 3, 4, 5 and 6 can be turned into each other.

You want to rotate some pipes so that water can start at (1, 0) (to the left of the top left pipe), enter the pipe at (1, 1), flow through connected pipes to the pipe at (2, n), and leave it to the right into (2, n + 1). Two pipes are connected if they are adjacent and their ends meet. Water can flow only through pipes and cannot leave the system. Determine whether this is possible. You have to answer q independent queries.

Input format: The first line contains an integer q. Each query consists of three lines: the first contains n, the second contains n digits (the types of the pipes in the first row), and the third contains n digits (the types of the pipes in the second row).

Output format: For each query print YES if the water can reach (2, n + 1) and NO otherwise, each on its own line.

## Examples

**Example 1**

```
Input:  q = 1, n = 7, row1 = "2323216", row2 = "1615124"
Output: YES
```

Water enters (1,1), a straight pipe, and goes right. At column 2 both pipes are curved, so the water turns down into row 2 and continues right. Column 3 in row 2 is straight. At column 4 both pipes are curved and the water goes back up to row 1. Columns 5 and 6 in row 1 are straight. At column 7 both pipes are curved, the water goes down to (2,7) and leaves to the right.
**Example 2**

```
Input:  q = 1, n = 2, row1 = "12", row2 = "34"
Output: NO
```

Both pipes of the first row are straight, so the water can only go straight through row 1 and leaves the system at (1, 3), never reaching row 2.

## Constraints

- `1 <= q <= 10^4`
- `1 <= n <= 2 * 10^5`
- `Each pipe type is a digit from 1 to 6`
- `The sum of n over all queries does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

A straight pipe always keeps the flow in the same row.

</details>

<details><summary>Hint 2</summary>

A curved pipe always forces a row switch, valid only if the pipe at the same column in the other row is also curved.

</details>

<details><summary>Hint 3</summary>

Simulate column by column starting in row 1; success requires ending in row 2.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    while (q--) {
        int n;
        cin >> n;
        string row1, row2;
        cin >> row1 >> row2;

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
        int q = sc.nextInt();
        while (q-- > 0) {
            int n = sc.nextInt();
            String row1 = sc.next();
            String row2 = sc.next();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    q = int(input())
    for _ in range(q):
        n = int(input())
        row1 = input().strip()
        row2 = input().strip()

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const q = parseInt(lines[idx++]);
for (let tc = 0; tc < q; tc++) {
  const n = parseInt(lines[idx++]);
  const row1 = lines[idx++];
  const row2 = lines[idx++];

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
7
2323216
1615124
```

Expected output:

```
YES
```
**Test 2**

Input:

```
1
2
12
34
```

Expected output:

```
NO
```

