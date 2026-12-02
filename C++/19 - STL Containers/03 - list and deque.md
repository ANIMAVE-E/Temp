# list and deque

*C++ › STL Containers*

Source: https://algorithmxlr8.io/languages/cpp/module-19-stl-containers/cpp-list-and-deque

vector's biggest weakness is inserting or removing in the middle which was already flagged as slow in the previous topic since every element after the affected position has to shift. **std::list** and **std::deque** are two alternative sequence containers each solving a different piece of that weakness.

---

## 1. std::list: A Doubly Linked List

std::list is implemented as a doubly linked list very similar in spirit to the Node class template Module 18 built by hand except each node also links backward to the previous node not just forward to the next one. Inserting or removing anywhere in a list costs the same small constant amount of work no matter where in the list it happens.

![A doubly linked list of three nodes with a fourth node being inserted in the middle without needing to shift any existing elements](images/cpp-list-and-deque/1789105726107-531998234.png)

*A list can insert anywhere without shifting existing elements since it only needs to relink a few neighboring nodes.*

```cpp
#include <list>

std::list<int> numbers = {10, 20, 30};
numbers.push_back(40);   // fast, adds to the end
numbers.push_front(5);   // fast, adds to the beginning too, unlike vector
```

---

## 2. push_front: A list Advantage Over vector

push_front adds an element to the very beginning of a list which runs in constant time. The same operation on a vector would be extremely slow since every single existing element would have to shift over by one position to make room which is exactly the cost the Vector topic already warned about for insertion away from the end.

---

## 3. list Does Not Support Indexing

A list does not support square bracket indexing or at() at all since a linked list has no way to jump directly to a specific position the way an array backed container can. Reaching the fifth element in a list means walking through the first four nodes one link at a time.

```cpp
std::list<int> numbers = {10, 20, 30};
// numbers[1]; // does not compile, list has no operator[]

auto it = numbers.begin();
std::advance(it, 1); // manually walk forward one step to reach the second element
std::cout << *it << std::endl; // 20
```

> **This is the fundamental tradeoff between vector and list**
>
> vector trades slow middle insertion for instant indexed access. list trades instant indexed access for fast insertion anywhere. Neither container is better in every situation since the right choice depends entirely on which operation a specific program actually does more often.

---

## 4. std::deque: The Best of Both in One Specific Way

std::deque short for double ended queue supports fast insertion and removal at both the front and the back like a list would while also supporting square bracket indexing like a vector does. It achieves this by storing its elements in separate fixed size blocks rather than one single contiguous array.

```cpp
#include <deque>

std::deque<int> numbers = {10, 20, 30};
numbers.push_front(5);  // fast, unlike vector
numbers.push_back(40);  // fast, same as vector
std::cout << numbers[1] << std::endl; // 20, indexing works too
```

---

## 5. Why deque Is Not Simply Always Used Instead of vector

deque's indexed access while fast still involves slightly more overhead than a plain vector's direct array access since it has to account for its block based internal structure. vector remains the better default whenever elements are only ever added at the end which covers the large majority of everyday use cases.

| Container | Fast at front | Fast at back | Fast indexed access | Fast middle insertion |
|---|---|---|---|---|
| vector | No | Yes | Yes | No |
| deque | Yes | Yes | Yes, slightly slower than vector | No |
| list | Yes | Yes | No | Yes |

---

## 6. Iterating Over a list or a deque

Both containers support the exact same range based for loop syntax vector already used which is one of the real strengths of the STL's shared container interface Module 19's introduction already highlighted. Switching between them rarely requires changing more than the declaration line itself.

```cpp
std::list<int> numbers = {10, 20, 30};
for (int n : numbers) {
    std::cout << n << " ";
}
```

---

## 7. A Second Worked Example: A Browser History Using deque

A simple browser history model shows deque used for exactly the situation it fits well adding new pages visited to the back while also supporting removing the oldest entries from the front once the history grows past some reasonable limit.

```cpp
#include <deque>

class BrowserHistory {
public:
    void visit(std::string url) {
        history.push_back(url);
        if (history.size() > maxSize) history.pop_front();
    }

private:
    std::deque<std::string> history;
    size_t maxSize = 50;
};
```

---

## 8. A Third Worked Example: A Task Queue Using list

A TaskQueue class inserting urgent tasks at the front and ordinary tasks at the back shows a list used for exactly the pattern it is built for frequent insertion at both ends without ever needing indexed access into the middle of the queue.

```cpp
#include <list>

class TaskQueue {
public:
    void addUrgent(std::string task) { tasks.push_front(task); }
    void addNormal(std::string task) { tasks.push_back(task); }

private:
    std::list<std::string> tasks;
};
```

---

## 9. Common Mistakes with list and deque

- Trying to use square bracket indexing on a list which does not compile at all.
- Reaching for list by default when a program's actual pattern is mostly appending to the end where vector would perform better.
- Forgetting deque's indexed access carries slightly more overhead than vector's despite both supporting the same [] syntax.
- Choosing vector for a design that genuinely needs frequent front insertion when deque or list would fit far better.

---

## 10. A Fourth Worked Example: Undo History Using a Doubly Linked Structure

An UndoStack built on a list rather than a vector shows removing the most recent action from either end cheaply which matters once an undo feature needs to trim old history from the front while still adding new actions to the back regularly.

```cpp
#include <list>

class UndoStack {
public:
    void recordAction(std::string action) {
        actions.push_back(action);
        if (actions.size() > maxHistory) actions.pop_front();
    }

private:
    std::list<std::string> actions;
    size_t maxHistory = 100;
};
```

---

## 11. Iterators and list Stay Valid Longer Than a vector's

> **A real practical advantage**
>
> Inserting or removing an element in a list does not invalidate iterators pointing at other elements the way a vector's reallocation can. This makes list genuinely safer to modify while iterating over it in certain patterns compared to vector where Module 17's dangling pointer warning about reallocation still fully applies.

---

## 12. A Fifth Worked Example: Merging Two Sorted Lists

A small merge function shows list's linking strength used the way many classic algorithms actually rely on it, splicing elements together without any of the copying a vector based merge would require.

```cpp
std::list<int> merged;
std::list<int> a = {1, 3, 5};
std::list<int> b = {2, 4, 6};

auto itA = a.begin();
auto itB = b.begin();
while (itA != a.end() && itB != b.end()) {
    if (*itA < *itB) { merged.push_back(*itA); ++itA; }
    else { merged.push_back(*itB); ++itB; }
}
while (itA != a.end()) { merged.push_back(*itA); ++itA; }
while (itB != b.end()) { merged.push_back(*itB); ++itB; }
```

---

## 13. Common Mistakes Revisited With Concrete Fixes

- Writing a loop that tries numbers[i] on a list which does not compile at all, the fix is always walking an iterator forward instead.
- Choosing deque purely for its front insertion speed in a program that never actually inserts at the front where plain vector would have been simpler and just as fast for the back only pattern actually used.

---

## 14. One Sentence Summary Worth Memorizing

list wins whenever frequent insertion anywhere matters more than indexed access and deque wins whenever both ends need to grow quickly while indexing still needs to work.

---

## 15. A Quick Reference for This Topic

| Container | Best fit |
|---|---|
| vector | Mostly reading by index or appending to the end |
| deque | Frequent insertion at both the front and the back plus indexing |
| list | Frequent insertion anywhere with no need for indexing at all |

---

## 16. Where This Module Goes Next

map and unordered_map right after this topic move from position based access to key based access entirely. set and unordered_set then apply that same key based idea to storing unique values with no separate mapped value at all.

---

## 17. A Quick Self Check

Before declaring a new container it helps to name out loud what the very next few operations on it will actually be since that single sentence usually points straight at whichever of the three sequence containers actually fits best.

---

## 18. A Final Note Before Moving On

Every sequence container in this module shares vector's core interface closely enough that switching between them later stays cheap if an access pattern ever changes down the line.

Keep that shared interface in mind whenever a container choice ever needs revisiting later in a project's life.

---

## 19. Key Takeaways

- **std::list** is a doubly linked list offering constant time insertion and removal anywhere but no indexed access at all.
- **std::deque** supports fast insertion and removal at both ends while still supporting indexed access like a vector.
- vector trades slow middle insertion for the fastest indexed access. list trades no indexed access for fast insertion anywhere.
- push_front is fast on list and deque but extremely slow on vector since every element would have to shift.
- Choosing between vector list and deque depends entirely on a program's actual access pattern not personal habit.
