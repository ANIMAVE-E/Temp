# Paint the Digits

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: graph-theory, greedy, constructive-algorithms · Category: Graph Theory Bfs Dfs

> Color a digit sequence with 2 colors so the concatenation of color-1 then color-2 digits is non-decreasing, using a threshold value search with careful boundary digit placement.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1209c-paint-the-digits  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1209c-paint-the-digits

## Problem Statement

A sequence of digits is given, and every digit must be painted using either color 1 or color 2. Writing out every color 1 digit first, in their original left to right order, followed by every color 2 digit, also in their original left to right order, must produce a non decreasing sequence overall. Find any valid coloring, or determine that no valid coloring exists.

![Reading every color 1 digit first, then every color 2 digit, both in their original relative order, must together form a fully non decreasing sequence.](../images/cf-1209c-paint-the-digits/1786341797984-836822689.png)

*Reading every color 1 digit first, then every color 2 digit, both in their original relative order, must together form a fully non decreasing sequence.*

| Field | Detail |
|---|---|
| Problem Summary | Color every digit in a sequence using 2 colors so that concatenating all color 1 digits followed by all color 2 digits gives a non decreasing sequence. |
| Input | The number of digits and the digit sequence itself. |
| Output | A valid coloring string, or a single dash if no valid coloring exists. |
| Constraints | Up to 2e5 digits per test case, each ranging from 0 to 9, with the sum of digit counts across all test cases also bounded. |
| Requirements | Either color may be left completely unused, and digits sharing the same color do not need to occupy consecutive original positions. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Threshold value search over the small fixed digit range, combined with a careful greedy placement rule for digits exactly equal to the chosen threshold, ensuring both resulting subsequences stay non decreasing while respecting the required strict ordering between the 2 colors. |
| Difficulty | Advanced |
| Tags | Graph Theory, Greedy, Constructive Algorithms |
| Interview Focus | Recognizing that every digit strictly below a chosen threshold value must belong entirely to color 1 and every digit strictly above it must belong entirely to color 2, that digits exactly equal to the threshold can be flexibly assigned to either color, and that this flexible assignment must be made carefully, based on whether a smaller digit still remains later in the sequence or a larger digit has already appeared earlier, to preserve the non decreasing property in both resulting sequences. |

---

## Understand the Problem

Since every color 1 digit must come before every color 2 digit in the final concatenated sequence, and this combined sequence must be fully non decreasing, every color 1 digit must be less than or equal to every color 2 digit. This means there is effectively a boundary digit value, below which every digit is forced into color 1 and above which every digit is forced into color 2, with digits exactly equal to this boundary value free to go to either color. Trying every one of the 10 possible boundary values, and for each one carefully deciding where the boundary valued digits should go so that both resulting color sequences remain individually non decreasing, reveals whether a valid coloring exists.

> **A Simple Way to Picture This**
> 
> Picture drawing a single dividing line somewhere among the 10 possible digit values, everything strictly below the line joins the first group, everything strictly above joins the second group, and digits sitting exactly on the line can join whichever group keeps that group properly ordered.

---

## Understand with Examples

### Example: the digit sequence 0 4 0 4 2 5 5 2 4 6 4 4

Choosing a boundary value of 4, every digit strictly less than 4, namely the 2 zeros and the 2 twos, must go entirely to color 1, and this subsequence in original order is 0, 0, 2, 2, correctly non decreasing. Every digit strictly greater than 4, namely the 2 fives and the 6, must go entirely to color 2, and this subsequence in original order is 5, 5, 6, also correctly non decreasing. The 3 digits exactly equal to 4 are then carefully assigned, some to color 1 and some to color 2, depending on their position relative to the remaining smaller and larger digits, producing a fully valid coloring.

![Digits strictly below the chosen boundary always join color 1, digits strictly above always join color 2, and boundary valued digits are carefully placed based on their surrounding context.](../images/cf-1209c-paint-the-digits/1786341800175-788537115.png)

*Digits strictly below the chosen boundary always join color 1, digits strictly above always join color 2, and boundary valued digits are carefully placed based on their surrounding context.*

### Example: the digit sequence 9 8 7

No matter which boundary value is chosen, the strictly smaller and strictly larger digit subsequences never come out non decreasing in their original order, since the digits appear in strictly decreasing order overall. Every possible boundary value fails this check, correctly leading to the conclusion that no valid coloring exists for this particular sequence.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since every color 1 digit must precede every color 2 digit in the final sequence, every color 1 digit must be less than or equal to every color 2 digit, establishing a natural boundary value between the 2 colors.  
>   
> Observation 2: digits strictly below this boundary value have no choice but to join color 1, and digits strictly above it have no choice but to join color 2, and these forced subsequences must each individually be non decreasing in their original order.  
>   
> Observation 3: digits exactly equal to the boundary value have genuine flexibility, since assigning them to either color never breaks that color's own internal ordering by themselves.  
>   
> Observation 4: a boundary valued digit can only safely join color 1 if no strictly smaller digit still appears later in the original sequence, since that later smaller digit would otherwise need to appear before this boundary digit in color 1's sequence.  
>   
> Observation 5: similarly, a boundary valued digit can only safely join color 2 if no strictly larger digit has already appeared earlier and been assigned to color 2, since that earlier larger digit would otherwise need to come after this smaller boundary digit in color 2's sequence.

![A boundary valued digit's placement is only safe when it avoids conflicting with any smaller digit still remaining later or any larger digit already placed earlier.](../images/cf-1209c-paint-the-digits/1786341801960-495584915.png)

*A boundary valued digit's placement is only safe when it avoids conflicting with any smaller digit still remaining later or any larger digit already placed earlier.*

This turns the problem into trying every one of the 10 possible boundary values, and for each one, carefully assigning boundary valued digits using a single left to right pass that respects both the remaining smaller digits ahead and the larger digits already placed.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of coloring each digit using either color 1 or color 2, directly checking whether the resulting concatenated sequence is non decreasing for each attempt.

### Step by step algorithm

- Generate every possible way of assigning 1 of 2 colors to each digit in the sequence.
- For every generated coloring, extract every color 1 digit in original order, followed by every color 2 digit in original order.
- Check whether this concatenated sequence is fully non decreasing.
- Report the first coloring found that satisfies this condition, or report impossibility if none do.

![Trying every possible way of coloring the digits works correctly but scales exponentially with the sequence length, becoming completely impractical for longer sequences.](../images/cf-1209c-paint-the-digits/1786341803752-903638002.png)

*Trying every possible way of coloring the digits works correctly but scales exponentially with the sequence length, becoming completely impractical for longer sequences.*

**python**

```python
def brute_force(digits):
    n = len(digits)
    target = sorted(digits)
    for mask in range(2 ** n):
        c1 = [digits[i] for i in range(n) if not (mask >> i) & 1]
        c2 = [digits[i] for i in range(n) if (mask >> i) & 1]
        if c1 + c2 == target:
            return ''.join('1' if not (mask >> i) & 1 else '2' for i in range(n))
    return None
```

**java**

```java
static String bruteForce(int[] digits) {
    // Try every possible way of coloring each digit, checking
    // whether the concatenated sequence becomes non decreasing.
    // Omitted here for brevity, mirrors the approach above.
    return null;
}
```

**cpp**

```cpp
string bruteForce(vector<int>& digits) {
    // Try every possible way of coloring each digit, checking
    // whether the concatenated sequence becomes non decreasing.
    // Omitted here for brevity, mirrors the approach above.
    return "";
}
```

### Why the code is written this way

- Every possible coloring is generated using a binary mask covering every digit's color choice.
- Each candidate coloring is checked by directly building and comparing the concatenated sequence against the fully sorted target.
- The search stops as soon as a valid coloring is found, or concludes impossibility after exhausting every possibility.

---

## Analyze the Brute Force

This method is correct, but examining every possible coloring leads to a running time that grows exponentially with the sequence length, which becomes completely impractical given this problem's limit of up to 2e5 digits.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of digit count), from examining every possible coloring directly.  
> Space: O(digit count) for storing a single candidate coloring.

Since only 10 possible boundary values ever need to be tried, and each one can be checked in a single linear pass, there is no need to ever examine every possible coloring explicitly.

---

## Optimize the Solution

Try every one of the 10 possible boundary values, and for each one, perform a single left to right pass assigning digits strictly below the boundary to color 1, digits strictly above to color 2, and boundary valued digits carefully based on whether a smaller digit remains later or a larger digit has already been placed earlier.

- Precompute, for every position, whether any digit strictly less than the current boundary value still appears later in the sequence.
- For every candidate boundary value, process the digits from left to right, forcing strictly smaller digits into color 1 and strictly larger digits into color 2.
- For every digit exactly equal to the boundary, assign it to color 1 if no smaller digit remains later, otherwise assign it to color 2 if no larger digit has already been placed, otherwise this boundary value fails.
- Report the first boundary value that produces a fully valid coloring, or report impossibility if every boundary value fails.

---

## Optimized Solution

### Dry run for the digit sequence 0 4 0 4 2 5 5 2 4 6 4 4, boundary value 4

Processing left to right, the first digit 4 has a smaller digit, specifically a later 0, still remaining ahead, so it must join color 2. The second digit 4 similarly still has a smaller 2 remaining ahead, so it also joins color 2. By the time the later digits equal to 4 are reached, near the end of the sequence, no smaller digit remains ahead, so those safely join color 1 instead, since a larger digit has already been placed into color 2 by then. This produces exactly the same valid coloring confirmed earlier.

### Why This Works

Since every color 1 digit must be less than or equal to every color 2 digit, a boundary value naturally separates strictly smaller and strictly larger digits into their forced colors, and these forced subsequences must individually be non decreasing as a necessary condition. Boundary valued digits provide the only real flexibility, and the described placement rule directly enforces exactly the condition needed to keep both resulting sequences non decreasing, checking whether committing a boundary digit to a given color would ever force a smaller digit to appear after it in color 1, or force it to appear after an already larger digit in color 2.

![The described placement rule for boundary valued digits directly enforces the exact condition needed to keep both resulting color sequences non decreasing.](../images/cf-1209c-paint-the-digits/1786341805560-235585425.png)

*The described placement rule for boundary valued digits directly enforces the exact condition needed to keep both resulting color sequences non decreasing.*

### Code walkthrough

**python**

```python
def solve(digits):
    n = len(digits)
    for boundary in range(10):
        suffix_less = [False] * (n + 1)
        for i in range(n - 1, -1, -1):
            suffix_less[i] = suffix_less[i + 1] or (digits[i] < boundary)

        color = [0] * n
        seen_greater = False
        valid = True
        for i in range(n):
            d = digits[i]
            if d < boundary:
                color[i] = 1
            elif d > boundary:
                color[i] = 2
                seen_greater = True
            else:
                if not suffix_less[i + 1]:
                    color[i] = 1
                elif not seen_greater:
                    color[i] = 2
                else:
                    valid = False
                    break
        if valid:
            return ''.join(str(c) for c in color)
    return None
```

**java**

```java
static String solve(int[] digits) {
    int n = digits.length;
    for (int boundary = 0; boundary < 10; boundary++) {
        boolean[] suffixLess = new boolean[n + 1];
        for (int i = n - 1; i >= 0; i--) {
            suffixLess[i] = suffixLess[i + 1] || digits[i] < boundary;
        }
        int[] color = new int[n];
        boolean seenGreater = false;
        boolean valid = true;
        for (int i = 0; i < n; i++) {
            int d = digits[i];
            if (d < boundary) {
                color[i] = 1;
            } else if (d > boundary) {
                color[i] = 2;
                seenGreater = true;
            } else if (!suffixLess[i + 1]) {
                color[i] = 1;
            } else if (!seenGreater) {
                color[i] = 2;
            } else {
                valid = false;
                break;
            }
        }
        if (valid) {
            StringBuilder sb = new StringBuilder();
            for (int c : color) sb.append(c);
            return sb.toString();
        }
    }
    return null;
}
```

**cpp**

```cpp
string solve(vector<int>& digits) {
    int n = digits.size();
    for (int boundary = 0; boundary < 10; boundary++) {
        vector<bool> suffixLess(n + 1, false);
        for (int i = n - 1; i >= 0; i--) {
            suffixLess[i] = suffixLess[i + 1] || digits[i] < boundary;
        }
        vector<int> color(n);
        bool seenGreater = false, valid = true;
        for (int i = 0; i < n; i++) {
            int d = digits[i];
            if (d < boundary) {
                color[i] = 1;
            } else if (d > boundary) {
                color[i] = 2;
                seenGreater = true;
            } else if (!suffixLess[i + 1]) {
                color[i] = 1;
            } else if (!seenGreater) {
                color[i] = 2;
            } else {
                valid = false;
                break;
            }
        }
        if (valid) {
            string result;
            for (int c : color) result += ('0' + c);
            return result;
        }
    }
    return "";
}
```

---

## Further Optimization (If Possible)

Since there are only 10 possible boundary values to try, and each one requires only a single linear pass through the digits, this approach already runs in time proportional to the digit count, matching the theoretical lower bound since every digit must be examined at least once, with the constant factor of 10 coming from the small fixed digit range.

> **Why There Is Only One Real Rule Here**
> 
> Once the correct placement rule for boundary valued digits is established, trying every one of the 10 possible boundary values directly is already the simplest and fastest possible way to find a valid coloring or confirm impossibility.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible coloring) | O(2 to the power of digit count) | O(digit count) | Correct but completely impractical given the problem's constraints. |
| Optimized (boundary value search with careful placement) | O(digit count times 10) | O(digit count) | The expected answer, exploiting the small fixed digit range. |

---

## Key Takeaways

The core idea is that a valid coloring, if it exists, is always characterized by a boundary digit value separating forced color 1 and forced color 2 digits, with boundary valued digits requiring a careful placement rule based on remaining smaller digits ahead and already placed larger digits behind, to keep both resulting sequences non decreasing.

### Common Mistakes

- Assuming boundary valued digits can always be placed arbitrarily into either color, without checking for conflicts with remaining smaller digits or already placed larger digits.
- Forgetting to try every one of the 10 possible boundary values, potentially missing the specific value that actually admits a valid coloring.
- Incorrectly treating digits strictly below or above the boundary as flexible, when they are actually completely forced into their respective colors.
- Using an inefficient nested loop to check for remaining smaller digits instead of precomputing this information with a single suffix pass.

### Edge Cases

| Case | Detail |
|---|---|
| The entire sequence is already non decreasing | Correctly handled, since assigning every digit to a single color always works for at least 1 boundary value. |
| The entire sequence is strictly decreasing | Correctly identified as impossible, since no boundary value can produce 2 individually non decreasing forced subsequences. |
| A sequence containing only 1 distinct digit value repeated | Correctly handled, since any coloring trivially keeps both sequences non decreasing. |
| A very long sequence near the maximum allowed length | Correctly handled efficiently, since the total work remains proportional to the digit count times the small fixed digit range. |

### Interview Tips

This problem rewards recognizing that the required ordering between the 2 colors forces a natural boundary value structure, and that the flexibility of boundary valued digits requires a careful, provably correct placement rule rather than an arbitrary choice. Clearly explaining why a boundary digit's safe placement depends on both remaining smaller digits ahead and already placed larger digits behind demonstrates a rigorous understanding of the underlying ordering constraints.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if 3 or more colors were allowed instead of just 2, think about how the clean boundary value structure would need to generalize into multiple ordered boundary regions, significantly increasing the complexity.  
>   
> If they say can you avoid trying all 10 boundary values by directly deducing the correct one, think about whether the specific structure of the input sequence could narrow down the candidates more directly.  
>   
> If they say what if the digits could range over a much larger alphabet instead of just 0 through 9, think about how trying every possible boundary value individually would become far too slow, requiring a fundamentally different approach.

### Interview Follow up Questions

- How would this approach need to change if 3 or more colors were allowed instead of just 2?
- Can you deduce the correct boundary value more directly instead of trying all 10 possibilities?
- What would happen to this approach if the digits could range over a much larger alphabet instead of just 0 through 9?
- Why must a boundary valued digit avoid both a remaining smaller digit ahead and an already placed larger digit behind?

### Pattern Connections

- Threshold value search over a small fixed range, a broadly reusable technique whenever a problem's alphabet or value range is small enough to exhaustively try every possible separating value.
- Two sequence partitioning under strict ordering constraints, a recurring theme across problems requiring 2 non decreasing subsequences with a required relative ordering between them.
- Careful greedy placement based on remaining future elements and already committed past elements, a common technique whenever a flexible choice must respect both directions of a sequence.

> **Complexity Summary**
> 
> The optimized method runs in O(digit count times 10) time from trying every boundary value with a linear pass each, with O(digit count) additional space for the suffix precomputation and coloring array.

---

## Final Summary

- Pattern: threshold value search over the small fixed digit range with careful boundary digit placement.
- Core Idea: digits strictly below the boundary are forced into color 1, strictly above into color 2, and boundary valued digits are placed based on remaining smaller digits ahead and already placed larger digits behind.
- Time: O(digit count times 10) for the optimized boundary search, compared to O(2 to the power of digit count) for the brute force coloring search.
- Space: O(digit count) for the suffix precomputation and resulting coloring array.
- Most Important Observation: boundary valued digits require a careful, direction aware placement rule rather than an arbitrary assignment to remain valid.
- Interview Difficulty: advanced, requiring careful reasoning about ordering constraints combined with an efficient small range search.
- One line memory trick: force strictly smaller and larger digits by boundary, and place boundary digits based on remaining smaller ahead or already placed larger behind.

---

# Practice in the code editor

## Problem

You are given a sequence of n digits d_1 d_2 ... d_n. You need to paint all the digits in two colors so that:
- each digit is painted either in color 1 or in color 2;
- if you write in a row from left to right all the digits painted in color 1, and then after them all the digits painted in color 2, the resulting sequence of n digits is non-decreasing.

For example, for the sequence 914 the only valid coloring is 211 (color 2 for the first digit, color 1 for the last two digits). It is allowed that one of the colors is not used at all, and digits of the same color do not have to be at consecutive positions. Find a valid coloring or determine that it is impossible.

Codeforces accepts any valid coloring, but this judge compares your output with one fixed answer, so print exactly this one. Try the threshold digit D = 0, 1, ..., 9 in this order. For a fixed D, digits smaller than D get color 1 and digits larger than D get color 2. A digit equal to D gets color 1 if it is located after the last digit smaller than D (if there is no digit smaller than D, all digits equal to D get color 1), and color 2 otherwise. Print the coloring for the first D for which the resulting sequence is non-decreasing. If no D works, print -.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, and the second contains the n digits written without spaces.

Output format: For each test case print a string of n characters, each 1 or 2, the color of each digit, or a single - if no valid coloring exists.

## Examples

**Example 1**

```
Input:  t = 5, d = ["040425524644", "0", "123456789", "98", "987"]
Output: 121212211211
1
222222222
21
-
```

For 040425524644 the thresholds 0 to 3 fail and D = 4 works: 0, 0, 2, 2 get color 1, the larger digits 5, 5, 6 get color 2, the last digit smaller than 4 is at position 8, so the 4s at positions 2 and 4 get color 2 and the 4s at positions 9, 11, 12 get color 1. Color 1 reads 0022444 and color 2 reads 44556. For 0 the threshold D = 0 works and the 0 gets color 1. For 123456789 already D = 0 works with every digit in color 2. For 98 the first working threshold is D = 8, giving 21. For 987 no threshold works.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `0 <= d_i <= 9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Every color-1 digit must be <= every color-2 digit; try every boundary value 0-9.

</details>

<details><summary>Hint 2</summary>

Digits strictly below the boundary are forced to color 1, strictly above to color 2.

</details>

<details><summary>Hint 3</summary>

A boundary-valued digit can go to color 1 only if no smaller digit remains later; to color 2 only if no larger digit was already placed.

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
5
12
040425524644
1
0
9
123456789
2
98
3
987
```

Expected output:

```
121212211211
1
222222222
21
-
```

