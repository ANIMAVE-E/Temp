# Memory Leaks

*C++ › Memory Management*

Source: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-memory-leaks

The previous topic noted in passing that forgetting delete causes a leak. This topic explains exactly what a **memory leak** actually is and why it happens and why a program riddled with them eventually runs out of memory even though it never crashes from an obvious bug anywhere in its logic.

---

## 1. What a Memory Leak Actually Is

A memory leak happens when heap memory is allocated with new but the pointer that was the only way to reach it gets lost before delete is ever called on it. The memory stays reserved by the operating system since nothing ever told it to release that memory but the program has no way left to reach it and free it either.

![A Car allocated on the heap through carPtr where carPtr later gets reassigned without deleting the original memory leaving it unreachable but still reserved](images/cpp-memory-leaks/1788934310106-705437381.png)

*A memory leak happens when the only pointer to a heap allocation is lost before delete is called on it.*

```cpp
void leakyFunction() {
    Car* carPtr = new Car(); // allocated on the heap
    carPtr = new Car();       // BUG: the first Car's address is gone, that memory is now leaked
    delete carPtr;            // only frees the second Car, the first one leaked
}
```

---

## 2. The Most Common Leak: Forgetting delete Entirely

The simplest and most common leak is just never calling delete at all. Every call to a function like this one leaks a little more memory every single time it runs and a function called repeatedly in a long running program can leak enough memory to eventually exhaust the system.

```cpp
void createCar() {
    Car* carPtr = new Car(); // never deleted, leaks every single call
    carPtr->speed = 60;
} // carPtr itself goes out of scope here but the Car object it pointed to does not get freed
```

> **The pointer variable and the heap memory it points to are two different things**
>
> carPtr the local variable does go out of scope and gets reclaimed from the stack automatically. But the Car object it was pointing at on the heap is a completely separate piece of memory that only delete can release and once carPtr is gone nothing can reach that Car object to free it ever again.

---

## 3. A Leak Caused by an Early return

A function with an early return statement that skips past its own delete call leaks memory on that particular code path even if every other path through the same function correctly frees its memory. This kind of leak is especially easy to introduce by accident while editing existing code later.

```cpp
void processCar(bool valid) {
    Car* carPtr = new Car();
    if (!valid) {
        return; // BUG: skips the delete below, leaks on this path
    }
    carPtr->speed = 60;
    delete carPtr;
}
```

---

## 4. A Leak Caused by an Exception

If an exception is thrown between a new and its matching delete the delete never runs at all which leaks the memory just as surely as an early return does. Module 21's Exception Handling topics cover this scenario properly along with the RAII pattern that solves it but it is worth recognizing the shape of this bug now.

```cpp
void riskyFunction() {
    Car* carPtr = new Car();
    mightThrowAnException(); // if this throws, the delete below never runs
    delete carPtr;
}
```

---

## 5. Why Leaks Are Especially Hard to Notice

A memory leak does not crash a program the moment it happens. The program keeps running completely normally while its memory usage very slowly climbs in the background often unnoticed until the program has been running for hours or days and finally runs out of memory entirely or starts running noticeably slower as the system struggles to find free memory.

---

## 6. A Leak Inside a Loop Is Especially Dangerous

A leak inside a loop that runs thousands or millions of times multiplies an otherwise tiny leak into a serious problem extremely quickly. A single forgotten delete inside a loop body that runs a million times leaks a million times more memory than the exact same mistake made just once outside any loop.

```cpp
for (int i = 0; i < 1000000; i++) {
    Car* carPtr = new Car(); // leaked a million times over
    carPtr->speed = i;
} // no delete anywhere, this loop leaks constantly
```

---

## 7. Tools That Help Detect Leaks

Real world C++ development relies on dedicated tools to catch leaks that are easy to miss just by reading code such as Valgrind on Linux or the sanitizer tools built into many modern compilers. These tools run a program and report exactly which allocations were never freed which is far more reliable than trying to trace every new and delete pair by eye in a large codebase.

---

## 8. A Second Worked Example: Fixing a Leaky Report Generator

A ReportGenerator function that allocates a buffer but has three different return paths where only one correctly frees it shows exactly the kind of real leak this topic warns about and how consolidating the cleanup fixes every path at once.

```cpp
// Before: leaks on two of three paths
char* generateReportBroken(bool hasData, bool isValid) {
    char* buffer = new char[1024];
    if (!hasData) return nullptr;  // leaks buffer
    if (!isValid) return nullptr;  // leaks buffer
    delete[] buffer;
    return nullptr;
}

// After: a single cleanup point every path goes through
char* generateReportFixed(bool hasData, bool isValid) {
    char* buffer = new char[1024];
    bool success = hasData && isValid;
    if (!success) {
        delete[] buffer; // every failing path still frees it
        return nullptr;
    }
    delete[] buffer;
    return nullptr;
}
```

---

## 9. The Real Fix Covered Later in This Module

> **Smart pointers solve this problem structurally**
>
> Every leak in this topic comes down to the same root cause: a plain pointer relies entirely on a programmer remembering to call delete on every possible path through a function. The unique_ptr and shared_ptr topics later in this module cover a tool that frees memory automatically no matter how a function exits which removes this entire category of bug at its source.

---

## 10. Common Mistakes That Cause Memory Leaks

- Reassigning a pointer to a new heap allocation without freeing whatever it was already pointing to first.
- An early return or a thrown exception that skips past a delete call further down the function.
- Allocating inside a loop without a matching delete somewhere inside that same loop body.
- Assuming a pointer going out of scope automatically frees the heap memory it was pointing to when it really only frees the pointer variable itself.

---

## 11. A Third Worked Example: A Leak Hidden Inside a Class

A class that allocates memory in its constructor but never frees it in a destructor leaks once for every single object of that class ever created. This is a leak hiding inside otherwise ordinary looking object oriented code rather than an obvious standalone function.

```cpp
class Buffer {
public:
    Buffer(int size) { data = new int[size]; } // allocates
    // no destructor at all, data is never freed
private:
    int* data;
};

int main() {
    for (int i = 0; i < 1000; i++) {
        Buffer b(100); // leaks 100 ints every single iteration
    }
    return 0;
}
```

---

## 12. The Fix for the Hidden Class Leak

Adding a proper destructor that frees exactly what the constructor allocated fixes the leak completely. This pairing of an acquiring constructor with a releasing destructor is precisely the RAII idea the next few topics keep building toward.

```cpp
class Buffer {
public:
    Buffer(int size) { data = new int[size]; }
    ~Buffer() { delete[] data; } // fixes the leak
private:
    int* data;
};
```

---

## 13. One Sentence Summary Worth Memorizing

A memory leak is simply heap memory that became unreachable before it was freed and the fix is always making sure every possible path through a program eventually calls delete exactly once.

---

## 14. A Fourth Worked Example: A Leak From a Missing Copy Handling

Copying a Buffer object the plain default way copies its raw pointer member rather than the data it points to leaving two objects pointing at the same allocation. Both destructors then try to free it leading to a double delete or worse depending on which runs first.

```cpp
Buffer original(10);
Buffer copy = original; // default copy just duplicates the pointer, not the data
// both original and copy now share one allocation, their destructors will both try to free it
```

---

## 15. Why This Foreshadows the Rule of Three

A class managing a raw resource like Buffer needs its own copy constructor and copy assignment operator written by hand or it inherits exactly this kind of bug from the compiler generated defaults. Module 13's Destructors topic already named this the Rule of Three and this is precisely the failure it exists to prevent.

---

## 16. Common Mistakes with Memory Leaks Revisited

- Letting the compiler generate a default copy constructor for a class that owns a raw pointer instead of writing one that copies the actual data.
- Assuming a leak inside a rarely called function is not worth fixing since it still accumulates every single time that function runs.

---

## 17. Where This Module Goes Next

The next topic covers dangling pointers, the opposite failure mode of freeing memory too early instead of too late. The three topics after that introduce smart pointers which solve both problems together by automating cleanup correctly no matter how a function exits.

---

## 18. A Quick Self Check

Before writing any function that calls new it helps to trace every single path that function could take and confirm each one reaches a matching delete exactly once. That one habit alone catches the overwhelming majority of leaks before they ever reach production.

Building that habit early pays off for the rest of this course and for every real C++ project written afterward.

---

## 19. Key Takeaways

- A **memory leak** happens when the only pointer to a heap allocation is lost before delete is called on it.
- A leaked allocation stays reserved by the system but becomes permanently unreachable by the program.
- Early returns and thrown exceptions are two common ways a delete call gets accidentally skipped.
- A leak does not crash a program immediately. It slowly grows memory usage until the system eventually runs out.
- A leak inside a loop that runs many times multiplies an otherwise small mistake into a serious problem quickly.
- Smart pointers covered later in this module solve memory leaks structurally rather than relying on remembering every delete call.
