# Introduction to Stack Usage

*Stacks › Basic Stack Usage*

> Learn to recognize the recurring problem patterns that call for a stack, and implement the classic balanced parentheses and postfix evaluation techniques

Source: https://algorithmxlr8.io/dsa-topic/stacks-basic-usage

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/stacks-basic-usage-1804c7a7040c0e319021.mp4)

[![Video lesson](images/stacks-basic-usage/video-poster.webp)](https://media.algorithmxlr8.io/dsa/stacks-basic-usage-1804c7a7040c0e319021.mp4)

## Introduction

A **stack** is a list where you can add or remove items only at one end. That end is called the **top**. The last item you put in is the first item you take out, and this rule is called **LIFO** (last in, first out).

Think of a pile of plates in a wedding kitchen. Each washed plate goes on top of the pile. When someone needs a plate, they take the top one. That is the plate that was placed last.

Many interview questions are stack questions in disguise. Checking brackets in code needs the newest item first. So do cancelling repeated letters and working out a maths expression. A stack solves each of them in one pass in O(n) time.

By the end of this doc you will be able to spot when a problem needs a stack and write the four classic stack solutions yourself.

![A stack with a at the bottom, b in the middle and c on top. Push and pop both happen at the top, so pop gives c first](images/stacks-basic-usage/01-overview-52791668.png)

*Items go in and come out at the top, so the last item pushed comes out first.*

## 1. The Problem It Solves

Here is the main problem we will use. Given a string made only of the brackets `(` `)` `[` `]` `{` `}`, decide if it is **balanced**. Balanced means every opening bracket is closed by a closing bracket of the same type in the right order.

So `{[()]}` is balanced. `{[(])}` is not, because the `(` is closed by a `]`. `(((` is not balanced either, because nothing is ever closed.

### The Naive Way

One simple idea is to keep deleting any pair `()` or `[]` or `{}` that sits side by side. If the string becomes empty, it was balanced.

![The string {()} becomes {} after removing (), then {} after removing , then empty after removing {}](images/stacks-basic-usage/02-naive-d7fd9966.png)

*The naive way deletes one inner pair per pass until the string is empty.*

### Why the Naive Way Is Slow

Each pass reads the whole string to find a pair. A string of n brackets can need up to n/2 passes. That is about n × n/2 steps, which is **O(n²)**.

Counting brackets does not work either. The string `([)]` has one of each bracket, so every count matches. Yet it is not balanced. The `)` arrives while `[` is still open.

## 2. The Core Idea

Look at what a closing bracket must match. It must match **the most recent opening bracket that is still open**. Not the first one and not any older one.

A stack gives you exactly that. Push every opening bracket you read. The top of the stack is then always the newest bracket that is still open.

![The stack holds { at the bottom, then , then ( on top. The next character is ) and it matches the ( on top](images/stacks-basic-usage/03-core-idea-b5c2c5a8.png)

*The next ) is compared only with the top of the stack.*

> 💡 **A closing item always pairs with the newest open item.** Keep the open items on a stack and compare each closing item with the top.

Why is this always correct? Brackets nest like boxes inside boxes. An inner box must close before the box around it. So the newest open bracket is the only one that is allowed to close next.

### Three Signals of a Stack

This shape shows up in many problems. Most of them give one of these three signals.

- **Matching**: an opening item must later be closed by its partner. Brackets and HTML tags work like this.
- **Cancelling**: a new item can undo only the item just before it. Removing equal neighbours and the undo button work like this.
- **Delayed work**: you keep values now and use the newest ones later. Postfix expressions work like this.

Your computer uses the same idea all the time. The browser back button returns to the page you opened last. Every function call pushes a **frame** (its local variables and return point) on the **call stack**. When the function returns, its frame is popped.

## 3. How a Stack Works

A stack needs only four operations. Each one works on the top, so each one takes O(1) time.

| Operation | What it does | Time |
|---|---|---|
| push(x) | Puts x on top | O(1) |
| pop() | Removes the top item | O(1) |
| top() or peek() | Reads the top item without removing it | O(1) |
| isEmpty() | True when the stack has no items | O(1) |

![An empty stack gets 5 pushed, then 8 pushed with 8 on top. A pop returns 8 and leaves 5 on top](images/stacks-basic-usage/04-push-pop-2ea089e7.png)

*Push 5 and push 8. The pop returns 8 because it went in last.*

In the picture we push 5 and then 8. The pop returns 8 because 8 went in last. After that 5 is on top again.

Every language in this doc has a ready stack. The table shows the names you will see in the code.

| Language | Stack | Push | Pop | Top |
|---|---|---|---|---|
| C++ | std::stack | `push(x)` | `pop()` | `top()` |
| Java | ArrayDeque | `push(x)` | `pop()` | `peek()` |
| Python | list | `append(x)` | `pop()` | `s[-1]` |
| C# | Stack | `Push(x)` | `Pop()` | `Peek()` |
| Go | slice | `append(s, x)` | `s = s[:len(s)-1]` | `s[len(s)-1]` |

> **Note:** Never pop or read the top of an empty stack. In C++ that is undefined behaviour. Java, Python and C# throw an error and Go panics. Check that the stack is not empty first.

## 4. Balanced Parentheses

Now we solve the main problem with a stack. Read the string from left to right and follow three rules.

- **Opening bracket** `(` `[` or `{`: push it.
- **Closing bracket**: return false if the stack is empty or the top is not its opening partner. Otherwise pop the top.
- **End of the string**: return true only if the stack is empty.

### Trace a Balanced String

Take `s = {[()]}`. The first three characters are opening brackets, so all three are pushed. The stack from bottom to top is now `{ [ (`.

![Indices 0 to 2 hold {,  and ( and are pushed. Indices 3 to 5 are not reached yet. The stack from bottom to top is {  (](images/stacks-basic-usage/05-brackets-pushed-c3bf1aa1.png)

*After three pushes the stack holds { [ ( with ( on top.*

At index 3 we read `)`. The top is `(`, which is its partner. So we pop it and the stack becomes `{ [`.

![Indices 0 and 1 are still open. Indices 2 and 3 form the matched pair ( and ). After the pop the stack is { ](images/stacks-basic-usage/06-brackets-first-pop-00ee5093.png)

*The ) at index 3 matches the ( on top, so the ( is popped.*

Index 4 is `]` and the top is `[`, so we pop again. Index 5 is `}` and the top is `{`, so we pop once more.

| Step | Index | Char | Action | Stack (bottom to top) |
|---|---|---|---|---|
| 1 | 0 | { | Opening, push | { |
| 2 | 1 | [ | Opening, push | { [ |
| 3 | 2 | ( | Opening, push | { [ ( |
| 4 | 3 | ) | Top is (, match, pop | { [ |
| 5 | 4 | ] | Top is [, match, pop | { |
| 6 | 5 | } | Top is {, match, pop | empty |
| 7 | end | none | Stack is empty, return true | empty |

![All six characters of {()} are matched and the stack is empty, so valid is true](images/stacks-basic-usage/07-brackets-valid-aa32e38b.png)

*Every bracket found its partner and the stack ended empty.*

Every closing bracket found its partner on top. The stack is empty at the end, so the answer is **true**.

### Two Ways to Fail

Now take `{[(])}`. The first three characters push `{ [ (` as before. At index 3 we read `]` but the top is `(`. They do not match, so we return false at once. Indices 4 and 5 are never read.

![Indices 0 to 2 are pushed. Index 3 is  while the top is (, which is a mismatch. Indices 4 and 5 are never read](images/stacks-basic-usage/08-brackets-mismatch-631d28ff.png)

*In {[(])} the ] at index 3 meets ( on top, so the answer is false.*

The string `(((` fails in a different way. Every character is pushed and no mismatch ever happens. It fails only at the end, because three brackets are still on the stack.

> 💡 **Always check that the stack is empty at the end.** Without that check `(((` would wrongly return true.

## 5. Remove Adjacent Duplicates

Given a string, keep removing two **adjacent** letters that are equal until no such pair is left. Adjacent means side by side. For `abbaca` the answer is `ca`.

This is the cancelling signal. A new letter can cancel only the letter just before it. When a pair is removed, the letters on both sides become neighbours and may cancel too. A stack handles this chain on its own.

- If the stack is not empty and its top equals the current letter, pop. The pair cancels.
- Otherwise push the current letter.
- At the end the letters on the stack, read from bottom to top, are the answer.

### Trace abbaca

| Step | Index | Letter | Action | Stack (bottom to top) |
|---|---|---|---|---|
| 1 | 0 | a | Stack empty, push | a |
| 2 | 1 | b | Top is a, push | a b |
| 3 | 2 | b | Top is b, pop | a |
| 4 | 3 | a | Top is a, pop | empty |
| 5 | 4 | c | Stack empty, push | c |
| 6 | 5 | a | Top is c, push | c a |

![Stack a b with b on top. Reading b pops it to leave a. Reading a pops it to leave the stack empty. Then c and a are pushed](images/stacks-basic-usage/09-dup-cancel-512ab9e6.png)

*The b cancels the b on top, then the a cancels the a below it.*

Look at step 4. The second `a` was not next to the first `a` in the input. It became its neighbour only after `bb` was removed. The stack noticed this for free, because the first `a` was back on top.

![The letters at indices 0 to 3 cancel out. Indices 4 and 5 holding c and a stay, so the answer is ca](images/stacks-basic-usage/10-dup-result-16ca0a42.png)

*The first four letters cancel out and c a is left.*

In C++ a `string` can be the stack with `push_back` and `pop_back`. Java uses a `StringBuilder` the same way. The stack is then already the answer string, so nothing needs reversing at the end.

## 6. Evaluating Postfix Expressions

In normal maths we write the operator between its two numbers, like `2 + 1`. This is called **infix** notation. In **postfix** notation the operator comes after its two numbers, like `2 1 +`. Postfix is also called Reverse Polish Notation (RPN).

Postfix never needs brackets or precedence rules. The expression `2 1 + 3 *` means (2 + 1) × 3 = 9.

This is the delayed work signal. A number cannot be used when we read it, because its operator comes later. So we keep it on a stack. When an operator arrives, it uses the two newest numbers.

- **Number**: push it.
- **Operator**: pop `b` and then pop `a`. Push `a op b`.
- **End**: exactly one number is left. That is the answer.

### Operand Order Matters

The first pop gives the right hand number `b`. The second pop gives the left hand number `a`. For `+` and `*` the order does not change the result. For `-` and `/` it does.

![The stack holds 5 at the bottom and 3 on top. b is popped first and gets 3. a is popped second and gets 5. For the token minus the result is 5 − 3 = 2](images/stacks-basic-usage/11-operand-order-e349be92.png)

*The first pop is b and the second pop is a, so 5 3 − gives 2.*

In `5 3 -` the stack holds 5 and then 3. We pop 3 into `b` and 5 into `a`. The result is a − b = 5 − 3 = 2. The wrong order would give −2.

### Trace 2 1 + 3 *

| Step | Token | Action | Stack (bottom to top) |
|---|---|---|---|
| 1 | 2 | Number, push | 2 |
| 2 | 1 | Number, push | 2 1 |
| 3 | + | b = 1, a = 2, push 2 + 1 = 3 | 3 |
| 4 | 3 | Number, push | 3 3 |
| 5 | * | b = 3, a = 3, push 3 × 3 = 9 | 9 |

![Push 2 and 1. The plus pops 1 and 2 and pushes 3. Push 3. The star pops 3 and 3 and pushes 9, which is the result](images/stacks-basic-usage/12-postfix-run-b6a3b4dd.png)

*Each operator pops two numbers and pushes one result.*

One number is left at the end, so the answer is **9**.

> **Note:** These problems want division that cuts toward zero. So 7 / 2 = 3 and −7 / 2 = −3. C++, Java, C# and Go already do this for integers. Python's `//` rounds down instead, so the Python code uses a small `divide` helper.

## 7. Basic Calculator Without Brackets

Most real inputs are infix, like `3+5*2`. Here `*` must happen before `+`. So the answer is 3 + 10 = 13 and not 16.

We can still solve it with one stack and no conversion to postfix. The stack holds numbers that will all be added at the end. Each number goes in with the sign written before it.

- Read the digits of a number into `num`. Keep the operator written before it in `op`, which starts as `+`.
- When the number ends and `op` is `+`, push `num`. If `op` is `-`, push `-num`.
- If `op` is `*` or `/`, pop the top and combine it with `num`. Push the result. This is how multiply and divide happen before plus and minus.
- At the end add every number on the stack.

### Trace 3+5*2

| Step | Number | op before it | Action | Stack (bottom to top) |
|---|---|---|---|---|
| 1 | 3 | + | Push 3 | 3 |
| 2 | 5 | + | Push 5 | 3 5 |
| 3 | 2 | * | Pop 5, push 5 × 2 = 10 | 3 10 |
| 4 | end | none | Add all: 3 + 10 = 13 | 13 |

![Push 3, then push 5. The 2 comes with sign star, so 5 is popped and 10 is pushed. Adding 3 and 10 gives 13](images/stacks-basic-usage/13-calculator-0154af66.png)

*Multiply joins the top number at once, then the stack is added up.*

The answer is **13**. Once more the stack keeps values to combine later. The only extra work is applying `*` and `/` right away.

> **Note:** This version handles the four operators `+ - * /` and spaces but not brackets. Brackets need a second stack or recursion, as in Basic Calculator (LeetCode 224).

## 8. Code Implementation

The program below has all four solutions. `isValid` checks brackets and `removeDuplicates` cancels equal neighbours. `evalRPN` works out a postfix list of tokens. `calculate` works out an infix string with + − * / and no brackets. `main` runs every example from this doc.

C# uses PascalCase names and Python uses snake_case names. Python also has a `divide` helper that cuts toward zero like the other languages.

**cpp**

```cpp
#include <iostream>
#include <stack>
#include <string>
#include <vector>
using namespace std;

char openingFor(char c) {
    if (c == ')') return '(';
    if (c == ']') return '[';
    return '{';
}

bool isValid(const string& s) {
    stack<char> st;
    for (char c : s) {
        if (c == '(' || c == '[' || c == '{') {
            st.push(c);
        } else {
            if (st.empty() || st.top() != openingFor(c)) {
                return false;
            }
            st.pop();
        }
    }
    return st.empty();
}

string removeDuplicates(const string& s) {
    string st;
    for (char c : s) {
        if (!st.empty() && st.back() == c) {
            st.pop_back();
        } else {
            st.push_back(c);
        }
    }
    return st;
}

int evalRPN(const vector<string>& tokens) {
    stack<int> st;
    for (const string& tok : tokens) {
        if (tok == "+" || tok == "-" || tok == "*" || tok == "/") {
            int b = st.top();
            st.pop();
            int a = st.top();
            st.pop();
            if (tok == "+") st.push(a + b);
            else if (tok == "-") st.push(a - b);
            else if (tok == "*") st.push(a * b);
            else st.push(a / b);
        } else {
            st.push(stoi(tok));
        }
    }
    return st.top();
}

int calculate(const string& s) {
    stack<int> st;
    int num = 0;
    char op = '+';
    for (int i = 0; i < (int)s.size(); i++) {
        char c = s[i];
        if (isdigit(c)) {
            num = num * 10 + (c - '0');
        }
        bool isLast = (i == (int)s.size() - 1);
        if ((!isdigit(c) && c != ' ') || isLast) {
            if (op == '+') {
                st.push(num);
            } else if (op == '-') {
                st.push(-num);
            } else if (op == '*') {
                int top = st.top();
                st.pop();
                st.push(top * num);
            } else {
                int top = st.top();
                st.pop();
                st.push(top / num);
            }
            op = c;
            num = 0;
        }
    }
    int result = 0;
    while (!st.empty()) {
        result += st.top();
        st.pop();
    }
    return result;
}

int main() {
    cout << boolalpha;
    cout << isValid("{[()]}") << endl;
    cout << isValid("{[(])}") << endl;
    cout << isValid("(((") << endl;
    cout << removeDuplicates("abbaca") << endl;
    cout << evalRPN({"2", "1", "+", "3", "*"}) << endl;
    cout << evalRPN({"5", "3", "-"}) << endl;
    cout << calculate("3+5*2") << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayDeque;
import java.util.Deque;

public class Main {
    static char openingFor(char c) {
        if (c == ')') return '(';
        if (c == ']') return '[';
        return '{';
    }

    static boolean isValid(String s) {
        Deque<Character> st = new ArrayDeque<>();
        for (char c : s.toCharArray()) {
            if (c == '(' || c == '[' || c == '{') {
                st.push(c);
            } else {
                if (st.isEmpty() || st.peek() != openingFor(c)) {
                    return false;
                }
                st.pop();
            }
        }
        return st.isEmpty();
    }

    static String removeDuplicates(String s) {
        StringBuilder st = new StringBuilder();
        for (char c : s.toCharArray()) {
            if (st.length() > 0 && st.charAt(st.length() - 1) == c) {
                st.deleteCharAt(st.length() - 1);
            } else {
                st.append(c);
            }
        }
        return st.toString();
    }

    static int evalRPN(String[] tokens) {
        Deque<Integer> st = new ArrayDeque<>();
        for (String tok : tokens) {
            if (tok.equals("+") || tok.equals("-") || tok.equals("*") || tok.equals("/")) {
                int b = st.pop();
                int a = st.pop();
                if (tok.equals("+")) st.push(a + b);
                else if (tok.equals("-")) st.push(a - b);
                else if (tok.equals("*")) st.push(a * b);
                else st.push(a / b);
            } else {
                st.push(Integer.parseInt(tok));
            }
        }
        return st.peek();
    }

    static int calculate(String s) {
        Deque<Integer> st = new ArrayDeque<>();
        int num = 0;
        char op = '+';
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (Character.isDigit(c)) {
                num = num * 10 + (c - '0');
            }
            boolean isLast = (i == s.length() - 1);
            if ((!Character.isDigit(c) && c != ' ') || isLast) {
                if (op == '+') {
                    st.push(num);
                } else if (op == '-') {
                    st.push(-num);
                } else if (op == '*') {
                    st.push(st.pop() * num);
                } else {
                    st.push(st.pop() / num);
                }
                op = c;
                num = 0;
            }
        }
        int result = 0;
        while (!st.isEmpty()) {
            result += st.pop();
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println(isValid("{[()]}"));
        System.out.println(isValid("{[(])}"));
        System.out.println(isValid("((("));
        System.out.println(removeDuplicates("abbaca"));
        System.out.println(evalRPN(new String[]{"2", "1", "+", "3", "*"}));
        System.out.println(evalRPN(new String[]{"5", "3", "-"}));
        System.out.println(calculate("3+5*2"));
    }
}

```

**python**

```python
def opening_for(c):
    if c == ')':
        return '('
    if c == ']':
        return '['
    return '{'


def is_valid(s):
    stack = []
    for c in s:
        if c in '([{':
            stack.append(c)
        else:
            if not stack or stack[-1] != opening_for(c):
                return False
            stack.pop()
    return not stack


def remove_duplicates(s):
    stack = []
    for c in s:
        if stack and stack[-1] == c:
            stack.pop()
        else:
            stack.append(c)
    return "".join(stack)


def divide(a, b):
    q = abs(a) // abs(b)
    return q if (a >= 0) == (b > 0) else -q


def eval_rpn(tokens):
    stack = []
    for tok in tokens:
        if tok in ("+", "-", "*", "/"):
            b = stack.pop()
            a = stack.pop()
            if tok == "+":
                stack.append(a + b)
            elif tok == "-":
                stack.append(a - b)
            elif tok == "*":
                stack.append(a * b)
            else:
                stack.append(divide(a, b))
        else:
            stack.append(int(tok))
    return stack[-1]


def calculate(s):
    stack = []
    num = 0
    op = '+'
    for i, c in enumerate(s):
        if c.isdigit():
            num = num * 10 + int(c)
        is_last = (i == len(s) - 1)
        if (not c.isdigit() and c != ' ') or is_last:
            if op == '+':
                stack.append(num)
            elif op == '-':
                stack.append(-num)
            elif op == '*':
                stack.append(stack.pop() * num)
            else:
                stack.append(divide(stack.pop(), num))
            op = c
            num = 0
    result = 0
    while stack:
        result += stack.pop()
    return result


if __name__ == "__main__":
    print(is_valid("{[()]}"))
    print(is_valid("{[(])}"))
    print(is_valid("((("))
    print(remove_duplicates("abbaca"))
    print(eval_rpn(["2", "1", "+", "3", "*"]))
    print(eval_rpn(["5", "3", "-"]))
    print(calculate("3+5*2"))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

public class Program
{
    static char OpeningFor(char c)
    {
        if (c == ')') return '(';
        if (c == ']') return '[';
        return '{';
    }

    static bool IsValid(string s)
    {
        Stack<char> st = new Stack<char>();
        foreach (char c in s)
        {
            if (c == '(' || c == '[' || c == '{')
            {
                st.Push(c);
            }
            else
            {
                if (st.Count == 0 || st.Peek() != OpeningFor(c))
                {
                    return false;
                }
                st.Pop();
            }
        }
        return st.Count == 0;
    }

    static string RemoveDuplicates(string s)
    {
        StringBuilder st = new StringBuilder();
        foreach (char c in s)
        {
            if (st.Length > 0 && st[st.Length - 1] == c)
            {
                st.Remove(st.Length - 1, 1);
            }
            else
            {
                st.Append(c);
            }
        }
        return st.ToString();
    }

    static int EvalRPN(string[] tokens)
    {
        Stack<int> st = new Stack<int>();
        foreach (string tok in tokens)
        {
            if (tok == "+" || tok == "-" || tok == "*" || tok == "/")
            {
                int b = st.Pop();
                int a = st.Pop();
                if (tok == "+") st.Push(a + b);
                else if (tok == "-") st.Push(a - b);
                else if (tok == "*") st.Push(a * b);
                else st.Push(a / b);
            }
            else
            {
                st.Push(int.Parse(tok));
            }
        }
        return st.Peek();
    }

    static int Calculate(string s)
    {
        Stack<int> st = new Stack<int>();
        int num = 0;
        char op = '+';
        for (int i = 0; i < s.Length; i++)
        {
            char c = s[i];
            if (char.IsDigit(c))
            {
                num = num * 10 + (c - '0');
            }
            bool isLast = (i == s.Length - 1);
            if ((!char.IsDigit(c) && c != ' ') || isLast)
            {
                if (op == '+')
                {
                    st.Push(num);
                }
                else if (op == '-')
                {
                    st.Push(-num);
                }
                else if (op == '*')
                {
                    st.Push(st.Pop() * num);
                }
                else
                {
                    st.Push(st.Pop() / num);
                }
                op = c;
                num = 0;
            }
        }
        int result = 0;
        while (st.Count > 0)
        {
            result += st.Pop();
        }
        return result;
    }

    static void Main()
    {
        Console.WriteLine(IsValid("{[()]}"));
        Console.WriteLine(IsValid("{[(])}"));
        Console.WriteLine(IsValid("((("));
        Console.WriteLine(RemoveDuplicates("abbaca"));
        Console.WriteLine(EvalRPN(new string[] { "2", "1", "+", "3", "*" }));
        Console.WriteLine(EvalRPN(new string[] { "5", "3", "-" }));
        Console.WriteLine(Calculate("3+5*2"));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

func openingFor(c byte) byte {
	if c == ')' {
		return '('
	}
	if c == ']' {
		return '['
	}
	return '{'
}

func isValid(s string) bool {
	st := []byte{}
	for i := 0; i < len(s); i++ {
		c := s[i]
		if c == '(' || c == '[' || c == '{' {
			st = append(st, c)
		} else {
			if len(st) == 0 || st[len(st)-1] != openingFor(c) {
				return false
			}
			st = st[:len(st)-1]
		}
	}
	return len(st) == 0
}

func removeDuplicates(s string) string {
	st := []byte{}
	for i := 0; i < len(s); i++ {
		c := s[i]
		if len(st) > 0 && st[len(st)-1] == c {
			st = st[:len(st)-1]
		} else {
			st = append(st, c)
		}
	}
	return string(st)
}

func evalRPN(tokens []string) int {
	st := []int{}
	for _, tok := range tokens {
		if tok == "+" || tok == "-" || tok == "*" || tok == "/" {
			b := st[len(st)-1]
			a := st[len(st)-2]
			st = st[:len(st)-2]
			if tok == "+" {
				st = append(st, a+b)
			} else if tok == "-" {
				st = append(st, a-b)
			} else if tok == "*" {
				st = append(st, a*b)
			} else {
				st = append(st, a/b)
			}
		} else {
			v, _ := strconv.Atoi(tok)
			st = append(st, v)
		}
	}
	return st[len(st)-1]
}

func calculate(s string) int {
	st := []int{}
	num := 0
	op := byte('+')
	for i := 0; i < len(s); i++ {
		c := s[i]
		isDigit := c >= '0' && c <= '9'
		if isDigit {
			num = num*10 + int(c-'0')
		}
		isLast := i == len(s)-1
		if (!isDigit && c != ' ') || isLast {
			if op == '+' {
				st = append(st, num)
			} else if op == '-' {
				st = append(st, -num)
			} else if op == '*' {
				st[len(st)-1] = st[len(st)-1] * num
			} else {
				st[len(st)-1] = st[len(st)-1] / num
			}
			op = c
			num = 0
		}
	}
	result := 0
	for len(st) > 0 {
		result += st[len(st)-1]
		st = st[:len(st)-1]
	}
	return result
}

func main() {
	fmt.Println(isValid("{[()]}"))
	fmt.Println(isValid("{[(])}"))
	fmt.Println(isValid("((("))
	fmt.Println(removeDuplicates("abbaca"))
	fmt.Println(evalRPN([]string{"2", "1", "+", "3", "*"}))
	fmt.Println(evalRPN([]string{"5", "3", "-"}))
	fmt.Println(calculate("3+5*2"))
}

```

- `openingFor` turns a closing bracket into its opening partner. `isValid` compares that partner with the top before it pops.
- The last line of `isValid` returns true only when the stack is empty. That is the check that catches `(((`.
- In `removeDuplicates` the string or string builder is the stack. Its last character is the top.
- In `evalRPN` the first pop goes into `b` and the second into `a`. That keeps `a - b` and `a / b` in the right order.
- In `calculate` a number is finished when we reach an operator or the last character. Only then is the saved `op` applied. Spaces are skipped.
- The program prints `true` `false` `false` `ca` `9` `2` `13` on separate lines. These match the traces above. Python and C# print True and False with a capital letter.

## 9. Time and Space Complexity

Every solution reads its input once. Each item is pushed at most once and popped at most once. Both operations cost O(1), so the total work is linear.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive bracket deleting | O(n²) | O(n) | Up to n/2 passes over the string |
| isValid | O(n) | O(n) | One pass, all brackets may be pushed |
| removeDuplicates | O(n) | O(n) | One pass, all letters may stay |
| evalRPN | O(n) | O(n) | One pass, numbers wait on the stack |
| calculate | O(n) | O(n) | One pass, one slot per number |

The space is O(n) in the worst case. For example `(((` pushes every character and pops none. Inputs that cancel early use much less.

## 10. Common Mistakes

These are the bugs beginners hit most often with stacks.

- **Popping an empty stack.** The input `]` brings a closing bracket when nothing is on the stack. Fix: check that the stack is not empty before every pop or top.
- **Skipping the final empty check.** `(((` never mismatches, so the code returns true by mistake. Fix: return true only if the stack is empty at the end.
- **Swapping the operands.** For `5 3 -` computing b − a gives −2 instead of 2. Fix: the first pop is `b` and the second pop is `a`.
- **Counting brackets instead of stacking them.** Counts cannot see order, so `([)]` looks fine. Fix: push the real opening bracket and compare types.
- **Rounding down in Python.** `-7 // 2` is −4 but these problems expect −3. Fix: divide the absolute values and put the sign back, like the `divide` helper.
- **Losing the last number in the calculator.** The last number has no operator after it. Fix: also apply `op` when `i` is the last index.

## 11. When To Use It

Look for these signals in the problem statement.

- Something opened must be closed later in nested order. Brackets, tags and folders in a path are examples.
- A new item can cancel or remove the item just before it.
- Values must wait until a later token says what to do with them.
- The question talks about undo, going back or the most recent item.

![Decision: if the newest item must be handled first and the task is matching, cancelling or delayed work, use a stack. Otherwise try a queue or other patterns](images/stacks-basic-usage/14-when-to-use-d2718431.png)

*First ask if the newest item comes first. Then look for matching, cancelling or delayed work.*

### Classic Problems

- Valid Parentheses, LeetCode 20 (the bracket check above)
- Remove All Adjacent Duplicates In String, LeetCode 1047 (the cancelling example above)
- Evaluate Reverse Polish Notation, LeetCode 150 (the postfix example above)
- Basic Calculator II, LeetCode 227 (the calculator above)
- Simplify Path, LeetCode 71 (a stack of folder names)

## 12. Key Takeaways

- A stack adds and removes items only at the top. The last item in is the first item out.
- Push, pop, top and isEmpty all run in O(1) time.
- Use a stack when the newest item must be handled first. Look for matching, cancelling or delayed work.
- Balanced brackets: push openers, pop on a match and check that the stack is empty at the end.
- Adjacent duplicates: pop when the top equals the new letter and push otherwise.
- Postfix: the first pop is the right operand and the second pop is the left operand.
- Each item is pushed and popped at most once, so all four solutions run in O(n) time and O(n) space.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Valid Parentheses](https://leetcode.com/problems/valid-parentheses/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/valid-parentheses.md) |
| 2 | [Remove All Adjacent Duplicates In String](https://leetcode.com/problems/remove-all-adjacent-duplicates-in-string/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/remove-all-adjacent-duplicates-in-string.md) |
| 3 | [Min Stack](https://leetcode.com/problems/min-stack/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/min-stack.md) |
| 4 | [Remove Duplicate Letters](https://leetcode.com/problems/remove-duplicate-letters/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Greedy/remove-duplicate-letters.md) |
| 5 | [Removing Stars From a String](https://leetcode.com/problems/removing-stars-from-a-string/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/removing-stars-from-a-string.md) |
| 6 | [Evaluate Reverse Polish Notation](https://leetcode.com/problems/evaluate-reverse-polish-notation/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/evaluate-reverse-polish-notation.md) |
| 7 | [Basic Calculator II](https://leetcode.com/problems/basic-calculator-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/basic-calculator-ii.md) |
| 8 | [Longest Valid Parentheses](https://leetcode.com/problems/longest-valid-parentheses/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Stacks/longest-valid-parentheses.md) |
