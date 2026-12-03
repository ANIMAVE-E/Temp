# Evaluate Reverse Polish Notation

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: stacks · Category: Stacks

> A direct, already-optimal stack-based evaluation of postfix notation, with careful attention to operand order and truncating division.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/evaluate-reverse-polish-notation  
Code editor: https://algorithmxlr8.io/solve-dsa/evaluate-reverse-polish-notation

## 1. Problem Statement

Given an array of strings tokens representing an arithmetic expression in Reverse Polish Notation (postfix notation), evaluate it. Valid operators are +, -, *, and /. Each operand may be an integer or another expression. Division between two integers should truncate toward zero. It is guaranteed the expression is always valid.

![](../images/evaluate-reverse-polish-notation/1785050781968-752703153.png)

*Numbers push onto a stack; an operator pops the two most recent operands, computes, and pushes the result back*

| Aspect | Detail |
|---|---|
| Input | An array of strings, each a number or one of +, -, *, / |
| Output | The single integer result of evaluating the expression |
| Goal | Correctly evaluate a postfix expression, handling operand order for subtraction and division correctly |
| Constraints | 1 <= tokens.length <= 10^4; each token is either an operator or an integer in the range [-200, 200] |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Reverse Polish (postfix) notation, where operators come AFTER their operands | A stack naturally evaluates postfix notation: numbers push, operators pop their operands, compute, and push the result |
| Order matters for non-commutative operators (subtraction, division) | The FIRST popped value is the RIGHT-hand operand, the SECOND popped is the LEFT-hand operand, since a stack reverses insertion order |

---

## 3. Understand the Problem

In postfix notation, an expression like "2 1 +" means "add 2 and 1" (the operator comes after its two operands); more complex expressions nest naturally, since each operator always applies to whatever two values were MOST RECENTLY computed or given, exactly matching a stack's behavior.

> **Analogy: A Calculator That Only Ever Operates on the Last Two Numbers Entered**
> 
> Imagine a calculator where entering a number simply remembers it, and pressing an operator button (+, -, *, /) immediately combines the two MOST RECENTLY entered (or computed) numbers, replacing them with the result. This is exactly how postfix notation is evaluated: a stack naturally tracks "the most recently available values," which is exactly what each operator needs to combine.

![](../images/evaluate-reverse-polish-notation/1785050783921-470953802.png)

*A number token is pushed directly; an operator token pops the two most recent values (b then a) and pushes a OP b back*

---

## 4. Understand with Examples

### Example: tokens = ["2","1","+","3","*"]

| Token | Action | Stack after |
|---|---|---|
| "2" | Push | [2] |
| "1" | Push | [2,1] |
| "+" | Pop 1 (b), pop 2 (a); push 2+1=3 | [3] |
| "3" | Push | [3,3] |
| "*" | Pop 3 (b), pop 3 (a); push 3*3=9 | [9] |

### Example: tokens = ["4","13","5","/","+"]

| Token | Action | Stack after |
|---|---|---|
| "4" | Push | [4] |
| "13" | Push | [4,13] |
| "5" | Push | [4,13,5] |
| "/" | Pop 5 (b), pop 13 (a); push 13/5 truncated = 2 | [4,2] |
| "+" | Pop 2 (b), pop 4 (a); push 4+2=6 | [6] |

---

## 5. How Should We Think?

Since postfix notation is DEFINED by "an operator applies to whatever two values came most recently before it," a stack directly and naturally evaluates the expression in a single linear pass.

> 💡 **Building the Intuition**
> 
> Observation 1: Postfix notation never needs parentheses or operator precedence rules, since the ORDER of tokens already fully determines exactly which values each operator combines: always the two most recently available ones.  
>   
> Observation 2: A number token is simply pushed, becoming available for a future operator.  
>   
> Observation 3: An operator token pops exactly two values, computes the result, and pushes it back, making that combined result available for any LATER operator to use, exactly modeling how sub-expressions nest in postfix notation.  
>   
> Observation 4: For non-commutative operators (subtraction and division), the pop ORDER matters: the value popped FIRST is the operator's RIGHT-hand operand (it was pushed later, so it is more recent), and the value popped SECOND is the LEFT-hand operand.  
>   
> Observation 5: After processing every token, the stack contains EXACTLY one value: the final answer.

This is a direct stack-based evaluation: numbers push, operators pop their two most recent operands (in the correct order), compute, and push the result back.

---

## 6. Brute Force Solution

Process the tokens left to right using a stack: push numbers directly, and for each operator, pop the two most recent values (in the correct order) and push the computed result.

### Step by step algorithm

- Walk through the tokens: if a token is a number, push it onto the stack.
- If a token is an operator, pop the top TWO values (b, then a), compute a OP b, and push the result back onto the stack.
- After all tokens are processed, the single remaining value on the stack is the answer.

**python**

```python
def eval_rpn(tokens):
    stack = []
    ops = {'+', '-', '*', '/'}
    for t in tokens:
        if t in ops:
            b = stack.pop()                                                # the SECOND popped operand is the RIGHT-hand side
            a = stack.pop()                                                # the FIRST popped operand is the LEFT-hand side
            if t == '+':
                stack.append(a + b)
            elif t == '-':
                stack.append(a - b)
            elif t == '*':
                stack.append(a * b)
            else:
                stack.append(int(a / b))                                   # truncate toward zero, not Python's default floor division
        else:
            stack.append(int(t))
    return stack[0]


if __name__ == "__main__":
    print(eval_rpn(["2", "1", "+", "3", "*"]))
```

**java**

```java
import java.util.*;

public class Main {
    int evalRPN(String[] tokens) {
        Deque<Integer> stack = new ArrayDeque<>();
        Set<String> ops = Set.of("+", "-", "*", "/");
        for (String t : tokens) {
            if (ops.contains(t)) {
                int b = stack.pop();                                                // the SECOND popped operand is the RIGHT-hand side
                int a = stack.pop();                                                // the FIRST popped operand is the LEFT-hand side
                switch (t) {
                    case "+": stack.push(a + b); break;
                    case "-": stack.push(a - b); break;
                    case "*": stack.push(a * b); break;
                    default: stack.push(a / b);                                        // Java's integer division already truncates toward zero
                }
            } else {
                stack.push(Integer.parseInt(t));
            }
        }
        return stack.peek();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String[] tokens = {"2", "1", "+", "3", "*"};
        System.out.println(solution.evalRPN(tokens));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int evalRPN(vector<string>& tokens) {
    vector<int> stack;
    unordered_set<string> ops = {"+", "-", "*", "/"};
    for (const string& t : tokens) {
        if (ops.count(t)) {
            int b = stack.back(); stack.pop_back();                                 // the SECOND popped operand is the RIGHT-hand side
            int a = stack.back(); stack.pop_back();                                 // the FIRST popped operand is the LEFT-hand side
            if (t == "+") stack.push_back(a + b);
            else if (t == "-") stack.push_back(a - b);
            else if (t == "*") stack.push_back(a * b);
            else stack.push_back(a / b);                                              // C++'s integer division already truncates toward zero
        } else {
            stack.push_back(stoi(t));
        }
    }
    return stack.back();
}

int main() {
    vector<string> tokens = {"2", "1", "+", "3", "*"};
    cout << evalRPN(tokens) << endl;
    return 0;
}
```

### Why the code is written this way

- Popping b BEFORE a is crucial: since b was pushed (or computed) more recently, it represents the operator's RIGHT-hand side, essential for correctly evaluating subtraction and division.
- This IS already the standard optimal approach for this problem; there is no meaningfully "slower" alternative worth comparing against, since a stack directly matches postfix notation's structure.

---

## 7. Analyze the Brute Force

Correctly evaluates any valid postfix expression, since the stack-based approach directly mirrors postfix notation's defining structure.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass through the tokens.  
> **Space:** O(n), for the stack in the worst case (a long sequence of numbers before any operators).

This approach is already optimal for this problem; there is no meaningful further optimization beyond correctly implementing the direct stack-based evaluation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since the direct stack-based approach is already the natural and optimal solution for postfix evaluation, "optimizing" here means ensuring the implementation correctly handles every subtlety: the pop order for non-commutative operators, and truncating (not flooring) integer division toward zero.

Walk through tokens with a stack. For a number, push it (after parsing). For an operator, pop b then a, compute a OP b (using truncating division, not floor division, for "/"), and push the result. Return the single remaining stack value at the end.

---

## 9. Optimized Solution

Process each token directly against a stack, carefully preserving operand order and using truncating (not flooring) division.

### Dry run for tokens = ["10","6","9","3","+","-11","*","/","*","17","+","5","+"]

| Step | Token | Stack after |
|---|---|---|
| 1-3 | 10, 6, 9 | [10,6,9] |
| 4 | 3 | [10,6,9,3] |
| 5 | "+" | pop 3,9 -> 9+3=12: [10,6,12] |
| 6 | -11 | [10,6,12,-11] |
| 7 | "*" | pop -11,12 -> 12*-11=-132: [10,6,-132] |
| 8 | "/" | pop -132,6 -> 6/-132 truncated=0: [10,0] |
| 9 | "*" | pop 0,10 -> 10*0=0: [0] |
| 10-11 | 17, "+" | pop 17,0 -> 0+17=17: [17] |
| 12-13 | 5, "+" | pop 5,17 -> 17+5=22: [22] |

> **Final answer**
> 
> The final stack contains just 22, matching the expected result.

**python**

```python
def eval_rpn(tokens):
    stack = []
    for t in tokens:
        if t in ('+', '-', '*', '/'):
            b, a = stack.pop(), stack.pop()                                 # pop in order: b first (right side), then a (left side)
            if t == '+':
                result = a + b
            elif t == '-':
                result = a - b
            elif t == '*':
                result = a * b
            else:
                result = int(a / b)                                        # truncate toward zero
            stack.append(result)
        else:
            stack.append(int(t))                                           # a plain operand: push it directly
    return stack[0]                                                        # exactly one value remains: the final answer


if __name__ == "__main__":
    print(eval_rpn(["10", "6", "9", "3", "+", "-11", "*", "/", "*", "17", "+", "5", "+"]))
```

**java**

```java
import java.util.*;

public class Main {
    int evalRPN(String[] tokens) {
        Deque<Integer> stack = new ArrayDeque<>();
        for (String t : tokens) {
            switch (t) {
                case "+": { int b = stack.pop(), a = stack.pop(); stack.push(a + b); break; }
                case "-": { int b = stack.pop(), a = stack.pop(); stack.push(a - b); break; }
                case "*": { int b = stack.pop(), a = stack.pop(); stack.push(a * b); break; }
                case "/": { int b = stack.pop(), a = stack.pop(); stack.push(a / b); break; }        // already truncates toward zero
                default: stack.push(Integer.parseInt(t));                                              // a plain operand: push it directly
            }
        }
        return stack.pop();                                                                            // exactly one value remains: the final answer
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String[] tokens = {"10", "6", "9", "3", "+", "-11", "*", "/", "*", "17", "+", "5", "+"};
        System.out.println(solution.evalRPN(tokens));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int evalRPN(vector<string>& tokens) {
    vector<int> stack;
    for (const string& t : tokens) {
        if (t == "+" || t == "-" || t == "*" || t == "/") {
            int b = stack.back(); stack.pop_back();
            int a = stack.back(); stack.pop_back();
            if (t == "+") stack.push_back(a + b);
            else if (t == "-") stack.push_back(a - b);
            else if (t == "*") stack.push_back(a * b);
            else stack.push_back(a / b);                                                              // already truncates toward zero
        } else {
            stack.push_back(stoi(t));                                                                    // a plain operand: push it directly
        }
    }
    return stack.back();                                                                                 // exactly one value remains: the final answer
}

int main() {
    vector<string> tokens = {"10", "6", "9", "3", "+", "-11", "*", "/", "*", "17", "+", "5", "+"};
    cout << evalRPN(tokens) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single linear pass.  
> **Space:** O(n), for the stack in the worst case.

### Why This Works

Postfix notation is constructed so that at every operator token, exactly the two most recently available values (numbers or previously-computed sub-results) are its intended operands; a stack naturally provides exactly "the two most recently available values" via two pops, making the evaluation direct and unambiguous, with no need for parentheses or precedence rules.

| Case | What happens |
|---|---|
| A number token | Pushed directly onto the stack |
| A commutative operator (+, *) | Order of the two popped operands does not affect the result |
| A non-commutative operator (-, /) | The FIRST popped value (b) is the right-hand side, the SECOND (a) is the left-hand side: computed as a OP b, not b OP a |

### Code walkthrough

- Checking whether a token is one of the four operator symbols (versus attempting to parse it as a number) correctly distinguishes operators from operands.
- Truncating division toward zero (rather than using a language's default floor division, which rounds toward negative infinity for negative results) is essential, since some languages' default behavior differs from the problem's specified truncation rule.
- The single remaining stack value at the end is guaranteed to be the final answer, since the problem guarantees the expression is always valid.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Direct stack-based evaluation (already optimal) | O(n) | O(n) | Correctly and directly matches postfix notation's inherent structure |

---

## 11. Key Takeaways

Postfix (Reverse Polish) notation is DESIGNED to be evaluated with a stack: an operator always combines the two most recently available values, with no need for parentheses or precedence rules, making the stack-based evaluation both natural and optimal.

### Common mistakes

- Popping the two operands in the WRONG order for subtraction or division, silently producing an incorrect result for non-commutative operations.
- Using a language's default integer division (which may round toward negative infinity) instead of explicitly truncating toward zero as the problem specifies.
- Forgetting to handle multi-digit or negative number tokens correctly when parsing (e.g., "-11" is a single negative number token, not a subtraction operator followed by 11).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single number with no operators at all | The result is simply that number |
| Division resulting in a negative fractional value (e.g., -7 / 2) | Truncates toward zero, giving -3 (not -4, which is what floor division would give) |
| Deeply nested sub-expressions | The stack naturally handles any nesting depth, since each computed sub-result simply becomes available for a later operator |

### Interview tips

- Explicitly calling out the "truncate toward zero, not floor" division rule and the correct pop order for non-commutative operators up front avoids two of the most common silent-bug pitfalls in this problem.

> **If The Interviewer Says This, Think This**
> 
> "Evaluate an expression in Reverse Polish / postfix notation" points directly and unambiguously to a stack-based evaluation.

### Interview Follow-up Questions

- How would you convert an INFIX expression (with parentheses and precedence) to postfix notation first? The Shunting Yard algorithm, itself also stack-based, handles this conversion, after which this same evaluation technique applies directly.
- How would you handle floating-point numbers instead of integers? The same stack-based approach applies directly; only the division truncation rule would no longer be needed (floating-point division would just work normally).
- How would you extend this to support additional operators (e.g., exponentiation, modulo)? Simply add another case to the operator-handling logic, following the exact same pop-two-compute-push pattern.

### Pattern Connections

- The foundational stack-based expression evaluation pattern, related conceptually to Basic Calculator II elsewhere in this category, which evaluates a more complex INFIX expression using similar stack-based principles.

> **Complexity Summary**
> 
> O(n) time, O(n) space: a single stack-based pass, already optimal for this problem.

---

## 12. Final Summary

- **Pattern:** Direct stack-based postfix (Reverse Polish Notation) evaluation
- **Core Idea:** A number pushes directly; an operator pops its two most recent operands (in the correct order for non-commutative ops), computes, and pushes the result back
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** The FIRST popped operand is always the RIGHT-hand side, essential for correctly evaluating subtraction and division
- **Interview Difficulty:** Medium
- **One-line memory trick:** Numbers push; an operator pops b then a, and pushes (a OP b)

---

# Practice in the code editor

## Problem

You are given an array of strings tokens that represents an arithmetic expression in a Reverse Polish Notation (postfix notation).

Evaluate the expression. Return an integer that represents the value of the expression.

Note that:
- The valid operators are '+', '-', '*', and '/'.
- Each operand may be an integer or another expression.
- The division between two integers always truncates toward zero.
- There will not be any division by zero.
- The input represents a valid arithmetic expression in a reverse polish notation.
- The answer and all the intermediate calculations can be represented in a 32-bit integer.

In postfix notation an operator comes after its two operands: the operator applies to the two most recent values, with the earlier one as the left operand. For example "4 13 5 / +" means 4 + (13 / 5).

Input format: the first line is n, the number of tokens. The second line has the n tokens separated by spaces.

Output format: print a single integer, the value of the expression.

## Examples

**Example 1**

```
Input:  tokens = ["2","1","+","3","*"]
Output: 9
```

((2 + 1) * 3) = 9.
**Example 2**

```
Input:  tokens = ["4","13","5","/","+"]
Output: 6
```

(4 + (13 / 5)) = 4 + 2 = 6, since 13 / 5 truncates to 2.
**Example 3**

```
Input:  tokens = ["10","6","9","3","+","-11","*","/","*","17","+","5","+"]
Output: 22
```

((10 * (6 / ((9 + 3) * -11))) + 17) + 5 = ((10 * (6 / -132)) + 17) + 5 = ((10 * 0) + 17) + 5 = 22, because 6 / -132 truncates to 0.

## Constraints

- `1 <= tokens.length <= 10^4`
- `tokens[i] is either an operator: '+', '-', '*', or '/', or an integer in the range [-200, 200]`

## Hints

<details><summary>Hint 1</summary>

Use a stack: push number tokens directly.

</details>

<details><summary>Hint 2</summary>

On an operator token, pop the top TWO values (b, then a, since b was pushed more recently), compute a OP b, and push the result.

</details>

<details><summary>Hint 3</summary>

Division must truncate toward zero, not floor (e.g., -7 / 2 = -3, not -4).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> tokens(n);
    for (int i = 0; i < n; i++) cin >> tokens[i];

    // Write your solution here.
    // Evaluate the postfix (Reverse Polish Notation) expression using a
    // stack: numbers push directly; an operator pops b then a, and
    // pushes (a OP b). Division truncates toward zero. Print the final
    // result.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        String[] tokens = new String[n];
        for (int i = 0; i < n; i++) tokens[i] = sc.next();

        // Write your solution here.
        // Evaluate the postfix (Reverse Polish Notation) expression using a
        // stack: numbers push directly; an operator pops b then a, and
        // pushes (a OP b). Division truncates toward zero. Print the final
        // result.
    }
}

```

**python**

```python
def main():
    n = int(input())
    tokens = input().split()

    # Write your solution here.
    # Evaluate the postfix (Reverse Polish Notation) expression using a
    # stack: numbers push directly; an operator pops b then a, and
    # pushes (a OP b). Division truncates toward zero. Print the final
    # result.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const tokens = data[1].split(' ');

// Write your solution here.
// Evaluate the postfix (Reverse Polish Notation) expression using a
// stack: numbers push directly; an operator pops b then a, and
// pushes (a OP b). Division truncates toward zero. Print the final
// result.

```

## Sample test cases

**Test 1**

Input:

```
5
2 1 + 3 *
```

Expected output:

```
9
```
**Test 2**

Input:

```
5
4 13 5 / +
```

Expected output:

```
6
```
**Test 3**

Input:

```
13
10 6 9 3 + -11 * / * 17 + 5 +
```

Expected output:

```
22
```

