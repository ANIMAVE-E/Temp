# Kirk and a Binary String

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: two-pointers, stack, greedy · Category: Two Pointers And Prefix Sum

> Construct a binary string with the maximum number of 0s while preserving every substring's longest non-decreasing subsequence length, using a stack based matching scan.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1204d-kirk-and-a-binary-string  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1204d-kirk-and-a-binary-string

## Problem Statement

Given a binary string s of length n, construct a binary string t of the same length such that, for every possible substring from position l to position r, the length of the longest non-decreasing subsequence of that substring is exactly the same in both s and t, and among all strings t satisfying this, the number of 0 characters in t is as large as possible.

![Every substring of t must share the exact same longest non-decreasing subsequence length as the corresponding substring of s, while t itself uses as many 0s as possible.](../images/cf-1204d-kirk-and-a-binary-string/1786447354473-347124531.png)

*Every substring of t must share the exact same longest non-decreasing subsequence length as the corresponding substring of s, while t itself uses as many 0s as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Construct a binary string with the maximum possible number of 0s, while preserving the longest non-decreasing subsequence length of every substring of the original string. |
| Input | The binary string s. |
| Output | A binary string t of the same length, satisfying the preservation condition with the maximum number of 0s. |
| Constraints | 1 <= length of s <= 10^5, s consists only of the characters 0 and 1. |
| Requirements | Every substring's longest non-decreasing subsequence length must match exactly between s and t. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Stack based matching, recognizing that each 1 either gets paired with a later 0 in a bracket-matching style relationship, or remains permanently unpaired and can be freely flipped to 0. |
| Difficulty | Advanced |
| Tags | Two Pointers, Stack, Greedy |
| Interview Focus | Recognizing that a subsequence-preservation constraint over every substring can often be captured by a simple bracket-matching style structure processed in 1 linear pass. |

---

## Understand the Problem

Since the string only contains 0s and1s, a longest non-decreasing subsequence of any substring is always achieved by picking every 0 up to some split point and every 1 from that split point onward, so its length only depends on how the 0s and1s are arranged relative to each other. Certain 1s are essential for matching a later 0's contribution to some substring's answer, while other 1s never play this role for any substring and can be safely turned into 0s without changing a single answer.

> **A Simple Way to Picture This**
> 
> Picture every 1 as an open bracket waiting to be closed by a later 0, and picture that a 1 which never gets closed by any following 0 is free to become a 0 itself, gaining an extra 0 for free.

---

## Understand with Examples

### Example: s = "110"

Scanning left to right, the first 1 is pushed, the second 1 is pushed, and then the 0 pops the most recently pushed 1, leaving the very first 1 unmatched at the end of the scan. Flipping this unmatched 1 to 0 gives t equal to 010, which has 2 zeros instead of the original 1, while every substring's longest non-decreasing subsequence length stays exactly the same.

![The most recently pushed 1 gets matched and stays a 1, while any 1 left unmatched at the very end becomes free to flip to 0.](../images/cf-1204d-kirk-and-a-binary-string/1786447356833-151257997.png)

*The most recently pushed 1 gets matched and stays a 1, while any 1 left unmatched at the very end becomes free to flip to 0.*

### Example: s = "0001111"

Since every 0 in this string comes before every 1, the stack accumulates all 4 ones without ever encountering a 0 to pop them, since the 0s all appear first when the stack is still empty. Every single 1 remains unmatched, so all of them can be flipped to 0, giving t equal to 0000000, since the original string was already fully sorted and every substring's answer already equaled its own full length regardless of the specific characters.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a 1 followed later by a 0 can serve as the boundary of a non-decreasing run ending right before that 0, contributing to some substring's longest non-decreasing subsequence length.  
>   
> Observation 2: processing left to right and matching each 0 with the most recently seen unmatched 1, in a stack based, nearest-match fashion, correctly identifies exactly which 1s are ever essential.  
>   
> Observation 3: any 1 that never gets matched with a following 0 throughout the entire scan can be flipped to 0 without ever changing any substring's longest non-decreasing subsequence length.  
>   
> Observation 4: matched 1s must remain as 1s, since flipping them would break the specific substrings whose answer depends on that exact matched pairing.

![Matching each 0 with the nearest unmatched earlier 1 identifies exactly which 1s are structurally essential and which are free to become 0.](../images/cf-1204d-kirk-and-a-binary-string/1786447358688-602898076.png)

*Matching each 0 with the nearest unmatched earlier 1 identifies exactly which 1s are structurally essential and which are free to become 0.*

This turns the problem into 1 linear scan using a stack of unmatched 1 positions, flipping whatever remains unmatched at the end.

---

## Brute Force Solution

A brute force approach might try every possible binary string of the same length as a candidate for t, checking each one against every substring's longest non-decreasing subsequence length in the original string.

### Step by step algorithm

- Generate every possible binary string of the same length as s.
- For each candidate string, compute the longest non-decreasing subsequence length of every substring.
- Compare these lengths against the corresponding lengths from the original string s.
- Among every candidate that matches on every single substring, track the 1 with the maximum number of 0s.
- Return the best candidate found.

![Generating every possible binary string of the same length and checking every substring against it grows exponentially with the string length.](../images/cf-1204d-kirk-and-a-binary-string/1786447360404-517273837.png)

*Generating every possible binary string of the same length and checking every substring against it grows exponentially with the string length.*

**python**

```python
def brute_force(s):
    # Try every possible binary string of the same length,
    # checking all substrings' longest non-decreasing subsequence.
    # Omitted here for brevity, since the number of candidate
    # strings grows exponentially with the string length.
    pass
```

**java**

```java
static String bruteForce(String s) {
    // Try every possible binary string of the same length,
    // checking all substrings' longest non-decreasing subsequence.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return s;
}
```

**cpp**

```cpp
string bruteForce(string s) {
    // Try every possible binary string of the same length,
    // checking all substrings' longest non-decreasing subsequence.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return s;
}
```

### Why the code is written this way

- Every possible candidate string is generated, matching the problem's requirement of finding some optimal string t.
- Every substring is checked directly against the original string's corresponding substring.
- This approach could work in principle on tiny inputs, but the exponential number of candidate strings makes it completely infeasible once the length grows.

---

## Analyze the Brute Force

Since there are 2 raised to the power n possible binary strings of length n, and checking all substrings for each candidate takes additional time on top of that, this approach becomes completely infeasible almost immediately, especially since the structure of which 1s matter can be determined directly through a single stack based scan.

> **Time and Space Complexity**
> 
> Time: exponential in the string length, infeasible beyond very small inputs.  
> Space: proportional to the string length, for storing each candidate string.

This motivates identifying essential 1s directly through a stack based matching process, rather than searching through every possible string.

---

## Optimize the Solution

Scan the string from left to right, pushing the position of every 1 onto a stack. Whenever a 0 is encountered and the stack is non-empty, pop the stack, matching this 0 with the most recently pushed unmatched 1. After the scan finishes, flip every position still remaining on the stack from 1 to 0.

![A single left to right scan with a stack of unmatched 1 positions replaces searching through every possible candidate string.](../images/cf-1204d-kirk-and-a-binary-string/1786447362079-357472401.png)

*A single left to right scan with a stack of unmatched 1 positions replaces searching through every possible candidate string.*

- Read the string s.
- Initialize an empty stack to track unmatched 1 positions.
- Scan through the string from left to right.
- Whenever a 1 is seen, push its position onto the stack.
- Whenever a 0 is seen and the stack is non-empty, pop the stack, leaving that matched 1 unchanged.
- After the scan, flip every position remaining on the stack to 0 in the output.

---

## Optimized Solution

### Dry run for s = "0111001100111011101000"

Scanning through the string, every 1 gets pushed and every 0 pops the most recently pushed unmatched 1 whenever the stack is non-empty. By the end of the scan, exactly 3 positions remain unmatched on the stack, corresponding to the second character and the pair right after the 2 zeros in the middle of the string. Flipping these 3 positions to 0 produces the expected output, with every substring's longest non-decreasing subsequence length preserved throughout.

### Why This Works

For any substring, its longest non-decreasing subsequence length depends only on how many 0s and 1s it contains and how they are arranged relative to each other, and specifically on whether certain 1s have a later 0 within that substring to pair with. A 1 that gets matched with a following 0 in the nearest stack based sense plays a genuine structural role for substrings spanning that exact pairing, so it must remain a 1, while a 1 that never gets matched by any 0 across the entire string plays no such role for any substring whatsoever, meaning turning it into a 0 leaves every substring's longest non-decreasing subsequence length completely unaffected, while strictly increasing the total count of 0s.

### Code walkthrough

**python**

```python
def solve(s):
    n = len(s)
    t = list(s)
    stack = []
    for i, ch in enumerate(s):
        if ch == '1':
            stack.append(i)
        else:
            if stack:
                stack.pop()
    for i in stack:
        t[i] = '0'
    return ''.join(t)
```

**java**

```java
static String solve(String s) {
    char[] t = s.toCharArray();
    Deque<Integer> stack = new ArrayDeque<>();
    for (int i = 0; i < s.length(); i++) {
        if (s.charAt(i) == '1') {
            stack.push(i);
        } else if (!stack.isEmpty()) {
            stack.pop();
        }
    }
    while (!stack.isEmpty()) {
        t[stack.pop()] = '0';
    }
    return new String(t);
}
```

**cpp**

```cpp
string solve(string s) {
    string t = s;
    vector<int> stack;
    for (int i = 0; i < (int)s.size(); i++) {
        if (s[i] == '1') {
            stack.push_back(i);
        } else if (!stack.empty()) {
            stack.pop_back();
        }
    }
    for (int i : stack) {
        t[i] = '0';
    }
    return t;
}
```

---

## Further Optimization (If Possible)

Since every character must be examined at least once, and each position is pushed onto or popped from the stack at most once across the entire scan, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every character must be visited at least once to determine whether it is a 0 or a 1, so no approach can process fewer than n characters.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible candidate string) | Exponential in the string length | Proportional to the string length | Completely infeasible beyond tiny inputs. |
| Stack based matching in 1 pass | O(n) | O(n), for the stack of unmatched positions | The expected and correct approach, identifying essential 1s directly. |

---

## Key Takeaways

The core idea is that a constraint requiring every substring's property to be preserved often reduces to a simple bracket-matching style relationship between characters, letting a single linear scan with a stack identify exactly which characters are structurally essential.

### Common Mistakes

- Matching 0s with 1s in the wrong order, instead of always matching with the most recently seen unmatched 1.
- Forgetting to flip every position still remaining on the stack after the scan finishes, missing some available 0 conversions.
- Assuming every 1 must stay a 1, missing the key insight that unmatched 1s are always safe to flip.
- Flipping a matched 1 to 0 by mistake, which would break the longest non-decreasing subsequence length for substrings spanning that specific pairing.

### Edge Cases

| Case | Detail |
|---|---|
| A string of all 0s | Correctly handled, since the stack stays empty throughout and the output equals the input exactly. |
| A string of all 1s | Correctly handled, since no 0 ever appears to match anything, leaving every 1 unmatched and flippable to 0. |
| A string already fully sorted, all 0s before all 1s | Correctly handled, since the stack accumulates every 1 without ever being popped, allowing the entire string to become 0s. |
| A single character string | Correctly handled, since the stack based scan works identically regardless of string length. |

### Interview Tips

This problem rewards recognizing that a global, every-substring preservation constraint can often be captured locally through a bracket-matching style pairing, rather than needing to reason about every substring individually. Clearly explaining why matched 1s are essential while unmatched 1s are entirely free demonstrates strong stack based greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed to maximize the number of 1s instead of 0s, think about how the matching direction would need to flip, matching 1s with earlier 0s instead.  
>   
> If they say what if the string could contain more than 2 distinct characters, think about how this specific binary stack matching trick would need a completely different generalization.  
>   
> If they say can you prove why a matched 1 must stay a 1, think about constructing the specific substring whose longest non-decreasing subsequence length would change if that 1 were flipped.

### Interview Follow up Questions

- How would you prove that flipping a matched 1 to 0 always changes some substring's longest non-decreasing subsequence length?
- How would this approach change if you instead needed to maximize the number of 1s in t?
- What would change if the string could contain a third character in addition to 0 and 1?
- How would you verify a constructed answer is correct without rechecking every substring individually?

### Pattern Connections

- Stack based nearest matching, a recurring technique whenever a global constraint reduces to pairing each element with its nearest valid partner.
- Bracket matching style reasoning, a widely useful idea whenever 2 types of elements need to be paired up in a left to right, nested or sequential fashion.
- Identifying essential versus free elements, a common theme whenever only some elements are structurally required while others can be freely modified.

> **Complexity Summary**
> 
> The stack based matching approach runs in O(n) time, using O(n) space for the stack of unmatched positions.

---

## Final Summary

- Pattern: stack based nearest matching between 1s and later 0s.
- Core Idea: a 1 matched with a later 0 is structurally essential and must remain a 1, while any unmatched 1 can be freely flipped to 0.
- Time: O(n), from 1 left to right scan using a stack.
- Space: O(n), for the stack of unmatched positions.
- Most Important Observation: flipping an unmatched 1 to 0 never changes any substring's longest non-decreasing subsequence length.
- Interview Difficulty: advanced, a strong example of reducing a global preservation constraint to local stack based matching.
- One line memory trick: match each 0 with the nearest unmatched earlier 1, flip whatever 1s are left over to 0.

---

# Practice in the code editor

## Problem

The only difference between the easy and the hard versions is the length of the string.

Kirk has a binary string s (a string consisting of zeroes and ones) of length n, and he asks you to find a binary string t of the same length which satisfies the following conditions:
- For any l and r (1 <= l <= r <= n), the length of the longest non-decreasing subsequence of the substring s_l s_{l+1} ... s_r is equal to the length of the longest non-decreasing subsequence of the substring t_l t_{l+1} ... t_r.
- The number of zeroes in t is the maximum possible.

A non-decreasing subsequence of a string p is a sequence of indices i_1 < i_2 < ... < i_k such that p_{i_1} <= p_{i_2} <= ... <= p_{i_k}. The length of the subsequence is k.

Codeforces accepts any optimal string, but this judge compares your output with one fixed string, so print the string built by the standard greedy rule: scan s from right to left while keeping a counter of unmatched zeroes, starting at 0. A 0 keeps its value and increases the counter. A 1 stays 1 if the counter is positive (and the counter decreases by one); otherwise it is changed to 0. This greedy string is optimal.

Input format: A single line containing the binary string s.

Output format: Print the binary string t.

## Examples

**Example 1**

```
Input:  s = "110"
Output: 010
```

The substrings of s have longest non-decreasing subsequence lengths: "1", "1", "0" -> 1, "11" -> 2, "10" -> 1, "110" -> 2. The string "010" gives exactly the same values ("01" -> 2, "10" -> 1, "010" -> 2). Turning the middle 1 into 0 as well would make "10" become "00" with length 2, so "010" has the most zeroes. The greedy rule gives the same result: the last 0 increases the counter, the middle 1 is matched with it and stays 1, and the first 1 finds the counter at 0 and becomes 0.
**Example 2**

```
Input:  s = "0001111"
Output: 0000000
```

Every substring of s has the form 0...01...1, so its longest non-decreasing subsequence is the whole substring. In the all-zero string every substring is also non-decreasing, so all lengths match and the number of zeroes is maximal.
**Example 3**

```
Input:  s = "010"
Output: 010
```

Each 1 must stay a 1 here: changing the 1 to 0 would make the substring "10" become "00" with length 2 instead of 1.

## Constraints

- `1 <= |s| <= 10^5`
- `s consists only of the characters '0' and '1'`

## Hints

<details><summary>Hint 1</summary>

Push the position of every 1 onto a stack as you scan left to right.

</details>

<details><summary>Hint 2</summary>

When you see a 0 and the stack is non-empty, pop it (that 1 is matched and must stay a 1).

</details>

<details><summary>Hint 3</summary>

Flip every position still on the stack after the scan to 0.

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
110
```

Expected output:

```
010
```
**Test 2**

Input:

```
010
```

Expected output:

```
010
```
**Test 3**

Input:

```
0001111
```

Expected output:

```
0000000
```

