# Stack vs Heap Memory

*C++ › Memory Management*

Source: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-stack-vs-heap-memory

Every object built throughout Modules 13 through 16 lived as a plain local variable declared inside a function. That is only one of two places C++ can store an object. The other is a completely different region of memory with different rules entirely. Understanding both the **stack** and the **heap** is the foundation everything else in this module builds on.

---

## 1. What the Stack Is

The **stack** is a region of memory that automatically manages local variables and function parameters. Every time a function is called a new block of stack memory is reserved for its local variables and every time that function returns that block is automatically reclaimed. This is exactly what has been happening every single time a Car car1; declaration went out of scope throughout this entire course.

![The stack holding local variables and function parameters automatically versus the heap holding objects created with new that must be freed manually with delete](images/cpp-stack-vs-heap-memory/1788933823045-963958243.png)

*The stack manages memory automatically and quickly. The heap gives manual control at the cost of needing to free it yourself.*

```cpp
void makeCar() {
    Car car1; // lives on the stack
    car1.speed = 60;
} // car1 is automatically destroyed and its memory reclaimed right here

int main() {
    makeCar();
    return 0;
}
```

---

## 2. Stack Memory Is Reclaimed Automatically

Nothing needs to be written by hand to free stack memory. The instant a local variable's enclosing scope ends its destructor runs and its memory is reclaimed automatically exactly as Module 13's Destructors topic already covered. This automatic behavior is the single biggest advantage the stack has over the heap.

![A Car object declared on the stack being automatically destroyed the moment its enclosing function scope ends](images/cpp-stack-vs-heap-memory/1788933823939-22980181.png)

*Stack memory needs no manual cleanup at all. It is reclaimed automatically the instant its scope ends.*

---

## 3. What the Heap Is

The **heap** is a separate much larger region of memory that is not tied to any function's scope at all. An object created on the heap using the new keyword stays alive for however long the program wants it to regardless of which function created it until the program explicitly frees it with delete.

```cpp
Car* carPtr = new Car(); // lives on the heap, not tied to any function's scope
carPtr->speed = 60;
delete carPtr; // must be freed manually or the memory leaks
```

---

## 4. Why Both Even Exist

The stack is extremely fast and automatic but it is limited in size and every object on it must have a lifetime tied to some function's scope. The heap is much larger and an object's lifetime can extend far beyond the function that created it but managing that lifetime correctly becomes the programmer's own responsibility. Real programs need both for different reasons.

| Feature | Stack | Heap |
|---|---|---|
| Speed | Very fast | Slower than the stack |
| Size limit | Small, typically a few megabytes | Much larger, limited mainly by system memory |
| Lifetime | Tied automatically to scope | Controlled manually until delete is called |
| Cleanup | Automatic | Manual, the programmer's responsibility |

---

## 5. When an Object Must Outlive Its Creating Function

A function returning a pointer to a local stack variable is a serious bug since that stack memory gets reclaimed the instant the function returns leaving the returned pointer pointing at memory that no longer belongs to anything. The heap is the correct tool whenever an object genuinely needs to survive past the function that created it.

```cpp
Car* createCarBroken() {
    Car localCar; // stack object
    return &localCar; // BUG: returns a pointer to memory that is about to be reclaimed
}

Car* createCarCorrect() {
    Car* heapCar = new Car(); // heap object, survives past this function returning
    return heapCar; // fine, the caller now owns this memory
}
```

> **This exact bug has a name**
>
> Returning a pointer or reference to a local stack variable is called returning a dangling reference and it is undefined behavior the instant the caller tries to use it. The next topic in this module covers dangling pointers properly since this is one of the most common ways to create one.

---

## 6. Stack Overflow

Because the stack is limited in size a program that keeps calling functions without returning such as an infinite recursive function eventually runs out of stack space entirely which crashes the program with what is called a **stack overflow**. This is a real and common bug especially with recursion that is missing its base case.

```cpp
void infiniteRecursion() {
    int localData[1000]; // takes up stack space every call
    infiniteRecursion();  // never stops, eventually crashes with a stack overflow
}
```

---

## 7. Large Objects and Arrays Often Belong on the Heap

A very large array declared as a plain local stack variable risks running into the stack's size limit and causing a stack overflow even without any recursion involved at all. Allocating that same large array on the heap instead avoids the stack's tighter size limit entirely.

```cpp
void riskyFunction() {
    int hugeArray[10000000]; // likely overflows the stack
}

void saferFunction() {
    int* hugeArray = new int[10000000]; // fine, the heap has much more room
    delete[] hugeArray;
}
```

---

## 8. A Second Worked Example: Comparing Both in One Function

Placing a stack object and a heap object side by side in the same function makes the difference in their lifetimes concrete. The stack object is gone the instant the function returns while the heap object would still be reachable through any pointer that was returned or stored elsewhere.

```cpp
Car* compareLifetimes() {
    Car stackCar;              // destroyed automatically when this function returns
    Car* heapCar = new Car();  // survives past this function returning

    stackCar.speed = 10;
    heapCar->speed = 20;

    return heapCar; // only heapCar can safely be returned
}
```

---

## 9. A Third Worked Example: A Recursive Function That Respects the Stack

A correctly written recursive factorial function shows the stack being used the way it is meant to be. Each call's local variables live briefly and get reclaimed automatically the instant that call returns while a proper base case ensures the recursion actually terminates rather than overflowing.

```cpp
#include <iostream>
int factorial(int n) {
    if (n <= 1) return 1; // base case, stops the recursion
    return n * factorial(n - 1); // each call gets its own stack frame
}

int main() {
    std::cout << factorial(5) << std::endl; // 120
    return 0;
}
```

---

## 10. Common Mistakes with Stack and Heap Memory

- Returning a pointer or reference to a local stack variable which becomes invalid the instant the function returns.
- Declaring a very large array or object directly on the stack and risking a stack overflow.
- Writing a recursive function with no base case which eventually overflows the stack.
- Assuming a heap object gets cleaned up automatically the way a stack object does.

---

## 11. A Fourth Worked Example: Choosing Stack or Heap for a Config Object

A small AppSettings object used only inside main and never passed anywhere else is a natural fit for the stack. The exact same object needed by several unrelated parts of a larger program long after main starts running is a natural fit for the heap instead.

```cpp
struct AppSettings { int volume; bool fullscreen; };

void runLocally() {
    AppSettings settings{50, true}; // stack, only used right here
}

AppSettings* runGlobally() {
    return new AppSettings{50, true}; // heap, needs to outlive this function
}
```

---

## 12. The Heap Is Sometimes Called Free Store

C++ documentation and the language standard itself often refer to the heap as the free store instead. Both names refer to the exact same region of memory managed through new and delete and it is worth recognizing free store as a synonym when it shows up in other material.

---

## 13. Common Mistakes Revisited With a Concrete Fix

Writing a function that returns &localVariable is the single most common stack related bug beginners write. The fix is always the same, allocate on the heap with new when an object genuinely needs to survive past the function that created it.

---

## 14. A Fifth Worked Example: Measuring the Difference

A small timed comparison between creating a million stack integers in a loop versus a million individually heap allocated integers makes the speed difference this topic describes genuinely observable rather than just theoretical.

```cpp
void stackVersion() {
    for (int i = 0; i < 1000000; i++) {
        int x = i; // stack, extremely fast
    }
}

void heapVersion() {
    for (int i = 0; i < 1000000; i++) {
        int* x = new int(i); // heap, measurably slower
        delete x;
    }
}
```

---

## 15. Common Mistakes with Stack and Heap Memory Revisited

- Choosing the heap for a small short lived object purely out of habit when the stack would have been simpler and faster.
- Choosing the stack for a large array without checking whether it risks a stack overflow.

---

## 16. One Sentence Summary Worth Memorizing

Reach for the stack by default since it is fast and automatic and reach for the heap only when an object genuinely needs to outlive its creating scope or is too large to safely fit on the stack.

---

## 17. Where This Module Goes Next

The next topic covers new and delete properly. The two after that cover memory leaks and dangling pointers, the two most common bugs the heap's manual control opens the door to. The three after that cover smart pointers, the modern tool that automates heap cleanup safely.

By the end of this module the choice between the two will feel like a natural first question rather than an afterthought.

Keep both regions in mind every time a new class or data structure is designed from here on.

---

## 18. Key Takeaways

- The **stack** automatically manages local variables and function parameters and reclaims their memory the instant their scope ends.
- The **heap** is a much larger region of memory whose lifetime is controlled manually until delete is called.
- Returning a pointer to a local stack variable is a serious bug since that memory is reclaimed the moment the function returns.
- A **stack overflow** happens when the stack runs out of space commonly from unbounded recursion or an oversized local array.
- An object that needs to outlive the function that created it belongs on the heap.
- The heap trades automatic cleanup for flexibility and size which is exactly the tradeoff the rest of this module explores in depth.
