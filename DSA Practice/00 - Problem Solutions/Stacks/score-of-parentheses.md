# Score of Parentheses

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: recursive substring parsing versus a single stack pass where each nesting level resolves and folds directly into its parent.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/score-of-parentheses  
Code editor: https://algorithmxlr8.io/solve-dsa/score-of-parentheses

## 1. Problem Statement

Given a balanced parentheses string s, return its SCORE according to these rules: "()" has score 1; "AB" (two balanced strings concatenated) has score A + B; and "(A)" (a balanced string wrapped in one more layer) has score 2 * A.

![](../images/score-of-parentheses/1785053884041-153929630.png)

*A stack of partial scores, one per nesting level, directly implements the scoring rules: "()" contributes 1, and closing a wrapped level DOUBLES its contents' score before folding it into the parent*

| Aspect | Detail |
|---|---|
| Input | A balanced parentheses string s |
| Output | The integer score of the string, per the stated rules |
| Goal | Compute the score in a single linear pass, without explicitly parsing a tree structure |
| Constraints | 2 <= s.length <= 50; s consists only of '(' and ')'; s is a balanced parentheses string |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Nested structure with rules that COMBINE based on depth (doubling per nesting level) | A stack, with each level of the stack representing the accumulated score of ONE nesting depth |
| "AB" scores as A + B (concatenation at the SAME level) | When a level completes, its score should be ADDED into its parent level's running total, not replace it |

---

## 3. Understand the Problem

Each matched pair of parentheses either directly scores 1 (if it is an empty "()"), or DOUBLES whatever score its contents accumulated (if it wraps something nested inside); multiple such groups appearing side by side at the same level simply ADD their scores together.

> **Analogy: A Nested Bonus Multiplier System**
> 
> Imagine a game where completing an empty task scores exactly 1 point, but completing a task that CONTAINS other sub-tasks DOUBLES whatever points those sub-tasks earned. Multiple sibling tasks (at the same level) simply add their points together. A stack, with one "current running total" per nesting level, directly tracks this: entering a nested task starts a fresh running total at zero, and completing it folds its (possibly doubled) score back into whatever level it was nested within.

![](../images/score-of-parentheses/1785053885922-160563832.png)

*Each stack level accumulates its own score; closing a level resolves its value (1, or double if non-empty) and folds it into the parent level below*

---

## 4. Understand with Examples

### Example: s = "(()(()))"

| Step | Stack (top to bottom) | Why |
|---|---|---|
| "(" : enter a new level | [0, 0] | A fresh nesting level begins, starting at 0 |
| "(" : enter another new level | [0, 0, 0] | Nesting deeper |
| ")" : close the innermost (empty) level: scores 1, folds into parent | [0, 1] | "()" directly scores 1 |
| "(" : enter a new level | [0, 1, 0] | - |
| "(" : enter another new level | [0, 1, 0, 0] | - |
| ")" : close the innermost (empty) level: scores 1, folds into parent | [0, 1, 1] | "()" scores 1 again |
| ")" : close this level (value 1, non-empty): doubles to 2, folds into parent | [0, 3] | A wrapped, non-empty level always doubles |
| ")" : close the outermost level (value 3): doubles to 6 | [6] | The final wrap doubles everything accumulated inside it |

> **Answer**
> 
> 6, matching the expected result

---

## 5. How Should We Think?

Before building an explicit parse tree to represent the nested structure, notice that a stack, with each level tracking the accumulated score for its own nesting depth, directly implements the scoring rules in a single linear pass.

> 💡 **Building the Intuition**
> 
> Observation 1: An opening parenthesis always begins a FRESH nesting level, which should start accumulating its own score from 0.  
>   
> Observation 2: A closing parenthesis completes the CURRENT (innermost) level: if that level's accumulated score is still exactly 0 (meaning nothing was nested inside, an empty "()"), it resolves to a score of 1; otherwise, its accumulated score DOUBLES (the "(A)" rule).  
>   
> Observation 3: Whatever score a level resolves to (1, or double its contents) must be ADDED into the PARENT level (the one just below it on the stack), correctly implementing the "AB = A + B" concatenation rule for siblings at the same depth.  
>   
> Observation 4: A stack initialized with a single 0 (representing the "outermost" implicit level) elegantly handles the very top of the string uniformly, with the final answer simply being whatever remains at the bottom once the entire string has been processed.

This is a stack-based technique where each level accumulates its own score: closing a level resolves it (1 if empty, doubled otherwise) and folds that resolved value into its parent.

---

## 6. Brute Force Solution

Recursively parse the string: split it into its top-level balanced pieces (siblings, summed), and for a string fully wrapped in one outer pair, recursively score its contents and double the result.

### Step by step algorithm

- Determine whether the entire string is ONE single top-level group (fully wrapped in one outer parenthesis pair); if so, recursively score the inner contents and double the result.
- Otherwise, split the string at every point the nesting depth returns to 0 (top-level sibling boundaries), recursively score each piece, and sum them.

**python**

```python
def score_of_parentheses(s):
    def score(sub):                                                        # recursively score one balanced string, splitting at top-level pairs
        if sub == '()':
            return 1
        if sub[0] == '(' and sub[-1] == ')' and is_one_group(sub):
            return 2 * score(sub[1:-1])
        parts = split_top_level(sub)                                       # split into top-level balanced pieces, sum their scores
        return sum(score(p) for p in parts)

    def is_one_group(sub):
        depth = 0
        for i, c in enumerate(sub):
            depth += 1 if c == '(' else -1
            if depth == 0 and i != len(sub) - 1:
                return False                                               # depth returned to 0 before the very end: NOT a single group
        return True

    def split_top_level(sub):
        parts, depth, start = [], 0, 0
        for i, c in enumerate(sub):
            depth += 1 if c == '(' else -1
            if depth == 0:
                parts.append(sub[start:i + 1])
                start = i + 1
        return parts

    return score(s)


if __name__ == "__main__":
    print(score_of_parentheses("(()(()))"))
```

**java**

```java
import java.util.*;

public class Main {
    int scoreOfParentheses(String s) {
        return score(s);
    }

    boolean isOneGroup(String sub) {
        int depth = 0;
        for (int i = 0; i < sub.length(); i++) {
            depth += (sub.charAt(i) == '(') ? 1 : -1;
            if (depth == 0 && i != sub.length() - 1) return false;                  // depth returned to 0 before the very end: NOT a single group
        }
        return true;
    }

    List<String> splitTopLevel(String sub) {
        List<String> parts = new ArrayList<>();
        int depth = 0, start = 0;
        for (int i = 0; i < sub.length(); i++) {
            depth += (sub.charAt(i) == '(') ? 1 : -1;
            if (depth == 0) {
                parts.add(sub.substring(start, i + 1));
                start = i + 1;
            }
        }
        return parts;
    }

    int score(String sub) {                                                            // recursively score one balanced string, splitting at top-level pairs
        if (sub.equals("()")) return 1;
        if (sub.charAt(0) == '(' && sub.charAt(sub.length() - 1) == ')' && isOneGroup(sub)) {
            return 2 * score(sub.substring(1, sub.length() - 1));
        }
        int total = 0;
        for (String part : splitTopLevel(sub)) total += score(part);                       // split into top-level balanced pieces, sum their scores
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.scoreOfParentheses("(()(()))"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isOneGroup(const string& sub) {
    int depth = 0;
    for (int i = 0; i < (int)sub.size(); i++) {
        depth += (sub[i] == '(') ? 1 : -1;
        if (depth == 0 && i != (int)sub.size() - 1) return false;                     // depth returned to 0 before the very end: NOT a single group
    }
    return true;
}

vector<string> splitTopLevel(const string& sub) {
    vector<string> parts;
    int depth = 0, start = 0;
    for (int i = 0; i < (int)sub.size(); i++) {
        depth += (sub[i] == '(') ? 1 : -1;
        if (depth == 0) {
            parts.push_back(sub.substr(start, i - start + 1));
            start = i + 1;
        }
    }
    return parts;
}

int score(const string& sub) {                                                           // recursively score one balanced string, splitting at top-level pairs
    if (sub == "()") return 1;
    if (sub.front() == '(' && sub.back() == ')' && isOneGroup(sub)) {
        return 2 * score(sub.substr(1, sub.size() - 2));
    }
    int total = 0;
    for (auto& part : splitTopLevel(sub)) total += score(part);                             // split into top-level balanced pieces, sum their scores
    return total;
}

int scoreOfParentheses(string s) {
    return score(s);
}

int main() {
    cout << scoreOfParentheses("(()(()))") << endl;
    return 0;
}
```

### Why the code is written this way

- Checking "is this the whole string one wrapped group" directly implements the "(A)" doubling rule.
- Splitting at depth-0 points directly implements the "AB" concatenation (summing) rule for sibling groups.

---

## 7. Analyze the Brute Force

Correctly computes the score, since it directly and recursively applies the exact rules given in the problem's definition.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, since each recursive call may rescan a substring, and nesting can be up to O(n) deep.  
> **Space:** O(n), for the recursion stack and intermediate substrings.

**Limitation:** repeatedly re-parsing substrings (checking "is one group," splitting into pieces) is unnecessary overhead; a single stack pass computes the identical result directly, without ever creating substrings.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force repeatedly re-parses substrings recursively. Instead, use a single stack, where each level (from the moment it is entered via "(") accumulates its own running score. When a level closes (via ")"), resolve it (1 if it was empty, or double if it had accumulated some inner score), then IMMEDIATELY fold that resolved value into the new top of the stack (the parent level), continuing in a single linear pass.

Initialize a stack with a single 0. For each character: "(" pushes a fresh 0. ")" pops the current level's value v, computes its resolved score (1 if v == 0, else 2*v), and adds that resolved score directly to the new top of the stack. Return the final remaining value (stack[0]) after processing the entire string.

---

## 9. Optimized Solution

Use a stack where each nesting level accumulates its own score; closing a level resolves and folds it directly into its parent, all in one linear pass.

### Dry run for s = "()(())"

| Character | Action | Stack after |
|---|---|---|
| ( | Push 0 | [0,0] |
| ) | Pop 0: resolves to 1 (empty). Add to new top | [1] |
| ( | Push 0 | [1,0] |
| ( | Push 0 | [1,0,0] |
| ) | Pop 0: resolves to 1 (empty). Add to new top | [1,1] |
| ) | Pop 1: resolves to 2*1=2 (non-empty, doubles). Add to new top | [3] |

> **Final answer**
> 
> The remaining stack value is 3 (score of "()" is 1, plus score of "(())" is 2, totaling 3 via the "AB" concatenation rule).

**python**

```python
def score_of_parentheses(s):
    stack = [0]                                                            # stack[-1] accumulates the score of the CURRENT nesting level
    for c in s:
        if c == '(':
            stack.append(0)                                                # a fresh, empty nesting level begins
        else:
            v = stack.pop()                                                # the just-completed level's total score
            add = 1 if v == 0 else 2 * v                                  # "()" scores exactly 1; anything nested doubles
            stack[-1] += add                                               # fold the completed level's score into its PARENT level
    return stack[0]


if __name__ == "__main__":
    print(score_of_parentheses("()(())"))
```

**java**

```java
import java.util.*;

public class Main {
    int scoreOfParentheses(String s) {
        Deque<Integer> stack = new ArrayDeque<>();
        stack.push(0);                                                                  // stack top accumulates the score of the CURRENT nesting level
        for (char c : s.toCharArray()) {
            if (c == '(') {
                stack.push(0);                                                             // a fresh, empty nesting level begins
            } else {
                int v = stack.pop();                                                        // the just-completed level's total score
                int add = (v == 0) ? 1 : 2 * v;                                              // "()" scores exactly 1; anything nested doubles
                stack.push(stack.pop() + add);                                               // fold the completed level's score into its PARENT level
            }
        }
        return stack.pop();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.scoreOfParentheses("()(())"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int scoreOfParentheses(string s) {
    vector<int> stack = {0};                                                            // stack.back() accumulates the score of the CURRENT nesting level
    for (char c : s) {
        if (c == '(') {
            stack.push_back(0);                                                            // a fresh, empty nesting level begins
        } else {
            int v = stack.back();
            stack.pop_back();                                                              // the just-completed level's total score
            int add = (v == 0) ? 1 : 2 * v;                                                 // "()" scores exactly 1; anything nested doubles
            stack.back() += add;                                                            // fold the completed level's score into its PARENT level
        }
    }
    return stack.back();
}

int main() {
    cout << scoreOfParentheses("()(())") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single linear pass.  
> **Space:** O(n), for the stack in the worst case (deeply nested parentheses).

### Why This Works

Each stack entry precisely represents "the accumulated score for whatever is currently open at this nesting depth." When a closing parenthesis resolves a level, the "1 if empty, else double" rule directly implements the problem's two base cases ("()" and "(A)"), and immediately folding that resolved value into the parent level directly implements the "AB = A + B" sibling-summing rule, since siblings at the SAME level naturally accumulate into the SAME stack entry as they are each closed in turn.

| Case | What happens |
|---|---|
| A level closes with accumulated value 0 | It was an empty "()", resolving to exactly 1 |
| A level closes with a non-zero accumulated value v | It had something nested inside, resolving to 2*v (the doubling rule) |
| Multiple sibling groups at the same level | Each one's resolved score is added into the SAME parent stack entry, naturally implementing summation |

### Code walkthrough

- The initial stack seeded with a single 0 represents the "outermost" implicit level, letting the very first characters of the string be processed uniformly, without special-casing.
- Resolving a level (1 or 2*v) and folding it into the parent happens in the SAME step, avoiding ever needing a separate "combine siblings" pass.
- The final answer is simply whatever remains in the stack after the entire string is processed (which will always be a single value, since the string is guaranteed balanced).

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (recursive parse: split, wrap-check, recurse) | O(n^2) | O(n) | Correct, but repeatedly re-parses and creates substrings |
| Optimized (single stack pass, resolve-and-fold) | O(n) | O(n) | Computes the identical result directly, with no substrings or re-parsing |

---

## 11. Key Takeaways

When a nested structure's scoring rule DEPENDS on nesting depth (doubling per level, here), a stack where each level tracks its own running score, resolved and folded into its parent upon closing, directly and efficiently implements the rules in a single pass, without ever needing to build an explicit tree or re-parse substrings.

### Common mistakes

- Forgetting to initialize the stack with a base 0 entry, which would require awkward special-casing for the very outermost level.
- Resolving a closed level's score but forgetting to FOLD it into the parent (instead, say, storing it separately), breaking the sibling-summation rule.
- Confusing "double the level's OWN value" (2*v, for a wrapped non-empty level) with "always contribute exactly 1," which only applies to a truly empty "()".

### Edge cases

| Edge case | Expected behavior |
|---|---|
| s = "()" | The simplest case: resolves directly to 1 |
| Deeply nested single chain (e.g., "((()))") | Doubles repeatedly at each level: 1, then 2, then 4 |
| Many sibling "()" groups (e.g., "()()()()") | Each contributes exactly 1, summing to the total count of groups |

### Interview tips

- Explicitly stating "each stack level IS a running score, and closing a level always folds its resolved value into its parent" up front conveys the complete mental model in one sentence.

> **If The Interviewer Says This, Think This**
> 
> "Nested scoring rule that DOUBLES per level, with siblings ADDING" points toward a stack where each level tracks its own accumulated score, resolved and folded into its parent on close.

### Interview Follow-up Questions

- How would the rule change if TRIPLING (not doubling) were used for wrapped groups instead? Simply change the "2 * v" resolution to "3 * v"; the rest of the technique applies identically.
- How would you compute the MAXIMUM nesting depth simultaneously, in the same pass? Track the stack's size at each point, updating a running maximum, since stack size directly corresponds to nesting depth.
- How does this connect to Remove Outermost Parentheses and Longest Valid Parentheses elsewhere in this category? All three rely on tracking NESTING DEPTH directly (via a counter or stack), rather than building an explicit parse tree, to solve structurally different but conceptually related problems.

### Pattern Connections

- The "each stack level accumulates its own score" technique, conceptually related to Remove Outermost Parentheses' depth-counter approach, both avoiding an explicit parse tree in favor of direct depth tracking.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(n) space.  
> Optimized (single stack pass, resolve-and-fold): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Stack where each nesting level accumulates its own running score
- **Core Idea:** "(" starts a fresh level at 0; ")" resolves the level (1 if empty, else double) and folds that value directly into its parent level, naturally implementing both the doubling and sibling-summing rules in one pass
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Resolving and folding happen in the SAME step, letting siblings at the same level naturally accumulate into the same parent stack entry
- **Interview Difficulty:** Medium
- **One-line memory trick:** "(" pushes 0; ")" pops v, adds (1 if v==0 else 2v) to the new top

---

# Practice in the code editor

## Problem

Given a balanced parentheses string s, return the score of the string.

The score of a balanced parentheses string is based on the following rule:
- "()" has score 1.
- AB has score A + B, where A and B are balanced parentheses strings.
- (A) has score 2 * A, where A is a balanced parentheses string.

So concatenating balanced strings adds their scores, and wrapping a balanced string in one more pair of parentheses doubles its score. Another way to see it: every innermost "()" at nesting depth d (the number of pairs around it) contributes 2^d to the total score, and the score is the sum of these contributions.

Input format: a single line containing s.

Output format: print a single integer, the score of s.

## Examples

**Example 1**

```
Input:  s = "()"
Output: 1
```

"()" has score 1 by the first rule.
**Example 2**

```
Input:  s = "(())"
Output: 2
```

The inner "()" has score 1 and wrapping it doubles that, giving 2.
**Example 3**

```
Input:  s = "(()(()))"
Output: 6
```

Inside the outer pair is "()(())" with score 1 + 2 = 3. The outer pair doubles it to 6.

## Constraints

- `2 <= s.length <= 50`
- `s consists of only '(' and ')'`
- `s is a balanced parentheses string`

## Hints

<details><summary>Hint 1</summary>

Use a stack where each nesting level accumulates its own running score, starting at 0 when entered.

</details>

<details><summary>Hint 2</summary>

On '(', push a fresh 0. On ')', pop the level's value v.

</details>

<details><summary>Hint 3</summary>

Resolve v: if it was 0 (empty), the level scores 1; otherwise it scores 2*v (doubling). Add that resolved score into the new top of the stack (its parent level).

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
    // "()" scores 1; "AB" scores A + B; "(A)" scores 2*A. Use a stack
    // where each nesting level accumulates its own score: '(' pushes
    // a fresh 0; ')' pops the level's value v, resolves it (1 if
    // v==0, else 2*v), and adds that into the new top (its parent
    // level). Print the final score.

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
        // "()" scores 1; "AB" scores A + B; "(A)" scores 2*A. Use a stack
        // where each nesting level accumulates its own score: '(' pushes
        // a fresh 0; ')' pops the level's value v, resolves it (1 if
        // v==0, else 2*v), and adds that into the new top (its parent
        // level). Print the final score.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # "()" scores 1; "AB" scores A + B; "(A)" scores 2*A. Use a stack
    # where each nesting level accumulates its own score: '(' pushes
    # a fresh 0; ')' pops the level's value v, resolves it (1 if
    # v==0, else 2*v), and adds that into the new top (its parent
    # level). Print the final score.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];

// Write your solution here.
// "()" scores 1; "AB" scores A + B; "(A)" scores 2*A. Use a stack
// where each nesting level accumulates its own score: '(' pushes
// a fresh 0; ')' pops the level's value v, resolves it (1 if
// v==0, else 2*v), and adds that into the new top (its parent
// level). Print the final score.

```

## Sample test cases

**Test 1**

Input:

```
()
```

Expected output:

```
1
```
**Test 2**

Input:

```
(())
```

Expected output:

```
2
```
**Test 3**

Input:

```
()()
```

Expected output:

```
2
```
**Test 4**

Input:

```
(()(()))
```

Expected output:

```
6
```

