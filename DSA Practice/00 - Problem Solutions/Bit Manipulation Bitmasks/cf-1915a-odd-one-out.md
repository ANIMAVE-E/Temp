# Odd One Out

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: bitmasks, implementation · Category: Bit Manipulation Bitmasks

> Find the one digit among three that differs from a matching pair, using the self-cancelling property of the bitwise exclusive or operation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1915a-odd-one-out  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1915a-odd-one-out

## Problem Statement

You are given three digits a, b, and c. Exactly two of them are equal to each other, while the third one is different from the other two. Find the value that occurs exactly once among the three.

![Two of the three digits match, and the goal is to spot the one that stands alone.](../images/cf-1915a-odd-one-out/1786229639164-668467315.png)

*Two of the three digits match, and the goal is to spot the one that stands alone.*

| Field | Detail |
|---|---|
| Problem Summary | Given three digits where exactly two match, find the digit that appears only once. |
| Input | Several test cases, each with three digits a, b, and c. |
| Output | For each test case, the digit that occurs exactly once. |
| Constraints | Each digit is between 0 and 9, and exactly two of the three digits are guaranteed equal. |
| Requirements | None beyond identifying the single differing value. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bitwise XOR cancellation. |
| Difficulty | Beginner |
| Tags | Bitmasks, Implementation |
| Interview Focus | Recognizing that XOR-ing all three values together automatically cancels the matching pair, leaving the odd one out, regardless of which two happen to match. |

---

## Understand the Problem

Since exactly two of the three digits are equal, the simplest way to think about the answer is that combining all three digits with an operation that cancels out equal values will leave behind exactly the digit that has no match. Comparing the digits directly, checking which pair matches, also works, but there is an operation that finds the answer in a single step without any comparisons at all.

> **A Simple Way to Picture This**
> 
> Picture three tiles laid on a table, two of them decorated identically and one decorated differently. If you had a magic light that made identical tiles vanish when shone on all of them together, only the different tile would remain glowing, no matter which two happened to match.

---

## Understand with Examples

### Example: a = 1, b = 2, c = 2

Here b and c both equal 2, while a is the odd one out. Comparing directly, since b equals c, the answer must be a, which is 1, matching the expected output.

![Whichever two digits match, the remaining digit is always the answer.](../images/cf-1915a-odd-one-out/1786229641477-371839845.png)

*Whichever two digits match, the remaining digit is always the answer.*

### Example: a = 5, b = 7, c = 5

Here a and c both equal 5, while b is the different one. Since a equals c, the answer is b, which is 7, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: exactly one of the three possible pairs, a and b, a and c, or b and c, must be equal, since the problem guarantees exactly two digits match.  
>   
> Observation 2: checking which pair matches directly tells you which variable holds the unmatched value.  
>   
> Observation 3: combining all three digits with the bitwise exclusive or operation cancels out any two equal values entirely, since a value exclusive ored with itself always produces zero.  
>   
> Observation 4: whichever two digits happen to match, exclusive oring all three together always leaves exactly the differing digit behind, since the matching pair cancels regardless of their position among a, b, and c.

![Exclusive oring all three digits together cancels the matching pair automatically, leaving only the differing one.](../images/cf-1915a-odd-one-out/1786229643259-460238752.png)

*Exclusive oring all three digits together cancels the matching pair automatically, leaving only the differing one.*

This turns the whole problem into either a small set of direct comparisons, or a single exclusive or operation across all three digits, both of which instantly reveal the differing value.

---

## Brute Force Solution

A direct way to solve this is to compare each pair of digits, find which pair matches, and report the remaining digit as the answer.

### Step by step algorithm

- Check if a equals b. If so, the answer is c.
- Otherwise, check if a equals c. If so, the answer is b.
- Otherwise, b and c must be the matching pair, so the answer is a.

![Checking each possible matching pair directly identifies which digit is the odd one out.](../images/cf-1915a-odd-one-out/1786229645254-543435777.png)

*Checking each possible matching pair directly identifies which digit is the odd one out.*

**python**

```python
def brute_force(a, b, c):
    if a == b:
        return c
    if a == c:
        return b
    return a
```

**java**

```java
static int bruteForce(int a, int b, int c) {
    if (a == b) return c;
    if (a == c) return b;
    return a;
}
```

**cpp**

```cpp
int bruteForce(int a, int b, int c) {
    if (a == b) return c;
    if (a == c) return b;
    return a;
}
```

### Why the code is written this way

- Every possible matching pair is checked in turn, covering every case the problem guarantees can occur.
- The very first matching pair found immediately tells us which variable holds the differing digit.

---

## Analyze the Brute Force

This method is correct and already very fast, since there are only three digits and at most two comparisons are ever needed. There is no performance concern here at all, given the tiny, fixed input size.

> **Time and Space Complexity**
> 
> Time: O(1), a constant number of comparisons regardless of input.  
> Space: O(1) extra.

Even though this approach is already fast enough, there is an even more elegant way to find the answer using a single bitwise operation instead of conditional comparisons.

---

## Optimize the Solution

Combine all three digits using the bitwise exclusive or operation. Since exclusive oring a value with itself produces zero, the matching pair cancels out entirely, leaving exactly the differing digit as the result.

- Take the three digits a, b, and c.
- Compute a exclusive or b exclusive or c in a single expression.
- The result is guaranteed to be the digit that occurs exactly once.

---

## Optimized Solution

### Dry run for a = 7, b = 7, c = 5

Exclusive oring 7 with 7 first gives 0, since any value exclusive ored with itself cancels to zero. Exclusive oring that result with 5 gives 5, matching the expected answer directly, without ever needing to check which pair matched.

### Why This Works

The exclusive or operation has the property that combining any value with itself always produces zero, and combining any value with zero leaves that value unchanged. Since two of the three digits are guaranteed equal, exclusive oring all three together always cancels that matching pair down to zero, and the zero then combines harmlessly with the third digit, leaving it exactly as the final result, no matter which two of the three positions happened to match.

![The exclusive or operation cancels the matching pair automatically, leaving the differing digit as the result.](../images/cf-1915a-odd-one-out/1786229646970-661609464.png)

*The exclusive or operation cancels the matching pair automatically, leaving the differing digit as the result.*

### Code walkthrough

**python**

```python
def solve(a, b, c):
    return a ^ b ^ c
```

**java**

```java
static int solve(int a, int b, int c) {
    return a ^ b ^ c;
}
```

**cpp**

```cpp
int solve(int a, int b, int c) {
    return a ^ b ^ c;
}
```

---

## Further Optimization (If Possible)

A single bitwise exclusive or across three fixed values is already as fast as any computation can possibly be, taking the same constant time regardless of the actual digit values involved. There is nothing left to speed up.

> **Why There Is Only One Real Rule Here**
> 
> The exclusive or operation already solves the entire problem in one expression. There is no further simplification possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (compare each pair) | O(1) | O(1) | Simple and perfectly fine, using direct comparisons. |
| Optimized (exclusive or all three) | O(1) | O(1) | The more elegant answer, computing the result in a single expression. |

---

## Key Takeaways

The core idea is that the bitwise exclusive or operation naturally cancels any matching pair of values, making it a clean, single-step way to isolate the one digit that differs from the other two.

### Common Mistakes

- Assuming a fixed position, like always checking if a equals b first, without also handling the case where a matches c instead.
- Forgetting that exclusive or works regardless of which two positions match, so no special casing is needed.
- Mixing up exclusive or with addition or other operations that do not have the same self-cancelling property.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The matching pair includes 0 | Exclusive oring still works correctly, since 0 exclusive ored with itself is still 0. |
| All three digits are single-digit values 0 through 9 | The exclusive or approach handles every possible digit value correctly. |
| The differing digit equals 0 | The result correctly comes out as 0 after the matching pair cancels. |
| The matching pair are adjacent or non-adjacent in the input order | The exclusive or approach is unaffected by the order the digits are given in. |

### Interview Tips

This problem is a classic, simple introduction to the self-cancelling property of the exclusive or operation, a building block used throughout many more advanced bitmask problems. Recognizing and explaining why exclusive or, rather than addition or comparison, is the natural tool here shows familiarity with a widely reused bitwise trick.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were five numbers with two matching pairs and one unique value, think about how exclusive oring all five would still isolate the unique one, since both matching pairs would cancel out.  
>   
> If they say can you solve this without any bitwise operations at all, think back to the direct pairwise comparison approach as a simple alternative.  
>   
> If they say what if the values were not simple digits but larger numbers, think about whether the same exclusive or trick still applies unchanged.

### Interview Follow up Questions

- How would this approach extend to finding a single unique value among many pairs of matching values?
- Can you solve this without using any bitwise operations at all?
- What changes if the values involved were much larger numbers instead of single digits?
- How would you adapt this if instead of finding the unique value, you needed to find which of the three positions it appeared in?

### Pattern Connections

- Bitmask cancellation problems, where exclusive or is used to eliminate paired or duplicated values.
- The classic single number problem, where exclusive oring an entire list isolates the one value that appears an odd number of times.
- Simple case analysis problems, where direct comparison offers an equally valid, if less elegant, alternative solution.

> **Complexity Summary**
> 
> Both the comparison approach and the exclusive or approach run in O(1) time and space, given the fixed, tiny input size.

---

## Final Summary

- Pattern: bitwise XOR cancellation.
- Core Idea: exclusive oring all three digits together automatically cancels the matching pair, leaving the differing digit behind.
- Time: O(1) for both the comparison and exclusive or approaches.
- Space: O(1) for both approaches.
- Most Important Observation: exclusive or of a value with itself is always zero, and exclusive or with zero leaves a value unchanged.
- Interview Difficulty: easy, a clean first example of the self-cancelling property of exclusive or.
- One line memory trick: exclusive or all three digits together, and the matching pair vanishes automatically.

---

# Practice in the code editor

## Problem

You are given three digits a, b and c. Two of them are equal, but the third one is different from the other two.

Find the value that occurs exactly once.

For example, if a = 1, b = 2 and c = 2, the digit 2 appears twice and the digit 1 appears once, so the answer is 1. The odd digit can be in any of the three positions, and the digits can be anything from 0 to 9. It is guaranteed that the three digits are never all equal and never all different.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains three digits a, b and c separated by spaces.

Output format: For each test case print one line with a single digit: the value that occurs exactly once among a, b and c.

## Examples

**Example 1**

```
Input:  t = 10, (a, b, c) = [(1, 2, 2), (4, 3, 4), (5, 5, 6), (7, 8, 8), (9, 0, 9), (3, 6, 3), (2, 8, 2), (5, 7, 7), (7, 7, 5), (5, 7, 5)]
Output: 1
3
6
7
0
6
8
5
5
7
```

In (1, 2, 2) the digit 2 repeats, so 1 is printed. In (4, 3, 4) the digit 4 repeats, so 3 is printed. In (5, 5, 6) the answer is 6, in (7, 8, 8) it is 7, in (9, 0, 9) it is 0, in (3, 6, 3) it is 6, in (2, 8, 2) it is 8, in (5, 7, 7) it is 5, in (7, 7, 5) it is 5 and in (5, 7, 5) it is 7.

## Constraints

- `1 <= t <= 270`
- `0 <= a, b, c <= 9`
- `Exactly two of a, b and c are equal.`

## Hints

<details><summary>Hint 1</summary>

Exactly one pair among a and b, a and c, or b and c must be equal.

</details>

<details><summary>Hint 2</summary>

Comparing pairs directly works, but there is a cleaner one-line trick.

</details>

<details><summary>Hint 3</summary>

Exclusive oring all three digits together always cancels the matching pair, leaving the differing digit.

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
        int a, b, c;
        cin >> a >> b >> c;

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
            int a = sc.nextInt(), b = sc.nextInt(), c = sc.nextInt();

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
        a, b, c = map(int, input().split())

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
  const [a, b, c] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
10
1 2 2
4 3 4
5 5 6
7 8 8
9 0 9
3 6 3
2 8 2
5 7 7
7 7 5
5 7 5
```

Expected output:

```
1
3
6
7
0
6
8
5
5
7
```

