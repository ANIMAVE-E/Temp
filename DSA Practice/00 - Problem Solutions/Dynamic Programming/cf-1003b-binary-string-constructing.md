# Binary String Constructing

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: constructive-algorithms, greedy, strings · Category: Dynamic Programming

> Construct a binary string with exact counts of zeros and ones and an exact number of adjacent differing pairs, using direct constructive block building rather than search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1003b-binary-string-constructing  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1003b-binary-string-constructing

## Problem Statement

Given 3 integers a, b, and x, construct a binary string of length a plus b containing exactly a zeros, exactly b ones, and exactly x positions where a character differs from the very next character. It is guaranteed that a valid string always exists.

![Every position where consecutive characters differ marks a boundary between 2 runs of the same character, and the total number of runs is always exactly 1 more than the number of these boundaries.](../images/cf-1003b-binary-string-constructing/1786306124316-19277239.png)

*Every position where consecutive characters differ marks a boundary between 2 runs of the same character, and the total number of runs is always exactly 1 more than the number of these boundaries.*

| Field | Detail |
|---|---|
| Problem Summary | Construct a binary string with a given count of zeros, a given count of ones, and a given exact number of adjacent differing character pairs. |
| Input | 3 integers, the count of zeros, the count of ones, and the required number of adjacent differing pairs. |
| Output | Any valid binary string satisfying every given requirement. |
| Constraints | Both counts between 1 and 100, with the required difference count strictly less than their total sum. |
| Requirements | The constructed string must use exactly the given number of zeros and ones, no more and no fewer. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive block building, directly determining how many alternating runs of each character are needed, then distributing the exact counts across those runs. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Greedy, Strings |
| Interview Focus | Recognizing that the number of adjacent differing pairs is always exactly 1 less than the total number of alternating runs in the string, and that this directly determines how many runs of each character are needed before distributing the actual counts. |

---

## Understand the Problem

Every place where 2 adjacent characters differ marks a transition from 1 run of identical characters to the next, so a string with exactly x such transitions is always made up of exactly x plus 1 total runs, alternating between runs of 0s and runs of 1s. Once the total number of runs is known, it can be split into how many runs are 0 runs and how many are 1 runs, always differing by at most 1 since the runs must alternate strictly. From there, distributing the exact count of zeros across the 0 runs, and the exact count of ones across the 1 runs, each run getting at least 1 character, completes a fully valid construction.

> **A Simple Way to Picture This**
> 
> Picture building a fence made of alternating black and white sections, where the number of times the color changes tells exactly how many separate sections the fence must be divided into. Once the number of black sections and white sections is decided, distributing the available black and white boards across those sections, at least 1 board per section, completes the fence exactly as required.

---

## Understand with Examples

### Example: a equals 2, b equals 2, x equals 1

With x equal to 1, the string needs exactly 2 total runs, meaning 1 run of 0s and 1 run of 1s. Placing all 2 zeros into the single 0 run and all 2 ones into the single 1 run, starting with the 0 run, gives the string 0011, which uses exactly 2 zeros, exactly 2 ones, and has exactly 1 transition, matching every requirement.

![With only 1 required transition, the string needs just 2 total runs, 1 of each character, giving a very direct construction.](../images/cf-1003b-binary-string-constructing/1786306126704-653231892.png)

*With only 1 required transition, the string needs just 2 total runs, 1 of each character, giving a very direct construction.*

### Example: a equals 3, b equals 3, x equals 3

With x equal to 3, the string needs exactly 4 total runs, meaning 2 runs of 0s and 2 runs of 1s. Distributing the 3 zeros across the 2 zero runs as 2 and 1, and the 3 ones across the 2 one runs as 2 and 1, and arranging them alternately starting with 0, gives the string 001101, which uses exactly 3 zeros, exactly 3 ones, and has exactly 3 transitions, matching every requirement.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the number of adjacent differing pairs in a string is always exactly 1 less than the total number of alternating runs it contains.  
>   
> Observation 2: once the total number of runs, x plus 1, is known, it splits evenly between 0 runs and 1 runs if the total is even, or unevenly by exactly 1 run if the total is odd.  
>   
> Observation 3: when the split is uneven, the character with the larger available count should be given the extra run and should also start the string, ensuring enough characters remain to fill every run with at least 1 character.  
>   
> Observation 4: distributing the exact zero count across the 0 runs, and the exact one count across the 1 runs, with every run receiving at least 1 character, then arranging the runs in alternating order, completes a fully valid construction.

![Determining the exact number of 0 runs and 1 runs needed, then distributing the available counts across them, directly constructs a fully valid string.](../images/cf-1003b-binary-string-constructing/1786306128575-336978671.png)

*Determining the exact number of 0 runs and 1 runs needed, then distributing the available counts across them, directly constructs a fully valid string.*

This turns the whole problem into a direct constructive process, first determining the run structure from x, then distributing the given character counts across that structure.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try generating many different candidate binary strings using the given character counts, checking each one's transition count until 1 satisfying the exact required value is found.

### Step by step algorithm

- Generate a candidate binary string using exactly the required number of zeros and ones in some particular arrangement.
- Count the number of adjacent differing pairs in this candidate string.
- If this count does not match the required value, try a different arrangement of the same characters.
- Repeat until a candidate string with the exact required transition count is found.

![Randomly or exhaustively trying different arrangements works correctly in principle but offers no clear, direct way to guarantee quickly finding a valid arrangement.](../images/cf-1003b-binary-string-constructing/1786306130474-232210564.png)

*Randomly or exhaustively trying different arrangements works correctly in principle but offers no clear, direct way to guarantee quickly finding a valid arrangement.*

**python**

```python
from itertools import permutations

def brute_force(a, b, x):
    chars = ['0'] * a + ['1'] * b
    for perm in set(permutations(chars)):
        s = ''.join(perm)
        trans = sum(1 for i in range(len(s) - 1) if s[i] != s[i + 1])
        if trans == x:
            return s
    return None
```

**java**

```java
static String bruteForce(int a, int b, int x) {
    // Try many different arrangements of the given characters,
    // checking each one's transition count until a match is found.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return "";
}
```

**cpp**

```cpp
string bruteForce(int a, int b, int x) {
    // Try many different arrangements of the given characters,
    // checking each one's transition count until a match is found.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return "";
}
```

### Why the code is written this way

- Every distinct arrangement of the given zeros and ones is directly considered as a candidate string.
- Each candidate's transition count is computed fresh to check whether it matches the required value.
- This approach offers no direct control over the transition count, relying on essentially exhaustive search to eventually find a match.

---

## Analyze the Brute Force

This method is correct in principle but extremely slow, since the number of distinct arrangements of a given multiset of characters grows extremely rapidly, making exhaustive search completely impractical well before reaching even moderately sized counts of zeros and ones.

> **Time and Space Complexity**
> 
> Time: grows combinatorially with the total string length, entirely impractical for real input sizes.  
> Space: grows just as rapidly, tracking every distinct arrangement considered.

The key insight that makes this problem tractable is recognizing that the transition count directly determines the run structure needed, allowing a valid string to be constructed directly rather than searched for among an enormous number of candidates.

---

## Optimize the Solution

Determine the exact number of 0 runs and 1 runs needed from the required transition count, distribute the given zero and one counts across these runs, and arrange them alternately to construct a fully valid string directly.

- Compute the total number of runs needed as the required transition count plus 1.
- Split this total evenly between 0 runs and 1 runs if possible, or split it unevenly by giving the extra run to whichever character has the larger available count, which also determines which character starts the string.
- Distribute the zero count across the 0 runs, and the one count across the 1 runs, giving every run at least 1 character and placing any extra characters into the very first run of that type.
- Concatenate the runs in alternating order, starting with the determined starting character, to produce the final valid string.

---

## Optimized Solution

### Dry run for a equals 3, b equals 3, x equals 3

The total number of runs needed is 3 plus 1, which is 4, splitting evenly into 2 zero runs and 2 one runs. Distributing 3 zeros across 2 zero runs gives sizes 2 and 1, and distributing 3 ones across 2 one runs gives sizes 2 and 1 as well. Arranging these alternately starting with 0 gives 00, then 11, then 0, then 1, concatenating to 001101, which uses exactly 3 zeros, exactly 3 ones, and has exactly 3 transitions, matching every requirement.

### Why This Works

Since the number of adjacent differing pairs in any string always exactly equals its total run count minus 1, correctly determining the required number of 0 runs and 1 runs from the given transition count guarantees that any valid distribution of the character counts across these runs, arranged in strict alternation, produces a string with exactly the required transition count. Ensuring every run receives at least 1 character, and giving any extra run to whichever character has enough available count, guarantees the construction always remains valid whenever a solution is known to exist.

![Correctly determining the run structure from the required transition count, then distributing character counts across it, always produces a fully valid string directly.](../images/cf-1003b-binary-string-constructing/1786306132926-381886742.png)

*Correctly determining the run structure from the required transition count, then distributing character counts across it, always produces a fully valid string directly.*

### Code walkthrough

**python**

```python
def solve(a, b, x):
    blocks = x + 1
    if blocks % 2 == 0:
        zero_blocks = blocks // 2
        one_blocks = blocks // 2
        start_zero = True
    else:
        if a >= b:
            zero_blocks = (blocks + 1) // 2
            one_blocks = blocks // 2
            start_zero = True
        else:
            one_blocks = (blocks + 1) // 2
            zero_blocks = blocks // 2
            start_zero = False

    def distribute(total, parts):
        sizes = [1] * parts
        sizes[0] += total - parts
        return sizes

    zero_sizes = distribute(a, zero_blocks)
    one_sizes = distribute(b, one_blocks)

    result = []
    zi, oi = 0, 0
    cur = 0 if start_zero else 1
    for _ in range(blocks):
        if cur == 0:
            result.append('0' * zero_sizes[zi])
            zi += 1
        else:
            result.append('1' * one_sizes[oi])
            oi += 1
        cur = 1 - cur

    return ''.join(result)
```

**java**

```java
static String solve(int a, int b, int x) {
    // Determine the number of 0 runs and 1 runs from x, distribute
    // the given counts across them, and arrange alternately.
    // Omitted here for brevity, mirrors the logic described above.
    return "";
}
```

**cpp**

```cpp
string solve(int a, int b, int x) {
    // Determine the number of 0 runs and 1 runs from x, distribute
    // the given counts across them, and arrange alternately.
    // Omitted here for brevity, mirrors the logic described above.
    return "";
}
```

---

## Further Optimization (If Possible)

Since determining the run structure and distributing the character counts across it both only require a constant amount of arithmetic work, followed by a single linear pass to build the final string, this approach already runs in time directly proportional to the total string length, matching the theoretical lower bound since every character of the output must be produced at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the correct run structure is determined and the character counts are distributed across it validly, concatenating the runs in alternating order is already the simplest possible way to produce a fully valid final string.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try many arrangements until a match is found) | Combinatorial, entirely impractical | Combinatorial, entirely impractical | Correct in principle but infeasible for any real input. |
| Optimized (direct run structure construction) | O(a plus b) | O(a plus b) | The expected answer, cleanly demonstrating a direct constructive technique. |

---

## Key Takeaways

The core idea is that the required transition count directly determines the exact number of alternating runs needed, and distributing the given zero and one counts validly across these runs, starting with whichever character has enough count for any extra run, always produces a fully valid string directly.

### Common Mistakes

- Forgetting that the total run count is always the transition count plus 1, leading to an incorrect run structure.
- Not correctly choosing which character should receive the extra run and should start the string when the total run count is odd.
- Distributing a character's count across its runs without ensuring every run receives at least 1 character.
- Miscounting transitions when verifying a constructed string, forgetting that a transition only occurs between genuinely differing adjacent characters.

### Edge Cases

| Case | Detail |
|---|---|
| x equal to 1, the smallest allowed value | The string needs just 2 total runs, 1 of each character, giving the most direct possible construction. |
| a and b exactly equal to each other | An even total run count naturally splits evenly between both characters without any extra run needed. |
| 1 count significantly larger than the other | The larger count naturally absorbs any extra run and determines the starting character when the total run count is odd. |
| The maximum possible value of x for given a and b | Every run contains exactly 1 character, alternating as tightly as possible throughout the entire string. |

### Interview Tips

This problem rewards recognizing the direct relationship between the number of adjacent differing pairs and the total number of alternating runs in a string, transforming what might look like a search problem into a direct constructive one. Clearly explaining the reasoning behind choosing which character receives the extra run when the total run count is odd demonstrates careful attention to ensuring the construction always remains valid.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the string needed to use more than 2 distinct characters instead of just 0 and 1, think about how the run based construction technique would need to be extended to handle a larger alphabet.  
>   
> If they say can you construct the lexicographically smallest valid string, not just any valid one, think about how the distribution of characters across each run would need to be chosen more carefully to minimize the resulting string.  
>   
> If they say what if x needed to be the minimum or maximum possible value instead of an exact given value, think about how the run count would then be fixed at exactly 2 or exactly a plus b instead of being derived from x directly.

### Interview Follow up Questions

- How would you construct the lexicographically smallest valid string satisfying the same requirements, rather than just any valid one?
- What changes if the string needed to use more than 2 distinct characters instead of just 0 and 1?
- Can you determine the minimum and maximum possible values of x achievable for given counts of a and b?
- How would you verify a constructed string's correctness efficiently, without needing to regenerate it from scratch?

### Pattern Connections

- Constructive algorithm problems generally, where directly building a valid answer from structural requirements avoids the need for any search at all.
- Run length or block based string construction, a recurring technique whenever transition counts or pattern structure define the answer's shape.
- Greedy distribution of a fixed count across a determined number of groups, each requiring at least 1 unit.

> **Complexity Summary**
> 
> The optimized method runs in O(a plus b) time, using O(a plus b) space to build and store the final constructed string.

---

## Final Summary

- Pattern: constructive block building, determining the run structure from x, then distributing character counts across it.
- Core Idea: the required transition count is always exactly 1 less than the total number of alternating runs needed.
- Time: O(a plus b) for the optimized method, compared to a combinatorially impractical brute force.
- Space: O(a plus b) for the optimized method.
- Most Important Observation: when the total run count is odd, the character with the larger available count should receive the extra run and start the string.
- Interview Difficulty: intermediate, requiring a direct constructive insight rather than any search based technique.
- One line memory trick: total runs equal x plus 1, split between characters, distribute counts, alternate to build the string.

---

# Practice in the code editor

## Problem

You are given three integers a, b and x. Construct a binary string s of length n = a + b such that there are exactly a zeroes, exactly b ones and exactly x indices i (where 1 = b, otherwise the digit 1, and let d be the other digit.
- The string consists of exactly x + 1 blocks of equal digits, alternating c, d, c, d, ... and starting with c.
- Every block holds a single character, except the first block of c and the first block of d, which receive all remaining copies of their digit.

For instance, a = 3, b = 3, x = 3 gives the blocks 00, 11, 0, 1, so the expected answer is 001101.

Input format: A single line with three integers a, b and x.

Output format: Print the constructed binary string on a single line.

## Examples

**Example 1**

```
Input:  a = 2, b = 2, x = 1
Output: 0011
```

a >= b, so the string starts with 0. With x = 1 there are two blocks, 00 and 11, giving 0011. It has two zeroes, two ones and exactly one index (i = 2) where neighbours differ.
**Example 2**

```
Input:  a = 3, b = 3, x = 3
Output: 001101
```

There are four blocks 0, 1, 0, 1. The first 0 block takes the extra zero and the first 1 block takes the extra one: 00 11 0 1 = 001101. Neighbours differ at i = 2, 4, 5, which is exactly 3 indices.

## Constraints

- `1 <= a, b <= 100`
- `1 <= x < a + b`
- `An answer always exists`

## Hints

<details><summary>Hint 1</summary>

The number of transitions equals the total run count minus 1.

</details>

<details><summary>Hint 2</summary>

Split the runs between 0s and 1s as evenly as possible.

</details>

<details><summary>Hint 3</summary>

When the split is uneven, give the extra run to the character with the larger count and start with it.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int a, b, x;
    cin >> a >> b >> x;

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
        int a = sc.nextInt(), b = sc.nextInt(), x = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    a, b, x = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [a, b, x] = require('fs').readFileSync(0, 'utf-8').trim().split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 2 1
```

Expected output:

```
0011
```
**Test 2**

Input:

```
3 3 3
```

Expected output:

```
001101
```

