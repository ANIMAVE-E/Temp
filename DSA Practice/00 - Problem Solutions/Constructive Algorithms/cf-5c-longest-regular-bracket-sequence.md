# Longest Regular Bracket Sequence

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: constructive algorithms, data structures · Category: Constructive Algorithms

> Find the length of the longest regular bracket substring and how many achieve that length, using a stack of unmatched positions with a sentinel boundary to measure each completed stretch instantly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-5c-longest-regular-bracket-sequence  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-5c-longest-regular-bracket-sequence

## Problem Statement

Given a string made only of opening and closing parenthesis characters, find the length of its longest substring that forms a regular bracket sequence, one where every opening bracket has a matching closing bracket in the correct order, along with how many substrings of that maximum length exist. If no such substring exists, report a length of 0 and a count of 1.

![A regular bracket sequence never has more closing brackets than opening ones at any point, and ends perfectly balanced.](../images/cf-5c-longest-regular-bracket-sequence/1786267625365-16039103.png)

*A regular bracket sequence never has more closing brackets than opening ones at any point, and ends perfectly balanced.*

| Field | Detail |
|---|---|
| Problem Summary | Find the length of the longest regular bracket substring within a given string, and how many substrings achieve that length. |
| Input | A single string of opening and closing parenthesis characters, up to 1000000 characters long. |
| Output | Two numbers, the maximum length found, and the count of substrings achieving that length. |
| Constraints | The string contains only the characters open parenthesis and close parenthesis. |
| Requirements | If no regular bracket substring exists at all, the length must be reported as 0 and the count as 1. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Stack based tracking of unmatched positions, using the stack's current top as a running base for measuring valid substring lengths. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Data Structures |
| Interview Focus | Recognizing that maintaining a stack of unmatched bracket positions, with a sentinel base value, allows the length of the current valid stretch to be computed instantly at every successfully matched closing bracket. |

---

## Understand the Problem

A regular bracket sequence requires that scanning from left to right never encounters more closing brackets than opening ones at any point, and ends with an equal count of both. Tracking the position of every currently unmatched opening bracket using a stack, along with a sentinel marking the boundary before any valid sequence could begin, allows the length of a completed valid stretch to be measured instantly the moment a closing bracket successfully matches, simply by comparing the current position against whatever position now sits at the top of the stack.

> **A Simple Way to Picture This**
> 
> Picture a stack of open doors, each representing an opening bracket waiting to be closed. Whenever a closing bracket successfully shuts the most recently opened door, checking how far back the next still open door, or the very starting wall if none remain, tells exactly how long the just completed balanced stretch really is.

---

## Understand with Examples

### Example: s = )((())))(()())

Scanning through the string, a stack tracks unmatched opening bracket positions, starting with a sentinel position before the string begins. Whenever a closing bracket matches, the length of the completed stretch is measured against whatever remains at the top of the stack. Working through the whole string this way, the longest completed stretch found has length 6, and exactly 2 separate stretches achieve this length, matching the expected output of 6 and 2.

![Every time a closing bracket successfully matches, comparing the current position against the new stack top instantly reveals the length of the just completed valid stretch.](../images/cf-5c-longest-regular-bracket-sequence/1786267627678-74591176.png)

*Every time a closing bracket successfully matches, comparing the current position against the new stack top instantly reveals the length of the just completed valid stretch.*

### Example: s = ))(

The very first character is a closing bracket with nothing to match, immediately becoming a new sentinel position. The second character is also a closing bracket with nothing to match, becoming the new sentinel. The third character is an opening bracket, pushed onto the stack, but nothing ever closes it. Since no valid stretch is ever completed, the answer is 0 and 1, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: an opening bracket always represents a potential future match, so pushing its position onto a stack allows it to be matched later against whichever closing bracket comes next.  
>   
> Observation 2: a closing bracket that successfully finds a match, by popping an opening bracket off the stack, completes a valid stretch whose length is exactly the current position minus whatever position now remains at the top of the stack, whether that is another still unmatched opening bracket or a sentinel boundary.  
>   
> Observation 3: a closing bracket that has nothing left to match, an empty stack, can never be part of any valid stretch extending from before it, so its own position becomes the new sentinel boundary for any future valid stretch.  
>   
> Observation 4: tracking the maximum length found this way, along with how many times that exact maximum length is achieved, directly answers both parts of the question in a single linear pass.

![A stack of unmatched positions, seeded with a sentinel boundary, allows every completed valid stretch's length to be measured instantly as brackets are matched.](../images/cf-5c-longest-regular-bracket-sequence/1786267629444-486064369.png)

*A stack of unmatched positions, seeded with a sentinel boundary, allows every completed valid stretch's length to be measured instantly as brackets are matched.*

This turns the whole problem into a single linear scan using a stack, pushing opening bracket positions, popping and measuring on successful matches, and resetting the sentinel boundary whenever a closing bracket has nothing to match.

---

## Brute Force Solution

A more roundabout way to solve this is to check every possible substring directly, verifying whether it forms a regular bracket sequence and tracking the longest such substrings found.

### Step by step algorithm

- Iterate over every possible starting position in the string.
- For each starting position, iterate over every possible ending position.
- For each candidate substring, check directly whether it forms a valid regular bracket sequence.
- Track the maximum length found among all valid substrings, along with how many substrings achieve that maximum length.

![Checking every possible substring directly finds the answer, but at overwhelming cost as the string grows long.](../images/cf-5c-longest-regular-bracket-sequence/1786267631185-791790329.png)

*Checking every possible substring directly finds the answer, but at overwhelming cost as the string grows long.*

**python**

```python
def is_regular(sub):
    balance = 0
    for c in sub:
        balance += 1 if c == "(" else -1
        if balance < 0:
            return False
    return balance == 0


def brute_force(s):
    n = len(s)
    max_len, count = 0, 0
    for i in range(n):
        for j in range(i + 1, n + 1):
            sub = s[i:j]
            if is_regular(sub):
                if len(sub) > max_len:
                    max_len, count = len(sub), 1
                elif len(sub) == max_len:
                    count += 1
    return (max_len, count) if max_len else (0, 1)
```

**java**

```java
static int[] bruteForce(String s) {
    // Check every possible substring directly for validity.
    // Omitted here for brevity, mirrors the nested enumeration described above.
    return new int[]{0, 1};
}
```

**cpp**

```cpp
pair<int,int> bruteForce(string s) {
    // Check every possible substring directly for validity.
    // Omitted here for brevity, mirrors the nested enumeration described above.
    return {0, 1};
}
```

### Why the code is written this way

- Every possible substring is generated directly by trying every pair of starting and ending positions.
- Each candidate substring is checked for validity by simulating a running balance and confirming it never goes negative and ends at 0.
- The maximum length and its associated count are tracked directly across every valid substring found.

---

## Analyze the Brute Force

This method is correct, since it checks every possible substring directly, but the number of substrings grows quadratically with the string length, and validating each one takes additional linear time, making this approach entirely infeasible once the string grows long, especially given the string can be up to 1000000 characters.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the most naive form, or O(n squared) with incremental balance tracking, both infeasible for large n.  
> Space: O(n) per candidate substring.

The brute force wastes enormous effort re-validating heavily overlapping substrings from scratch, when a single stack based linear pass can measure every valid stretch's length the instant it completes, without ever re-examining previously processed characters.

---

## Optimize the Solution

Use a stack of unmatched positions, seeded with a sentinel boundary, tracking the longest completed valid stretch and how many times that length is achieved.

- Initialize a stack containing a single sentinel value representing the position just before the string begins.
- Scan through the string from left to right.
- For an opening bracket, push its position onto the stack.
- For a closing bracket, pop the stack. If the stack becomes empty, push the current position as the new sentinel boundary. Otherwise, compute the length as the current position minus the new top of the stack, updating the maximum length and its count accordingly.
- After scanning the whole string, report the maximum length found and its count, or 0 and 1 if no valid stretch was ever completed.

---

## Optimized Solution

### Dry run for s = ))(

Starting with a stack containing the sentinel -1. The first character is a closing bracket, popping the sentinel, leaving the stack empty, so position 0 becomes the new sentinel. The second character is also a closing bracket, popping this new sentinel, again leaving the stack empty, so position 1 becomes the new sentinel. The third character is an opening bracket, pushed onto the stack. Scanning ends with no closing bracket ever successfully completing a match, so the maximum length remains 0, and the reported answer is 0 and 1, matching the expected output.

### Why This Works

Every successful match, where a closing bracket pops a corresponding opening bracket, completes a valid stretch whose exact length is captured by comparing the current position against whatever remains at the top of the stack, whether that is an earlier unmatched opening bracket bounding this particular stretch, or the sentinel boundary marking where the last unmatched closing bracket occurred. Since every character is processed exactly once, and each stack operation takes constant time on average, the entire scan completes in a single linear pass.

![Every successful bracket match instantly reveals the length of the completed valid stretch by comparing against the current stack top.](../images/cf-5c-longest-regular-bracket-sequence/1786267632976-579967815.png)

*Every successful bracket match instantly reveals the length of the completed valid stretch by comparing against the current stack top.*

### Code walkthrough

**python**

```python
def solve(s):
    stack = [-1]
    max_len, count = 0, 0
    for i, c in enumerate(s):
        if c == "(":
            stack.append(i)
        else:
            stack.pop()
            if not stack:
                stack.append(i)
            else:
                length = i - stack[-1]
                if length > max_len:
                    max_len, count = length, 1
                elif length == max_len:
                    count += 1
    return (max_len, count) if max_len else (0, 1)
```

**java**

```java
static int[] solve(String s) {
    Deque<Integer> stack = new ArrayDeque<>();
    stack.push(-1);
    int maxLen = 0, count = 0;
    for (int i = 0; i < s.length(); i++) {
        if (s.charAt(i) == '(') {
            stack.push(i);
        } else {
            stack.pop();
            if (stack.isEmpty()) {
                stack.push(i);
            } else {
                int length = i - stack.peek();
                if (length > maxLen) { maxLen = length; count = 1; }
                else if (length == maxLen) count++;
            }
        }
    }
    return maxLen > 0 ? new int[]{maxLen, count} : new int[]{0, 1};
}
```

**cpp**

```cpp
pair<int,int> solve(string s) {
    vector<int> stack;
    stack.push_back(-1);
    int maxLen = 0, count = 0;
    for (int i = 0; i < (int)s.size(); i++) {
        if (s[i] == '(') {
            stack.push_back(i);
        } else {
            stack.pop_back();
            if (stack.empty()) {
                stack.push_back(i);
            } else {
                int length = i - stack.back();
                if (length > maxLen) { maxLen = length; count = 1; }
                else if (length == maxLen) count++;
            }
        }
    }
    return maxLen > 0 ? make_pair(maxLen, count) : make_pair(0, 1);
}
```

---

## Further Optimization (If Possible)

Since every character is processed exactly once, and every stack operation runs in constant amortized time, this approach already achieves linear time, the fastest possible for a problem that fundamentally requires examining every character at least once. There is no meaningful further optimization to pursue.

> **Why There Is Only One Real Rule Here**
> 
> The stack based matching rule already captures every completed valid stretch's length in constant time per character, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every substring) | O(n cubed) or O(n squared) with incremental tracking | O(n) | Correct but infeasible for large strings. |
| Optimized (stack based matching) | O(n) | O(n) | The expected answer, processing the string in a single linear pass. |

---

## Key Takeaways

The core idea is that a stack of unmatched positions, seeded with a sentinel boundary, allows the length of every completed valid bracket stretch to be measured instantly the moment a match succeeds, turning what could be a costly substring search into a single efficient linear scan.

### Common Mistakes

- Forgetting to seed the stack with a sentinel boundary before the string begins, causing incorrect length calculations for a valid stretch starting at the very first character.
- Not updating the sentinel boundary correctly when a closing bracket has nothing left to match, leading to incorrect measurements for later stretches.
- Forgetting to reset the count to 1, rather than incrementing it, whenever a strictly longer valid stretch is found.
- Reporting an incorrect default of 0 and 0 instead of 0 and 1 when no valid stretch is ever found.

### Edge Cases

| Case | Detail |
|---|---|
| No regular bracket substring exists at all | Correctly reported as length 0 and count 1, as explicitly required. |
| The entire string is already a single regular bracket sequence | The maximum length equals the full string length, with a count of 1. |
| Multiple disjoint valid stretches of the same maximum length | Correctly counted together, even though they do not overlap or touch each other. |
| A string of only closing brackets, or only opening brackets | No valid stretch can ever be completed, correctly resulting in 0 and 1. |

### Interview Tips

This problem rewards recognizing that a stack tracking unmatched positions, rather than just tracking a simple balance count, is the key to instantly recovering the exact length of a completed valid stretch. Explaining why the sentinel boundary trick correctly anchors the very first potential valid stretch demonstrates a solid grasp of stack based interval tracking.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the string could also contain other characters besides brackets, think about how those characters would need to be skipped or treated as automatic breaks in any valid stretch.  
>   
> If they say can you solve this without using an explicit stack, think about tracking a running balance and separately recording the position of the last unmatched closing bracket.  
>   
> If they say what if you needed to report all the maximum length substrings themselves, not just their count, think about recording their starting positions as they are discovered during the same scan.

### Interview Follow up Questions

- Can you solve this using only a running balance counter instead of an explicit stack?
- How would you modify this to report the actual starting positions of every maximum length valid substring?
- What changes if the string could also contain other bracket types, such as square or curly brackets?
- How would you count the total number of valid substrings, not just those achieving the maximum length?

### Pattern Connections

- Stack based bracket matching problems, a foundational technique for validating and measuring nested structures.
- Running boundary or sentinel tracking problems, where a placeholder value anchors measurements for the very first valid stretch.
- Longest valid substring problems generally, where a single linear pass with an auxiliary structure avoids costly repeated substring checks.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, processing the entire string in a single linear pass.

---

## Final Summary

- Pattern: stack based tracking of unmatched positions, using the stack's current top as a running base for measuring valid substring lengths.
- Core Idea: a stack of unmatched positions, seeded with a sentinel boundary, allows every completed valid bracket stretch's length to be measured instantly upon a successful match.
- Time: O(n) for the optimized method, O(n cubed) or O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: comparing the current position against the stack's new top after a successful match instantly gives the length of the just completed valid stretch.
- Interview Difficulty: hard, a classic and highly reusable stack based technique for interval length tracking.
- One line memory trick: push opens, pop on close, measure against the new top, reset the sentinel on an empty stack.

---

# Practice in the code editor

## Problem

This is yet another problem dealing with regular bracket sequences.

A bracket sequence is called regular if by inserting + and 1 into it we can get a correct mathematical expression. For example, the sequences (())(), () and (()(())) are regular, while )(, (() and (()))( are not.

You are given a string of ( and ) characters. You are to find its longest substring that is a regular bracket sequence. You are to find the number of such substrings as well.

Notes:
- A substring is a contiguous part of the string. Substrings that start at different positions are counted separately, even if they look the same.
- If the string has no non-empty substring that is a regular bracket sequence, the answer is 0 1.

Input format:
The first and only line contains a non-empty string made of the characters ( and ).

Output format:
Print two integers separated by a space: the length of the longest substring that is a regular bracket sequence, and the number of such substrings of that length. If there are no such substrings, print 0 1.

## Examples

**Example 1**

```
Input:  s = ")((())))(()())"
Output: 6 2
```

The substring ((())) at positions 2 to 7 and the substring (()()) at positions 9 to 14 are both regular and have length 6. No longer regular substring exists, so the answer is 6 2.
**Example 2**

```
Input:  s = "))("
Output: 0 1
```

No non-empty substring of ))( is a regular bracket sequence, so the answer is 0 1.

## Constraints

- `1 <= s.length <= 10^6`
- `s consists only of the characters ( and )`

## Hints

<details><summary>Hint 1</summary>

Use a stack of unmatched positions, seeded with a sentinel boundary before the string begins.

</details>

<details><summary>Hint 2</summary>

On a successful match, the length is the current position minus the new stack top.

</details>

<details><summary>Hint 3</summary>

Track the maximum length found and reset the count whenever a strictly longer stretch appears.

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
)((())))(()())
```

Expected output:

```
6 2
```
**Test 2**

Input:

```
))(
```

Expected output:

```
0 1
```

