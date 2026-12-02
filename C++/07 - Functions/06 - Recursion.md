# Recursion

*C++ › Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-7-functions/cpp-recursion

A function is allowed to call itself. That is **recursion**, and it is the natural way to express any problem whose structure repeats at a smaller scale: a tree, a nested directory, a mathematical definition given in terms of itself.  
  
It is also the technique most likely to hang a program, because a recursive function that never stops does not loop forever quietly. It exhausts the call stack and crashes.

---

## 1. A Function That Calls Itself

Each call solves a slightly smaller version of the same problem and passes the rest on. The calls stack up until one of them can answer without recursing, and then the answers unwind back up the chain.

![Each call passing a smaller problem to the next until a base case answers without recursing](images/cpp-recursion/1785588174326-239140083.png)

*The chain goes down until something can answer outright, then the answers come back up.*

```cpp
#include <iostream>
using namespace std;

int factorial(int n) {
    if (n <= 1) return 1;          // base case
    return n * factorial(n - 1);    // recursive case
}

int main() {
    cout << factorial(5) << endl;   // 120
    // 5 * factorial(4)
    //     4 * factorial(3)
    //         3 * factorial(2)
    //             2 * factorial(1) -> 1
    return 0;
}
```

---

## 2. Every Recursive Function Needs Two Things

A **base case** that returns without recursing, and a **recursive case** that moves measurably towards it. Missing either one gives you infinite recursion, and progress that is not strictly towards the base case is just as broken as no base case at all.

![A base case that stops and a recursive case that moves towards it, together guaranteeing termination](images/cpp-recursion/1785588174326-328492292.png)

*Both parts are required, and the recursive case must genuinely get closer.*

```cpp
#include <iostream>
using namespace std;

// no base case, recurses until the stack runs out
int broken(int n) {
    return n * broken(n - 1);
}

// base case never reached for negative input
int alsoBroken(int n) {
    if (n == 0) return 1;
    return n * alsoBroken(n - 1);   // f(-1) goes to -2, -3, ...
}

// correct
int factorial(int n) {
    if (n <= 1) return 1;            // catches 0 and negatives
    return n * factorial(n - 1);
}
```

---

## 3. Each Call Uses Stack Space

Every call needs a **stack frame** holding its parameters, its locals and the address to return to. Those frames stay allocated until the call returns, so a deep recursion holds thousands of frames at once, and the stack is a fixed and comparatively small region of memory.

![Stack frames accumulating with each call until the fixed stack space is exhausted](images/cpp-recursion/1785588174326-241934339.png)

*The frames only unwind when calls return, so depth is a real memory cost.*

```cpp
#include <iostream>
using namespace std;

int countDown(int n) {
    if (n <= 0) return 0;
    return countDown(n - 1);
}

int main() {
    cout << countDown(1000) << endl;      // fine
    // cout << countDown(1000000) << endl;  // stack overflow, crash
    return 0;
}
```

> **A stack overflow is not an exception**
>
> It does not throw and cannot be caught. The program is terminated by the operating system, typically with a segmentation fault, and the message points at no particular line of your code.

---

## 4. Recursion Against a Loop

Anything expressible with recursion can be written as a loop and the reverse is also true. The choice is about which one states the problem more clearly, weighed against the stack cost. For simple counting, a loop wins on every measure.

![A naturally recursive structure suiting recursion while simple counting suits a cheaper loop](images/cpp-recursion/1785588174327-116299206.png)

*Match the tool to the shape of the problem, not to which feels cleverer.*

```cpp
#include <iostream>
using namespace std;

// recursive, elegant but uses n stack frames
int factorialRec(int n) {
    return (n <= 1) ? 1 : n * factorialRec(n - 1);
}

// iterative, constant stack space
int factorialIter(int n) {
    int result = 1;
    for (int i = 2; i <= n; i++) result *= i;
    return result;
}
```

| Problem | Prefer |
|---|---|
| Counting or summing a range | Loop |
| Walking a tree or graph | Recursion |
| Traversing nested directories | Recursion |
| Divide and conquer, such as merge sort | Recursion |
| Anything with very large depth | Loop, or an explicit stack |

---

## 5. Naive Recursion Can Repeat Enormous Work

The textbook Fibonacci example looks elegant and is exponentially slow, because it recomputes the same subproblems over and over. Recognising that pattern is the entry point to memoisation and dynamic programming.

![A recursive Fibonacci recomputing the same subproblems repeatedly, producing exponential work](images/cpp-recursion/1785588174327-858182786.png)

*The same branch is calculated again and again, which is where the time goes.*

```cpp
#include <iostream>
#include <vector>
using namespace std;

// exponential: fib(40) makes over 300 million calls
int fibSlow(int n) {
    if (n <= 1) return n;
    return fibSlow(n - 1) + fibSlow(n - 2);
}

// linear: each value computed once
long long fibFast(int n, vector<long long>& memo) {
    if (n <= 1) return n;
    if (memo[n] != -1) return memo[n];
    return memo[n] = fibFast(n - 1, memo) + fibFast(n - 2, memo);
}

int main() {
    vector<long long> memo(51, -1);
    cout << fibFast(50, memo) << endl;   // instant
    return 0;
}
```

The recursive shape is unchanged. Storing each result the first time it is computed turns an exponential algorithm into a linear one, and that idea underpins a large part of algorithm design.

---

## 6. Key Takeaways

- **Recursion** is a function calling itself, and it suits problems whose structure repeats at a smaller scale.
- Every recursive function needs a **base case** and a recursive case that **moves towards it**.
- Each call consumes a **stack frame**, and deep recursion causes a stack overflow that cannot be caught.
- Prefer a **loop** for simple counting and **recursion** for trees, graphs and divide and conquer.
- Naive recursion can **repeat the same work exponentially**, which memoisation fixes without changing the shape of the code.

---
