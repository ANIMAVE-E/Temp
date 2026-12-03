# Valid Parentheses

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: repeatedly erasing matched pairs versus a single-pass stack that checks each closing bracket against the current top.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/valid-parentheses  
Code editor: https://algorithmxlr8.io/solve-dsa/valid-parentheses

## 1. Problem Statement

Given a string s containing just the characters '(', ')', '{', '}', '[', and ']', determine if the input string is valid. A string is valid if: every opening bracket is closed by the same TYPE of closing bracket, and opening brackets are closed in the CORRECT ORDER (the most recently opened one must be closed first).

![](../images/valid-parentheses/1785022417092-903510285.png)

*A stack tracks unmatched opening brackets; each closing bracket must match whatever is currently on TOP of the stack*

| Aspect | Detail |
|---|---|
| Input | A string containing only the six bracket characters |
| Output | True if the string is validly matched and ordered, false otherwise |
| Goal | Verify both correct bracket TYPE matching and correct nesting ORDER |
| Constraints | 1 <= s.length <= 10^4; s consists only of bracket characters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Brackets must close in the OPPOSITE order they were opened (most recent first) | A stack, since it naturally provides last-in-first-out access, exactly matching how nested brackets must resolve |
| Both TYPE matching and ORDER matter | On each closing bracket, the stack's top (the most recently opened, still-unmatched bracket) must be checked against the expected type |

---

## 3. Understand the Problem

Every closing bracket must correspond to the MOST RECENTLY opened, still-unclosed bracket of the matching type; if any closing bracket does not match what was most recently opened, or if the string ends with unmatched opening brackets remaining, the string is invalid.

> **Analogy: A Stack of Nested Boxes That Must Be Closed in Reverse Order**
> 
> Imagine opening a series of nested boxes, one inside another. To validly close them all back up, the innermost (most recently opened) box must always be closed FIRST, before any box that contains it. Trying to close an outer box while an inner one is still open is invalid, exactly like a mismatched bracket sequence.

![](../images/valid-parentheses/1785022418910-203968065.png)

*Push every opening bracket; on a closing bracket, pop and verify it matches the expected type*

---

## 4. Understand with Examples

### Example: s = "()[]{}"

| Step | Stack after | Why |
|---|---|---|
| ( | [(] | Push opening bracket |
| ) | [] | Matches top of stack "(" : pop it |
| [ | [[] | Push opening bracket |
| ] | [] | Matches top of stack "[" : pop it |
| { | [{] | Push opening bracket |
| } | [] | Matches top of stack "{" : pop it |
| Answer | true | Stack is empty at the end: every bracket matched correctly |

### Example: s = "([)]"

| Step | Stack after | Why |
|---|---|---|
| ( | [(] | Push opening bracket |
| [ | [(,[] | Push opening bracket |
| ) | - | Top of stack is "[", but ")" expects "(": MISMATCH |
| Answer | false | The order is wrong: "(" was opened before "[", so it must close AFTER "[", not before |

---

## 5. How Should We Think?

Before repeatedly scanning and erasing matched pairs from the string (slow and clumsy), notice that a stack directly models "the most recently opened bracket must close first," resolving both type and order in a single pass.

> 💡 **Building the Intuition**
> 
> Observation 1: Every opening bracket needs to be "remembered" until its matching closing bracket is found.  
>   
> Observation 2: The bracket that must be closed NEXT is always the MOST RECENTLY opened one still unmatched, exactly the last-in-first-out behavior a stack provides.  
>   
> Observation 3: On each closing bracket, popping the stack's top and checking it matches the expected opening type directly verifies both the type AND the order in one step.  
>   
> Observation 4: If a closing bracket appears when the stack is empty (nothing to match against), or the popped bracket does not match, the string is immediately invalid.  
>   
> Observation 5: After processing the entire string, the stack must be completely empty for the string to be valid: any remaining unmatched opening brackets mean the string was never properly closed.

This is the classic stack-based bracket matching technique: push every opening bracket, and on each closing bracket, verify it matches whatever is currently on top of the stack.

---

## 6. Brute Force Solution

Repeatedly search for and remove any innermost matched pair ("()", "[]", or "{}") from the string, until no more such pairs exist; the string is valid only if it becomes completely empty.

### Step by step algorithm

- Search the string for any occurrence of "()", "[]", or "{}" and remove it.
- Repeat until no more such pairs can be found; the string is valid if and only if it is now completely empty.

**python**

```python
def is_valid(s):
    while '()' in s or '[]' in s or '{}' in s:                             # repeatedly erase any innermost matched pair
        s = s.replace('()', '').replace('[]', '').replace('{}', '')
    return s == ''                                                          # valid only if EVERYTHING cancels out completely


if __name__ == "__main__":
    print(is_valid("()[]{}"))
    print(is_valid("([)]"))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isValid(String s) {
        while (s.contains("()") || s.contains("[]") || s.contains("{}")) {          // repeatedly erase any innermost matched pair
            s = s.replace("()", "").replace("[]", "").replace("{}", "");
        }
        return s.isEmpty();                                                            // valid only if EVERYTHING cancels out completely
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.isValid("()[]{}"));
        System.out.println(solution.isValid("([)]"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValid(string s) {
    size_t pos;
    while ((pos = s.find("()")) != string::npos ||                                  // repeatedly erase any innermost matched pair
           (pos = s.find("[]")) != string::npos ||
           (pos = s.find("{}")) != string::npos) {
        s.erase(pos, 2);
    }
    return s.empty();                                                                  // valid only if EVERYTHING cancels out completely
}

int main() {
    cout << boolalpha << isValid("()[]{}") << endl;
    cout << boolalpha << isValid("([)]") << endl;
    return 0;
}
```

### Why the code is written this way

- Repeatedly removing any innermost matched pair simulates "resolving" brackets from the inside out, eventually reducing a valid string to nothing.
- This directly reflects the definition of validity, but does so very inefficiently, rescanning the string from scratch after every single removal.

---

## 7. Analyze the Brute Force

Correctly determines validity, since repeatedly removing matched innermost pairs is a valid (if slow) way to fully resolve a properly nested string down to nothing.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, since each removal can require rescanning the string from scratch.  
> **Space:** O(n), for the string being repeatedly modified.

**Limitation:** repeatedly rescanning the string is far slower than necessary; a stack resolves the exact same logic in a single O(n) pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force repeatedly rescans the whole string after each removal. Instead, use a stack: push every opening bracket as it is encountered. On a closing bracket, immediately check whether the stack's top matches the expected type (popping it if so); if not (or the stack is empty), the string is invalid immediately. At the end, the string is valid only if the stack is completely empty.

Walk through the string once. For each opening bracket, push it. For each closing bracket, check if the stack is empty or its top does not match the expected corresponding opening bracket; if so, return false immediately. After the full walk, return whether the stack is empty.

---

## 9. Optimized Solution

Push opening brackets onto a stack; verify each closing bracket against the stack's current top in a single linear pass.

### Dry run for s = "([)]"

| Character | Action | Stack after |
|---|---|---|
| ( | Push | ( |
| [ | Push | (, [ |
| ) | Expects top to be "(", but top is "[": MISMATCH, return false immediately | - |

> **Final answer**
> 
> The function returns false as soon as the mismatch is detected, matching the expected result.

**python**

```python
def is_valid(s):
    stack = []
    pairs = {')': '(', ']': '[', '}': '{'}                                  # maps each closing bracket to its expected opening match
    for c in s:
        if c in '([{':
            stack.append(c)                                                # push every opening bracket
        else:
            if not stack or stack.pop() != pairs[c]:                       # a closing bracket must match the MOST RECENT unmatched opening one
                return False
    return not stack                                                        # valid only if every opening bracket found its match


if __name__ == "__main__":
    print(is_valid("()[]{}"))
    print(is_valid("([)]"))
```

**java**

```java
import java.util.*;

public class Main {
    boolean isValid(String s) {
        Deque<Character> stack = new ArrayDeque<>();
        Map<Character, Character> pairs = Map.of(')', '(', ']', '[', '}', '{');           // maps each closing bracket to its expected opening match
        for (char c : s.toCharArray()) {
            if (c == '(' || c == '[' || c == '{') {
                stack.push(c);                                                                // push every opening bracket
            } else {
                if (stack.isEmpty() || stack.pop() != pairs.get(c)) return false;                 // a closing bracket must match the MOST RECENT unmatched opening one
            }
        }
        return stack.isEmpty();                                                                // valid only if every opening bracket found its match
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.isValid("()[]{}"));
        System.out.println(solution.isValid("([)]"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValid(string s) {
    stack<char> st;
    unordered_map<char, char> pairs = {{')', '('}, {']', '['}, {'}', '{'}};              // maps each closing bracket to its expected opening match
    for (char c : s) {
        if (c == '(' || c == '[' || c == '{') {
            st.push(c);                                                                       // push every opening bracket
        } else {
            if (st.empty() || st.top() != pairs[c]) return false;                                // a closing bracket must match the MOST RECENT unmatched opening one
            st.pop();
        }
    }
    return st.empty();                                                                       // valid only if every opening bracket found its match
}

int main() {
    cout << boolalpha << isValid("()[]{}") << endl;
    cout << boolalpha << isValid("([)]") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass through the string.  
> **Space:** O(n), for the stack in the worst case (all opening brackets).

### Why This Works

The stack always holds exactly the sequence of currently unmatched opening brackets, from oldest (bottom) to most recent (top). Since a valid string requires the MOST RECENTLY opened bracket to close FIRST, checking each closing bracket against the stack's top is precisely the correct check. If the string is valid throughout and the stack ends up empty, every opening bracket found its match in the correct order.

| Case | What happens |
|---|---|
| A closing bracket matches the stack's top | Pop it and continue |
| A closing bracket does NOT match the top (or the stack is empty) | Immediately invalid, return false |
| The string ends with the stack still non-empty | Invalid: some opening brackets were never closed |

### Code walkthrough

- A hash map from each closing bracket to its expected opening match keeps the comparison logic clean and easy to extend to more bracket types.
- Checking "stack is empty" BEFORE popping prevents an error when a closing bracket appears with no corresponding opening bracket at all.
- The final "stack is empty" check catches the case of unmatched opening brackets remaining at the end (e.g., the string "(((").

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (repeatedly remove matched pairs) | O(n^2) | O(n) | Correct, but rescans the string after every single removal |
| Optimized (stack-based single pass) | O(n) | O(n) | Resolves both type and order matching directly in one pass |

---

## 11. Key Takeaways

Whenever a "must close/resolve in reverse order of opening" structure appears (brackets, nested scopes, matching tags), a stack is almost always the right tool, since it naturally provides last-in-first-out access matching that exact requirement.

### Common mistakes

- Forgetting to check whether the stack is empty before popping on a closing bracket, causing an error on strings like just ")".
- Forgetting the final "is the stack empty" check, incorrectly accepting strings with leftover unmatched opening brackets like "(((".
- Comparing bracket CHARACTERS directly instead of using a proper type-matching map, which can get error-prone with more bracket types.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A string with only opening brackets (e.g., "(((") | Invalid: the stack is non-empty at the end |
| A string with only closing brackets (e.g., ")))") | Invalid: the stack is empty when a closing bracket needs a match |
| An empty string | Trivially valid (though constraints guarantee at least 1 character in this specific problem) |

### Interview tips

- Explicitly stating "a stack models last-in-first-out, exactly matching how nested brackets must resolve" up front demonstrates the key pattern-recognition insight clearly.

> **If The Interviewer Says This, Think This**
> 
> "Brackets/parentheses must close in the correct NESTED order" points directly toward a stack-based matching approach.

### Interview Follow-up Questions

- How would you extend this to also validate custom bracket-like tags (e.g., HTML tags)? The exact same stack technique applies, pushing opening tags and matching them against closing tags.
- What is the maximum stack size needed, and when does it occur? Up to n/2 in the worst case, when the first half of the string consists entirely of opening brackets.
- How would you modify this to also RETURN the position of the first invalid character, rather than just true/false? Track the current index when a mismatch or empty-stack pop is detected, and return that index instead of immediately returning false.

### Pattern Connections

- The foundational stack-based matching pattern that generalizes to many other problems in this category, including Longest Valid Parentheses and Score of Parentheses.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(n) space.  
> Optimized (stack-based single pass): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Stack-based bracket matching
- **Core Idea:** Push opening brackets; on each closing bracket, verify it matches the stack's current top, popping it; the string is valid only if the stack ends empty
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** A stack's last-in-first-out behavior exactly matches the requirement that the most recently opened bracket must close first
- **Interview Difficulty:** Easy
- **One-line memory trick:** Push opens; on a close, pop and check it matches; valid only if the stack ends empty

---

# Practice in the code editor

## Problem

Given a string s containing just the characters '(', ')', '{', '}', '[' and ']', determine if the input string is valid.

An input string is valid if:
- Open brackets must be closed by the same type of brackets.
- Open brackets must be closed in the correct order.
- Every close bracket has a corresponding open bracket of the same type.

In the correct order means that the bracket opened last must be closed first, so brackets may be nested inside each other but may not cross, as in "([)]". A string that still has unclosed open brackets at the end is not valid.

Input format: a single line containing the string s.

Output format: print true if s is valid, otherwise print false.

## Examples

**Example 1**

```
Input:  s = "()[]{}"
Output: true
```

Each open bracket is immediately closed by a bracket of the same type.
**Example 2**

```
Input:  s = "([)]"
Output: false
```

The '[' is opened after '(' and must be closed first, but ')' arrives while '[' is still open.
**Example 3**

```
Input:  s = "{[]}"
Output: true
```

The pair [] is nested inside {}, and both are closed in the correct order.

## Constraints

- `1 <= s.length <= 10^4`
- `s consists of parentheses only '()[]{}'`

## Hints

<details><summary>Hint 1</summary>

Use a stack: push every opening bracket as it is encountered.

</details>

<details><summary>Hint 2</summary>

On a closing bracket, check whether the stack's top matches the expected opening type; if not (or the stack is empty), the string is invalid.

</details>

<details><summary>Hint 3</summary>

The string is valid only if the stack is completely empty after processing every character.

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
    // Determine if s (containing only '(', ')', '{', '}', '[', ']') is
    // validly matched and nested. Print "true" or "false".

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
        // Determine if s (containing only '(', ')', '{', '}', '[', ']') is
        // validly matched and nested. Print "true" or "false".
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Determine if s (containing only '(', ')', '{', '}', '[', ']') is
    # validly matched and nested. Print "true" or "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];

// Write your solution here.
// Determine if s (containing only '(', ')', '{', '}', '[', ']') is
// validly matched and nested. Print "true" or "false".

```

## Sample test cases

**Test 1**

Input:

```
()[]{}
```

Expected output:

```
true
```
**Test 2**

Input:

```
([)]
```

Expected output:

```
false
```
**Test 3**

Input:

```
{[]}
```

Expected output:

```
true
```

