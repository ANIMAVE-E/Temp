# Light It Up

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: dynamic-programming, prefix-sums, greedy · Category: Dynamic Programming

> Find the maximum total lit time achievable by inserting at most 1 new flip moment into a lamp's program, using prefix sum analysis to check the 2 extreme ends of every interval efficiently.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1000b-light-it-up  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1000b-light-it-up

## Problem Statement

A smart lamp turns on at moment 0, follows a program of flip times, and turns off at moment M regardless of its current state. The lamp starts lit, and flips its state at every given program moment. At most 1 additional flip moment can be inserted anywhere into the program, keeping it strictly increasing. Find the maximum possible total time the lamp stays lit.

![Inserting a new flip moment splits the interval it falls within, and flips the lit or unlit status of every single moment that comes afterward.](../images/cf-1000b-light-it-up/1786306345482-352840032.png)

*Inserting a new flip moment splits the interval it falls within, and flips the lit or unlit status of every single moment that comes afterward.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum total lit time achievable by inserting at most 1 new flip moment into the lamp's existing program. |
| Input | The program length and power off moment, followed by the existing strictly increasing flip moments. |
| Output | The maximum achievable total lit time. |
| Constraints | Program length up to 100000, with the power off moment up to 1000000000. |
| Requirements | Inserting a point keeps the program strictly increasing, and it flips every subsequent moment's state, not just the interval it lands in. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix sum analysis combined with a per interval optimal insertion position, since inserting a point flips every subsequent interval's contribution, and the best insertion point within any single interval always sits at one of its 2 extreme ends. |
| Difficulty | Advanced |
| Tags | Dynamic Programming, Prefix Sums, Greedy |
| Interview Focus | Recognizing that inserting a new flip point does not just split its local interval but flips the state of every interval coming afterward, and deriving a formula involving only the lit time accumulated before the insertion point to efficiently evaluate every possible insertion position. |

---

## Understand the Problem

Without any insertion, the lamp's total lit time is simply the sum of every interval where its state is on, alternating starting from on at moment 0. Inserting a new flip point at some moment x leaves everything strictly before x completely unchanged, but flips the state of everything from x onward, since there is now 1 additional toggle earlier in the sequence affecting every subsequent interval's parity. This means the new total lit time can be expressed using only the lit time accumulated strictly before x, combined with the fact that the remaining time from x to M, under this flipped parity, contributes exactly its total duration minus whatever was originally lit during that same remaining stretch.

> **A Simple Way to Picture This**
> 
> Picture a light switch being flicked on and off following a fixed schedule, then suddenly deciding to add 1 extra flick somewhere along the way. Everything before that extra flick stays exactly as originally planned, but everything from that point onward gets its entire on and off pattern swapped, since there is now 1 more flick earlier in the sequence shifting everything after it.

---

## Understand with Examples

### Example: program [4, 6, 7], power off at moment 10

Without any insertion, the lamp is lit from 0 to 4, off from 4 to 6, lit from 6 to 7, and off from 7 to 10, giving a total lit time of 4 plus 1, which is 5. Inserting a new flip point at moment 3 keeps the lamp lit from 0 to 3 unchanged, but flips everything afterward, turning off from 3 to 4, on from 4 to 6, off from 6 to 7, and on from 7 to 10, giving a new total lit time of 3 plus 2 plus 3, which is exactly 8, matching the expected output.

![Inserting a flip point near the end of an already lit interval extends that lit portion while also flipping every subsequent interval's state favorably.](../images/cf-1000b-light-it-up/1786306347962-751215955.png)

*Inserting a flip point near the end of an already lit interval extends that lit portion while also flipping every subsequent interval's state favorably.*

### Example: program [3, 4], power off at moment 7

Without any insertion, the lamp is lit from 0 to 3, off from 3 to 4, and lit from 4 to 7, giving a total lit time of 3 plus 3, which is exactly 6. Checking every possible insertion position confirms that no single additional flip point can improve upon this total, since inserting anywhere either shortens an already lit portion or does not sufficiently extend the flipped remainder, matching the expected output of 6, meaning the program should be left untouched.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: inserting a new flip point at moment x leaves the lit time strictly before x completely unaffected, since nothing about the schedule changes before that point.  
>   
> Observation 2: everything from x onward has its state flipped compared to the original schedule, meaning the new lit contribution from x to the end equals the total remaining duration minus whatever was originally lit during that same stretch.  
>   
> Observation 3: expressing the new total lit time purely in terms of the lit time accumulated before x reveals that within any single original interval, this expression changes linearly as x moves through it, meaning the best choice within that interval always sits at 1 of its 2 extreme ends.  
>   
> Observation 4: checking both extreme ends of every original interval, along with the option of not inserting anything at all, and taking the best result found, directly gives the maximum achievable lit time.

![Within any single original interval, the new total lit time changes linearly with the insertion position, so only the 2 extreme ends of each interval ever need to be checked.](../images/cf-1000b-light-it-up/1786306350394-18851753.png)

*Within any single original interval, the new total lit time changes linearly with the insertion position, so only the 2 extreme ends of each interval ever need to be checked.*

This turns the whole problem into a prefix sum based formula evaluated at just 2 candidate positions per original interval, combined with the option of leaving the program entirely unchanged.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try inserting a new flip point at every single possible integer moment between 0 and M, recomputing the entire lamp schedule and its total lit time from scratch for each attempted insertion.

### Step by step algorithm

- For every possible integer moment not already present in the program, temporarily insert it into a sorted copy of the program.
- Recompute the lamp's full lit and unlit schedule using this modified program from scratch.
- Sum the total lit time for this specific modified program.
- Track the largest total lit time found across every attempted insertion, including the option of leaving the program unchanged.

![Recomputing the entire schedule from scratch for every single possible insertion point works correctly but repeats an enormous amount of overlapping computation.](../images/cf-1000b-light-it-up/1786306351880-319325594.png)

*Recomputing the entire schedule from scratch for every single possible insertion point works correctly but repeats an enormous amount of overlapping computation.*

**python**

```python
def brute_force(n, M, a):
    def lit_time(prog):
        points = [0] + prog + [M]
        total = 0
        for i in range(len(points) - 1):
            if i % 2 == 0:
                total += points[i + 1] - points[i]
        return total

    best = lit_time(a)
    existing = set(a)
    for x in range(1, M):
        if x in existing:
            continue
        new_prog = sorted(a + [x])
        best = max(best, lit_time(new_prog))
    return best
```

**java**

```java
static long bruteForce(int n, long M, long[] a) {
    // Try every possible insertion point, recomputing the full
    // schedule and its total lit time from scratch each time.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(int n, long long M, vector<long long>& a) {
    // Try every possible insertion point, recomputing the full
    // schedule and its total lit time from scratch each time.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible integer insertion point is directly tried, one at a time, across the entire allowed range.
- The full lamp schedule is recomputed completely from scratch for every single attempted insertion.
- The largest total lit time found across every attempt, including leaving the program unchanged, becomes the final answer.

---

## Analyze the Brute Force

This method is correct but far too slow, since trying every possible integer insertion point directly, and recomputing the entire schedule for each one, costs time proportional to the power off moment itself multiplied by the program length, becoming completely infeasible when the power off moment can be as large as 1000000000.

> **Time and Space Complexity**
> 
> Time: O(M times n) in the worst case, entirely impractical for large values of M.  
> Space: O(n) for storing the modified program during each attempt.

The repeated full schedule recomputation for every single candidate insertion point is the clear bottleneck, and recognizing that only 2 specific candidate positions per original interval ever need to be checked, using an efficient prefix sum based formula, avoids this massive repeated work entirely.

---

## Optimize the Solution

Compute the original total lit time and the lit time accumulated up to every original boundary point, then evaluate a direct formula at just 2 candidate insertion positions within every original interval, tracking the best total lit time found.

- Compute the original total lit time by summing every interval where the lamp is on, alternating starting from on at moment 0.
- Compute the lit time accumulated strictly before every original boundary point using a running prefix sum.
- For every original interval, evaluate the new total lit time formula at whichever extreme end of that interval is the better candidate, based on whether the interval is currently lit or unlit.
- Track the largest value found across every candidate position, along with the option of leaving the program entirely unchanged, as the final answer.

---

## Optimized Solution

### Dry run for program [4, 6, 7], power off at moment 10

The original total lit time is 4 plus 1, which is 5. Checking the first interval, from 0 to 4, which is currently lit, the best candidate insertion point sits near its end, at moment 3, giving a lit time before this point of 3. Applying the formula using this candidate produces a new total lit time of exactly 8. Checking every other interval's best candidate produces results no better than this, so the final answer becomes 8, matching the expected output.

### Why This Works

Since the new total lit time can be expressed purely as a function of the lit time accumulated before the insertion point, and this expression changes linearly as the insertion point moves through any single original interval, either strictly increasing throughout a lit interval or strictly decreasing throughout an unlit interval, the best possible value within any interval must always occur at 1 of its 2 extreme ends. Checking both relevant extreme ends across every original interval, alongside the baseline option of no insertion at all, guarantees the true global maximum is found without ever needing to check every individual moment directly.

![Since the lit time formula changes linearly within each interval, only its 2 extreme ends ever need to be checked to find the true optimal insertion point.](../images/cf-1000b-light-it-up/1786306353458-635703273.png)

*Since the lit time formula changes linearly within each interval, only its 2 extreme ends ever need to be checked to find the true optimal insertion point.*

### Code walkthrough

**python**

```python
def solve(n, M, a):
    b = [0] + a + [M]
    total_intervals = n + 1

    original_lit = 0
    lit_before = [0] * (total_intervals + 1)
    for i in range(total_intervals):
        length = b[i + 1] - b[i]
        if i % 2 == 0:
            original_lit += length
        lit_before[i + 1] = lit_before[i] + (length if i % 2 == 0 else 0)

    best = original_lit
    for i in range(total_intervals):
        length = b[i + 1] - b[i]
        if length < 2:
            continue
        if i % 2 == 0:
            x = b[i + 1] - 1
            lb = lit_before[i] + (x - b[i])
        else:
            x = b[i] + 1
            lb = lit_before[i]
        candidate = 2 * lb + M - x - original_lit
        best = max(best, candidate)

    return best
```

**java**

```java
static long solve(int n, long M, long[] a) {
    // Compute original lit time and prefix lit sums, then evaluate
    // the formula at the best extreme end of every interval.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
long long solve(int n, long long M, vector<long long>& a) {
    // Compute original lit time and prefix lit sums, then evaluate
    // the formula at the best extreme end of every interval.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since computing the original lit time and the prefix lit sums only requires a single linear pass over the program, and evaluating the formula at 2 candidate positions per interval also only requires another linear pass, this approach already runs in time directly proportional to the program length, matching the theoretical lower bound since every interval must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the prefix lit sums are correctly computed, evaluating the direct formula at just the 2 relevant extreme ends of every interval is already the simplest possible way to find the true maximum achievable lit time.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible insertion point directly) | O(M times n) | O(n) | Correct but entirely infeasible for large values of M. |
| Optimized (prefix sums with per interval extreme end checking) | O(n) | O(n) | The expected answer, cleanly demonstrating prefix sum analysis combined with a linear per interval insight. |

---

## Key Takeaways

The core idea is that inserting a flip point flips every subsequent interval's state, and expressing the resulting total lit time purely through the lit time accumulated before the insertion point reveals a linear relationship within every original interval, meaning only its 2 extreme ends ever need to be checked to find the true optimum.

### Common Mistakes

- Assuming insertion only affects its own local interval, forgetting that it flips every subsequent interval's state as well.
- Checking only the middle or an arbitrary position within each interval instead of specifically its 2 relevant extreme ends.
- Forgetting to also consider the baseline option of not inserting anything at all, which can sometimes already be optimal.
- Skipping intervals with a length of exactly 1, where no valid distinct integer insertion point actually exists within them.

### Edge Cases

| Case | Detail |
|---|---|
| Every interval already has length exactly 1 | No valid insertion point exists anywhere, so the answer is always simply the original lit time. |
| A very long single lit interval at the very start | The best insertion point sits right near its end, maximizing the beneficial flip of everything afterward. |
| A very long single unlit interval right before the end | The best insertion point sits right near its beginning, minimizing how much originally lit time gets flipped away. |
| The optimal answer is to leave the program completely untouched | The baseline original lit time candidate must still be correctly considered alongside every insertion candidate. |

### Interview Tips

This problem rewards recognizing the somewhat subtle but crucial fact that a single insertion flips every subsequent interval, not just its own local one, and translating this insight into a clean formula depending only on the lit time accumulated before the insertion point. Clearly explaining why this formula behaves linearly within each interval, and therefore only needs checking at 2 extreme positions, demonstrates strong analytical reasoning applied to an initially deceptive problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if more than 1 insertion were allowed, think about how the flipping effect would compound with each additional insertion, likely requiring a more involved dynamic programming formulation.  
>   
> If they say can you also report the actual chosen insertion point, not just the resulting lit time, think about tracking which specific candidate position produced the best result during the linear scan.  
>   
> If they say what if removals were also allowed instead of only insertions, think about how removing a point would similarly flip every subsequent interval, requiring a similar but distinct formula.

### Interview Follow up Questions

- How would this problem change if more than 1 insertion were allowed?
- Can you also report the actual chosen insertion point that achieves the maximum lit time, not just the value itself?
- What if removals from the program were also allowed instead of only insertions, how would the approach change?
- How would you formally prove that only the 2 extreme ends of each interval ever need to be checked?

### Pattern Connections

- Prefix sum analysis generally, a foundational technique whenever a modification's effect can be expressed purely in terms of accumulated values before a certain point.
- Linear function optimization over a bounded interval, where checking only the extreme endpoints is sufficient once linearity is established.
- State flipping problems, a recurring pattern in scheduling and toggle based problems where a single change ripples forward through the rest of a sequence.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time for both the prefix sum computation and the per interval candidate evaluation, using O(n) space for the prefix sums.

---

## Final Summary

- Pattern: prefix sum analysis combined with checking the 2 extreme ends of every interval as candidate insertion points.
- Core Idea: inserting a flip point flips the state of every subsequent interval, not just its own local one.
- Time: O(n) for the optimized method, compared to O(M times n) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: the resulting lit time formula behaves linearly within each interval, so only its 2 extreme ends matter.
- Interview Difficulty: advanced, requiring the specific insight about flipping subsequent intervals combined with prefix sum reasoning.
- One line memory trick: check both extreme ends of every interval using the prefix lit sum formula, plus the no insertion baseline.

---

# Practice in the code editor

## Problem

Recently you bought a brand new smart lamp with programming features. Every day it turns power on at moment 0 and turns power off at moment M. The lamp also lets you set a program that switches its state between "lights on" and "lights off". Unfortunately, some program is already installed into the lamp.

The program is an array a of length n that is good: 0 < a_1 < a_2 < ... < a_n < M, and every a_i is an integer. The lamp turns on at moment 0, and at every moment a_i it flips its state to the opposite one (on becomes off, off becomes on). Flipping happens instantly. Regardless of its current state, the lamp turns off at moment M.

You may insert at most one new integer x into the program, at any position (also before a_1 or after a_n), so long as the program stays good: still strictly increasing and still strictly between 0 and M. You may also leave the program unchanged.

Find the maximum possible total time during which the lamp is lit, that is, the total length of all time intervals inside [0, M] when the lamp is on.

Input format: The first line contains two integers n and M. The second line contains n integers a_1, a_2, ..., a_n, the already installed program.

Output format: Print a single integer, the maximum possible total time of the lamp being lit.

## Examples

**Example 1**

```
Input:  n = 3, M = 10, a = [4,6,7]
Output: 8
```

Without changes the lamp is lit on [0,4) and [6,7), total 5. Inserting x = 3 gives the program [3,4,6,7]; the lamp is lit on [0,3), [4,6) and [7,10), total 3 + 2 + 3 = 8, which is the best possible.
**Example 2**

```
Input:  n = 2, M = 7, a = [3,4]
Output: 6
```

The lamp is lit on [0,3) and [4,7), total 6. Every possible insertion turns off more lit time than it gains, so it is best not to insert anything.

## Constraints

- `1 <= n <= 10^5`
- `2 <= M <= 10^9`
- `0 < a_1 < a_2 < ... < a_n < M`

## Hints

<details><summary>Hint 1</summary>

Inserting a point flips every subsequent interval's state, not just its own.

</details>

<details><summary>Hint 2</summary>

Express the new lit time using only the lit time accumulated before the insertion point.

</details>

<details><summary>Hint 3</summary>

This formula is linear within each interval, so only its 2 extreme ends need checking.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long M;
    cin >> n >> M;
    vector<long long> a(n);
    for (auto &x : a) cin >> x;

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
        int n = sc.nextInt();
        long M = sc.nextLong();
        long[] a = new long[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextLong();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, M = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, M] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 10
4 6 7
```

Expected output:

```
8
```
**Test 2**

Input:

```
2 7
3 4
```

Expected output:

```
6
```

