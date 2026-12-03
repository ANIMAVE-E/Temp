# Dreamoon and WiFi

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Find the probability that a command string with unrecognized characters, each randomly resolved, ends at the same position as a known target, using bitmask enumeration over the unknowns.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-476b-dreamoon-and-wifi  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-476b-dreamoon-and-wifi

## Problem Statement

Dreamoon starts at position 0 on a number line. Drazil sends a string s1 of plus and minus commands, each moving 1 unit in the positive or negative direction. Dreamoon's phone instead receives a string s2 of the same length, where some commands are correctly recognized as plus or minus, but others show up as a question mark, meaning unrecognized. For every question mark, Dreamoon flips a fair coin to decide plus or minus. Find the probability that Dreamoon ends up at the exact same final position that Drazil's original commands would have produced.

![Every unrecognized command is an independent coin flip between moving forward or backward one step.](../images/cf-476b-dreamoon-and-wifi/1786261355486-130877775.png)

*Every unrecognized command is an independent coin flip between moving forward or backward one step.*

| Field | Detail |
|---|---|
| Problem Summary | Find the probability that a string of commands with some unrecognized characters, each randomly resolved, lands on the same final position as a known target string. |
| Input | Two equal length strings, the original commands and the received commands with possible question marks. |
| Output | The probability of ending at the correct position, accurate to a small error tolerance. |
| Constraints | Both strings have length at most 10. |
| Requirements | Every recognized command is followed exactly as received, only question marks are randomized. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bitmask enumeration over unknown positions. |
| Difficulty | Intermediate |
| Tags | Bitmasks |
| Interview Focus | Recognizing that since the string length is tiny, every possible resolution of the question marks can be represented as a small bitmask and enumerated directly. |

---

## Understand the Problem

The target final position is fixed and can be computed directly from the original command string. The actual final position depends on the fixed commands in the received string, plus whatever the question marks happen to resolve to. Since each question mark independently becomes plus or minus with equal probability, every possible combination of resolutions is equally likely, and the answer is the fraction of these combinations that happen to land exactly on the target position.

> **A Simple Way to Picture This**
> 
> Picture a handful of coins, one for each question mark, all about to be flipped at once. Every possible combination of heads and tails represents one equally likely outcome. Counting how many of these combinations land Dreamoon on the correct final spot, then dividing by the total number of combinations, gives exactly the probability being asked for.

---

## Understand with Examples

### Example: s1 = plus minus plus minus, s2 = plus minus question question

The target position, computed from s1, is 0. The received string s2 already fixes the first two moves at plus then minus, contributing a net of 0 so far, and leaves the last two moves as question marks. Trying all four combinations for these two question marks gives final positions of 2, 0, 0, and negative 2. Exactly two out of these four combinations land on the target of 0, giving a probability of 0.5, matching the expected output.

![Trying every combination of the unresolved question marks reveals exactly how many land on the target position.](../images/cf-476b-dreamoon-and-wifi/1786261357514-393922766.png)

*Trying every combination of the unresolved question marks reveals exactly how many land on the target position.*

### Example: s1 = plus plus plus, s2 = question question minus

The target position, computed from s1, is 3. The received string s2 fixes the last move as minus, contributing negative 1, and leaves the first two moves as question marks. Trying all four combinations for these two question marks gives final positions of 1, negative 1, negative 1, and negative 3, none of which ever reach 3. The probability is therefore 0, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the target position is simply the sum of plus 1 for every plus and minus 1 for every minus in the original string s1.  
>   
> Observation 2: in the received string s2, every recognized character contributes a fixed, known amount to the final position, leaving only the question marks undecided.  
>   
> Observation 3: since the string length is at most 10, there are at most 10 question marks, meaning at most 1024 possible ways to resolve all of them, each equally likely.  
>   
> Observation 4: representing each possible resolution as a small bitmask, where each bit decides plus or minus for one specific question mark, lets every combination be tried directly and checked against the target position.

![Each bit of a small bitmask decides whether one specific question mark becomes plus or minus.](../images/cf-476b-dreamoon-and-wifi/1786261359121-579600673.png)

*Each bit of a small bitmask decides whether one specific question mark becomes plus or minus.*

This turns the whole problem into computing the target position once, then trying every one of the at most 1024 bitmask combinations for the question marks, counting how many reach the target, and dividing by the total number of combinations tried.

---

## Brute Force Solution

Since the number of question marks is already small, the direct approach here is to enumerate every possible bitmask over the question marks, simulate the resulting final position for each one, and count how many match the target.

### Step by step algorithm

- Compute the target position by summing plus 1 and minus 1 across every character of s1.
- Compute the fixed contribution from every non-question-mark character in s2, and record the positions of every question mark.
- For every possible bitmask over the question marks, from 0 up to 2 raised to the number of question marks minus 1, compute the resulting final position by adding plus or minus 1 for each question mark based on its corresponding bit.
- Count how many of these bitmask combinations produce a final position equal to the target, and divide this count by the total number of bitmasks tried.

![Trying every possible bitmask over the question marks directly computes the exact probability.](../images/cf-476b-dreamoon-and-wifi/1786261361213-656235531.png)

*Trying every possible bitmask over the question marks directly computes the exact probability.*

**python**

```python
def solve(s1, s2):
    target = sum(1 if c == "+" else -1 for c in s1)
    fixed = sum(1 if c == "+" else -1 for c in s2 if c != "?")
    q_positions = [i for i, c in enumerate(s2) if c == "?"]
    k = len(q_positions)
    if k == 0:
        return 1.0 if fixed == target else 0.0
    count = 0
    for mask in range(1 << k):
        value = fixed
        for i in range(k):
            value += 1 if (mask >> i) & 1 else -1
        if value == target:
            count += 1
    return count / (1 << k)
```

**java**

```java
static double solve(String s1, String s2) {
    int target = 0;
    for (char c : s1.toCharArray()) target += (c == '+') ? 1 : -1;
    int fixed = 0;
    List<Integer> qPositions = new ArrayList<>();
    for (int i = 0; i < s2.length(); i++) {
        char c = s2.charAt(i);
        if (c == '?') qPositions.add(i);
        else fixed += (c == '+') ? 1 : -1;
    }
    int k = qPositions.size();
    if (k == 0) return (fixed == target) ? 1.0 : 0.0;
    int count = 0;
    for (int mask = 0; mask < (1 << k); mask++) {
        int value = fixed;
        for (int i = 0; i < k; i++) {
            value += ((mask >> i) & 1) == 1 ? 1 : -1;
        }
        if (value == target) count++;
    }
    return (double) count / (1 << k);
}
```

**cpp**

```cpp
double solve(string s1, string s2) {
    int target = 0;
    for (char c : s1) target += (c == '+') ? 1 : -1;
    int fixed = 0;
    vector<int> qPositions;
    for (int i = 0; i < (int)s2.size(); i++) {
        if (s2[i] == '?') qPositions.push_back(i);
        else fixed += (s2[i] == '+') ? 1 : -1;
    }
    int k = qPositions.size();
    if (k == 0) return (fixed == target) ? 1.0 : 0.0;
    int count = 0;
    for (int mask = 0; mask < (1 << k); mask++) {
        int value = fixed;
        for (int i = 0; i < k; i++) {
            value += ((mask >> i) & 1) ? 1 : -1;
        }
        if (value == target) count++;
    }
    return (double) count / (1 << k);
}
```

### Why the code is written this way

- The target and fixed contributions are computed once, upfront, avoiding repeated recomputation for every bitmask.
- Every bitmask directly represents one possible outcome of all the coin flips at once.
- The final probability is exactly the fraction of successful bitmasks, since every bitmask is equally likely.

---

## Analyze the Brute Force

This method is correct and already efficient, since the number of question marks is capped at 10, giving at most 1024 bitmasks to check, each taking time proportional to the number of question marks. This is already extremely fast given the tiny constraints.

> **Time and Space Complexity**
> 
> Time: O(2 raised to k times k), where k is the number of question marks, at most 10.  
> Space: O(k) to store the question mark positions.

Since the constraints are already so small, this brute force enumeration is already essentially optimal, and there is little practical benefit to optimizing further, though the same result can be reached slightly more directly using a closed form counting argument.

---

## Optimize the Solution

Instead of checking the resulting value for every bitmask individually, recognize that the number of favorable outcomes follows a direct combinatorial count based on how many question marks need to become plus versus minus to reach the target exactly.

- Compute the target position and the fixed contribution from s2 exactly as before.
- Compute how much the k question marks need to contribute in total to reach the target, called the required difference.
- If flipping p of the k question marks to plus and the rest to minus can reach this required difference, using the relationship that the contribution is p minus the remaining count, solve directly for p.
- If p is a valid whole number between 0 and k, the number of favorable outcomes is the number of ways to choose which p question marks become plus, computed with a binomial coefficient, divided by the total 2 raised to k outcomes.

---

## Optimized Solution

### Dry run for s1 = plus minus plus minus, s2 = plus minus question question

The target is 0, and the fixed contribution from s2 is 0, leaving a required difference of 0 from the 2 question marks. If p of the 2 question marks become plus and the rest become minus, the contribution is p minus 2 minus p, which simplifies to 2p minus 2. Setting this equal to 0 gives p equal to 1. The number of ways to choose exactly 1 out of 2 question marks to be plus is 2, out of 4 total outcomes, giving a probability of 0.5, matching the expected answer.

### Why This Works

Since every question mark independently contributes either plus 1 or minus 1, choosing exactly p of them to be plus and the rest to be minus produces a fixed, predictable total contribution, and every choice of which specific p question marks are picked is equally likely. Counting how many ways exist to pick exactly the right number of question marks to be plus, using a binomial coefficient, directly gives the count of favorable outcomes without ever needing to simulate each one individually.

![A direct binomial coefficient count replaces checking every individual bitmask outcome.](../images/cf-476b-dreamoon-and-wifi/1786261362837-893737639.png)

*A direct binomial coefficient count replaces checking every individual bitmask outcome.*

### Code walkthrough

**python**

```python
from math import comb


def solve_fast(s1, s2):
    target = sum(1 if c == "+" else -1 for c in s1)
    fixed = sum(1 if c == "+" else -1 for c in s2 if c != "?")
    k = s2.count("?")
    if k == 0:
        return 1.0 if fixed == target else 0.0
    needed = target - fixed
    # contribution = 2p - k, solve for p
    if (needed + k) % 2 != 0:
        return 0.0
    p = (needed + k) // 2
    if p < 0 or p > k:
        return 0.0
    return comb(k, p) / (1 << k)
```

**java**

```java
static double solveFast(String s1, String s2) {
    int target = 0;
    for (char c : s1.toCharArray()) target += (c == '+') ? 1 : -1;
    int fixed = 0, k = 0;
    for (char c : s2.toCharArray()) {
        if (c == '?') k++;
        else fixed += (c == '+') ? 1 : -1;
    }
    if (k == 0) return (fixed == target) ? 1.0 : 0.0;
    int needed = target - fixed;
    if ((needed + k) % 2 != 0) return 0.0;
    int p = (needed + k) / 2;
    if (p < 0 || p > k) return 0.0;
    return binomial(k, p) / (double) (1 << k);
}

static long binomial(int n, int r) {
    long result = 1;
    for (int i = 0; i < r; i++) result = result * (n - i) / (i + 1);
    return result;
}
```

**cpp**

```cpp
long long binomial(int n, int r) {
    long long result = 1;
    for (int i = 0; i < r; i++) result = result * (n - i) / (i + 1);
    return result;
}

double solveFast(string s1, string s2) {
    int target = 0;
    for (char c : s1) target += (c == '+') ? 1 : -1;
    int fixed = 0, k = 0;
    for (char c : s2) {
        if (c == '?') k++;
        else fixed += (c == '+') ? 1 : -1;
    }
    if (k == 0) return (fixed == target) ? 1.0 : 0.0;
    int needed = target - fixed;
    if ((needed + k) % 2 != 0) return 0.0;
    int p = (needed + k) / 2;
    if (p < 0 || p > k) return 0.0;
    return (double) binomial(k, p) / (1 << k);
}
```

---

## Further Optimization (If Possible)

Given that k is capped at 10, both the bitmask enumeration and the binomial coefficient approach already run essentially instantly, using only a small, bounded number of operations regardless of the specific input. There is no meaningful further speedup available here.

> **Why Both Approaches Are Already Fast Enough**
> 
> With k capped at 10, even the full 1024-outcome enumeration finishes instantly, so the binomial shortcut mainly offers conceptual elegance rather than a meaningful performance gain here.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Bitmask enumeration | O(2 raised to k times k) | O(k) | Simple, direct, and already fast enough given the tiny constraints. |
| Binomial coefficient shortcut | O(k) | O(1) extra | A more elegant closed form, though not meaningfully faster here. |

---

## Key Takeaways

The core idea is that with only up to 10 unresolved commands, every possible resolution can be represented as a small bitmask and enumerated directly, or equivalently counted with a binomial coefficient once the required number of plus outcomes is identified.

### Common Mistakes

- Forgetting that every bitmask combination is equally likely, since each represents one specific, equally probable coin flip outcome.
- Miscounting the fixed contribution from already recognized characters in the received string.
- Getting the parity check wrong in the binomial shortcut, missing that an impossible required difference should return a probability of 0.
- Using integer division instead of floating point division when computing the final probability.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No question marks at all | The probability is either exactly 1 or exactly 0, depending on whether the fixed position already matches the target. |
| Every character is a question mark | The probability depends entirely on the binomial distribution over all possible outcomes. |
| The required difference is impossible to achieve with any number of question marks | The probability is exactly 0. |
| The strings have the maximum allowed length of 10 | Both approaches still finish essentially instantly. |

### Interview Tips

This problem rewards recognizing that a tiny input size, at most 10 characters, makes full enumeration over all possible outcomes completely practical, even though it would not scale to larger inputs. Explaining why every bitmask outcome carries equal probability, and how that directly translates into a simple counting problem, or an even more elegant binomial coefficient, demonstrates a clear understanding of how input size constraints should shape the choice of approach.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the string length could be up to 30 instead of 10, think about how full bitmask enumeration would become too slow, making the binomial coefficient approach the only truly scalable option.  
>   
> If they say can you compute this without any floating point arithmetic, think about representing the answer as an exact fraction using the binomial coefficient and the total outcome count.  
>   
> If they say what if the coin were biased instead of fair, think about how the probability calculation would need to weight each outcome differently instead of treating them as equally likely.

### Interview Follow up Questions

- How would your approach change if the string length could be as large as 30 or 40?
- Can you express the final answer as an exact fraction instead of a floating point number?
- What changes if the coin used for unrecognized commands were biased instead of fair?
- How would you adapt this if some question marks were more likely to resolve one way based on additional given information?

### Pattern Connections

- Bitmask enumeration problems, where a small number of independent binary choices can be tried exhaustively.
- Binomial probability problems, where counting favorable outcomes among independent equally likely choices reduces to a combinatorial formula.
- Small input size recognition problems, where noticing a tiny bound immediately suggests brute force enumeration is not just acceptable but often the cleanest approach.

> **Complexity Summary**
> 
> The bitmask enumeration runs in O(2 raised to k times k) time and O(k) space. The binomial coefficient shortcut runs in O(k) time and O(1) extra space.

---

## Final Summary

- Pattern: bitmask enumeration over unknown positions.
- Core Idea: with at most 10 question marks, every possible resolution can be represented as a small bitmask and enumerated directly, or counted with a binomial coefficient.
- Time: O(2 raised to k times k) for full enumeration. O(k) for the binomial coefficient shortcut.
- Space: O(k) for enumeration. O(1) extra for the binomial approach.
- Most Important Observation: every bitmask combination of question mark outcomes is equally likely, turning the probability into a simple counting question.
- Interview Difficulty: medium, a clean example of recognizing when a tiny input bound makes full enumeration the natural approach.
- One line memory trick: try every combination of the question marks, or count directly with a binomial coefficient.

---

# Practice in the code editor

## Problem

Dreamoon stands at position 0 on a number line. Drazil sends him a list of commands through Wi-Fi, and Dreamoon follows them. Each command is one of two types:
- "+": go 1 unit in the positive direction.
- "-": go 1 unit in the negative direction.

The Wi-Fi connection is poor, so Dreamoon's phone reports some of the commands as unrecognized, shown as "?". Dreamoon follows every recognized command, and for every unrecognized command he tosses a fair coin: he moves 1 unit in the positive or the negative direction with the same probability 0.5.

You are given the original list of commands s1 sent by Drazil and the list s2 received by Dreamoon. What is the probability that Dreamoon ends at the position where Drazil's original commands would have taken him?

With q question marks there are 2^q equally likely outcomes. If the known commands of s2 leave Dreamoon short of the target by some amount, the answer is the number of ways the q coin tosses add up to exactly that amount, divided by 2^q.

Input format: the first line contains the string s1, made of "+" and "-". The second line contains the string s2 of the same length, made of "+", "-" and "?".

Output format: print the probability as a real number with exactly 12 digits after the decimal point.

## Examples

**Example 1**

```
Input:  s1 = "++-+-", s2 = "+-+-+"
Output: 1.000000000000
```

Both lists contain three + and two -, so both end at position +1. There are no question marks, so Dreamoon surely ends at the right place.
**Example 2**

```
Input:  s1 = "+-+-", s2 = "+-??"
Output: 0.500000000000
```

The target position is 0. The known commands + and - also give 0, so the two coin tosses must cancel out: +- or -+. That is 2 of the 4 equally likely outcomes, a probability of 0.5.
**Example 3**

```
Input:  s1 = "+++", s2 = "??-"
Output: 0.000000000000
```

The target is +3. The known command - leaves Dreamoon at -1, and two tosses can add at most +2, reaching at most +1. So the probability is 0.

## Constraints

- `1 <= length of s1 = length of s2 <= 10`
- `s1 consists of + and -`
- `s2 consists of +, - and ?`

## Hints

<details><summary>Hint 1</summary>

Compute the target position directly from s1.

</details>

<details><summary>Hint 2</summary>

Since there are at most 10 question marks, every possible resolution can be tried as a small bitmask.

</details>

<details><summary>Hint 3</summary>

Count how many of the 2^k bitmask outcomes reach the target position, and divide by 2^k.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s1, s2;
    cin >> s1 >> s2;

    // Write your solution here.
    // Enumerate every bitmask over the question marks, count matches.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s1 = sc.next();
        String s2 = sc.next();

        // Write your solution here.
        // Enumerate every bitmask over the question marks, count matches.
    }
}

```

**python**

```python
def main():
    s1 = input().strip()
    s2 = input().strip()

    # Write your solution here.
    # Enumerate every bitmask over the question marks, count matches.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s1 = lines[0].trim();
const s2 = lines[1].trim();

// Write your solution here.
// Enumerate every bitmask over the question marks, count matches.

```

## Sample test cases

**Test 1**

Input:

```
++-+-
+-+-+
```

Expected output:

```
1.000000000000
```
**Test 2**

Input:

```
+-+-
+-??
```

Expected output:

```
0.500000000000
```
**Test 3**

Input:

```
+++
??-
```

Expected output:

```
0.000000000000
```

