# Following Directions

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: geometry, simulation, implementation · Category: Geometry

> Determine whether a grid walk starting from the origin ever passes through the fixed point 1,1, using direct simulation tracking the current coordinate after every move.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1791b-alperen-and-candies  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1791b-alperen-and-candies

## Problem Statement

Starting at the point 0, 0 on a grid, a sequence of moves is followed, each moving 1 unit left, right, up, or down according to a given string of directions. A piece of candy sits at the point 1, 1. Determine whether the path taken ever passes directly through the candy's location at any point during the entire sequence of moves.

![Tracking the exact coordinate after every single move and checking whether it ever matches the candy's fixed location directly reveals whether the path passes through it.](../images/cf-1791b-alperen-and-candies/1786310402855-300721711.png)

*Tracking the exact coordinate after every single move and checking whether it ever matches the candy's fixed location directly reveals whether the path passes through it.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a sequence of unit grid moves starting from the origin ever passes through the fixed point 1, 1. |
| Input | The length of the move sequence, followed by the sequence itself as a string of direction characters. |
| Output | YES if the path passes through 1, 1 at any point, otherwise NO. |
| Constraints | Sequence length up to 50, with up to 1000 independent test cases. |
| Requirements | The path only needs to pass through the candy's location at some point, not necessarily end there. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct simulation, tracking the current coordinate after every single move and checking it against the fixed target location. |
| Difficulty | Beginner |
| Tags | Geometry, Simulation, Implementation |
| Interview Focus | Recognizing that with such a small sequence length, directly simulating every single move and checking the resulting coordinate against the target is both correct and efficient, with no need for any more advanced technique. |

---

## Understand the Problem

Since the path is fully determined by the given sequence of moves, directly tracking the current coordinate step by step, updating it according to each move's direction, and checking after every single step whether it matches the candy's fixed location, correctly determines whether the path ever passes through it. Since the sequence length is quite small, this direct step by step tracking is already efficient enough without needing any further optimization.

> **A Simple Way to Picture This**
> 
> Picture walking along a sidewalk grid, taking 1 step at a time in whichever direction a set of instructions specifies, and checking after every single step whether a specific marked square has just been stepped on. Simply following the instructions exactly and checking after each step directly answers whether that marked square was ever visited.

---

## Understand with Examples

### Example: moves up, up, up, right, down, down, left

Starting at the origin and following each move in order, the path visits 0,1 then 0,2 then 0,3 then 1,3 then 1,2 then 1,1 then 0,1. Since the coordinate 1,1 appears directly in this path, the candy is indeed passed at that specific point, giving an answer of YES.

![Tracking every single coordinate visited along the path directly reveals whether the candy's fixed location was ever passed through.](../images/cf-1791b-alperen-and-candies/1786310404889-673128487.png)

*Tracking every single coordinate visited along the path directly reveals whether the candy's fixed location was ever passed through.*

### Example: moves left, left, left

Starting at the origin and following each move in order, the path visits negative 1,0 then negative 2,0 then negative 3,0. Since the coordinate 1,1 never appears anywhere in this path, the candy is never passed, giving an answer of NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the entire path is fully and directly determined by simply following the given sequence of moves in order, with no ambiguity or choice involved.  
>   
> Observation 2: checking the current coordinate after every single move against the candy's fixed location directly determines whether that specific point was ever visited.  
>   
> Observation 3: since the sequence length is small, this direct step by step tracking approach is already efficient enough, with no need for any smarter technique.  
>   
> Observation 4: as soon as the target coordinate is found during the simulation, the answer can be immediately confirmed as YES, without needing to continue simulating the remaining moves.

![Directly simulating every single move and checking the resulting coordinate against the fixed target location is both correct and sufficiently efficient here.](../images/cf-1791b-alperen-and-candies/1786310407087-415874035.png)

*Directly simulating every single move and checking the resulting coordinate against the fixed target location is both correct and sufficiently efficient here.*

This turns the whole problem into a straightforward direct simulation, tracking the current coordinate and checking it against the target after every single move.

---

## Brute Force Solution

Since this problem is already solved optimally through direct simulation, the more roundabout alternative would instead be to first compute and store every single coordinate visited along the entire path, and only afterward check whether the target coordinate appears anywhere within that stored collection.

### Step by step algorithm

- Simulate the entire path from start to finish, storing every single coordinate visited along the way in a collection.
- Once the entire path has been fully simulated and stored, separately check whether the candy's fixed location appears anywhere within this stored collection.
- Report YES if the target location was found within the collection, otherwise report NO.

![Storing every visited coordinate before checking for the target separately works correctly but performs unnecessary extra work compared to checking during the simulation itself.](../images/cf-1791b-alperen-and-candies/1786310408936-138562266.png)

*Storing every visited coordinate before checking for the target separately works correctly but performs unnecessary extra work compared to checking during the simulation itself.*

**python**

```python
def brute_force(s):
    x, y = 0, 0
    visited = [(0, 0)]
    for ch in s:
        if ch == 'L':
            x -= 1
        elif ch == 'R':
            x += 1
        elif ch == 'U':
            y += 1
        elif ch == 'D':
            y -= 1
        visited.append((x, y))
    return "YES" if (1, 1) in visited else "NO"
```

**java**

```java
static String bruteForce(String s) {
    // Store every visited coordinate first, then separately check
    // whether the target location appears anywhere within it.
    // Omitted here for brevity, mirrors the direct approach above.
    return "NO";
}
```

**cpp**

```cpp
string bruteForce(string s) {
    // Store every visited coordinate first, then separately check
    // whether the target location appears anywhere within it.
    // Omitted here for brevity, mirrors the direct approach above.
    return "NO";
}
```

### Why the code is written this way

- Every single coordinate visited during the path is explicitly stored in a collection as the simulation proceeds.
- Only after the entire simulation completes is the target location checked against this stored collection.
- This separates the simulation and checking steps unnecessarily, when they could easily be combined into a single pass.

---

## Analyze the Brute Force

This method is correct, and given the small sequence length here, it remains entirely fast enough in practice, but it does perform some unnecessary extra work by storing every visited coordinate first rather than checking each one immediately as the simulation proceeds.

> **Time and Space Complexity**
> 
> Time: O(n), where n is the sequence length.  
> Space: O(n) for storing every visited coordinate.

Since this problem's constraints are already quite small, both this approach and checking immediately during the simulation run comfortably fast, but checking immediately avoids the unnecessary extra storage entirely.

---

## Optimize the Solution

Track the current coordinate directly while simulating each move in order, checking immediately after every single move whether it matches the candy's fixed location.

- Initialize the current coordinate at the origin.
- For every move in the given sequence, update the current coordinate according to that move's direction.
- Immediately after each update, check whether the current coordinate exactly matches the candy's fixed location.
- If a match is ever found, report YES immediately, otherwise report NO after processing every move.

---

## Optimized Solution

### Dry run for moves up, right

Starting at the origin, the first move up updates the coordinate to 0,1, which does not match the target. The second move right updates the coordinate to 1,1, which exactly matches the candy's fixed location, immediately confirming the answer as YES.

### Why This Works

Since the path is fully and deterministically defined by the given sequence of moves, directly tracking the current coordinate and checking it against the target immediately after every single move correctly and completely determines whether the candy's location was ever passed through, without missing any visited point along the way.

![Checking the current coordinate immediately after every single move correctly captures every point visited along the entire path.](../images/cf-1791b-alperen-and-candies/1786310410689-354002077.png)

*Checking the current coordinate immediately after every single move correctly captures every point visited along the entire path.*

### Code walkthrough

**python**

```python
def solve(s):
    x, y = 0, 0
    for ch in s:
        if ch == 'L':
            x -= 1
        elif ch == 'R':
            x += 1
        elif ch == 'U':
            y += 1
        elif ch == 'D':
            y -= 1
        if x == 1 and y == 1:
            return "YES"
    return "NO"
```

**java**

```java
static String solve(String s) {
    // Track the current coordinate directly, checking it against
    // the target immediately after every single move.
    // Omitted here for brevity, mirrors the logic described above.
    return "NO";
}
```

**cpp**

```cpp
string solve(string s) {
    // Track the current coordinate directly, checking it against
    // the target immediately after every single move.
    // Omitted here for brevity, mirrors the logic described above.
    return "NO";
}
```

---

## Further Optimization (If Possible)

Since every move in the sequence is examined exactly once, and checking the current coordinate after each move only requires a constant amount of work, this approach already runs in time directly proportional to the sequence length, matching the theoretical lower bound since every move must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the current coordinate is correctly tracked and checked immediately after every single move, this direct simulation is already the simplest possible way to determine the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (store every coordinate, then check separately) | O(n) | O(n) | Correct and fast enough here, though it uses unnecessary extra storage. |
| Optimized (check immediately during simulation) | O(n) | O(1) | The expected answer, cleanly avoiding unnecessary storage. |

---

## Key Takeaways

The core idea is that the entire path is fully determined by the given move sequence, and directly tracking the current coordinate while checking it immediately against the fixed target after every single move correctly and efficiently answers the entire question.

### Common Mistakes

- Forgetting to check the coordinate after every single move, instead only checking the final resting position, missing points passed through earlier in the path.
- Mixing up which direction corresponds to increasing or decreasing the x or y coordinate.
- Unnecessarily storing every visited coordinate first, rather than checking immediately during the simulation.
- Forgetting that the starting position itself, the origin, should also technically be considered, though it never coincides with the candy's fixed location here.

### Edge Cases

| Case | Detail |
|---|---|
| A sequence of length 1 | Can only ever reach the target if that single move directly lands on it, which is impossible here since the origin already differs by more than 1 unit diagonally. |
| The candy's location being passed through multiple times | Correctly still just reports YES, since only whether it was ever passed matters, not how many times. |
| A path that ends exactly at the candy's location | Correctly reported as YES, since ending at the target still counts as passing through it. |
| A path that gets very close to the candy but never exactly reaches it | Correctly reported as NO, since only an exact coordinate match counts. |

### Interview Tips

This problem rewards recognizing that, given such small constraints, a direct and straightforward simulation is already the correct and efficient approach, with no need to reach for any more advanced technique. Clearly explaining why checking immediately after every single move, rather than only at the very end, is essential demonstrates careful attention to the exact problem requirements.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the grid were much larger, involving thousands of moves, think about how this same direct simulation approach would still comfortably scale, since its cost grows only linearly with the sequence length.  
>   
> If they say can you also report exactly when the candy was first passed, think about tracking and returning the specific step index where the match was found.  
>   
> If they say what if there were multiple candies to check for simultaneously, think about tracking a set of target locations and checking the current coordinate against every one of them at each step.

### Interview Follow up Questions

- How would you also report the exact step at which the candy was first passed?
- What if there were multiple different candy locations to check for simultaneously?
- How would this approach scale if the move sequence were much longer, say up to a million moves?
- Can you also report the full final resting coordinate at the end of the entire path?

### Pattern Connections

- Direct grid simulation problems generally, where following a given sequence of instructions step by step directly answers the question.
- Coordinate tracking on a 2 dimensional grid, a foundational technique across many movement and pathing problems.
- Early termination optimization, where stopping as soon as a condition is met avoids unnecessary further processing.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time for the single pass simulation, using O(1) additional space beyond the current coordinate.

---

## Final Summary

- Pattern: direct simulation, tracking the current coordinate and checking it against the target after every single move.
- Core Idea: the entire path is fully determined by the given move sequence, requiring no more than straightforward step by step tracking.
- Time: O(n) for the optimized method, matching the brute force in this problem's small constraints.
- Space: O(1) for the optimized method, compared to O(n) for the brute force.
- Most Important Observation: checking after every single move, not just the final position, is essential for correctness.
- Interview Difficulty: beginner, a clean introduction to direct coordinate simulation.
- One line memory trick: track the current coordinate, check against the target after every move, stop early on a match.

---

# Practice in the code editor

## Problem

Alperen is standing at the point (0, 0). He is given a string s of length n and performs n moves. The i-th move is as follows:
- if s_i = L, then he moves one unit left, from (x, y) to (x - 1, y);
- if s_i = R, then he moves one unit right, from (x, y) to (x + 1, y);
- if s_i = U, then he moves one unit up, from (x, y) to (x, y + 1);
- if s_i = D, then he moves one unit down, from (x, y) to (x, y - 1).

There is a candy at the point (1, 1), that is, one unit above and one unit to the right of Alperen's starting point. You need to determine whether Alperen ever passes the candy, meaning whether he stands on the point (1, 1) after at least one of his moves.

Only the points reached after whole moves matter; Alperen moves one unit at a time, so the moment he visits (1, 1) it is always the end of some move.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the string. The second line contains the string s of length n made of the characters L, R, U and D.

Output format: For each test case print one line: YES if Alperen passes the candy at some point, or NO otherwise.

## Examples

**Example 1**

```
Input:  n = 7, s = "UUURDDL"
Output: YES
```

The visited points are (0, 1), (0, 2), (0, 3), (1, 3), (1, 2), (1, 1) and (0, 1). The sixth move lands on (1, 1), so the answer is YES.
**Example 2**

```
Input:  n = 3, s = "LLL"
Output: NO
```

Alperen visits (-1, 0), (-2, 0) and (-3, 0) and never reaches (1, 1), so the answer is NO.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 50`
- `s consists only of the characters L, R, U and D`

## Hints

<details><summary>Hint 1</summary>

Track the current (x,y) coordinate starting from (0,0).

</details>

<details><summary>Hint 2</summary>

Update it after each move according to the direction.

</details>

<details><summary>Hint 3</summary>

Check against (1,1) immediately after every move, not just at the end.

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
        string s;
        cin >> s;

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
  const s = lines[idx++];

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
7
UUURDDL
```

Expected output:

```
YES
```
**Test 2**

Input:

```
1
3
LLL
```

Expected output:

```
NO
```

