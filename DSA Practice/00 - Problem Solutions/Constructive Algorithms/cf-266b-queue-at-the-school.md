# Queue at the School

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: constructive algorithms, implementation · Category: Constructive Algorithms

> Simulate simultaneous boy-then-girl adjacent swaps in a queue over t seconds, skipping past freshly swapped positions to correctly model the simultaneity.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-266b-queue-at-the-school  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-266b-queue-at-the-school

## Problem Statement

A queue of n children, each either a boy marked B or a girl marked G, stands in a line. Every second, for each adjacent pair where a boy is immediately in front of a girl, the two swap places at the same instant, letting the girl move ahead. Given the initial arrangement and a number of seconds t, determine the arrangement after exactly t seconds.

![Boys standing directly in front of girls swap places with them every second, simultaneously across the whole line.](../images/cf-266b-queue-at-the-school/1786264101259-364671298.png)

*Boys standing directly in front of girls swap places with them every second, simultaneously across the whole line.*

| Field | Detail |
|---|---|
| Problem Summary | Simulate t seconds of simultaneous adjacent boy-then-girl swaps in a queue and report the final arrangement. |
| Input | Integers n and t, followed by a string s of length n made of the characters B and G. |
| Output | The string describing the arrangement after t seconds. |
| Constraints | n and t are both at most 50. |
| Requirements | All qualifying swaps within a second must be treated as happening at the same instant, not one after another. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct simulation with careful same-second, non-overlapping pair handling. |
| Difficulty | Beginner |
| Tags | Constructive Algorithms, Implementation |
| Interview Focus | Recognizing that a naive left-to-right swap pass can accidentally swap the same position twice within a single second, and avoiding that by skipping past any pair just swapped. |

---

## Understand the Problem

Since n and t are both capped at just 50, the total number of swaps to simulate is tiny, making a direct second-by-second simulation completely practical. The only real subtlety is that all qualifying swaps in a given second happen simultaneously, so a position that was just swapped into must not be swapped again within that same second.

> **A Simple Way to Picture This**
> 
> Picture a single frame of a video capturing everyone stepping forward at once, not one person at a time. If a boy just stepped back to let a girl through, that girl should not immediately trigger yet another swap with whoever is now behind her in that very same frame.

---

## Understand with Examples

### Example: n = 5, t = 1, s = BGGBG

Scanning left to right, position 1 is B and position 2 is G, so they swap, giving GB at the front. Position 3 is G already, so no swap there. Position 4 is B and position 5 is G, so they swap too. After one second, the arrangement becomes GBGGB, matching the expected output.

![Scanning left to right and swapping each qualifying boy-then-girl pair, then skipping past it, produces the correct result for one second.](../images/cf-266b-queue-at-the-school/1786264104630-267171250.png)

*Scanning left to right and swapping each qualifying boy-then-girl pair, then skipping past it, produces the correct result for one second.*

### Example: n = 5, t = 2, s = BGGBG

Continuing from the result after one second, GBGGB, running the same process again for the second second gives GGBGB, matching the expected output. Each additional second is simply one more independent pass over the current arrangement.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since n and t are both extremely small, at most 50 each, simulating every second directly is completely feasible without needing any clever shortcut.  
>   
> Observation 2: within a single second, every qualifying boy-then-girl pair swaps at the same instant, so scanning left to right and swapping greedily works correctly only if the position just swapped into is skipped rather than reconsidered immediately.  
>   
> Observation 3: repeating this one-second process exactly t times, updating the arrangement each time, produces the final answer directly.  
>   
> Observation 4: skipping ahead by two positions immediately after a swap, rather than by just one, is exactly what prevents a freshly swapped girl from being immediately swapped again with whoever now follows her.

![Repeating one second of simultaneous swaps exactly t times, skipping past each swapped pair, builds the final arrangement.](../images/cf-266b-queue-at-the-school/1786264106294-294569455.png)

*Repeating one second of simultaneous swaps exactly t times, skipping past each swapped pair, builds the final arrangement.*

This turns the whole problem into a direct simulation, one second at a time, scanning left to right and skipping past any pair just swapped to correctly capture the simultaneous nature of each second.

---

## Brute Force Solution

Since the constraints are already tiny, the direct simulation described above is also the natural brute force starting point, so this section instead considers a naive version that swaps one position at a time without skipping, to highlight why that naive version can be wrong.

### Step by step algorithm

- For each of the t seconds, scan the current arrangement from left to right.
- Whenever a boy is found immediately followed by a girl, swap them and move to the very next position.
- This naive version risks reconsidering a freshly swapped girl in the same second if the scan does not skip ahead correctly.
- After processing every second, report the resulting arrangement.

![A scan that fails to skip past a freshly swapped pair can accidentally apply more than one swap to the same girl within a single second.](../images/cf-266b-queue-at-the-school/1786264107909-389261637.png)

*A scan that fails to skip past a freshly swapped pair can accidentally apply more than one swap to the same girl within a single second.*

**python**

```python
def naive(n, t, s):
    s = list(s)
    for _ in range(t):
        i = 0
        while i < n - 1:
            if s[i] == "B" and s[i + 1] == "G":
                s[i], s[i + 1] = s[i + 1], s[i]
            i += 1
    return "".join(s)
```

**java**

```java
static String naive(int n, int t, String s) {
    char[] a = s.toCharArray();
    for (int sec = 0; sec < t; sec++) {
        for (int i = 0; i < n - 1; i++) {
            if (a[i] == 'B' && a[i + 1] == 'G') {
                char tmp = a[i]; a[i] = a[i + 1]; a[i + 1] = tmp;
            }
        }
    }
    return new String(a);
}
```

**cpp**

```cpp
string naive(int n, int t, string s) {
    for (int sec = 0; sec < t; sec++) {
        for (int i = 0; i < n - 1; i++) {
            if (s[i] == 'B' && s[i + 1] == 'G') {
                swap(s[i], s[i + 1]);
            }
        }
    }
    return s;
}
```

### Why the code is written this way

- The scan checks each adjacent pair moving strictly left to right, one position at a time.
- Whenever a boy immediately precedes a girl, the two are swapped in place.
- The index always advances by exactly one position after every step, regardless of whether a swap just happened.

---

## Analyze the Brute Force

This naive version is fast enough given the tiny constraints, but it is not actually correct. Advancing by only one position after a swap allows the just-swapped girl to be immediately compared against the next position in the very same second, potentially triggering a second swap that should not happen until the following second.

> **Time and Space Complexity**
> 
> Time: O(n times t), fast enough regardless.  
> Space: O(n) for the arrangement.

Tracing through example one, BGGBG with t = 1, the naive version would swap positions 1 and 2 to get GBGGB, then immediately check the new position 2, which is B, against position 3, G, triggering a second unwanted swap within the same second. The correct approach must skip past any pair just swapped.

---

## Optimize the Solution

Fix the naive scan by skipping two positions ahead immediately after any swap, rather than always advancing by exactly one.

- Scan the current arrangement from left to right using an index that can be advanced by different amounts.
- Whenever a boy is found immediately followed by a girl, swap the two and advance the index by two positions, skipping past both.
- Whenever no swap happens at the current position, advance the index by just one position as usual.
- Repeat this scan exactly t times, once per second, to build the final arrangement.

---

## Optimized Solution

### Dry run for n = 5, t = 1, s = BGGBG

Starting the scan at position 1, B is found followed by G at position 2, so they swap, giving GB at the front, and the index jumps to position 3, skipping past both swapped positions. Position 3 holds G, no swap needed, advancing to position 4. Position 4 is B followed by G at position 5, so they swap too. After this single pass, the arrangement is GBGGB, matching the expected output exactly, with no unwanted double swap.

### Why This Works

Skipping two positions ahead immediately after a swap guarantees that a girl who was just moved forward is never reconsidered for another swap within that same second, correctly modeling the simultaneous nature of every second's swaps. Since t is capped at just 50 and each second only requires a single linear scan, repeating this process t times remains extremely fast.

![Advancing by two positions after every swap correctly prevents any position from participating in more than one swap per second.](../images/cf-266b-queue-at-the-school/1786264109819-750697069.png)

*Advancing by two positions after every swap correctly prevents any position from participating in more than one swap per second.*

### Code walkthrough

**python**

```python
def solve(n, t, s):
    a = list(s)
    for _ in range(t):
        i = 0
        while i < n - 1:
            if a[i] == "B" and a[i + 1] == "G":
                a[i], a[i + 1] = a[i + 1], a[i]
                i += 2
            else:
                i += 1
    return "".join(a)
```

**java**

```java
static String solve(int n, int t, String s) {
    char[] a = s.toCharArray();
    for (int sec = 0; sec < t; sec++) {
        int i = 0;
        while (i < n - 1) {
            if (a[i] == 'B' && a[i + 1] == 'G') {
                char tmp = a[i]; a[i] = a[i + 1]; a[i + 1] = tmp;
                i += 2;
            } else {
                i += 1;
            }
        }
    }
    return new String(a);
}
```

**cpp**

```cpp
string solve(int n, int t, string s) {
    for (int sec = 0; sec < t; sec++) {
        int i = 0;
        while (i < n - 1) {
            if (s[i] == 'B' && s[i + 1] == 'G') {
                swap(s[i], s[i + 1]);
                i += 2;
            } else {
                i += 1;
            }
        }
    }
    return s;
}
```

---

## Further Optimization (If Possible)

Since n and t are both capped at just 50, the total work across every second is already tiny, on the order of 2500 character comparisons at most. There is no meaningful further optimization to pursue, since the current approach already runs comfortably within any reasonable time limit.

> **Why There Is Only One Real Rule Here**
> 
> The only correctness rule needed is skipping past a position just swapped into. Once that rule is applied, the simulation is already as simple and efficient as it needs to be.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Naive (advance by one always) | O(n times t) | O(n) | Fast but incorrect, since it can apply more than one swap to the same girl within a single second. |
| Optimized (skip two after a swap) | O(n times t) | O(n) | The expected answer, correctly modeling simultaneous swaps. |

---

## Key Takeaways

The core idea is that simulating each second directly is entirely practical given the tiny constraints, but correctness depends entirely on skipping past any position just swapped into, so that no one participates in more than one swap within the same second.

### Common Mistakes

- Advancing the scan index by only one position after a swap, allowing a freshly swapped girl to trigger a second unwanted swap in the same second.
- Modifying the arrangement in place while still scanning it for the current second, rather than clearly finishing one full second before starting the next.
- Off-by-one errors when checking the last valid pair of positions near the end of the line.

### Edge Cases

| Case | Detail |
|---|---|
| t equals 0 | No seconds pass, and the arrangement should be reported exactly as given. |
| All boys or all girls | No qualifying pair exists, and the arrangement never changes across any number of seconds. |
| A single child | No adjacent pair exists at all, so nothing changes regardless of t. |
| Arrangement stabilizes before t seconds | Once no boy is immediately followed by a girl, running further seconds no longer changes anything. |

### Interview Tips

This problem rewards careful attention to the meaning of simultaneous, since a natural first attempt at simulation often silently violates it. Explaining clearly why the scan must skip two positions after a swap, using a concrete example to show the naive version failing, demonstrates a solid grasp of the subtlety involved.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the queue also had a third kind of child, think about how the swap condition generalizes to whichever adjacent pair is defined as needing to swap.  
>   
> If they say can you do this without allocating a new array each second, think about updating the arrangement in place using the same skip-ahead scanning rule.  
>   
> If they say what if t could be extremely large, think about detecting when the arrangement stabilizes and stopping early, since further seconds would then do nothing.

### Interview Follow up Questions

- How would you detect early that the arrangement has stabilized and no longer changes across further seconds?
- What changes if instead of a single swap rule, multiple different swap conditions applied simultaneously?
- Can you solve this without allocating a new list or string on every single second?
- How would you extend this to a two dimensional grid instead of a single line?

### Pattern Connections

- Cellular automaton style simulation problems, where every cell updates simultaneously based on its neighbors.
- Careful in-place array simulation problems, where advancing an index correctly after a modification is essential for correctness.
- Small constraint direct simulation problems, where brute force time complexity is not the concern, but correctness of the update rule is.

> **Complexity Summary**
> 
> The optimized method runs in O(n times t) time and O(n) space, comfortably fast given the tiny constraints.

---

## Final Summary

- Pattern: direct simulation with careful same-second, non-overlapping pair handling.
- Core Idea: scan left to right each second, swapping every boy-then-girl pair and skipping past it, correctly modeling simultaneous swaps.
- Time: O(n times t) for the optimized method, identical for the naive but incorrect version.
- Space: O(n) for storing the arrangement.
- Most Important Observation: a position just swapped into must be skipped rather than reconsidered within the same second.
- Interview Difficulty: easy, a good warm up problem for careful simulation reasoning.
- One line memory trick: swap and skip two, not one, to keep every second truly simultaneous.

---

# Practice in the code editor

## Problem

During the break, n schoolchildren, boys and girls, formed a queue in the canteen. Positions in the queue are numbered from 1 to n, and the child at position 1 is served first. After a while the boys started to feel awkward standing in front of the girls, so they began to let the girls move forward each second.

The process works like this. If at time x a boy stands at position i and a girl stands at position i + 1, then at time x + 1 the girl stands at position i and the boy stands at position i + 1. All such swaps in one second happen at the same time and are decided by the queue at time x, so a child moves by at most one position per second. For example, in "BGG" only the first boy and the first girl swap during one second, giving "GBG".

You are given the initial arrangement of the queue at time 0 and an integer t. Determine how the queue looks after t seconds.

Input format: the first line contains two integers n and t, the number of children and the number of seconds. The second line contains a string s of length n, where the i-th character is "B" if a boy stands at position i and "G" if a girl stands there.

Output format: print the string of n characters that describes the queue after t seconds, in the same B and G notation.

## Examples

**Example 1**

```
Input:  n = 5, t = 1, s = "BGGBG"
Output: "GBGGB"
```

At time 0 a boy stands in front of a girl at positions 1 and 2 and at positions 4 and 5. Both pairs swap at the same time, giving GBGGB.
**Example 2**

```
Input:  n = 5, t = 2, s = "BGGBG"
Output: "GGBGB"
```

After the first second the queue is GBGGB. Now the only boy directly in front of a girl is at position 2, so positions 2 and 3 swap and the queue becomes GGBGB.
**Example 3**

```
Input:  n = 4, t = 1, s = "GGGB"
Output: "GGGB"
```

The only boy is already last, so no boy stands in front of a girl and the queue does not change.

## Constraints

- `1 <= n, t <= 50`
- `s consists only of the characters B and G`

## Hints

<details><summary>Hint 1</summary>

Simulate each second directly, since n and t are both tiny.

</details>

<details><summary>Hint 2</summary>

Within one second, every qualifying swap happens simultaneously, not one after another.

</details>

<details><summary>Hint 3</summary>

After swapping a pair, skip two positions ahead instead of one, so the freshly swapped girl is not reconsidered.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, t;
    string s;
    cin >> n >> t >> s;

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
        int n = sc.nextInt(), t = sc.nextInt();
        String s = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, t = map(int, input().split())
    s = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, t] = lines[0].split(' ').map(Number);
const s = lines[1].trim();

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 1
BGGBG
```

Expected output:

```
GBGGB
```
**Test 2**

Input:

```
5 2
BGGBG
```

Expected output:

```
GGBGB
```
**Test 3**

Input:

```
4 1
GGGB
```

Expected output:

```
GGGB
```

