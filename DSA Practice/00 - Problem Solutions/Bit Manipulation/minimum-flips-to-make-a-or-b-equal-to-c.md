# Minimum Flips to Make a OR b Equal to c

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: bit-manipulation · Category: Bit Manipulation

> Brute force to optimized: per-bit branching versus a direct closed form using three popcount expressions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-flips-to-make-a-or-b-equal-to-c  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-flips-to-make-a-or-b-equal-to-c

## 1. Problem Statement

Given three integers **a**, **b**, and **c**, find the minimum number of bits that need to be flipped in a and b (combined) so that the bitwise OR of a and b equals c.

![](../images/minimum-flips-to-make-a-or-b-equal-to-c/1784884438425-982209867.png)

*Three independent popcount expressions replace a per-bit branching loop entirely*

| Aspect | Detail |
|---|---|
| Input | a, b, c, three non-negative integers |
| Output | The minimum number of bit flips needed across a and b combined so that a OR b equals c |
| Goal | Compute this minimum efficiently, ideally without a per-bit branching loop |
| Constraints | 1 <= a, b, c <= 1000000000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A per-bit condition depends on 3 boolean values (bit of a, b, and c) | A small truth table analysis, one case per bit position |
| Need a count of positions matching a condition | Express the condition as a bitwise AND/NOT expression, then take a population count (popcount) |
| Each bit position is decided independently, with no carrying or cross-position dependency | Fully parallelizable: solvable with whole-integer bitwise operations, not a per-bit loop |

---

## 3. Understand the Problem

Given three integers **a**, **b**, and **c**, find the minimum number of bits that need to be flipped in a and b (combined) so that the bitwise OR of a and b equals c.

> **Analogy: Adjusting Two Dimmer Switches to Match a Target Reading**
> 
> Like having two rows of on-off switches whose combined "any switch on" reading needs to match a target pattern exactly, and counting the fewest individual switch flips across both rows needed to make that happen.

![](../images/minimum-flips-to-make-a-or-b-equal-to-c/1784727789571-408957086.png)

*Flip the fewest bits across a and b so that their bitwise OR matches c exactly*

---

## 4. Understand with Examples

### Example: a = 2 (010), b = 6 (110), c = 5 (101)

| Bit position | a bit | b bit | c bit | Flips needed | Why |
|---|---|---|---|---|---|
| bit 0 | 0 | 0 | 1 | 1 | c requires a 1 here but both a and b are 0, so exactly one of them must be flipped on |
| bit 1 | 1 | 1 | 0 | 2 | c requires a 0 here but both a and b are 1, so both must independently be flipped off |
| bit 2 | 0 | 1 | 1 | 0 | a OR b is already 1 here, matching c, so no flip is needed |
| Total | - | - | - | 3 | Summing every bit position's required flips gives the overall minimum |

### Example: a = 4 (100), b = 2 (010), c = 7 (111)

| Bit position | a bit | b bit | c bit | Flips needed | Why |
|---|---|---|---|---|---|
| bit 0 | 0 | 0 | 1 | 1 | c requires a 1 here but both a and b are 0, so one flip turns either bit on |
| bit 1 | 0 | 1 | 1 | 0 | b already has a 1 here matching c, so no flip is needed |
| bit 2 | 1 | 0 | 1 | 0 | a already has a 1 here matching c, so no flip is needed |
| Total | - | - | - | 1 | Only bit 0 required a flip |

### Edge case: a = 1, b = 2, c = 3

Here a OR b is already 1 OR 2 equals 3, exactly matching c, so **0** flips are needed at all.

---

## 5. How Should We Think?

Before writing any bitwise expressions, notice that every bit position's flip requirement depends only on 3 independent boolean facts at that position: a's bit, b's bit, and c's bit, with no interaction between different positions at all.

> 💡 **Building the Intuition**
> 
> Observation 1: Since a, b, and c's bit at any position are each independently 0 or 1, there are only 8 possible combinations at any bit position, and only a small handful of them ever require a flip.  
>   
> Observation 2: If c's bit is 0, every 1 bit present in a or b at that position must individually be flipped off, contributing 1 flip each, so up to 2 flips can be needed at a single position.  
>   
> Observation 3: If c's bit is 1, at most 1 flip is ever needed, and only when neither a nor b already has a 1 there; if either one already does, the OR already satisfies c and no flip is needed.  
>   
> Observation 4: Each of these three flip-contributing conditions, "a has an extra 1 where c wants 0", "b has an extra 1 where c wants 0", and "c wants a 1 but neither a nor b provides one", is itself expressible as a bitwise AND of the right operands, possibly negated, so counting how many bit positions satisfy each condition is just a population count of that AND expression.  
>   
> Whenever a per-bit decision only depends on a small, fixed number of boolean inputs at that same position, write the decision as a bitwise expression and take its popcount, replacing a 32-iteration branching loop with a small, fixed number of whole-integer operations.

This turns 3 separate per-position branches into 3 direct popcount expressions evaluated once each over the entire integer, a pattern useful whenever bit positions are truly independent of one another.

---

## 6. Brute Force Solution

Check every one of the 32 bit positions individually, extracting the corresponding bit from a, b, and c, and use explicit conditional branches to determine and add up how many flips are needed at that position.

### Step by step algorithm

- For each bit position, extract the bit of a, b, and c there.
- If c's bit is 0, count how many of a and b have a 1 there, since each one needs to be flipped off.
- If c's bit is 1 but both a and b have 0 there, exactly one flip is needed to turn either one on.

**python**

```python
def min_flips(a, b, c):
    total = 0
    for i in range(32):
        bit_a = (a >> i) & 1
        bit_b = (b >> i) & 1
        bit_c = (c >> i) & 1
        if bit_c == 0:
            total += bit_a + bit_b                                  # flip off every 1 bit present here
        else:
            if bit_a == 0 and bit_b == 0:
                total += 1                                             # need exactly one flip to turn a bit on
    return total


if __name__ == "__main__":
    print(min_flips(2, 6, 5))
```

**java**

```java
import java.util.*;

public class Main {
    int minFlips(int a, int b, int c) {
        int total = 0;
        for (int i = 0; i < 32; i++) {
            int bitA = (a >> i) & 1;
            int bitB = (b >> i) & 1;
            int bitC = (c >> i) & 1;
            if (bitC == 0) {
                total += bitA + bitB;                                       // flip off every 1 bit present here
            } else {
                if (bitA == 0 && bitB == 0) total += 1;                        // need exactly one flip to turn a bit on
            }
        }
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.minFlips(2, 6, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minFlips(int a, int b, int c) {
    int total = 0;
    for (int i = 0; i < 32; i++) {
        int bitA = (a >> i) & 1;
        int bitB = (b >> i) & 1;
        int bitC = (c >> i) & 1;
        if (bitC == 0) {
            total += bitA + bitB;                                         // flip off every 1 bit present here
        } else {
            if (bitA == 0 && bitB == 0) total += 1;                          // need exactly one flip to turn a bit on
        }
    }
    return total;
}

int main() {
    cout << minFlips(2, 6, 5) << endl;
    return 0;
}
```

### Why the code is written this way

- All three relevant bits, bit_a, bit_b, and bit_c, are extracted up front at each position, since the branching logic that follows needs to inspect all three together, not just one at a time.
- The two cases are structured as bit_c == 0 versus bit_c == 1, since a position where c wants a 0 can need up to 2 flips (both a and b), while a position where c wants a 1 can need at most 1 flip, a fundamentally different flip count ceiling per case.
- total += bit_a + bit_b directly adds 0, 1, or 2 depending on how many of a and b are set, rather than writing two separate if-statements for a and b individually, since simply summing the two 0/1 bit values already produces the correct flip count for that branch.

---

## 7. Analyze the Brute Force

Every bit position's exact flip requirement is directly computed and summed, so the true minimum flip count is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(32), a fixed number of position checks.  
> **Space:** O(1), only a running total is kept.

**Limitation:** although already fast, this relies on explicit per-position branching logic with several cases to get right, when the whole computation can instead be expressed directly as a small number of bitwise expressions with no branching at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force is already O(32), effectively constant time, so there is no asymptotic bottleneck left to remove; what remains is the branching itself, several nested conditionals repeated 32 times that must all be gotten exactly right. Looking closely at those conditionals, each one is really just testing a fixed combination of a's bit, b's bit, and c's bit, existence questions that bitwise AND and NOT can express directly without ever touching an explicit bit index. "A bit of a is set where c is not" is exactly a AND (NOT c). "A bit of b is set where c is not" is exactly b AND (NOT c). "Neither a nor b is set where c is" is exactly c AND (NOT a) AND (NOT b). Once each condition is written as a single whole-integer expression, counting how many bit positions satisfy it is just a population count, collapsing the entire 32-iteration branching loop into 3 popcount calls.

The total flip count can be expressed directly as a sum of three population counts computed over whole numbers at once, with no per-bit branching: the count of set bits in a that are at a position where c is 0 (each needs turning off), plus the count of set bits in b at a position where c is 0 (each also needs turning off), plus the count of positions where c is 1 but neither a nor b has a bit set there (each needs exactly one flip to turn on).

---

## 9. Optimized Solution

Compute the answer directly as popcount(a AND NOT c) plus popcount(b AND NOT c) plus popcount(c AND NOT a AND NOT b).

### Dry run for a = 2 (010), b = 6 (110), c = 5 (101)

| Term | Computation | Popcount | Why |
|---|---|---|---|
| a AND NOT c | 010 AND 010 = 010 | 1 | This counts positions where a has an extra 1 bit that c does not want, each needing a flip to turn off |
| b AND NOT c | 110 AND 010 = 010 | 1 | This counts positions where b has an extra 1 bit that c does not want, each needing a flip to turn off |
| c AND NOT a AND NOT b | 101 AND 101 AND 001 = 001 | 1 | This counts positions where c wants a 1 but neither a nor b provides one, each needing exactly one flip to turn on |
| Total | 1 + 1 + 1 | 3 | Summing all three independent popcounts gives the overall minimum number of flips |

![](../images/minimum-flips-to-make-a-or-b-equal-to-c/1784727791242-922698684.png)

*Optimized: three whole-number bitwise expressions, each with a direct popcount, no per-bit branching*

**python**

```python
def min_flips(a, b, c):
    not_c = ~c
    turn_off_a = bin(a & not_c).count('1')                    # bits of a that must be turned off
    turn_off_b = bin(b & not_c).count('1')                      # bits of b that must be turned off
    turn_on = bin(c & ~a & ~b).count('1')                        # bits where neither a nor b has a 1, but c needs one
    return turn_off_a + turn_off_b + turn_on


if __name__ == "__main__":
    print(min_flips(2, 6, 5))
```

**java**

```java
import java.util.*;

public class Main {
    int minFlips(int a, int b, int c) {
        int turnOffA = Integer.bitCount(a & ~c);                     // bits of a that must be turned off
        int turnOffB = Integer.bitCount(b & ~c);                       // bits of b that must be turned off
        int turnOn = Integer.bitCount(c & ~a & ~b);                      // bits where neither a nor b has a 1, but c needs one
        return turnOffA + turnOffB + turnOn;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.minFlips(2, 6, 5));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minFlips(int a, int b, int c) {
    int turnOffA = __builtin_popcount(a & ~c);                     // bits of a that must be turned off
    int turnOffB = __builtin_popcount(b & ~c);                       // bits of b that must be turned off
    int turnOn = __builtin_popcount(c & ~a & ~b);                      // bits where neither a nor b has a 1, but c needs one
    return turnOffA + turnOffB + turnOn;
}

int main() {
    cout << minFlips(2, 6, 5) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) using a hardware popcount instruction, or O(32) with a manual bit counting loop.  
> **Space:** O(1), only a few intermediate values are kept.

### Why This Works

The three bitwise expressions partition every possible per-bit scenario into exactly the cases that require a flip, with no overlap between them: a bit position contributing to a AND NOT c can never also contribute to c AND NOT a AND NOT b, since the first requires c's bit to be 0 and the second requires it to be 1. Because the three counted sets of positions are mutually exclusive, simply adding their three popcounts gives the exact total flip count, with no double counting and nothing missed.

| Expression | Positions it counts |
|---|---|
| a & ~c | Where a has a 1 bit but c wants a 0 there: a must be flipped off |
| b & ~c | Where b has a 1 bit but c wants a 0 there: b must be flipped off |
| c & ~a & ~b | Where c wants a 1 but neither a nor b has one: either a or b must be flipped on |

### Code walkthrough

- ~c computes the bitwise NOT of c once, so it can be reused in both the turn_off_a and turn_off_b expressions without recomputing it twice.
- a & ~c isolates exactly the bits where a is 1 and c is 0, matching the "must flip a off" condition directly, with no loop needed.
- bin(...).count('1') / Integer.bitCount(...) / __builtin_popcount(...) counts the set bits of each expression's result in one call, replacing an explicit per-bit counting loop.
- The three popcounts are computed entirely independently of each other and simply summed, since the underlying bit positions they each count never overlap.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (32 iterations, per-bit branching) | O(32) | O(1) | Correct and already fast, but relies on explicit branching logic repeated 32 times |
| Optimized (3 popcount expressions) | O(1) with hardware popcount, O(32) with a manual count | O(1) | Same asymptotic bound in the worst case, but replaces all branching with 3 direct bitwise expressions |

---

## 11. Key Takeaways

This problem rewards recognizing that a per-bit conditional decision (based on 3 boolean values at each position) can often be collapsed into a small number of direct bitwise expressions evaluated over entire integers at once, removing branching entirely in favor of population counts.

### Common mistakes

- Miscounting the case where c is 0 but both a and b have a 1 there, forgetting that this requires 2 separate flips, not just 1, since both extra bits must independently be turned off.
- Forgetting that the bitwise NOT needs to be interpreted within the relevant bit width in some languages, since NOT on a signed integer type also flips higher order bits that do not matter here but can confuse debugging output if inspected directly.
- Assuming the three popcount terms could overlap and need deduplication, when they are actually always mutually exclusive by construction, since each depends on a different, non-overlapping combination of c's bit being 0 or 1.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| a OR b already equal to c | All three popcount terms evaluate to 0, correctly giving an answer of 0 flips |
| a and b both equal to 0 with c nonzero | Every set bit of c falls entirely into the c AND NOT a AND NOT b term, each requiring exactly one flip |

### Interview tips

- Derive the closed form expression on the whiteboard by walking through the truth table of the 3 possible bit combinations (c is 0, c is 1 with neither set, c is 1 with at least one set) rather than presenting it as a memorized formula, since deriving it demonstrates real understanding.

> **If The Interviewer Says This, Think This**
> 
> "Minimum flips or changes to make a bitwise combination equal a target" points toward per-bit case analysis first to find the flip rule, then expressing that rule as bitwise AND/NOT/OR expressions and taking a popcount, instead of writing an explicit per-bit loop.

### Interview Follow-up Questions

- How would this change if the operation were AND instead of OR? The per-bit truth table changes completely: a target 1 requires both a and b to be 1, so any missing one needs exactly one flip, while a target 0 only requires at least one of them to become 0, changing which bitwise expressions apply.
- What if only a could be modified, not b? The problem simplifies to directly comparing a against a target derived from b and c, effectively reducing to counting differing bits between a and that derived target.
- Can this be generalized to more than two source numbers ORed together? Yes, the same style of per-bit case analysis still applies, though the truth table over more source bits grows larger and the resulting bitwise expressions become more involved.

### Pattern Connections

- Same "derive a per-bit truth table, then express it as a bitwise expression plus popcount" technique as Total Hamming Distance's per-bit-position counting.
- Same branchless bit-counting philosophy as UTF-8 Validation's leading-1-bit count, replacing explicit conditionals with a direct arithmetic or bitwise computation.
- Same "partition into mutually exclusive counted cases, then sum" reasoning used broadly whenever a total count is built from several non-overlapping bitwise conditions.

> **Complexity Summary**
> 
> Brute force: O(32) time with per-bit branching, O(1) space.  
> Optimized: O(1) time with hardware popcount (or O(32) with a manual count), O(1) space, using 3 direct bitwise expressions instead of branching.

---

## 12. Final Summary

- **Pattern:** Per-bit truth-table case analysis collapsed into bitwise AND/NOT expressions plus popcount
- **Core Idea:** Every bit position's flip requirement depends only on that position's own bits of a, b, and c, so the total is a sum of three mutually exclusive popcounts, each expressible as a single bitwise expression
- **Time:** O(1) with hardware popcount, O(32) with a manual bit count
- **Space:** O(1)
- **Most Important Observation:** A per-bit conditional decision that depends on a small fixed number of boolean inputs can always be rewritten as a bitwise expression and counted with popcount, removing branching entirely
- **Interview Difficulty:** Medium to Hard
- **One-line memory trick:** Three non-overlapping popcounts: turn a off, turn b off, turn either on

---

# Practice in the code editor

## Problem

Given 3 positives numbers a, b and c. Return the minimum flips required in some bits of a and b to make ( a OR b == c ). (bitwise OR operation).

Flip operation consists of change any single bit 1 to 0 or change the bit 0 to 1 in their binary representation.

Look at each bit position on its own. If the bit of c is 1, at least one of a and b must have a 1 there, so you need one flip when both are 0. If the bit of c is 0, both a and b must have a 0 there, so every 1 among them must be flipped. Only a and b may be changed, never c.

Input format: a single line with three integers a, b and c separated by spaces.

Output format: print a single integer, the minimum number of bit flips.

## Examples

**Example 1**

```
Input:  a = 2, b = 6, c = 5
Output: 3
```

In binary a = 010, b = 110 and c = 101. Bit 0: c has 1 but a and b both have 0, so flip one of them (1 flip). Bit 1: c has 0 but a and b both have 1, so flip both (2 flips). Bit 2: c has 1 and b already has 1. After flips a = 1, b = 4, c = 5 such that (a OR b == c), using 3 flips.
**Example 2**

```
Input:  a = 4, b = 2, c = 7
Output: 1
```

In binary a = 100, b = 010 and c = 111. Only bit 0 is wrong (c has 1, a and b have 0), so one flip is enough.
**Example 3**

```
Input:  a = 1, b = 2, c = 3
Output: 0
```

1 OR 2 is already 3, so no flips are needed.

## Constraints

- `1 <= a <= 10^9`
- `1 <= b <= 10^9`
- `1 <= c <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Look at each bit position of a, b, and c completely independently; a flip at one bit position never affects any other bit position.

</details>

<details><summary>Hint 2</summary>

If c's bit at some position is 1, then a's bit or b's bit (or both) must also be 1 there; if BOTH are currently 0, exactly 1 flip is needed to turn either one on.

</details>

<details><summary>Hint 3</summary>

If c's bit at some position is 0, then BOTH a's bit and b's bit must be 0 there; every bit among a and b that is currently 1 at that position needs its own separate flip to turn it off.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int a, b, c;
    cin >> a >> b >> c;

    // Write your solution here.
    // Print the minimum number of bits that must be flipped in a and b
    // (combined) so that (a OR b) equals c.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int a = sc.nextInt();
        int b = sc.nextInt();
        int c = sc.nextInt();

        // Write your solution here.
        // Print the minimum number of bits that must be flipped in a and b
        // (combined) so that (a OR b) equals c.
    }
}

```

**python**

```python
def main():
    a, b, c = map(int, input().split())

    # Write your solution here.
    # Print the minimum number of bits that must be flipped in a and b
    # (combined) so that (a OR b) equals c.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(Number);
const [a, b, c] = data;

// Write your solution here.
// Print the minimum number of bits that must be flipped in a and b
// (combined) so that (a OR b) equals c.

```

## Sample test cases

**Test 1**

Input:

```
2 6 5
```

Expected output:

```
3
```
**Test 2**

Input:

```
4 2 7
```

Expected output:

```
1
```
**Test 3**

Input:

```
1 2 3
```

Expected output:

```
0
```

