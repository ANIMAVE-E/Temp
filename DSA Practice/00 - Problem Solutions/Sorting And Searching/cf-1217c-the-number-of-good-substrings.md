# The Number Of Good Substrings

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: bit-manipulation, strings, math · Category: Sorting And Searching

> Count the substrings of a binary string whose binary value exactly equals their length, using an exponential growth bound to limit the search per starting position.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1217c-the-number-of-good-substrings  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1217c-the-number-of-good-substrings

## Problem Statement

Given a binary string, a substring is called good if, when that substring is read as a binary number, permitting leading zeroes, its value exactly equals its own length. Count how many good substrings exist in the given string, counting every starting and ending position pair separately, even when 2 substrings happen to represent the exact same binary value.

![A substring is good only when its binary value exactly matches how many characters long it is.](../images/cf-1217c-the-number-of-good-substrings/1786391285906-158326020.png)

*A substring is good only when its binary value exactly matches how many characters long it is.*

| Field | Detail |
|---|---|
| Problem Summary | Count the substrings of a binary string whose binary value exactly equals their length. |
| Input | 1 or more binary strings, each to be processed independently. |
| Output | For each string, the count of good substrings it contains. |
| Constraints | The combined length of all given strings stays large enough that checking every substring directly is far too slow. |
| Requirements | Leading zeroes inside a substring are allowed and do not affect its binary value, only its length. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Exponential growth bounding, recognizing that a binary value doubles with every extra digit while the length grows by only 1, so any fixed starting digit can only ever extend a small, bounded number of steps before it stops being useful. |
| Difficulty | Intermediate |
| Tags | Bit Manipulation, Strings, Math |
| Interview Focus | Recognizing when 1 quantity grows exponentially against another that grows only linearly, since this bounds the useful search range to a small constant, turning an apparently quadratic problem into a linear one. |

---

## Understand the Problem

Since leading zeroes never change a binary number's value, only the digits from the first 1 onward actually determine a substring's value, while every character in the substring, zeroes included, counts toward its length. This means a substring made mostly of zeroes followed by a short stretch of meaningful digits can still be good, as long as its total length happens to match that stretch's binary value exactly.

> **A Simple Way to Picture This**
> 
> Picture reading a substring left to right, silently skipping over any leading zeroes for the purpose of computing its value, but still counting every character, zeroes included, toward how long the substring is.

---

## Understand with Examples

### Example: string 1011

Checking every substring of 1011 against the good condition finds exactly 5 that qualify: the single digit 1 at position 1, the single digit 1 at position 3, the single digit 1 at position 4, the pair 10 covering positions 1 and 2, and the triple 011 covering positions 2 through 4, since 011 read as binary equals 3, exactly matching its own length of 3.

![In the string 1011, the substring 011 is good because its binary value of 3 exactly matches its length of 3.](../images/cf-1217c-the-number-of-good-substrings/1786391287925-260823222.png)

*In the string 1011, the substring 011 is good because its binary value of 3 exactly matches its length of 3.*

### Example: why 01 is not good

The substring 01, taken from positions 2 and 3 of the same string, reads as binary value 1, but its length is 2, and since 1 does not equal 2, this substring does not qualify as good, even though its value alone does not exceed its length.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a substring's binary value is decided entirely by its digits from the first 1 onward, since any zeroes before that first 1 contribute nothing to the value.  
>   
> Observation 2: for a fixed starting 1, extending the substring 1 digit further right roughly doubles its value, while its length only grows by 1.  
>   
> Observation 3: because of this doubling, the value overtakes any plausible length within only a handful of extra digits, so each starting 1 only ever needs to be extended a small, bounded number of steps.  
>   
> Observation 4: for a substring starting at some 1, prepending 1 or more of the zeroes that sit immediately before it only increases the substring's length, never its value, so those prepended zeroes can be used to make an otherwise slightly too short substring match exactly.  
>   
> Observation 5: tracking, for each 1, how many zeroes immediately precede it is enough to correctly account for every good substring that starts on one of those zeroes too.

![Because a binary value roughly doubles with each extra digit while length only grows by 1, every starting position only needs a few extra digits checked before it can be safely abandoned.](../images/cf-1217c-the-number-of-good-substrings/1786391289848-117259129.png)

*Because a binary value roughly doubles with each extra digit while length only grows by 1, every starting position only needs a few extra digits checked before it can be safely abandoned.*

This turns the problem into 1 pass over the string, with only a small bounded amount of extra work at each position.

---

## Brute Force Solution

A brute force approach might check every possible substring directly, converting each one to its binary value and comparing that value against the substring's own length.

### Step by step algorithm

- For every possible starting position in the string, consider every possible ending position at or after it.
- For each such substring, compute its binary value by reading its digits in order.
- Compare that computed value against the substring's own length.
- If they match exactly, count this substring as good.
- Report the total count once every substring has been checked.

![Recomputing the binary value of every possible substring from scratch repeats work that a smarter bounded scan would avoid entirely.](../images/cf-1217c-the-number-of-good-substrings/1786391291483-589582116.png)

*Recomputing the binary value of every possible substring from scratch repeats work that a smarter bounded scan would avoid entirely.*

**python**

```python
def brute_force(s):
    n = len(s)
    count = 0

    for l in range(n):
        for r in range(l, n):
            value = int(s[l:r+1], 2)
            length = r - l + 1
            if value == length:
                count += 1

    return count
```

**java**

```java
static int bruteForce(String s) {
    int n = s.length();
    int count = 0;

    for (int l = 0; l < n; l++) {
        for (int r = l; r < n; r++) {
            long value = Long.parseLong(s.substring(l, r + 1), 2);
            int length = r - l + 1;
            if (value == length) count++;
        }
    }
    return count;
}
```

**cpp**

```cpp
int bruteForce(string s) {
    int n = s.size();
    int count = 0;

    for (int l = 0; l < n; l++) {
        long long value = 0;
        for (int r = l; r < n; r++) {
            value = value * 2 + (s[r] - '0');
            int length = r - l + 1;
            if (value == length) count++;
        }
    }
    return count;
}
```

### Why the code is written this way

- Every substring is checked directly, guaranteeing correctness by exhaustive comparison.
- Computing the binary value incrementally within the inner loop still visits every substring, matching the problem's own requirement exactly.
- This approach works correctly, but checking every one of the roughly n squared substrings becomes impractical once the string grows long.

---

## Analyze the Brute Force

Checking every possible substring means the total work grows with the square of the string's length, which becomes impractical once the string grows large, especially since almost every substring's binary value grows so quickly that it could have been ruled out after only a handful of extra digits, long before reaching the substring's full length.

> **Time and Space Complexity**
> 
> Time: O(length of the string squared), from checking every substring.  
> Space: O(1) additional space beyond the running count.

This motivates bounding how far each starting position needs to be extended, using the fact that binary values grow exponentially while lengths only grow linearly.

---

## Optimize the Solution

For each position holding a 1, track how many consecutive zeroes sit immediately before it, then extend the substring 1 digit at a time to the right, stopping as soon as its binary value exceeds the substring's own length plus that count of preceding zeroes, since no further extension could possibly help from that point onward.

![Bounding each starting 1's extension by the count of zeroes right before it replaces checking every possible substring from scratch.](../images/cf-1217c-the-number-of-good-substrings/1786391293137-909927274.png)

*Bounding each starting 1's extension by the count of zeroes right before it replaces checking every possible substring from scratch.*

- Scan through the string once, keeping a running count of consecutive zeroes seen so far.
- Whenever a 1 is reached, begin extending a substring rightward from that position, 1 digit at a time.
- After each extension, compare the growing binary value against the current length plus the tracked zero count.
- Count this extension as a good substring whenever the value does not exceed that combined threshold.
- Stop extending as soon as the value exceeds the threshold, then reset the zero count and continue scanning from the next position.

---

## Optimized Solution

### Dry run for string 1011

Starting at the first 1, extending to length 1 gives value 1, a match, and extending to length 2 gives value 2, also a match, but extending to length 3 gives value 5, already too large to fix with any available preceding zeroes, so this starting position stops there. Moving to the next 1, which follows a single zero, extending to length 1 gives value 1, matching only once the preceding zero is available, since the substring alone has length 1 but with 1 zero available the effective threshold covers both lengths 1 and 2 depending on the value, correctly capturing both the standalone 1 and the earlier zero prefixed match, together with the final single 1 at the last position, giving 5 in total.

### Why This Works

Since a binary number with a given number of digits starting with 1 is always at least half of 2 raised to that many digits, and this lower bound already meets or exceeds the digit count itself for every possible length, extending a substring even a handful of digits past its useful range always pushes its value far beyond what any reasonable length could match, so stopping early the moment the value exceeds the available threshold never misses a valid good substring while still keeping the total work small.

![Tracking the zeroes right before each 1 and stopping the extension the moment the value outgrows length plus those zeroes correctly counts every good substring in 1 bounded pass.](../images/cf-1217c-the-number-of-good-substrings/1786391294763-687904905.png)

*Tracking the zeroes right before each 1 and stopping the extension the moment the value outgrows length plus those zeroes correctly counts every good substring in 1 bounded pass.*

### Code walkthrough

**python**

```python
def solve(s):
    n = len(s)
    count = 0
    zero_run = 0

    for i in range(n):
        if s[i] == '0':
            zero_run += 1
            continue

        value = 0
        for j in range(i, n):
            value = value * 2 + int(s[j])
            length = j - i + 1
            if value > length + zero_run:
                break
            count += 1

        zero_run = 0

    return count
```

**java**

```java
static long solve(String s) {
    int n = s.length();
    long count = 0;
    int zeroRun = 0;

    for (int i = 0; i < n; i++) {
        if (s.charAt(i) == '0') {
            zeroRun++;
            continue;
        }

        long value = 0;
        for (int j = i; j < n; j++) {
            value = value * 2 + (s.charAt(j) - '0');
            int length = j - i + 1;
            if (value > length + zeroRun) break;
            count++;
        }
        zeroRun = 0;
    }
    return count;
}
```

**cpp**

```cpp
long long solve(string s) {
    int n = s.size();
    long long count = 0;
    int zeroRun = 0;

    for (int i = 0; i < n; i++) {
        if (s[i] == '0') {
            zeroRun++;
            continue;
        }

        long long value = 0;
        for (int j = i; j < n; j++) {
            value = value * 2 + (s[j] - '0');
            int length = j - i + 1;
            if (value > length + zeroRun) break;
            count++;
        }
        zeroRun = 0;
    }
    return count;
}
```

---

## Further Optimization (If Possible)

Since every starting 1 already stops extending after only a small, bounded number of digits, roughly proportional to the logarithm of the string's length, this approach already runs close to linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every character must be examined at least once to classify it as a zero or a 1, so no approach can do better than a single linear pass, and the bounded extension per starting 1 adds only a small logarithmic factor on top.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every substring) | O(length of the string squared) | O(1) additional space | Correct but far too slow once the string grows long. |
| Bounded extension per starting 1 | O(length of the string times the logarithm of its value range) | O(1) additional space | The expected and correct approach, exploiting exponential value growth to bound the work. |

---

## Key Takeaways

The core idea is that a binary value grows exponentially with each extra digit while length only grows by 1, so any starting position only ever needs to be extended a small, bounded number of steps before it can be safely abandoned.

### Common Mistakes

- Forgetting that leading zeroes inside a substring add to its length without changing its value.
- Only starting substrings at positions holding a 1 and forgetting to also credit the zeroes immediately before that 1.
- Recomputing each substring's binary value from scratch instead of extending it incrementally 1 digit at a time.
- Not stopping the inner extension early, leading back to the same slow quadratic behavior as the brute force.

### Edge Cases

| Case | Detail |
|---|---|
| A string made entirely of zeroes | Correctly results in a count of 0, since an all zero substring always has value 0, never matching its own positive length. |
| A string made entirely of ones | Correctly handled, since every starting 1 still stops extending quickly once its value outgrows its length. |
| A single character string | Correctly results in a count of 1 if that character is 1, and 0 if it is 0. |
| Many consecutive zeroes before a single 1 | Correctly handled, since the tracked zero count lets that 1 also match slightly longer, zero prefixed substrings. |

### Interview Tips

This problem rewards recognizing an exponential versus linear growth mismatch as the key to bounding an otherwise quadratic search. Clearly explaining why a binary value with a given number of digits can never fall below roughly half of 2 raised to that many digits demonstrates a solid, precise grasp of why the early stopping is always safe.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the string used a larger base than binary, think about how the same exponential growth argument would still bound the extension, just with a smaller base meaning slightly longer bounded extensions.  
>   
> If they say what if you needed to also report the actual good substrings, not just their count, think about how the same bounded scan already identifies each one as it is found.  
>   
> If they say can you process many strings efficiently together, think about why processing each string independently already gives a total time proportional to their combined length.

### Interview Follow up Questions

- How would this approach change if the string were interpreted in base 3 or another base instead of binary?
- How would you modify this approach to also output the actual good substrings, not just their count?
- What would change if a good substring instead needed its value to be at most its length, rather than exactly equal?
- How would you adapt this approach to work on a stream of characters where the string is not fully available upfront?

### Pattern Connections

- Exponential versus linear growth bounding, a recurring technique whenever 1 quantity doubles while another grows only linearly, turning an unbounded search into a small bounded one.
- Incremental value computation while extending a window, a common building block across many string and array scanning problems.
- Treating leading zeroes as free length, a subtle idea that shows up whenever a numeric interpretation ignores its own leading digits.

> **Complexity Summary**
> 
> The bounded extension per starting 1 approach runs in O(length of the string times the logarithm of its value range) time, using O(1) additional space beyond the input.

---

## Final Summary

- Pattern: exponential versus linear growth bounding.
- Core Idea: a binary value doubles with each extra digit while length grows by only 1, so every starting position only needs a few extra digits checked.
- Time: O(length of the string times the logarithm of its value range), from the bounded scan.
- Space: O(1) additional space beyond the input.
- Most Important Observation: zeroes immediately before a 1 extend that 1's reach without changing its value, and must be credited too.
- Interview Difficulty: intermediate, a clean introduction to exponential bounding arguments.
- One line memory trick: extend each starting 1 until its value outgrows length plus its preceding zeroes, then stop.

---

# Practice in the code editor

## Problem

You are given a binary string s (each character is either 0 or 1).

Let f(t) be the decimal value of the string t read as a binary number, possibly with leading zeroes. For example f(011) = 3, f(00101) = 5, f(00001) = 1, f(10) = 2, f(000) = 0 and f(000100) = 4.

The substring s_l, s_{l+1}, ..., s_r is called good if its length equals its value: r - l + 1 = f(s_l ... s_r). For example, the string 1011 has 5 good substrings: s_1..s_1 = 1, s_3..s_3 = 1, s_4..s_4 = 1, s_1..s_2 = 10 and s_2..s_4 = 011.

Calculate the number of good substrings of s. Substrings at different positions are counted separately even if they are equal as strings. You have to answer t independent queries.

Input format: The first line contains an integer t, the number of queries. Each of the next t lines contains one binary string s.

Output format: For each query print one integer on its own line, the number of good substrings of s.

## Examples

**Example 1**

```
Input:  t = 1, s = "1011"
Output: 5
```

The good substrings are the three single 1s (value 1, length 1), "10" at positions 1 to 2 (value 2, length 2) and "011" at positions 2 to 4 (value 3, length 3).
**Example 2**

```
Input:  t = 2, s = ["1", "10"]
Output: 1
2
```

For "1" the only substring has value 1 and length 1. For "10" the substring "1" (value 1, length 1) and the whole string "10" (value 2, length 2) are good, while "0" has value 0.
**Example 3**

```
Input:  t = 1, s = "0000"
Output: 0
```

Every substring has value 0 but a positive length, so none is good.

## Constraints

- `1 <= t <= 1000`
- `1 <= |s| <= 2 * 10^5`
- `s consists only of the characters 0 and 1`
- `The sum of |s| over all queries does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Leading zeroes inside a substring add to its length but not to its binary value.

</details>

<details><summary>Hint 2</summary>

A binary value doubles with each extra digit, while length only grows by 1.

</details>

<details><summary>Hint 3</summary>

For each 1 in the string, extend rightward only until the value outgrows length plus the zeroes right before it.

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
        s = input().strip()

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const t = parseInt(lines[0]);
for (let i = 1; i <= t; i++) {
  const s = lines[i];

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
1011
```

Expected output:

```
5
```

