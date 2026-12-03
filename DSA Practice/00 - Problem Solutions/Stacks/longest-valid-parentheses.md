# Longest Valid Parentheses

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: checking every substring directly versus a stack with a resettable base position that computes run length in one pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-valid-parentheses  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-valid-parentheses

## 1. Problem Statement

Given a string s containing just the characters '(' and ')', find the length of the LONGEST valid (well-formed) parentheses SUBSTRING (a contiguous run, not just any subsequence).

![](../images/longest-valid-parentheses/1785052796777-777300153.png)

*A stack of indices, with a special "base" marker that resets whenever a close-parenthesis has nothing valid to match, tracks the current valid run's length directly*

| Aspect | Detail |
|---|---|
| Input | A string s consisting only of '(' and ')' |
| Output | The length of the longest contiguous substring that is a valid parentheses sequence |
| Goal | Find the longest valid run in a single linear pass |
| Constraints | 0 <= s.length <= 3*10^4; s[i] is '(' or ')' |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Validity of parentheses (matching, nesting) | The classic stack-based bracket matching technique, extended here to also TRACK LENGTH, not just yes/no validity |
| Need the LONGEST contiguous valid run, not just whether one exists | A "base index" trick: track the position just before the current valid run began, so a simple index subtraction gives the run's length at any point |

---

## 3. Understand the Problem

Unlike simply checking whether a whole string is validly matched, this problem needs the LENGTH of the longest contiguous SUBSTRING that is itself validly matched, which may be shorter than the whole string, and there could be multiple separate valid runs interspersed with invalid characters.

> **Analogy: Finding the Longest Unbroken Streak of Correctly Paired Gloves**
> 
> Imagine matching up gloves (left and right) laid out in a row, where correctly paired ones can chain together into a longer streak, but a mismatched or leftover glove breaks the streak entirely, starting a fresh count from right after it. This problem asks for the length of the LONGEST such unbroken streak anywhere in the row, not just whether the whole row is perfectly paired.

![](../images/longest-valid-parentheses/1785052798982-995175397.png)

*When a close-bracket finds nothing to match (the stack becomes empty), it becomes a fresh "base" marking where the next potential valid run would begin*

---

## 4. Understand with Examples

### Example: s = ")()())"

| Index | Character | Effect | Current valid run length |
|---|---|---|---|
| 0 | ) | Nothing to match: becomes the new base | 0 |
| 1 | ( | Push | - |
| 2 | ) | Matches: run length = 2 - 0 = 2 | 2 |
| 3 | ( | Push | - |
| 4 | ) | Matches: run length = 4 - 0 = 4 | 4 |
| 5 | ) | Nothing to match (stack empties again): becomes the new base | 0 |

> **Answer**
> 
> The maximum run length observed is 4, matching the expected result

---

## 5. How Should We Think?

Before checking every possible substring for validity directly (expensive), notice that a stack of indices, combined with a "base" marker for wherever the current run last reset, directly tracks the current valid run's length as the string is scanned once.

> 💡 **Building the Intuition**
> 
> Observation 1: An opening bracket always gets pushed, remembering its position as a potential future match point.  
>   
> Observation 2: A closing bracket first tries to pop (match) the most recently pushed position; if this SUCCEEDS (the stack still has something left afterward), the current valid run extends from just after whatever is now the new top all the way to the current position, a length directly computable via subtraction.  
>   
> Observation 3: If popping empties the stack entirely, this closing bracket has NOTHING to match (an invalid, "broken streak" character); it becomes pushed itself, marking the new base position from which any future valid run would be measured.  
>   
> Observation 4: Starting the stack with a sentinel value of -1 (representing "position just before the string begins") elegantly handles the very beginning of the string as if there were already a valid base there, avoiding special-case logic.

This is a stack-based technique tracking a "base" position: whenever a closing bracket successfully matches, the run length is computed directly as the current index minus whatever base is now exposed on top of the stack.

---

## 6. Brute Force Solution

Check every possible substring (of even length, since odd-length substrings can never be validly balanced) for validity directly, tracking the longest one found.

### Step by step algorithm

- For every starting index i and every even ending length, check whether that substring is a fully valid parentheses sequence (using a simple balance-counter check).
- Track the maximum length among all valid substrings found.

**python**

```python
def is_valid(s):
    balance = 0
    for c in s:
        balance += 1 if c == '(' else -1
        if balance < 0:
            return False
    return balance == 0

def longest_valid_parentheses(s):
    n = len(s)
    max_len = 0
    for i in range(n):
        for j in range(i + 2, n + 1, 2):                                   # only EVEN lengths can possibly be valid
            if is_valid(s[i:j]):
                max_len = max(max_len, j - i)
    return max_len


if __name__ == "__main__":
    print(longest_valid_parentheses(")()())"))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isValid(String s) {
        int balance = 0;
        for (char c : s.toCharArray()) {
            balance += (c == '(') ? 1 : -1;
            if (balance < 0) return false;
        }
        return balance == 0;
    }

    int longestValidParentheses(String s) {
        int n = s.length();
        int maxLen = 0;
        for (int i = 0; i < n; i++) {
            for (int j = i + 2; j <= n; j += 2) {                                    // only EVEN lengths can possibly be valid
                if (isValid(s.substring(i, j))) {
                    maxLen = Math.max(maxLen, j - i);
                }
            }
        }
        return maxLen;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.longestValidParentheses(")()())"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValid(const string& s) {
    int balance = 0;
    for (char c : s) {
        balance += (c == '(') ? 1 : -1;
        if (balance < 0) return false;
    }
    return balance == 0;
}

int longestValidParentheses(string s) {
    int n = s.size();
    int maxLen = 0;
    for (int i = 0; i < n; i++) {
        for (int j = i + 2; j <= n; j += 2) {                                        // only EVEN lengths can possibly be valid
            if (isValid(s.substr(i, j - i))) {
                maxLen = max(maxLen, j - i);
            }
        }
    }
    return maxLen;
}

int main() {
    cout << longestValidParentheses(")()())") << endl;
    return 0;
}
```

### Why the code is written this way

- Only even-length substrings are ever checked, since a valid parentheses sequence must have an equal number of opens and closes.
- The validity check itself uses a simple running balance counter, going negative if a close ever exceeds the opens seen so far.

---

## 7. Analyze the Brute Force

Correctly finds the longest valid substring, since every possible candidate substring is explicitly checked.

> **Time and Space Complexity**
> 
> **Time:** O(n^3): O(n^2) substrings, each requiring an O(n) validity check.  
> **Space:** O(1) extra (excluding the substring being checked).

**Limitation:** checking every substring independently repeats a huge amount of overlapping work; a single stack-based pass with a "base" marker finds the answer directly in O(n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force checks every substring from scratch. Instead, maintain a stack of indices, seeded with a -1 sentinel (representing the position just before the string starts). For each opening bracket, push its index. For each closing bracket, pop; if the stack becomes empty, push the current index as a new base; otherwise, the current valid run's length is the current index minus whatever is now exposed on top of the stack, updating the running maximum.

Initialize a stack with -1. Walk through s: for '(', push the index. For ')', pop; if the stack is now empty, push the current index (a new base); otherwise, compute i - stack.top() and update the maximum length seen so far.

---

## 9. Optimized Solution

Use a stack of indices with a -1 sentinel base, computing the current valid run's length directly whenever a closing bracket successfully matches.

### Dry run for s = ")()())"

| i | char | Action | Stack after | maxLen |
|---|---|---|---|---|
| 0 | ) | Pop -1: stack empty, push 0 (new base) | [0] | 0 |
| 1 | ( | Push 1 | [0,1] | 0 |
| 2 | ) | Pop 1: stack=[0], not empty; length = 2-0=2 | [0] | 2 |
| 3 | ( | Push 3 | [0,3] | 2 |
| 4 | ) | Pop 3: stack=[0], not empty; length = 4-0=4 | [0] | 4 |
| 5 | ) | Pop 0: stack empty, push 5 (new base) | [5] | 4 |

> **Final answer**
> 
> The maximum length observed throughout is 4, matching the expected result.

**python**

```python
def longest_valid_parentheses(s):
    stack = [-1]                                                            # a "base" sentinel: the index just BEFORE the current valid run
    max_len = 0
    for i, c in enumerate(s):
        if c == '(':
            stack.append(i)                                                # remember this opening bracket's position
        else:
            stack.pop()                                                    # try to match this closing bracket against the most recent open
            if not stack:
                stack.append(i)                                            # nothing to match: this ')' becomes the NEW base
            else:
                max_len = max(max_len, i - stack[-1])                      # the current valid run spans from just after the new top to here
    return max_len


if __name__ == "__main__":
    print(longest_valid_parentheses(")()())"))
```

**java**

```java
import java.util.*;

public class Main {
    int longestValidParentheses(String s) {
        Deque<Integer> stack = new ArrayDeque<>();
        stack.push(-1);                                                                 // a "base" sentinel: the index just BEFORE the current valid run
        int maxLen = 0;
        for (int i = 0; i < s.length(); i++) {
            if (s.charAt(i) == '(') {
                stack.push(i);                                                            // remember this opening bracket's position
            } else {
                stack.pop();                                                               // try to match this closing bracket against the most recent open
                if (stack.isEmpty()) {
                    stack.push(i);                                                            // nothing to match: this ')' becomes the NEW base
                } else {
                    maxLen = Math.max(maxLen, i - stack.peek());                              // the current valid run spans from just after the new top to here
                }
            }
        }
        return maxLen;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.longestValidParentheses(")()())"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int longestValidParentheses(string s) {
    vector<int> stack;
    stack.push_back(-1);                                                                   // a "base" sentinel: the index just BEFORE the current valid run
    int maxLen = 0;
    for (int i = 0; i < (int)s.size(); i++) {
        if (s[i] == '(') {
            stack.push_back(i);                                                               // remember this opening bracket's position
        } else {
            stack.pop_back();                                                                  // try to match this closing bracket against the most recent open
            if (stack.empty()) {
                stack.push_back(i);                                                                // nothing to match: this ')' becomes the NEW base
            } else {
                maxLen = max(maxLen, i - stack.back());                                            // the current valid run spans from just after the new top to here
            }
        }
    }
    return maxLen;
}

int main() {
    cout << longestValidParentheses(")()())") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single linear pass.  
> **Space:** O(n), for the stack in the worst case.

### Why This Works

The stack, at any point, holds exactly the "unmatched" positions: the -1 sentinel or the most recent base, followed by any currently-unmatched opening brackets. When a closing bracket successfully pops an opening bracket, whatever is now exposed on top of the stack is precisely the position just BEFORE the current valid run started, so subtracting it from the current index gives exactly that run's length. When a closing bracket has nothing to match (an invalid character), it correctly becomes the new "reset point" for measuring any future valid run.

| Case | What happens |
|---|---|
| '(' encountered | Pushed, becoming a potential future match point |
| ')' successfully matches (stack non-empty after popping) | Run length = current index - new stack top; update the maximum |
| ')' has nothing to match (stack empties) | Push the current index as a new base for future runs |

### Code walkthrough

- The initial -1 sentinel elegantly handles a valid run starting at index 0, since 0 - (-1) = 1 would correctly measure a length-1 (single character) scenario, and more generally sets up the base correctly from the very start.
- Checking "stack is empty" immediately after popping (not before) correctly distinguishes a successful match from an unmatched closing bracket.
- The running maximum is updated only on a SUCCESSFUL match, since an unmatched closing bracket cannot be part of any valid run.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (check every substring directly) | O(n^3) | O(1) extra | Massively repeats overlapping validity checks |
| Optimized (stack with a base marker) | O(n) | O(n) | Tracks the current valid run's length directly in a single pass |

---

## 11. Key Takeaways

Extending simple bracket-MATCHING (yes/no valid) to bracket-LENGTH (longest valid run) is achieved by tracking a "base" position on the stack, resetting it whenever a bracket has nothing to match, and computing the run length directly via index subtraction whenever a match succeeds.

### Common mistakes

- Forgetting the initial -1 sentinel, which would require awkward special-casing for a valid run starting at the very beginning of the string.
- Updating the maximum length even when a closing bracket fails to match (the stack becomes empty), incorrectly counting an invalid position as part of a valid run.
- Confusing this with the simpler Valid Parentheses problem, which only needs a yes/no answer, not a length.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| An empty string | The answer is 0, since there are no characters at all |
| A string of only opening brackets (e.g., "((((") | The answer is 0, since nothing ever successfully matches |
| An entirely valid string (e.g., "()()()") | The full length is correctly identified as the longest run |

### Interview tips

- Explicitly explaining the ROLE of the -1 sentinel and why the stack top (after a successful pop) represents "the position just before the current run" clarifies the trickiest part of this technique.

> **If The Interviewer Says This, Think This**
> 
> "LONGEST valid parentheses SUBSTRING" (not just a yes/no validity check) points toward a stack tracking a resettable "base" position, enabling direct length computation on each successful match.

### Interview Follow-up Questions

- How would you solve this without a stack, using O(1) extra space instead? A two-pass approach (scanning left-to-right tracking open/close counts, then right-to-left) can achieve the same result without a stack, at the cost of a slightly less intuitive derivation.
- How does this problem build on the simpler Valid Parentheses problem? It extends the SAME stack-based matching idea, additionally tracking a resettable base position specifically to measure the LENGTH of each successfully matched run.
- What would change if the string could also contain other bracket types (e.g., [ and {)? The core "base" tracking idea would still apply, but the matching logic itself would need to verify TYPE correctness as well, similar to the original Valid Parentheses problem's type-checking.

### Pattern Connections

- A length-tracking extension of the core stack-based bracket matching technique from Valid Parentheses elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(n^3) time, O(1) extra space.  
> Optimized (stack with a base marker): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Stack-based bracket matching with a resettable "base" position
- **Core Idea:** A stack of indices, seeded with -1, tracks the position just before the current valid run; a successful match computes the run's length directly via subtraction, while an unmatched close resets the base
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Whatever is exposed on the stack's top right after a successful pop is exactly the position just before the current valid run began
- **Interview Difficulty:** Hard
- **One-line memory trick:** Stack seeded with -1; pop on ')'; empty means new base, else length = i - new top

---

# Practice in the code editor

## Problem

Given a string containing just the characters '(' and ')', return the length of the longest valid (well-formed) parentheses substring.

A string is valid (well-formed) when every '(' has a matching ')' after it, every ')' has a matching '(' before it, and the pairs are properly nested, as in "()", "(())" or "()(())". The answer must be a contiguous substring of s.

If s is empty or contains no valid substring, the answer is 0.

Input format: One line containing the string s. The line may be empty.

Output format: Print a single integer, the length of the longest valid parentheses substring.

## Examples

**Example 1**

```
Input:  s = "(()"
Output: 2
```

The longest valid parentheses substring is "()".
**Example 2**

```
Input:  s = ")()())"
Output: 4
```

The longest valid parentheses substring is "()()".
**Example 3**

```
Input:  s = "()(())"
Output: 6
```

The whole string is valid: "()" followed by "(())".

## Constraints

- `0 <= s.length <= 3 * 10^4`
- `s[i] is '(', or ')'`

## Hints

<details><summary>Hint 1</summary>

Use a stack of indices, seeded with -1 (a 'base' sentinel representing the position just before the string starts).

</details>

<details><summary>Hint 2</summary>

Push the index of every '('; for ')', pop first.

</details>

<details><summary>Hint 3</summary>

If the stack becomes empty after popping, push the current index as a new base; otherwise, the current valid run's length is the current index minus the new stack top.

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
    // Find the length of the longest contiguous substring that is a
    // valid (well-formed) parentheses sequence. A stack of indices,
    // seeded with -1 as a "base" sentinel, computes the current valid
    // run's length directly whenever a ')' successfully matches. Print
    // the length.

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
        // Find the length of the longest contiguous substring that is a
        // valid (well-formed) parentheses sequence. A stack of indices,
        // seeded with -1 as a "base" sentinel, computes the current valid
        // run's length directly whenever a ')' successfully matches. Print
        // the length.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Find the length of the longest contiguous substring that is a
    # valid (well-formed) parentheses sequence. A stack of indices,
    # seeded with -1 as a "base" sentinel, computes the current valid
    # run's length directly whenever a ')' successfully matches. Print
    # the length.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0] || '';

// Write your solution here.
// Find the length of the longest contiguous substring that is a
// valid (well-formed) parentheses sequence. A stack of indices,
// seeded with -1 as a "base" sentinel, computes the current valid
// run's length directly whenever a ')' successfully matches. Print
// the length.

```

## Sample test cases

**Test 1**

Input:

```
(()
```

Expected output:

```
2
```
**Test 2**

Input:

```
)()())
```

Expected output:

```
4
```
**Test 3**

Input:

```
()(())
```

Expected output:

```
6
```

