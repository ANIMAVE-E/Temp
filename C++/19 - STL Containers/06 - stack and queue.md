# stack and queue

*C++ › STL Containers*

Source: https://algorithmxlr8.io/languages/cpp/module-19-stl-containers/cpp-stack-and-queue

Module 18 built a Stack class template entirely by hand wrapping a vector underneath. The STL already provides **std::stack** ready to use along with **std::queue** its first in first out counterpart. Both follow one strict access rule instead of the flexible access every earlier container in this module offered.

---

## 1. std::stack: Last In First Out

A stack only ever allows access to its most recently added element following the exact same last in first out rule Module 18's hand written Stack class template already demonstrated. push adds a new element to the top and pop removes the most recently added one.

![A stack popping elements in reverse order of insertion last in first out alongside a queue popping elements in the same order they were inserted first in first out](images/cpp-stack-and-queue/1789106137846-408522222.png)

*A stack always returns the most recently added element first while a queue always returns the oldest remaining element first.*

```cpp
#include <stack>

std::stack<int> numbers;
numbers.push(1);
numbers.push(2);
numbers.push(3);

std::cout << numbers.top() << std::endl; // 3, the most recently pushed
numbers.pop();
std::cout << numbers.top() << std::endl; // 2, now the most recent
```

---

## 2. stack Has No Iteration at All

A stack deliberately does not support a range based for loop or any other way to look at elements besides the very top one. This is not a missing feature. It is the entire point: a stack's interface is intentionally narrow to enforce the last in first out discipline the container exists to guarantee.

---

## 3. std::queue: First In First Out

A queue instead only allows access to its oldest remaining element. push adds a new element to the back and pop removes the element that has been waiting the longest following the exact opposite order from a stack.

```cpp
#include <queue>

std::queue<int> numbers;
numbers.push(1);
numbers.push(2);
numbers.push(3);

std::cout << numbers.front() << std::endl; // 1, the oldest one
numbers.pop();
std::cout << numbers.front() << std::endl; // 2, now the oldest remaining
```

| Container | Access rule | Read function | Add function | Remove function |
|---|---|---|---|---|
| stack | Last in first out | top() | push() | pop() |
| queue | First in first out | front() | push() | pop() |

---

## 4. stack and queue Are Built on Top of Another Container

Neither stack nor queue implements its own storage from scratch. Both are what the STL calls container adapters wrapping deque by default underneath and only exposing the narrow push top front and pop interface their access rule requires. This is exactly the composition idea Module 14 covered rather than a fresh data structure.

> **Choosing a different underlying container is possible but rarely needed**
>
> A stack or queue can be told to wrap a different container such as list instead of the default deque through an extra template argument. In everyday code the default is almost always the right choice and this customization is worth knowing about mainly for recognizing it if it shows up in someone else's code.

---

## 5. Checking Size and Emptiness

Both containers support size() and empty() exactly the way every other STL container in this module has. This is especially important here since calling top() front() or pop() on an empty stack or queue is undefined behavior.

```cpp
std::stack<int> numbers;
if (!numbers.empty()) {
    std::cout << numbers.top() << std::endl;
} else {
    std::cout << "Stack is empty" << std::endl;
}
```

---

## 6. A Second Worked Example: Checking Balanced Parentheses

A classic algorithm using a stack to verify that every opening parenthesis in a string has a matching closing one shows stack used for exactly the kind of problem it naturally fits: tracking what still needs to be closed in the reverse order it was opened.

```cpp
bool isBalanced(std::string text) {
    std::stack<char> openBrackets;
    for (char c : text) {
        if (c == '(') openBrackets.push(c);
        else if (c == ')') {
            if (openBrackets.empty()) return false;
            openBrackets.pop();
        }
    }
    return openBrackets.empty();
}
```

---

## 7. A Third Worked Example: A Print Queue

A simple PrintQueue class shows queue used the way its name literally suggests. Print jobs are handled in exactly the order they arrived with the oldest job always printed next regardless of how many newer jobs have been added since.

```cpp
#include <queue>

class PrintQueue {
public:
    void addJob(std::string document) { jobs.push(document); }
    void printNext() {
        if (!jobs.empty()) {
            std::cout << "Printing: " << jobs.front() << std::endl;
            jobs.pop();
        }
    }

private:
    std::queue<std::string> jobs;
};
```

---

## 8. Common Mistakes with stack and queue

- Calling top() front() or pop() on an empty stack or queue without checking empty() first.
- Confusing the two access rules and reaching for a stack when a first in first out order was actually needed or the reverse.
- Expecting a range based for loop to work on either container when neither one supports any general iteration at all.
- Forgetting that both containers are adapters built on top of another container rather than independent data structures of their own.

---

## 9. A Fourth Worked Example: Reversing a Sequence With a Stack

Pushing every element of a sequence onto a stack and then popping them all back off shows a genuinely simple way to reverse order using nothing but the last in first out rule itself rather than any dedicated reverse function.

```cpp
std::vector<int> reverseWithStack(std::vector<int>& input) {
    std::stack<int> temp;
    for (int x : input) temp.push(x);

    std::vector<int> result;
    while (!temp.empty()) {
        result.push_back(temp.top());
        temp.pop();
    }
    return result;
}
```

---

## 10. priority_queue Briefly Previewed

> **A related container worth knowing the name of**
>
> std::priority_queue is a third container adapter that always keeps the largest or smallest element accessible through top() rather than the oldest or most recent one. It sits outside what this module covers in depth but recognizing its name helps when it shows up in later material or real code.

---

## 11. A Fifth Worked Example: A Breadth First Search Preview

A queue driving a simple breadth first traversal shows exactly why queue's first in first out order matters for real algorithms, visiting nodes in the order they were discovered rather than the order a stack would visit them in.

```cpp
std::queue<int> toVisit;
std::set<int> visited;
toVisit.push(startNode);

while (!toVisit.empty()) {
    int current = toVisit.front();
    toVisit.pop();
    if (visited.count(current)) continue;
    visited.insert(current);
    // process current, then push its neighbors
}
```

---

## 12. Common Mistakes Revisited With Concrete Fixes

- Using a stack where a queue was actually needed and getting results in the wrong order without any compile error to catch the mistake.
- Forgetting to check empty() before calling top() or front() inside a loop that drains a stack or queue completely.

---

## 13. A Quick Self Check

Before choosing between stack and queue for a new design it helps to ask a single concrete question. Does the most recently added item need to come out first or does the oldest one. That one answer settles the choice immediately.

---

## 14. This Topic Closes Out Module 19

vector list deque map unordered_map set unordered_set stack and queue together cover the containers that handle the overwhelming majority of everyday C++ storage needs. Module 20 shifts focus to the algorithms and iterators that work across every one of them.

---

## 15. One Sentence Closing Thought

A narrow interface is not a limitation here. It is the entire reason stack and queue exist at all rather than just reaching for a plain vector with self imposed discipline.

---

## 16. A Sixth Worked Example: Checking a String Is a Palindrome With a Deque

Comparing characters from both ends of a deque toward the middle shows a container adapter's underlying deque used directly for a task neither stack nor queue alone could express as naturally.

```cpp
bool isPalindrome(std::string text) {
    std::deque<char> chars(text.begin(), text.end());
    while (chars.size() > 1) {
        if (chars.front() != chars.back()) return false;
        chars.pop_front();
        chars.pop_back();
    }
    return true;
}
```

---

## 17. A Quick Reference for This Topic

| Container | Real world analogy |
|---|---|
| stack | A pile of plates, the last one placed is the first one taken |
| queue | A checkout line, the first person in line is served first |

---

## 18. A Final Note Before Moving On

This closes out every container Module 19 set out to cover. The next module puts each of them to work through the STL's algorithm library.

Carrying that full picture forward makes the container decision feel automatic rather than effortful going into Module 20.

---

## 19. Key Takeaways

- **std::stack** follows a last in first out access rule using top() push() and pop().
- **std::queue** follows a first in first out access rule using front() push() and pop().
- Neither container supports general iteration or indexing since their interfaces are intentionally narrow.
- Both are container adapters built on top of deque by default rather than independent data structures.
- Calling top() front() or pop() on an empty stack or queue is undefined behavior so always check empty() first.
