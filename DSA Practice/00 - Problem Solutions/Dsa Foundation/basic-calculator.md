# Basic Calculator

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: strings, stacks, math · Category: Dsa Foundation

> Brute force to optimized: repeatedly resolving innermost parentheses by rebuilding the string versus a single-pass stack that saves the result and sign at each open group.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/basic-calculator  
Code editor: https://algorithmxlr8.io/solve-dsa/basic-calculator

## 1. Problem Statement

**Problem Summary:** Given a string s representing a math expression made only of non negative integers, plus signs, minus signs, parentheses, and spaces, evaluate it and return the resulting integer.

![](../images/basic-calculator/1784795076808-517856880.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given a string expression of non negative integers, plus, minus, parentheses, and spaces, evaluate it to a single integer. |
| Input | s, a string containing digits, "+", "-", "(", ")", and spaces. |
| Output | A single integer, the value the expression evaluates to. |
| Constraints | 1 <= s.length <= 30000, s represents a valid expression, the result fits in a signed 32 bit integer. |
| Requirements | This is a pure evaluation with a single numeric answer; parentheses may nest arbitrarily deeply, so the approach must correctly handle any level of nesting, not just a fixed depth. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Stack based expression evaluation, where opening a group pushes the outer context, and closing a group pops it back and combines it with the finished inner result. |
| Difficulty | Advanced |
| Tags | Strings, Stacks, Math |
| Interview Focus | Recognizing that a stack naturally "pauses" the outer computation while an inner group is resolved, and identifying exactly which two values, the running result and the sign, need to be saved and restored at each group boundary. |

---

## 3. Understand the Problem

Given a string **s** representing a math expression made only of non negative integers, plus signs, minus signs, parentheses, and spaces, evaluate it and return the resulting integer.

> **Analogy: Working Out a Bill With Grouped Add-Ons**
> 
> Picture reading a receipt where some charges are grouped together in brackets to show they should be combined before being added or subtracted from the rest. To get the final total, the bracketed groups need to be worked out first, and then folded into the running total using whatever sign, plus or minus, applies to that entire group.

![](../images/basic-calculator/1784657187123-911365222.png)

*Evaluate grouped parts first, then combine everything into one total*

---

## 4. Understand with Examples

### Example: s = "1 + 1"

The result is **2**.

### Example: s = "(1+(4+5+2)-3)"

The innermost group, 4 plus 5 plus 2, is 11. That makes the outer expression 1 plus 11 minus 3, which is **9**.

### Edge case: s = " 2-1 + 2 "

Spaces are simply ignored, leaving 2 minus 1 plus 2, which is **3**.

---

## 5. How Should We Think?

Nested parentheses mean this expression has a self similar structure, an inner group behaves like its own smaller expression, so it is worth asking exactly what information the outer expression actually needs to remember while an inner group is being worked out.

> 💡 **How Should We Think?**
> 
> Observation 1: Resolving the innermost group first, then treating its computed value as a single number in place of the parentheses, is the natural way to think about nested expressions, and repeatedly rewriting the string does exactly this, just inefficiently.  
>   
> Observation 2: What the outer expression genuinely needs to remember while an inner group is being resolved is only two numbers, the running total built up so far outside this group, and the sign this entire group needs to be combined with once it closes, nothing else about the outer context matters until the group finishes.  
>   
> Observation 3: Parentheses always close in the exact reverse order they opened, the most recently opened group is always the very next one to close, which is precisely the behavior a stack provides.  
>   
> Observation 4: Testing "(1+(2))" confirms it, pushing the result and sign each time a group opens, and popping them back to combine with the finished inner value each time a group closes, correctly reproduces the nested evaluation in a single left to right pass, with no rescanning of the string at all.

That reframing, a stack as a way to pause and later resume exactly two saved numbers, is what turns a repeatedly-rewritten-string simulation into a single clean pass.

---

## 6. Brute Force Solution

Repeatedly find the innermost pair of parentheses, evaluate just the flat expression inside it, and splice that computed value directly back into the string in place of the parentheses. Once no parentheses remain, evaluate whatever flat expression is left.

### Step by step algorithm

- While the string still contains an opening parenthesis, find the first closing parenthesis, and the opening parenthesis that matches it, which must be the closest one before it.
- Evaluate the flat expression between that matching pair using a simple left to right pass tracking a running sign.
- Replace that entire parenthesized piece, including the parentheses themselves, with its computed value.
- Once no parentheses remain, evaluate the final flat expression the same way.

![](../images/basic-calculator/1784657189024-35741982.png)

*Brute force flow: repeatedly resolve the innermost parentheses, then evaluate what remains*

**python**

```python
def eval_flat(expr):                         # evaluate an expression with no parentheses at all
    result = 0
    num = 0
    sign = 1
    for ch in expr + "+":                        # a trailing "+" flushes the very last number
        if ch.isdigit():
            num = num * 10 + int(ch)
        elif ch in "+-":
            result += sign * num                    # apply the previous sign to the number just read
            num = 0
            sign = 1 if ch == "+" else -1
    return result


def calculate(s):
    while "(" in s:
        close = s.index(")")                      # the first closing parenthesis found
        open_ = s.rindex("(", 0, close)             # its matching opening parenthesis, just before it
        inner_value = eval_flat(s[open_ + 1:close])   # evaluate only what is inside this pair
        s = s[:open_] + str(inner_value) + s[close + 1:]  # splice the value back into the string
    return eval_flat(s)                           # no parentheses left, evaluate what remains


if __name__ == "__main__":
    s = "(1+(4+5+2)-3)"
    print(calculate(s))
```

**java**

```java
import java.util.*;

public class Main {
    static int evalFlat(String expr) {                    // evaluate an expression with no parentheses at all
        int result = 0, num = 0, sign = 1;
        for (char ch : (expr + "+").toCharArray()) {       // a trailing "+" flushes the very last number
            if (Character.isDigit(ch)) {
                num = num * 10 + (ch - '0');
            } else if (ch == '+' || ch == '-') {
                result += sign * num;                          // apply the previous sign to the number just read
                num = 0;
                sign = ch == '+' ? 1 : -1;
            }
        }
        return result;
    }

    static int calculate(String s) {
        while (s.contains("(")) {
            int close = s.indexOf(')');                      // the first closing parenthesis found
            int open = s.lastIndexOf('(', close);              // its matching opening parenthesis, just before it
            int innerValue = evalFlat(s.substring(open + 1, close));  // evaluate only what is inside this pair
            s = s.substring(0, open) + innerValue + s.substring(close + 1);  // splice the value back in
        }
        return evalFlat(s);                                 // no parentheses left, evaluate what remains
    }

    public static void main(String[] args) {
        String s = "(1+(4+5+2)-3)";
        System.out.println(calculate(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int evalFlat(string expr) {                       // evaluate an expression with no parentheses at all
    int result = 0, num = 0, sign = 1;
    expr += "+";                                         // a trailing "+" flushes the very last number
    for (char ch : expr) {
        if (isdigit(ch)) {
            num = num * 10 + (ch - '0');
        } else if (ch == '+' || ch == '-') {
            result += sign * num;                             // apply the previous sign to the number just read
            num = 0;
            sign = ch == '+' ? 1 : -1;
        }
    }
    return result;
}

int calculate(string s) {
    while (s.find('(') != string::npos) {
        int close = s.find(')');                          // the first closing parenthesis found
        int open = s.rfind('(', close);                     // its matching opening parenthesis, just before it
        int innerValue = evalFlat(s.substr(open + 1, close - open - 1));  // evaluate what is inside this pair
        s = s.substr(0, open) + to_string(innerValue) + s.substr(close + 1);  // splice the value back in
    }
    return evalFlat(s);                                    // no parentheses left, evaluate what remains
}

int main() {
    string s = "(1+(4+5+2)-3)";
    cout << calculate(s) << endl;
    return 0;
}
```

### Dry run for s = "(1+(4+5+2)-3)"

| Pass | Parentheses resolved | String afterward |
|---|---|---|
| 1 | (4+5+2) becomes 11 | (1+11-3) |
| 2 | (1+11-3) becomes 9 | 9 |

---

## 7. Analyze the Brute Force

This is correct, since resolving one parenthesized group at a time, from the inside out, eventually removes every group and leaves a single flat expression to evaluate.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case. Each pass rescans and rebuilds a string of length up to n, and a deeply nested expression can require up to n such passes.  
> **Space:** O(n), for the string being rebuilt on every pass.

**Limitation:** repeatedly rescanning and rebuilding the entire string, once for every level of nesting, does a lot of duplicated work on the parts of the string that are not changing. The whole expression can instead be evaluated in a single left to right pass, remembering what to do once a parenthesis closes by saving it on a stack the moment that parenthesis opens.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why repeatedly rewriting the string works but is wasteful: every pass rescans the entire string again, even the parts far away from the group that just got resolved, and a deeply nested expression needs one pass per level of nesting.  
>   
> What actually needs to be remembered when a group opens: just two numbers, the result accumulated so far outside the group, and the sign that entire group carries into the outer expression once it closes.  
>   
> Why a stack is exactly the right structure for this: groups always close in the exact reverse order they opened, so pushing those two numbers on open and popping them on close always restores exactly the right outer context.  
>   
> Can the entire expression be evaluated in a single pass this way: yes, since every parenthesis is handled the moment it is seen, with no need to ever look back at the string or rebuild it.  
>   
> The core idea: track a running result and sign; on an opening parenthesis, push both and reset them to start the group fresh; on a closing parenthesis, finish the group, then pop and combine it back into the saved outer result and sign.

Walk through the string once. Track a running result and the sign currently in effect. When an opening parenthesis is seen, save the result and sign built up so far onto a stack, then start fresh for the group that is beginning. When a closing parenthesis is seen, finish the group, then combine it back into whatever was saved just before that group started.

---

## 9. Optimized Solution

Walk the string once, pushing the running result and sign onto a stack whenever a group opens, and popping them back to combine with the finished group whenever it closes.

### Dry run for s = "(1+(2))"

| Character | Action | Result | Stack |
|---|---|---|---|
| ( | Save result 0 and sign +1, start fresh | 0 | [0, +1] |
| 1 | Start building the number 1 | 0 | [0, +1] |
| + | Add 1 with the current sign | 1 | [0, +1] |
| ( | Save result 1 and sign +1, start fresh | 0 | [0, +1, 1, +1] |
| 2 | Start building the number 2 | 0 | [0, +1, 1, +1] |
| ) | Add 2, then combine with the saved sign and result | 3 | [0, +1] |
| ) | Add nothing new, then combine with the saved sign and result | 3 | [] |

The final result is **3**, matching 1 plus 2.

![](../images/basic-calculator/1784657190820-388526143.png)

*Optimized flow: save the running result and sign on a stack whenever a group opens*

**python**

```python
def calculate(s):
    stack = []
    result = 0
    num = 0
    sign = 1
    for ch in s:
        if ch.isdigit():
            num = num * 10 + int(ch)
        elif ch in "+-":
            result += sign * num                    # apply the previous sign to the number just read
            num = 0
            sign = 1 if ch == "+" else -1
        elif ch == "(":
            stack.append(result)                     # remember the result built up so far
            stack.append(sign)                       # remember the sign this whole group carries
            result = 0
            sign = 1
        elif ch == ")":
            result += sign * num                     # finish the number just before this closing bracket
            num = 0
            result *= stack.pop()                     # apply the sign the group carried in from outside
            result += stack.pop()                     # add back the result from before the group started
    result += sign * num                            # flush whatever number the expression ends on
    return result


if __name__ == "__main__":
    s = "(1+(2))"
    print(calculate(s))
```

**java**

```java
import java.util.*;

public class Main {
    static int calculate(String s) {
        Deque<Integer> stack = new ArrayDeque<>();
        int result = 0, num = 0, sign = 1;
        for (char ch : s.toCharArray()) {
            if (Character.isDigit(ch)) {
                num = num * 10 + (ch - '0');
            } else if (ch == '+' || ch == '-') {
                result += sign * num;                          // apply the previous sign to the number just read
                num = 0;
                sign = ch == '+' ? 1 : -1;
            } else if (ch == '(') {
                stack.push(result);                             // remember the result built up so far
                stack.push(sign);                               // remember the sign this whole group carries
                result = 0;
                sign = 1;
            } else if (ch == ')') {
                result += sign * num;                           // finish the number just before this closing bracket
                num = 0;
                result *= stack.pop();                           // apply the sign the group carried in from outside
                result += stack.pop();                            // add back the result from before the group started
            }
        }
        result += sign * num;                                 // flush whatever number the expression ends on
        return result;
    }

    public static void main(String[] args) {
        String s = "(1+(2))";
        System.out.println(calculate(s));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int calculate(string s) {
    stack<int> st;
    int result = 0, num = 0, sign = 1;
    for (char ch : s) {
        if (isdigit(ch)) {
            num = num * 10 + (ch - '0');
        } else if (ch == '+' || ch == '-') {
            result += sign * num;                             // apply the previous sign to the number just read
            num = 0;
            sign = ch == '+' ? 1 : -1;
        } else if (ch == '(') {
            st.push(result);                                   // remember the result built up so far
            st.push(sign);                                     // remember the sign this whole group carries
            result = 0;
            sign = 1;
        } else if (ch == ')') {
            result += sign * num;                              // finish the number just before this closing bracket
            num = 0;
            result *= st.top(); st.pop();                        // apply the sign the group carried in from outside
            result += st.top(); st.pop();                         // add back the result from before the group started
        }
    }
    result += sign * num;                                    // flush whatever number the expression ends on
    return result;
}

int main() {
    string s = "(1+(2))";
    cout << calculate(s) << endl;
    return 0;
}
```

### Why This Works

This works because the two values saved at every opening parenthesis, the outer result and the sign that group carries, are exactly and only what is needed to correctly fold the group's final value back into the outer expression once it closes; since groups close in the exact reverse order they opened, a stack always hands back the correct outer context, and since nothing about the string outside the current group is touched while that group is being resolved, the whole expression is evaluated correctly in a single left to right pass.

| Case | What Happens | Result |
|---|---|---|
| An opening parenthesis is encountered | The current result and sign are pushed, then reset to start the new group fresh | The outer context is safely preserved while the new group begins from a clean slate |
| A closing parenthesis is encountered | The just finished number is flushed into the group's own result, which is then multiplied by the popped sign and added to the popped outer result | The group's value is correctly folded into the exact context that was active right before it opened |

> **Time and Space Complexity**
> 
> **Time:** O(n), a genuine complexity class improvement, every character is visited exactly once.  
> **Space:** O(n), for the stack in the worst case of deeply nested parentheses, this is the real floor for this problem, since a single pass over the input is unavoidable and the stack depth genuinely reflects how deeply nested the expression is.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (repeatedly resolve innermost parentheses) | O(n squared) worst case | O(n), for the string being rebuilt | Not applicable, a single numeric answer with no ordering requirement | Correct, but rescans large portions of the string once per level of nesting. |
| Optimized (single pass, save result and sign on a stack) | O(n) | O(n), for the stack in the worst case | Not applicable, a single numeric answer with no ordering requirement | The correct general answer, evaluates the entire expression in one linear pass. |

---

## 11. Key Takeaways

Whenever an expression can be nested inside itself, a stack is the natural way to remember "what to come back to" once the current nested part finishes, avoiding the repeated rescanning that comes from resolving one group at a time and rebuilding the string. Saving both the result so far and the sign in effect, right when a group opens, is what makes combining everything back together correct once that group closes.

### Common Mistakes

- Forgetting to flush the very last number in the expression once the loop finishes, since there is no trailing operator to trigger it.
- Popping the result and sign off the stack in the wrong order when a group closes.
- Not handling multi digit numbers correctly, a number can be more than one character long and must be built up digit by digit.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An expression with no parentheses at all | Should still evaluate correctly using the same running sign logic. |
| Consecutive signs before a parenthesis, like a minus sign directly in front of an opening parenthesis | Negates everything inside that group. |

### Interview Tips

Explaining why a stack is needed here, specifically that it lets the algorithm "pause" the outer expression, fully resolve an inner group, then resume exactly where it left off, is a much stronger signal than just producing working code without explaining the reasoning behind the stack.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"why do you need a stack here"**, think: parentheses close in the exact reverse order they open, and a stack always hands back the correct saved outer context.  
> If the interviewer says **"what exactly do you push"**, think: only the two numbers that matter, the outer result so far and the sign the group carries.  
> If the interviewer says **"can you avoid rescanning the string"**, think: handle every parenthesis the moment it is seen, in a single left to right pass, with no rebuilding.

### Interview Follow-up Questions

- Why is a stack specifically well suited to nested structures that must close in reverse order of opening?
- How would you extend this evaluator to also support multiplication and division, which require respecting operator precedence?
- Can you evaluate the expression without an explicit stack, using recursion instead, and how do the two approaches compare?
- How would you validate that the parentheses in the input are properly balanced before attempting to evaluate the expression at all?
- How would this approach change if the expression could also contain variables that need to be substituted before evaluation?

### Pattern Connections

- Valid Parentheses and other bracket matching problems, which use the exact same close-in-reverse-order-of-opening property that makes a stack the natural structure here.
- Basic Calculator II and III, which extend this same running-result-and-sign idea to also handle multiplication, division, and full operator precedence.
- Decode String, which reuses this identical push-on-open, pop-and-combine-on-close stack pattern for a completely different kind of nested structure.
- Any recursive descent expression evaluator, where the stack based iterative version here is the non recursive equivalent of resolving nested groups via function calls.

> **Complexity Summary**
> 
> The repeated parenthesis resolution approach runs in O(n squared) time in the worst case, rescanning and rebuilding the string once per level of nesting, using O(n) space. The single pass stack based approach runs in O(n) time, a genuine complexity class improvement, using O(n) space for the stack, the real floor for this problem.

---

## 12. Final Summary

- **Pattern:** stack based expression evaluation, where opening a group pushes the outer context, and closing a group pops it back and combines it with the finished inner result.
- **Core Idea:** only two numbers need to be saved when a group opens, the outer result so far and the sign the group carries, and since groups close in the exact reverse order they open, a stack always restores exactly the right context in a single left to right pass.
- **Time:** O(n squared) worst case for the brute force, O(n) for the optimized version.
- **Space:** O(n) for both versions, for the rebuilt string in the brute force and for the stack in the optimized version.
- **Most Important Observation:** a stack is the natural tool whenever a nested structure needs to "pause" an outer context, resolve an inner one, and resume exactly where it left off.
- **Interview Difficulty:** easy to describe the repeated-resolution idea; identifying exactly which two values need to be pushed and popped is what shows real understanding.
- **One line memory trick:** push result and sign on open, pop and combine on close, flush the last number at the very end.

---

# Practice in the code editor

## Problem

Given a string s representing a valid expression, implement a basic calculator to evaluate it, and return the result of the evaluation.

Note: You are not allowed to use any built-in function which evaluates strings as mathematical expressions, such as eval().

The expression contains non-negative integers, the operators '+' and '-', opening and closing parentheses, and spaces. Spaces can appear anywhere, including at the start and the end of the line, and must be ignored. Parentheses can be nested to any depth.

- '+' is only used for addition and is never unary, so "+1" and "+(2 + 3)" never appear.
- '-' can be binary subtraction or a unary minus, so "-1" and "-(2 + 3)" are valid and negate what follows.
- There are never two operators in a row.

Input format: a single line containing the expression s. The line may begin or end with spaces.

Output format: print a single integer, the value of the expression.

## Examples

**Example 1**

```
Input:  s = "1 + 1"
Output: 2
```

1 plus 1 equals 2.
**Example 2**

```
Input:  s = " 2-1 + 2 "
Output: 3
```

Spaces are ignored: 2 - 1 = 1, then 1 + 2 = 3.
**Example 3**

```
Input:  s = "(1+(4+5+2)-3)+(6+8)"
Output: 23
```

The innermost group is (4+5+2) = 11, so (1+11-3) = 9. The second group is (6+8) = 14, and 9 + 14 = 23.

## Constraints

- `1 <= s.length <= 3 * 10^5`
- `s consists of digits, '+', '-', '(', ')', and ' '`
- `s represents a valid expression`
- `'+' is not used as a unary operation (i.e., "+1" and "+(2 + 3)" is invalid)`
- `'-' could be used as a unary operation (i.e., "-1" and "-(2 + 3)" is valid)`
- `There will be no two consecutive operators in the input`
- `Every number and running calculation will fit in a signed 32-bit integer`

## Hints

<details><summary>Hint 1</summary>

Track a running result, the current number being built, and a sign that applies to that number.

</details>

<details><summary>Hint 2</summary>

Whenever you encounter an opening parenthesis, you are about to start a fresh sub-expression; save the result accumulated so far and the sign it should be combined with once the parenthesis closes, then reset and recurse into the sub-expression.

</details>

<details><summary>Hint 3</summary>

A stack is a natural way to remember these saved (result, sign) pairs across however many levels of nested parentheses appear, since the most recently opened parenthesis is always the next one to close.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    getline(cin, s);

    // Write your solution here.
    // Print the result of evaluating the expression s, which may contain
    // digits, '+', '-', parentheses, and spaces. Do not use a built-in
    // expression evaluator.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.nextLine();

        // Write your solution here.
        // Print the result of evaluating the expression s, which may contain
        // digits, '+', '-', parentheses, and spaces. Do not use a built-in
        // expression evaluator.
    }
}

```

**python**

```python
def main():
    s = input()

    # Write your solution here.
    # Print the result of evaluating the expression s, which may contain
    # digits, '+', '-', parentheses, and spaces. Do not use a built-in
    # expression evaluator.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').replace(/\n$/, '');

// Write your solution here.
// Print the result of evaluating the expression s, which may contain
// digits, '+', '-', parentheses, and spaces. Do not use a built-in
// expression evaluator.

```

## Sample test cases

**Test 1**

Input:

```
1 + 1
```

Expected output:

```
2
```
**Test 2**

Input:

```
 2-1 + 2 
```

Expected output:

```
3
```
**Test 3**

Input:

```
(1+(4+5+2)-3)+(6+8)
```

Expected output:

```
23
```

