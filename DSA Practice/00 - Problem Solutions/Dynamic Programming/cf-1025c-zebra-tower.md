# Zebra

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: strings, two-pointers, circular-array · Category: Dynamic Programming

> Find the longest alternating run achievable in a black and white string, allowing repeated split-and-double-reversal operations, using the circular string doubling technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1025c-zebra-tower  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1025c-zebra-tower

## Problem Statement

Given a string made only of the letters b and w, representing black and white plasticine strips, find the longest contiguous run of alternating colors, a zebra, that can be formed. Before selecting the zebra, any number of times, the string can be split at some position into 2 parts, each part reversed, and then stuck back together in the same order.

![Repeatedly splitting the string into 2 parts and reversing each one before rejoining them turns out to make every possible rotation of the original string reachable.](../images/cf-1025c-zebra-tower/1786305489303-976490371.png)

*Repeatedly splitting the string into 2 parts and reversing each one before rejoining them turns out to make every possible rotation of the original string reachable.*

| Field | Detail |
|---|---|
| Problem Summary | Find the longest alternating contiguous run achievable, allowing the string to first be transformed through repeated split and double reversal operations. |
| Input | A string of only the characters b and w. |
| Output | The maximum possible zebra length achievable. |
| Constraints | String length up to 100000. |
| Requirements | The split and double reversal operation can be applied any number of times, including zero. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Circular string technique, doubling the string to represent every possible rotation, then finding the longest alternating run within this doubled string, capped at the original string's length. |
| Difficulty | Advanced |
| Tags | Strings, Two Pointers, Circular Array |
| Interview Focus | Recognizing that repeatedly splitting the string and reversing both halves before rejoining them is capable of producing every possible rotation of the original string, transforming the problem into a classic circular string longest alternating run computation. |

---

## Understand the Problem

Splitting the string at some position and reversing both resulting pieces before rejoining them, repeated any number of times, is capable of producing every single rotation of the original string, meaning the string can effectively be treated as circular for the purposes of this problem. Once this is understood, the problem becomes finding the longest alternating run of colors considering the string as wrapping around from its end back to its beginning, which is a classic technique solved by examining the string doubled with itself and finding the longest alternating stretch within that doubled version, while never allowing the answer to exceed the original string's own length.

> **A Simple Way to Picture This**
> 
> Picture a string of colored beads arranged not in a straight line but around a circle instead, since the splitting and flipping operation effectively lets any starting point along the original line become the new beginning. Finding the longest smoothly alternating stretch of beads around this circle is exactly the same as finding the longest alternating stretch in the line written out twice in a row.

---

## Understand with Examples

### Example: string bwwwbwwbw

Considering the string as circular, wrapping its end back around to its beginning, reveals a longer alternating stretch than what exists in the original straight line reading alone. Doubling the string and searching for the longest alternating run within it, while capping the result at the original string's length of 9, finds a stretch of exactly 5 alternating characters, matching the expected output.

![Considering the string as circular, by examining it doubled with itself, reveals a longer alternating stretch than reading the original string in a straight line alone.](../images/cf-1025c-zebra-tower/1786305491653-227268882.png)

*Considering the string as circular, by examining it doubled with itself, reveals a longer alternating stretch than reading the original string in a straight line alone.*

### Example: string bwwbwwb

Examining this string both in its original straight line form and as a circular wraparound, the longest alternating stretch found in either case remains exactly 3 characters long, meaning no operation can actually improve upon what is already achievable directly, matching the expected output of 3.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the split and double reversal operation, applied repeatedly, is capable of producing every possible rotation of the original string, making the string effectively circular for this problem's purposes.  
>   
> Observation 2: the longest alternating run in a circular string can be found by examining the string written out twice in a row, since any wraparound stretch appears as a normal contiguous stretch somewhere within this doubled version.  
>   
> Observation 3: the found alternating run length must never be allowed to exceed the original string's own length, since a stretch cannot meaningfully wrap around more than once.  
>   
> Observation 4: a single linear scan through the doubled string, tracking the current alternating run length and resetting it whenever 2 consecutive characters match, directly finds the answer.

![Treating the string as circular by examining it doubled with itself, then capping the result at the original length, directly finds the true maximum zebra length.](../images/cf-1025c-zebra-tower/1786305493349-431652814.png)

*Treating the string as circular by examining it doubled with itself, then capping the result at the original length, directly finds the true maximum zebra length.*

This turns the whole problem into a single linear scan over the doubled string, tracking the longest alternating run found, capped appropriately at the original string's length.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate every possible sequence of split and double reversal operations, tracking every distinct string reachable this way, and searching for the longest alternating run across every single reachable version.

### Step by step algorithm

- Starting from the original string, apply the split and double reversal operation at every possible split position to generate new candidate strings.
- Continue applying this operation repeatedly to every newly generated string, tracking every distinct string ever reached.
- For every distinct string reached, compute its longest alternating contiguous run directly.
- Report the largest alternating run length found across every single reachable string.

![Directly simulating every possible sequence of operations works correctly in principle but explores an enormous number of reachable strings unnecessarily.](../images/cf-1025c-zebra-tower/1786305495001-406709581.png)

*Directly simulating every possible sequence of operations works correctly in principle but explores an enormous number of reachable strings unnecessarily.*

**python**

```python
def brute_force(s):
    def longest_run(t):
        best = 1
        run = 1
        for i in range(1, len(t)):
            run = run + 1 if t[i] != t[i - 1] else 1
            best = max(best, run)
        return best

    def op(t, k):
        return t[:k][::-1] + t[k:][::-1]

    seen = {s}
    frontier = [s]
    for _ in range(6):
        new_frontier = []
        for cur in frontier:
            for k in range(len(cur) + 1):
                nxt = op(cur, k)
                if nxt not in seen:
                    seen.add(nxt)
                    new_frontier.append(nxt)
        frontier = new_frontier

    return max(longest_run(t) for t in seen)
```

**java**

```java
static int bruteForce(String s) {
    // Simulate every possible sequence of split and double reversal
    // operations, tracking every reachable string.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 1;
}
```

**cpp**

```cpp
int bruteForce(string s) {
    // Simulate every possible sequence of split and double reversal
    // operations, tracking every reachable string.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 1;
}
```

### Why the code is written this way

- Every possible split position is tried at every step, generating a rapidly growing set of newly reachable strings.
- Every distinct string ever reached is checked directly for its own longest alternating run.
- This approach becomes impractical extremely quickly, since the number of distinct reachable strings grows very rapidly with each additional operation applied.

---

## Analyze the Brute Force

This method is correct in principle but far too slow, since exploring every possible sequence of operations generates an explosively growing number of distinct reachable strings, making this approach completely impractical beyond only the smallest possible inputs.

> **Time and Space Complexity**
> 
> Time: grows extremely rapidly with the number of operations explored, entirely impractical for real input sizes.  
> Space: grows just as rapidly, tracking every distinct reachable string.

The key insight that makes this problem tractable is recognizing that the entire set of operations, no matter how many times applied, only ever produces rotations of the original string, entirely avoiding the need to explore any actual sequence of operations directly.

---

## Optimize the Solution

Double the original string to represent every possible rotation, scan through this doubled string tracking the longest alternating run found, and cap the final answer at the original string's own length.

- Create a doubled version of the string by concatenating it with itself.
- Scan through this doubled string, tracking a running alternating run length, resetting it to 1 whenever 2 consecutive characters match.
- Track the largest running alternating run length seen throughout this scan.
- Cap this largest value at the original string's length before reporting it as the final answer.

---

## Optimized Solution

### Dry run for string bwwwbwwbw

Doubling the string gives bwwwbwwbwbwwwbwwbw. Scanning through this doubled string, the alternating run length grows and resets at various points as matching consecutive characters are encountered, and at some point during the scan, a run of exactly 5 alternating characters is found, wrapping across what was originally the end and beginning of the string. Since this run length, 5, does not exceed the original string's length of 9, it is reported directly as the final answer, matching the expected output.

### Why This Works

Since the split and double reversal operation is capable of producing every possible rotation of the original string, considering the string as circular correctly captures every achievable arrangement. Doubling the string and scanning for the longest alternating run within it correctly finds every possible wraparound stretch, since any circular stretch appears as an ordinary contiguous stretch somewhere within the doubled version, and capping the result at the original length correctly prevents counting any stretch that would need to wrap around more than once.

![Scanning the doubled string for the longest alternating run correctly captures every possible circular wraparound stretch achievable through the allowed operations.](../images/cf-1025c-zebra-tower/1786305496694-970673964.png)

*Scanning the doubled string for the longest alternating run correctly captures every possible circular wraparound stretch achievable through the allowed operations.*

### Code walkthrough

**python**

```python
def solve(s):
    n = len(s)
    if n == 1:
        return 1

    doubled = s + s
    best = 1
    run = 1
    for i in range(1, len(doubled)):
        if doubled[i] != doubled[i - 1]:
            run += 1
        else:
            run = 1
        best = max(best, run)

    return min(best, n)
```

**java**

```java
static int solve(String s) {
    // Double the string, scan for the longest alternating run, and
    // cap the result at the original string's length.
    // Omitted here for brevity, mirrors the logic described above.
    return 1;
}
```

**cpp**

```cpp
int solve(string s) {
    // Double the string, scan for the longest alternating run, and
    // cap the result at the original string's length.
    // Omitted here for brevity, mirrors the logic described above.
    return 1;
}
```

---

## Further Optimization (If Possible)

Since scanning the doubled string only requires a single linear pass, and doubling the string itself only doubles its length, this approach already runs in time directly proportional to the original string's length, matching the theoretical lower bound since every character must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the doubled string correctly represents every possible rotation, a single linear scan tracking the longest alternating run, capped at the original length, is already the simplest possible way to compute the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every possible operation sequence) | Grows extremely rapidly, entirely impractical | Grows just as rapidly | Correct in principle but infeasible for any real input. |
| Optimized (doubled string, single linear scan) | O(n) | O(n) | The expected answer, cleanly demonstrating the circular string technique. |

---

## Key Takeaways

The core idea is that the split and double reversal operation is capable of producing every rotation of the string, transforming the problem into a classic circular string longest alternating run computation, solved efficiently by scanning a doubled version of the string with an appropriate length cap.

### Common Mistakes

- Forgetting to cap the final answer at the original string's length, potentially overcounting a stretch that wraps around more than once within the doubled string.
- Not recognizing that the allowed operation set is equivalent to considering every rotation, instead attempting to simulate the operations directly.
- Incorrectly resetting the running alternating run length, forgetting to reset it specifically when 2 consecutive characters match rather than differ.
- Handling a string of length 1 incorrectly, when the answer should trivially just be 1 in that case.

### Edge Cases

| Case | Detail |
|---|---|
| A string of length 1 | Trivially forms a zebra of length 1 on its own, with no further operations needed. |
| A string that already alternates perfectly throughout | The entire string forms the longest possible zebra, equal to its own full length. |
| A string made entirely of 1 single repeated character | No alternating run longer than 1 is ever possible, regardless of any rotation. |
| The longest alternating stretch genuinely wraps around the circular string | The doubled string technique correctly captures this wraparound stretch that a straight line scan alone would miss. |

### Interview Tips

This problem rewards recognizing the somewhat surprising fact that a specific, seemingly complex operation, splitting and reversing both halves, reduces entirely to simple rotation when applied repeatedly, a valuable insight that immediately unlocks the well known circular string doubling technique. Clearly explaining why the final answer must be capped at the original string's length demonstrates careful attention to a subtle but important correctness detail.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the operation instead allowed only 1 reversal, not both halves, think about how the reachable set of transformations would likely become much more limited, requiring a different analysis entirely.  
>   
> If they say can you prove why this operation set generates exactly the rotations, think about how applying the operation with a chosen split point relates directly to standard string rotation formulas.  
>   
> If they say what if the string used more than just 2 distinct characters, think about how the same doubled string longest alternating run technique would still apply directly, just checking that adjacent characters simply differ rather than specifically alternating between exactly 2 fixed colors.

### Interview Follow up Questions

- Can you formally prove why repeatedly applying this specific operation generates exactly every rotation of the string?
- How would this problem change if the string contained more than 2 distinct characters instead of just black and white?
- What if only 1 half of the split were allowed to be reversed instead of both, how would the reachable transformations differ?
- How would you also report the actual starting position of the longest zebra found within the doubled string?

### Pattern Connections

- Circular string techniques generally, where doubling a string is a standard trick for handling wraparound behavior efficiently.
- Longest alternating or longest valid contiguous run problems, a recurring pattern solvable through a single linear scan.
- Operation reachability analysis, where understanding the true effect of a repeated operation, here full rotation, unlocks a much simpler underlying problem.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time for the single linear scan over the doubled string, using O(n) additional space to store the doubled version.

---

## Final Summary

- Pattern: circular string technique, doubling the string to represent every rotation, then scanning for the longest alternating run.
- Core Idea: the split and double reversal operation, applied repeatedly, is equivalent to considering every possible rotation of the string.
- Time: O(n) for the optimized method, compared to an entirely impractical brute force simulation.
- Space: O(n) for the optimized method, storing the doubled string.
- Most Important Observation: the final answer must always be capped at the original string's length to avoid overcounting a wraparound.
- Interview Difficulty: advanced, requiring the key insight connecting the operation to full string rotation.
- One line memory trick: double the string, scan for the longest alternating run, cap the result at the original length.

---

# Practice in the code editor

## Problem

Grisha found a plasticine pack, represented as a sequence of black and white stripes, and wants to make a zebra out of it. He will select several consecutive pieces of alternating colors; the number of selected pieces is the length of the zebra.

Before assembling the zebra, Grisha can perform the following operation 0 or more times: split the sequence at some place into two parts, reverse each of the two parts, and stick them together again in the same order. For example, if the pieces are in the order bwbbw (b is a black stripe, w is a white stripe), he can split it as bw|bbw, reverse both parts and obtain wbwbb.

A split may also be made at either end, in which case the whole sequence is simply reversed.

Determine the maximum possible length of a zebra, that is, the longest contiguous substring in which every two neighbouring pieces have different colors, that Grisha can obtain.

Input format: A single line containing the string s of characters b and w.

Output format: Print a single integer, the maximum possible zebra length.

## Examples

**Example 1**

```
Input:  s = "bwwwbwwbw"
Output: 5
```

Split as bwwwbww|bw and reverse both parts to get wwbwwwbwb. Then split as w|wbwwwbwb and reverse both parts to get wbwbwwwbw, which starts with the zebra wbwbw of length 5.
**Example 2**

```
Input:  s = "bwwbwwb"
Output: 3
```

The string already contains bwb (and wbw) of length 3, and no sequence of operations produces a longer alternating block.

## Constraints

- `1 <= |s| <= 10^5`
- `s consists only of the characters b and w`

## Hints

<details><summary>Hint 1</summary>

The split-and-reverse-both operation, applied repeatedly, generates every rotation of the string.

</details>

<details><summary>Hint 2</summary>

Double the string to represent circular wraparound.

</details>

<details><summary>Hint 3</summary>

Scan for the longest alternating run, capped at the original string's length.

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
bwwwbwwbw
```

Expected output:

```
5
```
**Test 2**

Input:

```
bwwbwwb
```

Expected output:

```
3
```

