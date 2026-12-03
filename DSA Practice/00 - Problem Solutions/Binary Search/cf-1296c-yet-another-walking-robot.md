# Yet Another Walking Robot

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: data-structures, hashing, implementation · Category: Binary Search

> Find the shortest substring of a robot's movement path that can be removed without changing its final position, using a hash map of prefix coordinates.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1296c-yet-another-walking-robot  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1296c-yet-another-walking-robot

## Problem Statement

A robot starts at point (0, 0) and follows a path described by a string s of length n, made of the characters L, R, U, and D, each moving the robot one step left, right, up, or down. Find the shortest possible non-empty substring of s that can be removed so that the robot still ends at exactly the same final point as the original path. If no such substring exists, report that it is impossible, otherwise report the starting and ending positions of the shortest such substring.

![Removing a substring keeps the endpoint unchanged exactly when that substring's own net movement is zero.](../images/cf-1296c-yet-another-walking-robot/1786229085827-144886056.png)

*Removing a substring keeps the endpoint unchanged exactly when that substring's own net movement is zero.*

| Field | Detail |
|---|---|
| Problem Summary | Find the shortest substring of a movement string that can be deleted without changing the robot's final position. |
| Input | Several test cases, each with the length n and the movement string s. |
| Output | For each test case, the 1-indexed starting and ending positions of the shortest valid substring, or -1 if none exists. |
| Constraints | n is up to 200000, and the sum of n across test cases is also bounded by 200000. |
| Requirements | The removed substring must be non-empty and contiguous. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Shortest zero-net-displacement window using a prefix position hash map. |
| Difficulty | Intermediate |
| Tags | Data Structures, Hashing, Implementation |
| Interview Focus | Recognizing that removing a substring preserves the endpoint exactly when that substring's own net displacement is zero, turning the problem into finding the shortest zero-sum window over 2D prefix positions. |

---

## Understand the Problem

Removing a substring keeps the robot's final point unchanged exactly when the removed portion, taken on its own, moves the robot a net of zero, meaning it starts and ends at the same relative position. This means the search reduces to finding the shortest stretch of the path whose own individual moves cancel out completely, in both the left-right direction and the up-down direction at once.

> **A Simple Way to Picture This**
> 
> Picture tracking the robot's exact coordinate after every single step, like leaving a breadcrumb trail. If the robot's breadcrumb at some earlier step exactly matches its breadcrumb at some later step, then the entire stretch of moves between those two breadcrumbs cancelled out perfectly, and removing that stretch changes nothing about where the robot ends up.

---

## Understand with Examples

### Example: s = LRUD

Tracking the robot's coordinate after each step, it starts at (0,0), moves to (-1,0) after L, back to (0,0) after R, then to (0,1) after U, and back to (0,0) after D. The coordinate (0,0) repeats at the very start, after the second step, and after the fourth step. The shortest gap between two matching coordinates is between the start and the second step, a gap of 2, corresponding to removing the first two characters, L and R, which cancel out exactly.

![The coordinate (0,0) repeats after just 2 steps, giving the shortest possible cancelling substring.](../images/cf-1296c-yet-another-walking-robot/1786229088678-606759871.png)

*The coordinate (0,0) repeats after just 2 steps, giving the shortest possible cancelling substring.*

### Example: s = LURLLR

Tracking coordinates step by step gives (0,0), (-1,0), (-1,1), (0,1), (-1,1), (-2,1), (-1,1). The coordinate (-1,1) first appears after the second step and reappears after the fourth step, a gap of 2, corresponding to removing the third and fourth characters, R and L, which cancel out. No shorter cancelling stretch exists anywhere else in the path.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: track the robot's coordinate after every prefix of the path, from the very start up through every step.  
>   
> Observation 2: if the exact same coordinate appears at two different points in this sequence, the stretch of moves between them has a net displacement of zero, meaning it can be safely removed without affecting the final position.  
>   
> Observation 3: to find the shortest such removable stretch, remember the most recent step index at which each coordinate was last seen, and whenever a coordinate repeats, the gap since its last occurrence is a candidate answer.  
>   
> Observation 4: always keep track of only the most recent occurrence of each coordinate, since a more recent repeat can only ever produce a shorter or equal gap compared to an older one.

![Remembering only the most recent visit to each coordinate lets every repeat immediately reveal a candidate shortest gap.](../images/cf-1296c-yet-another-walking-robot/1786229091743-232467078.png)

*Remembering only the most recent visit to each coordinate lets every repeat immediately reveal a candidate shortest gap.*

This turns the whole problem into a single pass through the path, tracking coordinates and the most recent step at which each one was seen, updating the best gap whenever a coordinate repeats.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible substring of the path, remove it, recompute the robot's final position for the shortened path, and check whether it still matches the original endpoint.

### Step by step algorithm

- Compute the robot's true final endpoint by simulating the entire original path.
- Try every possible substring, starting from the shortest length and working upward.
- For each candidate substring, remove it from the path, simulate the resulting shortened path, and check if the endpoint still matches.
- Report the first, and therefore shortest, substring found that preserves the endpoint, or -1 if none does.

![Testing every possible substring from shortest to longest eventually finds a valid one, if any exists, but at large cost.](../images/cf-1296c-yet-another-walking-robot/1786229094629-533884527.png)

*Testing every possible substring from shortest to longest eventually finds a valid one, if any exists, but at large cost.*

**python**

```python
DELTA = {"L": (-1, 0), "R": (1, 0), "U": (0, 1), "D": (0, -1)}


def endpoint(t):
    x = y = 0
    for c in t:
        dx, dy = DELTA[c]
        x += dx
        y += dy
    return x, y


def brute_force(s):
    n = len(s)
    target = endpoint(s)
    for length in range(1, n + 1):
        for l in range(0, n - length + 1):
            r = l + length
            shortened = s[:l] + s[r:]
            if endpoint(shortened) == target:
                return (l + 1, r)
    return -1
```

**java**

```java
static int[] bruteForce(String s) {
    // Try every substring from shortest to longest, remove it, and check if the endpoint
    // of the shortened path still matches the original endpoint.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return new int[]{-1};
}
```

**cpp**

```cpp
vector<int> bruteForce(string s) {
    // Try every substring from shortest to longest, remove it, and check if the endpoint
    // of the shortened path still matches the original endpoint.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return {-1};
}
```

### Why the code is written this way

- Substring lengths are tried in increasing order, guaranteeing the first success found is the shortest possible.
- Every candidate removal is checked by fully resimulating the shortened path's endpoint.
- The search stops as soon as any valid substring of the current length is found.

---

## Analyze the Brute Force

This method is correct, since it tries every possible substring directly. But the number of substrings is proportional to the square of the path length, and resimulating the endpoint for each one adds another factor of the path length, making this approach far too slow for paths with up to 200000 steps.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the worst case, considering every substring and resimulating each one.  
> Space: O(n) per resimulated path.

The brute force wastes enormous effort resimulating overlapping paths from scratch. Tracking prefix coordinates once and reusing them to instantly recognize cancelling stretches removes nearly all of this redundant work.

---

## Optimize the Solution

Track the robot's coordinate after every prefix of the path in a single pass, using a hash map to remember the most recent step index at which each coordinate was seen, updating the best found gap whenever a coordinate repeats.

- Start at coordinate (0,0) at step 0, and record this as the most recent step seen at that coordinate.
- Walk through the path one step at a time, updating the current coordinate according to the character at that step.
- If the current coordinate has been seen before, compute the gap since its most recent occurrence, and update the best answer if this gap is smaller than any found so far.
- Update the most recent step index for the current coordinate to the current step, regardless of whether a match was found.
- After the full pass, report the shortest gap found as the answer, or -1 if no coordinate ever repeated.

---

## Optimized Solution

### Dry run for LURLLR

Starting at (0,0) at step 0, the coordinates after each step are (-1,0) at step 1, (-1,1) at step 2, (0,1) at step 3, (-1,1) at step 4, (-2,1) at step 5, and (-1,1) at step 6. At step 4, the coordinate (-1,1) matches its most recent occurrence at step 2, giving a gap of 2, the first candidate found. At step 6, the same coordinate (-1,1) matches its most recent occurrence, now updated to step 4, giving another gap of 2, which does not improve the best answer. The final answer is the substring from position 3 to position 4, a gap of 2, matching what we found earlier by hand.

### Why This Works

A stretch of the path can be safely removed exactly when its own net displacement is zero, which happens exactly when the coordinate before it starts matches the coordinate right after it ends. Scanning through prefix coordinates and remembering only the most recent occurrence of each one guarantees that every repeat found gives the tightest possible gap available at that point in the scan, since any earlier occurrence of the same coordinate would only produce a longer or equal gap.

![Tracking only the most recent occurrence of each coordinate guarantees every detected repeat gives the shortest possible gap at that point.](../images/cf-1296c-yet-another-walking-robot/1786229097224-479711442.png)

*Tracking only the most recent occurrence of each coordinate guarantees every detected repeat gives the shortest possible gap at that point.*

### Code walkthrough

**python**

```python
DELTA = {"L": (-1, 0), "R": (1, 0), "U": (0, 1), "D": (0, -1)}


def solve(s):
    n = len(s)
    x, y = 0, 0
    last_seen = {(0, 0): 0}
    best_len = None
    best_lr = None
    for i in range(1, n + 1):
        dx, dy = DELTA[s[i - 1]]
        x += dx
        y += dy
        if (x, y) in last_seen:
            l = last_seen[(x, y)]
            length = i - l
            if best_len is None or length < best_len:
                best_len = length
                best_lr = (l + 1, i)
        last_seen[(x, y)] = i
    return best_lr if best_lr is not None else -1
```

**java**

```java
static int[] solve(String s) {
    int n = s.length();
    int x = 0, y = 0;
    Map<Long, Integer> lastSeen = new HashMap<>();
    lastSeen.put(encode(0, 0), 0);
    int bestLen = -1, bestL = -1, bestR = -1;
    for (int i = 1; i <= n; i++) {
        char c = s.charAt(i - 1);
        if (c == 'L') x--; else if (c == 'R') x++; else if (c == 'U') y++; else y--;
        long key = encode(x, y);
        if (lastSeen.containsKey(key)) {
            int l = lastSeen.get(key);
            int length = i - l;
            if (bestLen == -1 || length < bestLen) { bestLen = length; bestL = l + 1; bestR = i; }
        }
        lastSeen.put(key, i);
    }
    return bestLen == -1 ? new int[]{-1} : new int[]{bestL, bestR};
}

static long encode(int x, int y) {
    return ((long) (x + 200001) << 20) | (y + 200001);
}
```

**cpp**

```cpp
pair<int,int> solve(string s) {
    int n = s.size();
    int x = 0, y = 0;
    unordered_map<long long, int> lastSeen;
    auto encode = [](int x, int y) { return ((long long)(x + 200001) << 20) | (y + 200001); };
    lastSeen[encode(0, 0)] = 0;
    int bestLen = -1, bestL = -1, bestR = -1;
    for (int i = 1; i <= n; i++) {
        char c = s[i - 1];
        if (c == 'L') x--; else if (c == 'R') x++; else if (c == 'U') y++; else y--;
        long long key = encode(x, y);
        auto it = lastSeen.find(key);
        if (it != lastSeen.end()) {
            int l = it->second;
            int length = i - l;
            if (bestLen == -1 || length < bestLen) { bestLen = length; bestL = l + 1; bestR = i; }
        }
        lastSeen[key] = i;
    }
    if (bestLen == -1) return {-1, -1};
    return {bestL, bestR};
}
```

---

## Further Optimization (If Possible)

The single pass through the path already looks at each step exactly once, using constant time hash map operations at each step. Since every character of the path must be read at least once to know the answer, this is already the fastest possible approach.

> **Why There Is Only One Real Rule Here**
> 
> Once the prefix coordinates are tracked with a hash map of most recent occurrences, the entire search collapses into one linear scan. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every substring, resimulate) | O(n cubed) | O(n) per resimulated path | Correct but far too slow for the given constraints. |
| Optimized (prefix coordinate hash map) | O(n) | O(n) | The expected answer, one linear pass with constant time lookups. |

---

## Key Takeaways

The core idea is that a substring can be removed without changing the endpoint exactly when its own net displacement is zero, and tracking prefix coordinates with a hash map of most recent occurrences finds the shortest such stretch in a single pass.

### Common Mistakes

- Forgetting to include the starting coordinate (0,0) at step 0 as an initial entry in the tracking map.
- Keeping every past occurrence of a coordinate instead of only the most recent one, missing the shortest possible gap.
- Mixing up 0-indexed step counts with the required 1-indexed output positions.
- Not updating the most recent occurrence for a coordinate after checking it, causing later gaps to be measured incorrectly.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Path never returns to any previous coordinate | No valid substring exists, report -1. |
| Entire path itself has zero net displacement | The whole path can be removed, one of the possible valid answers. |
| Path of length 1 | Never revisits a coordinate, always -1. |
| Multiple candidate substrings share the same shortest length | Any one of them is an acceptable answer. |

### Interview Tips

This problem rewards recognizing that a two dimensional movement problem reduces cleanly to a coordinate repetition search, much like the classic one dimensional shortest zero-sum subarray problem, just extended to two dimensions. Explaining why only the most recent occurrence of each coordinate needs to be remembered, rather than every occurrence, demonstrates a clear grasp of why the greedy single pass is both correct and optimal.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the robot could also move diagonally, think about how the coordinate tracking would need to account for the additional movement directions.  
>   
> If they say can you find all substrings achieving the minimum length, not just one, think about storing every occurrence of each coordinate instead of only the most recent.  
>   
> If they say what if multiple non-overlapping substrings could be removed instead of just one, think about how the problem would change into a more general interval selection question.

### Interview Follow up Questions

- How would you find every substring achieving the minimum removable length, not just one example?
- What changes if the robot moved on a three dimensional grid instead of two dimensions?
- Can you adapt this approach if removals were restricted to only a specific portion of the path?
- How would you solve this if you needed to answer many queries about different sub-ranges of the same path?

### Pattern Connections

- Shortest zero-sum subarray problems, where a hash map of prefix sums finds the tightest cancelling stretch in linear time.
- Coordinate tracking problems, where extending a one dimensional prefix sum idea to two dimensions solves a seemingly harder geometric question.
- Any problem where remembering only the most recent occurrence of a repeating state is enough to guarantee optimality.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, tracking prefix coordinates and their most recent occurrence in a single pass.

---

## Final Summary

- Pattern: shortest zero-net-displacement window using a prefix position hash map.
- Core Idea: a substring can be removed without changing the endpoint exactly when its own net displacement is zero, found by detecting repeated prefix coordinates.
- Time: O(n) for the optimized method. O(n cubed) for the brute force.
- Space: O(n) for the optimized method, to store prefix coordinates and their most recent occurrence.
- Most Important Observation: keeping only the most recent occurrence of each coordinate guarantees every detected repeat gives the shortest possible gap at that point.
- Interview Difficulty: medium, a clean two dimensional extension of the classic shortest zero-sum subarray pattern.
- One line memory trick: track every prefix coordinate, and the shortest repeat gap is the answer.

---

# Practice in the code editor

## Problem

There is a robot on a coordinate plane, initially at the point (0, 0). Its path is described by a string s of length n made of the characters 'L', 'R', 'U' and 'D'. From the point (x, y): 'L' moves it to (x - 1, y), 'R' to (x + 1, y), 'U' to (x, y + 1) and 'D' to (x, y - 1).

You must optimize the path by removing exactly one non-empty substring of s, but the final point of the robot must not change: if the original path ends at (x_e, y_e), the path after the removal must also end at (x_e, y_e). Remove the shortest possible non-empty substring with this property. It is possible that no such substring exists. The removed substring may be the whole string, leaving an empty path.

A substring of s is a string obtained by deleting some characters (possibly none) from the beginning and from the end of s. For example, the substrings of "LURLLR" include "LU", "LR", "LURLLR" and "URL", but not "RR" or "UL".

On Codeforces any shortest substring is accepted; here one specific answer is expected: among all shortest valid substrings, print the one with the smallest starting position l.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each test case takes two lines: the first contains an integer n, the length of the path, and the second contains the string s.

Output format: for each test case print one line: either two integers l and r (1 <= l <= r <= n), the 1-based start and end positions of the substring to remove, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  t = 2, cases = [[n = 4, s = "LRUD"], [n = 6, s = "LURLLR"]]
Output: 1 2
3 4
```

Case 1: removing "LR" (positions 1 to 2) does not change where the robot ends, and a single move always changes the endpoint, so length 2 is the shortest; "UD" at positions 3 to 4 also works, but l = 1 is smaller. Case 2: the robot is at (-1, 1) after both the 2nd and the 4th move, so removing positions 3 to 4 ("RL") keeps the endpoint.
**Example 2**

```
Input:  t = 1, n = 5, s = "UUUUU"
Output: -1
```

Every non-empty substring consists only of 'U' moves, so removing it lowers the final point. It is impossible.
**Example 3**

```
Input:  t = 1, n = 2, s = "RU"
Output: -1
```

Removing "R", "U" or "RU" always changes the final point (1, 1).

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 2 * 10^5`
- `s consists only of the characters 'L', 'R', 'U' and 'D'`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Removing a substring keeps the endpoint unchanged exactly when that substring's own net displacement is zero.

</details>

<details><summary>Hint 2</summary>

Track the robot's coordinate after every prefix of the path, and look for repeated coordinates.

</details>

<details><summary>Hint 3</summary>

Keep only the most recent occurrence of each coordinate in a hash map, updating the best gap whenever a repeat is found.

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
        // Track prefix coordinates in a hash map, find the shortest repeat gap.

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
            int n = Integer.parseInt(sc.nextLine().trim());
            String s = sc.nextLine().trim();

            // Write your solution here.
            // Track prefix coordinates in a hash map, find the shortest repeat gap.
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
        # Track prefix coordinates in a hash map, find the shortest repeat gap.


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
  // Track prefix coordinates in a hash map, find the shortest repeat gap.
}

```

## Sample test cases

**Test 1**

Input:

```
2
4
LRUD
6
LURLLR
```

Expected output:

```
1 2
3 4
```

