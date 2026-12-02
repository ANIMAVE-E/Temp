# Iterators Basics

*C++ › STL Algorithms and Iterators*

Source: https://algorithmxlr8.io/languages/cpp/module-20-stl-algorithms-and-iterators/cpp-iterators-basics

Module 19's introduction to the STL already named the three cooperating pieces without going deep on the third one. Every container in that module got iterated with a range based for loop which was secretly using **iterators** underneath the whole time. This topic opens that hood properly.

---

## 1. What an Iterator Actually Is

An **iterator** is an object that points to a position inside a container and knows how to move to the next position. It behaves very similarly to a raw pointer from Module 9 and in fact for some containers like vector an iterator really is implemented as a thin wrapper around a plain pointer underneath.

```cpp
#include <vector>

std::vector<int> numbers = {10, 20, 30};
std::vector<int>::iterator it = numbers.begin(); // points at the first element
std::cout << *it << std::endl; // 10, dereferenced just like a pointer
```

---

## 2. begin() and end()

Every STL container offers begin() returning an iterator to its first element and end() returning an iterator to one position past the last element rather than the last element itself. That one past the last position exists purely as a marker to detect when iteration has finished.

![A vector of three elements with begin pointing at the first element and end pointing one position past the last element](images/cpp-iterators-basics/1789151143105-44058546.png)

*end() points one position past the last element rather than at it. It serves purely as a marker for when to stop.*

```cpp
std::vector<int> numbers = {10, 20, 30};

for (auto it = numbers.begin(); it != numbers.end(); ++it) {
    std::cout << *it << " "; // 10 20 30
}
```

---

## 3. What the Range Based for Loop Was Really Doing

Every range based for loop used throughout Module 19 compiles down to almost exactly the explicit iterator loop above. Writing for (int n : numbers) is convenient shorthand the compiler expands into calling begin() and end() and advancing an iterator automatically behind the scenes.

```cpp
for (int n : numbers) {
    std::cout << n << " ";
}
// is roughly equivalent to
for (auto it = numbers.begin(); it != numbers.end(); ++it) {
    int n = *it;
    std::cout << n << " ";
}
```

---

## 4. Using auto With Iterators

Writing out std::vector::iterator by hand every time is verbose enough that auto from Module 2 is almost always used instead letting the compiler figure out the exact iterator type on its own. Real C++ code reaches for auto with iterators essentially all the time.

```cpp
auto it = numbers.begin(); // much shorter than std::vector<int>::iterator it = numbers.begin();
```

---

## 5. Advancing and Dereferencing

++it moves an iterator forward to the next position exactly the way incrementing a pointer would. *it dereferences it to read or write the value at its current position. Both operators behave the same familiar way Module 9's pointer topics already covered.

---

## 6. Why Iterators Exist: One Interface for Every Container

The real reason iterators matter is that they let the exact same algorithm work across completely different containers without that algorithm needing any special knowledge of each one's internal layout. std::sort covered next in this module works on a vector's iterators and on a deque's iterators through the exact same code.

---

## 7. Not Every Container's Iterator Supports Every Operation

A vector's iterator supports jumping forward by an arbitrary number of steps at once in constant time. A list's iterator only supports moving one step at a time since a linked list has no way to jump ahead directly. This distinction is called an iterator's category and it is exactly why Module 19's list topic showed std::advance walking forward one step at a time instead of plain addition.

| Iterator category | Example container | Can jump ahead directly |
|---|---|---|
| Random access | vector, deque | Yes |
| Bidirectional | list, map, set | No, only one step at a time forward or backward |

---

## 8. Iterator Invalidation Revisited

> **This connects directly back to Module 17's dangling pointer warning**
>
> An iterator into a vector can become invalid the exact same way a raw pointer into one can specifically when the vector reallocates its internal storage after growing. Using an invalidated iterator is undefined behavior for the same underlying reason a dangling pointer is which is a lesson worth carrying forward from Module 17 directly into how iterators get used here.

---

## 9. A Second Worked Example: Manually Finding a Value

Before std::find gets covered properly in this module's Searching topic walking a vector by hand with an iterator to locate a specific value shows exactly what that algorithm is doing underneath in plain explicit terms.

```cpp
std::vector<int> numbers = {10, 20, 30, 40};
int target = 30;
auto it = numbers.begin();

while (it != numbers.end() && *it != target) {
    ++it;
}

if (it != numbers.end()) {
    std::cout << "Found at position " << (it - numbers.begin()) << std::endl;
} else {
    std::cout << "Not found" << std::endl;
}
```

---

## 10. A Third Worked Example: Iterating Over a map

Dereferencing a map's iterator returns a key value pair rather than a single value reached through first and second exactly the way earlier map examples already used with the range based for loop's auto& entry syntax.

```cpp
std::map<std::string, int> scores = {{"Amit", 90}, {"Priya", 85}};

for (auto it = scores.begin(); it != scores.end(); ++it) {
    std::cout << it->first << ": " << it->second << std::endl;
}
```

---

## 11. Common Mistakes with Iterators

- Dereferencing end() directly which points at nothing valid and is undefined behavior.
- Using an iterator after the container it points into has reallocated or otherwise invalidated it.
- Assuming every container's iterator supports jumping ahead by an arbitrary amount the way a vector's does.
- Writing an explicit iterator loop when a plain range based for loop would have been clearer for a simple full traversal.

---

## 12. A Fourth Worked Example: A Simple Custom Iterator Style Loop

Writing a small function that accepts a begin and end iterator pair directly rather than a specific container type shows the real payoff of iterators, the exact function below works unchanged whether it is handed a vector's iterators or a deque's.

```cpp
#include <iostream>
#include <vector>
#include <deque>
template <typename Iter>
void printRange(Iter begin, Iter end) {
    for (auto it = begin; it != end; ++it) {
        std::cout << *it << " ";
    }
}

int main() {
    std::vector<int> v = {1, 2, 3};
    std::deque<int> d = {4, 5, 6};
    printRange(v.begin(), v.end());
    printRange(d.begin(), d.end());
    return 0;
}
```

---

## 13. const_iterator for Read Only Access

A const_iterator behaves exactly like a regular iterator for reading values but refuses to compile any attempt to modify the element it points at. cbegin() and cend() return this read only version explicitly which is a genuinely good habit whenever a loop only needs to read.

```cpp
std::vector<int> numbers = {1, 2, 3};
for (auto it = numbers.cbegin(); it != numbers.cend(); ++it) {
    std::cout << *it << " "; // *it = 5 here would fail to compile
}
```

---

## 14. Reverse Iterators

rbegin() and rend() return iterators that walk a container backward starting from the last element toward the first. Incrementing a reverse iterator actually moves it toward the front rather than the back.

```cpp
std::vector<int> numbers = {1, 2, 3};
for (auto it = numbers.rbegin(); it != numbers.rend(); ++it) {
    std::cout << *it << " "; // 3 2 1
}
```

---

## 15. Common Mistakes Revisited With Concrete Fixes

- Incrementing past end() in a manual loop which is undefined behavior when the fix is always checking the loop condition before every increment.
- Trying to modify an element through a const_iterator when the fix is switching to a regular iterator for that specific loop.

---

## 16. One Sentence Summary Worth Memorizing

An iterator is the generalized pointer that lets one algorithm written once work correctly across every container this course has covered.

---

## 17. Where This Module Goes Next

sort() and Common Algorithms right after this topic puts iterators to work immediately. Searching and Lambda Expressions then build on that same foundation to cover finding values and writing small inline functions used alongside these algorithms.

---

## 18. A Quick Self Check

Reading a loop condition written as it != container.end() rather than it < container.end() is worth noticing since not every iterator category supports ordering comparisons the way a vector's does.

Building that habit early avoids a whole category of confusing compile errors on containers that lack ordering comparisons.

---

## 19. Key Takeaways

- An **iterator** points to a position inside a container and knows how to move to the next one.
- begin() returns an iterator to the first element and end() returns one to the position just past the last element.
- A range based for loop is convenient shorthand that compiles down to an explicit iterator loop underneath.
- Not every container's iterator supports the same operations since a list's iterator cannot jump ahead the way a vector's can.
- An iterator can become invalidated the same way a raw pointer can. This happens most commonly when a vector reallocates.
