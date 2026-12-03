# Basic Calculator II

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: a general two-stack precedence-climbing parser versus a simpler single-stack technique tracking only the previous operator.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/basic-calculator-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/basic-calculator-ii

## 1. Problem Statement

Given a string s representing a basic (parenthesis-free) arithmetic expression, containing non-negative integers and the operators +, -, *, and / (with standard operator precedence: * and / before + and -), evaluate the expression and return its value. Integer division truncates toward zero. The expression may contain spaces.

![](../images/basic-calculator-ii/1785053373155-509905128.png)

*"+" and "-" defer their signed value onto a stack; "*" and "/" resolve immediately against the stack's current top, since they have higher precedence*

| Aspect | Detail |
|---|---|
| Input | A string s representing a valid arithmetic expression |
| Output | The integer result of evaluating the expression, respecting standard operator precedence |
| Goal | Correctly apply * and / BEFORE + and -, in a single linear pass, without building a full parse tree |
| Constraints | 1 <= s.length <= 3*10^5; s consists of digits, ' ', '+', '-', '*', '/'; the expression is valid and evaluates to an integer in the 32-bit range |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Operator PRECEDENCE must be respected (* and / bind tighter than + and -) | A stack naturally defers lower-precedence operations while immediately resolving higher-precedence ones as soon as they are seen |
| No parentheses are involved (simplifying the grammar) | A single left-to-right pass suffices, tracking only the PREVIOUS operator, rather than needing a full recursive-descent parser |

---

## 3. Understand the Problem

Unlike simple left-to-right evaluation, "*" and "/" must be applied BEFORE "+" and "-", regardless of their position in the string; this requires deferring the addition/subtraction terms until it is certain no higher-precedence operation still needs to modify them first.

> **Analogy: Building a Grocery Receipt Where Discounts Apply Before the Final Total**
> 
> Imagine tallying a grocery receipt where each item's price might first need a multiplier or division applied (like a "buy 2 get discount" multiplier) before it becomes a fixed LINE ITEM that simply gets added to (or subtracted from) the final total. Each line item, once its own multiplication/division is fully resolved, is placed onto a running list of "final, signed line items"; the grand total is just the sum of that list at the very end.

![](../images/basic-calculator-ii/1785053375081-289479908.png)

*"+" and "-" push a new signed line item onto the stack; "*" and "/" instead modify the MOST RECENT line item in place, since they bind more tightly*

---

## 4. Understand with Examples

### Example: s = "3+5/2"

| Step | Stack after | Why |
|---|---|---|
| Parse "3", see "+": push 3 | [3] | A pending "+" simply defers the number as a new signed term |
| Parse "5", see "/": push 5, then immediately resolve using the operator BEFORE this new number (still "+")... actually: push 5 first (op was "+"), THEN "/", applied to the NEXT number | [3,5] | The "/" seen here applies to the upcoming number (2), not to 5 directly |
| Parse "2", end of string (flushed): op is "/", so pop 5, compute 5/2=2 (truncated), push 2 | [3,2] | "/" resolves immediately against the most recent pushed term |
| Answer | sum([3,2]) = 5 | Matches the expected result |

---

## 5. How Should We Think?

Before building an explicit expression tree or fully parsing operator precedence recursively, notice that tracking just the PREVIOUS operator, combined with a stack of already-resolved signed terms, is enough to correctly apply precedence in a single linear pass.

> 💡 **Building the Intuition**
> 
> Observation 1: A number is always associated with the operator that immediately PRECEDED it (or "+" implicitly, for the very first number).  
>   
> Observation 2: If that preceding operator is "+" or "-", the number (correctly signed) can simply be pushed onto the stack as a new, independent term, since addition and subtraction do not need to "look ahead" at what comes next.  
>   
> Observation 3: If the preceding operator is "*" or "/", the number must instead be combined IMMEDIATELY with whatever is currently on TOP of the stack (popping it, computing the result, and pushing the combined value back), since multiplication and division bind more tightly and must be resolved before any later addition/subtraction can safely proceed.  
>   
> Observation 4: By the time the entire string (plus a convenient trailing "+" sentinel to flush the final number) has been processed, the stack contains only fully-resolved, independent signed terms; the final answer is simply their sum.

This is a stack-based single-pass technique: "+"/"-" defer a new signed term onto the stack, while "*"/"/" immediately combine with the stack's current top, correctly respecting operator precedence without any explicit parsing structure.

---

## 6. Brute Force Solution

Use a general-purpose two-stack (numbers and operators) shunting-yard-style approach, explicitly comparing operator precedence and resolving pending operators whenever a new one of equal or lower precedence arrives.

### Step by step algorithm

- Parse numbers and operators from the string; push numbers onto a number stack.
- Before pushing a new operator, repeatedly resolve any pending operator on the operator stack that has precedence >= the new one's (applying it to the top two numbers), then push the new operator.
- After the full string is processed, resolve any remaining pending operators to get the final answer.

**python**

```python
def calculate(s):
    s = s.replace(' ', '')
    nums = []
    ops = []

    def apply_top():
        b, a, op = nums.pop(), nums.pop(), ops.pop()                       # apply the MOST RECENT pending operator to the last two numbers
        if op == '+':
            nums.append(a + b)
        elif op == '-':
            nums.append(a - b)
        elif op == '*':
            nums.append(a * b)
        else:
            nums.append(int(a / b))

    i = 0
    while i < len(s):
        if s[i].isdigit():
            j = i
            while j < len(s) and s[j].isdigit():
                j += 1
            nums.append(int(s[i:j]))
            i = j
        else:
            while ops and precedence(ops[-1]) >= precedence(s[i]):         # resolve any pending operator of >= precedence FIRST
                apply_top()
            ops.append(s[i])
            i += 1
    while ops:
        apply_top()
    return nums[0]

def precedence(op):
    return 2 if op in '*/' else 1


if __name__ == "__main__":
    print(calculate("3+5/2"))
```

**java**

```java
import java.util.*;

public class Main {
    int precedence(char op) {
        return (op == '*' || op == '/') ? 2 : 1;
    }

    int calculate(String s) {
        s = s.replace(" ", "");
        Deque<Integer> nums = new ArrayDeque<>();
        Deque<Character> ops = new ArrayDeque<>();
        int i = 0;
        while (i < s.length()) {
            char c = s.charAt(i);
            if (Character.isDigit(c)) {
                int j = i;
                while (j < s.length() && Character.isDigit(s.charAt(j))) j++;
                nums.push(Integer.parseInt(s.substring(i, j)));
                i = j;
            } else {
                while (!ops.isEmpty() && precedence(ops.peek()) >= precedence(c)) {         // resolve any pending operator of >= precedence FIRST
                    applyTop(nums, ops);
                }
                ops.push(c);
                i++;
            }
        }
        while (!ops.isEmpty()) applyTop(nums, ops);
        return nums.pop();
    }

    void applyTop(Deque<Integer> nums, Deque<Character> ops) {
        int b = nums.pop(), a = nums.pop();
        char op = ops.pop();                                                                   // apply the MOST RECENT pending operator to the last two numbers
        if (op == '+') nums.push(a + b);
        else if (op == '-') nums.push(a - b);
        else if (op == '*') nums.push(a * b);
        else nums.push(a / b);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.calculate("3+5/2"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int precedence(char op) {
    return (op == '*' || op == '/') ? 2 : 1;
}

void applyTop(vector<int>& nums, vector<char>& ops) {
    int b = nums.back(); nums.pop_back();
    int a = nums.back(); nums.pop_back();
    char op = ops.back(); ops.pop_back();                                                     // apply the MOST RECENT pending operator to the last two numbers
    if (op == '+') nums.push_back(a + b);
    else if (op == '-') nums.push_back(a - b);
    else if (op == '*') nums.push_back(a * b);
    else nums.push_back(a / b);
}

int calculate(string s) {
    s.erase(remove(s.begin(), s.end(), ' '), s.end());
    vector<int> nums;
    vector<char> ops;
    int i = 0;
    while (i < (int)s.size()) {
        if (isdigit(s[i])) {
            int j = i;
            while (j < (int)s.size() && isdigit(s[j])) j++;
            nums.push_back(stoi(s.substr(i, j - i)));
            i = j;
        } else {
            while (!ops.empty() && precedence(ops.back()) >= precedence(s[i])) {                 // resolve any pending operator of >= precedence FIRST
                applyTop(nums, ops);
            }
            ops.push_back(s[i]);
            i++;
        }
    }
    while (!ops.empty()) applyTop(nums, ops);
    return nums.back();
}

int main() {
    cout << calculate("3+5/2") << endl;
    return 0;
}
```

### Why the code is written this way

- This is a general precedence-climbing technique (similar to the Shunting Yard algorithm), correctly handling operator precedence for ANY set of operators, not just this specific problem's four.
- It works correctly, but is more general (and slightly more complex) than strictly necessary for a grammar with only two precedence levels.

---

## 7. Analyze the Brute Force

Correctly evaluates the expression, respecting operator precedence, since it explicitly compares precedence levels before resolving any pending operator.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass, since each number and operator is processed a constant number of times.  
> **Space:** O(n), for the two stacks in the worst case.

**Limitation:** this general two-stack precedence-climbing approach is more machinery than necessary for a grammar with only TWO precedence levels; a simpler single-stack technique (tracking just the previous operator) achieves the identical result with less bookkeeping.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since this specific grammar has only two precedence levels (+/- vs. */), the general operator-stack machinery is unnecessary. Instead, track just ONE variable: the operator that preceded the CURRENT number being parsed. When a new operator (or the end of the string) is reached, use that PRECEDING operator to decide what to do: "+"/"-" push a new signed term; "*"/"/" combine immediately with the stack's current top.

Append a trailing "+" to the (space-stripped) string, ensuring the final number is always flushed identically to every other number. Walk through the string, accumulating digits into num. On any non-digit character: based on the PREVIOUS operator (op), either push num (or -num) onto the stack, or pop the stack's top and combine it with num via multiplication or truncating division, pushing the result back. Update op to the current character, and reset num to 0. Return the sum of the final stack.

---

## 9. Optimized Solution

Track just the previous operator; "+"/"-" defer a new signed term onto the stack, while "*"/"/" immediately combine with the stack's current top.

### Dry run for s = "3+5/2" (with a trailing "+" appended)

| Character(s) processed | num | op (before update) | Action | Stack after |
|---|---|---|---|---|
| "3" | 3 | - | Digit: accumulate | - |
| "+" | - | "+" (initial) | Push 3 (op was "+"). Update op="+" | [3] |
| "5" | 5 | - | Digit: accumulate | - |
| "/" | - | "+" | Push 5 (op was "+"). Update op="/" | [3,5] |
| "2" | 2 | - | Digit: accumulate | - |
| "+" (trailing sentinel) | - | "/" | Pop 5, compute 5/2=2 (truncated), push 2 (op was "/"). Update op="+" | [3,2] |

> **Final answer**
> 
> sum([3,2]) = 5, matching the expected result.

**python**

```python
def calculate(s):
    stack = []                                                              # holds SIGNED terms, already fully resolved for * and /
    num = 0
    op = '+'                                                                # the operator that PRECEDED the number currently being built
    s = s.replace(' ', '') + '+'                                            # a trailing '+' forces the final number to be flushed too
    for c in s:
        if c.isdigit():
            num = num * 10 + int(c)
        else:
            if op == '+':
                stack.append(num)
            elif op == '-':
                stack.append(-num)
            elif op == '*':
                stack.append(stack.pop() * num)                            # resolve immediately: no operator has higher precedence to wait for
            else:
                stack.append(int(stack.pop() / num))                       # truncate toward zero
            op = c
            num = 0
    return sum(stack)


if __name__ == "__main__":
    print(calculate("3+5/2"))
```

**java**

```java
import java.util.*;

public class Main {
    int calculate(String s) {
        Deque<Integer> stack = new ArrayDeque<>();                                    // holds SIGNED terms, already fully resolved for * and /
        int num = 0;
        char op = '+';                                                                  // the operator that PRECEDED the number currently being built
        s = s.replace(" ", "") + "+";                                                   // a trailing '+' forces the final number to be flushed too
        for (char c : s.toCharArray()) {
            if (Character.isDigit(c)) {
                num = num * 10 + (c - '0');
            } else {
                if (op == '+') stack.push(num);
                else if (op == '-') stack.push(-num);
                else if (op == '*') stack.push(stack.pop() * num);                          // resolve immediately: no operator has higher precedence to wait for
                else stack.push(stack.pop() / num);                                            // truncate toward zero (Java's integer division already does this)
                op = c;
                num = 0;
            }
        }
        int total = 0;
        for (int v : stack) total += v;
        return total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.calculate("3+5/2"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int calculate(string s) {
    vector<int> stack;                                                                       // holds SIGNED terms, already fully resolved for * and /
    int num = 0;
    char op = '+';                                                                              // the operator that PRECEDED the number currently being built
    s.erase(remove(s.begin(), s.end(), ' '), s.end());
    s += '+';                                                                                     // a trailing '+' forces the final number to be flushed too
    for (char c : s) {
        if (isdigit(c)) {
            num = num * 10 + (c - '0');
        } else {
            if (op == '+') stack.push_back(num);
            else if (op == '-') stack.push_back(-num);
            else if (op == '*') { stack.back() *= num; }                                             // resolve immediately: no operator has higher precedence to wait for
            else { stack.back() /= num; }                                                                // truncate toward zero (C++'s integer division already does this)
            op = c;
            num = 0;
        }
    }
    int total = 0;
    for (int v : stack) total += v;
    return total;
}

int main() {
    cout << calculate("3+5/2") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single linear pass.  
> **Space:** O(n), for the stack in the worst case (a long chain of + and - terms).

### Why This Works

Because "*" and "/" bind more tightly than "+" and "-", a number preceded by "*" or "/" must ALWAYS combine with whatever number came immediately before it (already resolved, sitting on top of the stack), rather than being treated as its own independent term. Deferring "+" and "-" terms onto the stack (rather than immediately summing them) correctly delays their combination until every higher-precedence operation touching them has already been resolved.

| Case | What happens |
|---|---|
| Previous operator was "+" | The new number is pushed directly onto the stack |
| Previous operator was "-" | The NEGATED new number is pushed onto the stack |
| Previous operator was "*" or "/" | The stack's current top is popped, combined with the new number, and the result is pushed back |

### Code walkthrough

- Appending a trailing "+" sentinel to the string is a clean trick that avoids needing separate "flush the final number" logic after the main loop.
- The op variable always represents "the operator that came BEFORE the number just finished being parsed," which is exactly what determines how that number should be combined.
- Truncating division (not floor division) is achieved naturally in Java/C++ via their built-in integer division semantics, while Python requires an explicit int() cast after true division to achieve the same truncation-toward-zero behavior.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (general two-stack precedence climbing) | O(n) | O(n) | Correctly general, but more machinery than a two-level grammar strictly needs |
| Optimized (single stack, track only the previous operator) | O(n) | O(n) | Simpler bookkeeping, exploiting the grammar's exactly-two precedence levels |

---

## 11. Key Takeaways

When a grammar has a SMALL, FIXED number of precedence levels (here, just two: */  above +/-), a single stack combined with tracking only the immediately preceding operator is sufficient to correctly evaluate the expression in one pass, without needing a full general-purpose precedence-climbing parser.

### Common mistakes

- Forgetting to flush the final number (no trailing operator naturally triggers its processing), typically fixed by appending a sentinel operator to the string.
- Using floor division instead of truncating-toward-zero division for negative results (e.g., -3 / 2 should give -1, not -2).
- Confusing WHICH operator determines an action: it is always the operator that PRECEDED the just-finished number, not the operator currently being read.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single number with no operators | The trailing "+" sentinel correctly flushes it as the only stack entry, summing to itself |
| Consecutive spaces or spaces around operators | Stripped entirely before processing, since they carry no semantic meaning here |
| A chain of only "*" and "/" (e.g., "2*3/2") | Each resolves immediately against the running top, correctly producing a single final term |

### Interview tips

- Explicitly stating "since there are only two precedence levels, tracking just the PREVIOUS operator suffices, no general parser needed" demonstrates recognizing the simpler structure this specific problem allows, compared to a fully general expression evaluator.

> **If The Interviewer Says This, Think This**
> 
> "Evaluate an expression with operator PRECEDENCE, but NO parentheses" points toward a single-stack, track-the-previous-operator technique, simpler than a full precedence-climbing parser.

### Interview Follow-up Questions

- How would you extend this to support parentheses as well? A recursive approach (or an explicit stack of "contexts," pushing a new evaluation frame on "(" and popping/combining on ")") would be needed, closely related to Basic Calculator (the parentheses-supporting variant).
- How would you handle unary minus (e.g., "-3+5")? Special-case an operator appearing at the very start (or right after another operator) as applying to a leading implicit 0, or otherwise directly negate the following number.
- What is the space complexity in the WORST case, and when does it occur? O(n), when the expression is a long chain of "+" and "-" terms, since each pushes a new, never-combined stack entry.

### Pattern Connections

- A simplified, single-stack variant of the general expression-evaluation pattern also used in Evaluate Reverse Polish Notation elsewhere in this category, here additionally handling INFIX notation and operator precedence directly.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (single stack, track previous operator): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Single-stack expression evaluation, tracking only the previous operator
- **Core Idea:** "+"/"-" defer a new signed term onto the stack; "*"/"/" immediately combine with the stack's current top, correctly respecting the grammar's two precedence levels in one linear pass
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** A number's handling is determined by the operator that PRECEDED it, not the operator currently being read
- **Interview Difficulty:** Hard
- **One-line memory trick:** "+"/"-" push (signed); "*"/"/" pop-combine-push; sum the final stack

---

# Practice in the code editor

## Problem

Given a string s which represents an expression, evaluate this expression and return its value.

The integer division should truncate toward zero.

You may assume that the given expression is always valid. All intermediate results will be in the range of [-2^31, 2^31 - 1].

Note: You are not allowed to use any built-in function which evaluates strings as mathematical expressions, such as eval().

The expression contains non-negative integers and the operators '+', '-', '*' and '/', with any number of spaces between the tokens (and possibly at the start and the end). There are no parentheses. Normal precedence applies: '*' and '/' are evaluated before '+' and '-', and operators of the same precedence are evaluated from left to right. For example, "14-3/2" is 14 - 1 = 13.

Input format: a single line containing the expression s. The line may begin or end with spaces.

Output format: print a single integer, the value of the expression.

## Examples

**Example 1**

```
Input:  s = "3+2*2"
Output: 7
```

Multiplication comes first: 2 * 2 = 4, then 3 + 4 = 7.
**Example 2**

```
Input:  s = " 3/2 "
Output: 1
```

3 / 2 = 1.5, which truncates toward zero to 1.
**Example 3**

```
Input:  s = " 3+5 / 2 "
Output: 5
```

Division comes first: 5 / 2 truncates to 2, then 3 + 2 = 5.

## Constraints

- `1 <= s.length <= 3 * 10^5`
- `s consists of integers and operators ('+', '-', '*', '/') separated by some number of spaces`
- `s represents a valid expression`
- `All the integers in the expression are non-negative integers in the range [0, 2^31 - 1]`
- `The answer is guaranteed to fit in a 32-bit integer`

## Hints

<details><summary>Hint 1</summary>

Track just the operator that PRECEDED the number currently being parsed.

</details>

<details><summary>Hint 2</summary>

If that operator is '+' or '-', push the (correctly signed) number onto a stack as a new term.

</details>

<details><summary>Hint 3</summary>

If it's '*' or '/', pop the stack's current top, combine it with the new number immediately, and push the result back. The final answer is the sum of the stack.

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
    // Evaluate the expression (digits, +, -, *, /, spaces; no
    // parentheses), respecting operator precedence (* and / before +
    // and -). Division truncates toward zero. Track just the previous
    // operator: '+'/'-' push a signed term onto a stack, '*'/'/'
    // combine immediately with the stack's current top. Print the
    // final sum of the stack.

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
        // Evaluate the expression (digits, +, -, *, /, spaces; no
        // parentheses), respecting operator precedence (* and / before +
        // and -). Division truncates toward zero. Track just the previous
        // operator: '+'/'-' push a signed term onto a stack, '*'/'/'
        // combine immediately with the stack's current top. Print the
        // final sum of the stack.
    }
}

```

**python**

```python
def main():
    s = input()

    # Write your solution here.
    # Evaluate the expression (digits, +, -, *, /, spaces; no
    # parentheses), respecting operator precedence (* and / before +
    # and -). Division truncates toward zero. Track just the previous
    # operator: '+'/'-' push a signed term onto a stack, '*'/'/'
    # combine immediately with the stack's current top. Print the
    # final sum of the stack.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split('\n');
const s = data[0];

// Write your solution here.
// Evaluate the expression (digits, +, -, *, /, spaces; no
// parentheses), respecting operator precedence (* and / before +
// and -). Division truncates toward zero. Track just the previous
// operator: '+'/'-' push a signed term onto a stack, '*'/'/'
// combine immediately with the stack's current top. Print the
// final sum of the stack.

```

## Sample test cases

**Test 1**

Input:

```
3+2*2
```

Expected output:

```
7
```
**Test 2**

Input:

```
 3/2 
```

Expected output:

```
1
```
**Test 3**

Input:

```
 3+5 / 2 
```

Expected output:

```
5
```

