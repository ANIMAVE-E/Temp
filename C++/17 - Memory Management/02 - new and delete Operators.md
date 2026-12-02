# new and delete Operators

*C++ › Memory Management*

Source: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-new-and-delete-operators

The previous topic used new and delete without explaining their syntax in full. **new** is the operator that actually creates an object on the heap and **delete** is the operator that releases it back. This topic covers exactly how both work including the array versions and what happens when new cannot find enough memory.

---

## 1. The Basic new Syntax

new followed by a type creates one object of that type on the heap and returns a pointer to it. For a class type new also runs that class's constructor exactly the same way a stack object's constructor runs. The only difference is where the resulting object actually lives in memory.

![new Car reserving memory on the heap and returning a pointer which is used and later released back with delete](images/cpp-new-and-delete-operators/1788933874466-84913750.png)

*new reserves heap memory and runs the constructor. delete runs the destructor and releases that memory back.*

```cpp
Car* carPtr = new Car(); // allocates one Car on the heap, runs Car's constructor
carPtr->brand = "Toyota";
carPtr->accelerate();
delete carPtr; // runs Car's destructor, releases the memory
```

---

## 2. new With Constructor Arguments

Just like a stack object new can pass arguments directly to a constructor. This works with any constructor overload a class defines exactly the same way Module 13's Constructor Overloading topic already covered for stack objects.

```cpp
Car* carPtr = new Car("Toyota", 60); // calls Car(std::string, int) on the heap
delete carPtr;
```

---

## 3. The Basic delete Syntax

delete followed by a pointer runs that object's destructor and releases its heap memory back to the system. After delete runs the pointer itself still holds the same old address but that address no longer refers to a valid object at all which is a dangerous state the very next topic in this module covers in depth.

> **delete does not erase the pointer variable itself**
>
> delete carPtr; frees the memory carPtr was pointing at but carPtr itself still holds that same now invalid address afterward. Setting carPtr = nullptr; right after delete is a common defensive habit covered properly in the Dangling Pointers topic next.

---

## 4. Allocating an Array on the Heap

new followed by a type and a bracketed size allocates an array of that many elements on the heap all at once and returns a pointer to the first element. This is the heap equivalent of the fixed size arrays Module 8 covered except the size here can be decided at runtime rather than being fixed at compile time.

```cpp
int size = 10; // decided at runtime
int* numbers = new int[size]; // allocates 10 ints on the heap

for (int i = 0; i < size; i++) {
    numbers[i] = i * i;
}
delete[] numbers; // array version needs the matching array delete
```

---

## 5. delete[] Must Match new[]

An array allocated with new[] must always be freed with delete[] not plain delete. Using the wrong version is undefined behavior. It might appear to work by accident on some systems but it is never actually correct and can corrupt memory or crash unpredictably.

| Allocated with | Must be freed with |
|---|---|
| new Type() | delete pointer |
| new Type[size] | delete[] pointer |

---

## 6. What Happens When new Cannot Find Enough Memory

If the heap genuinely runs out of available memory new throws an exception called std::bad_alloc rather than returning nullptr the way some other languages' allocation functions do. Module 21's Exception Handling topics cover try catch properly but it is worth knowing now that a failed new is treated as an exceptional situation rather than a value to check.

```cpp
try {
    int* hugeArray = new int[100000000000]; // may throw if this much memory is not available
} catch (std::bad_alloc& e) {
    std::cout << "Allocation failed" << std::endl;
}
```

---

## 7. The nothrow Version of new

A special form new(std::nothrow) returns nullptr on failure instead of throwing an exception which can be useful in code that specifically wants to check a pointer rather than catch an exception. This form needs the  header included and is used far less often than plain new in typical application code.

```cpp
#include <new>

int* arr = new(std::nothrow) int[100000000000]; // returns nullptr instead of throwing
if (arr == nullptr) {
    std::cout << "Allocation failed" << std::endl;
}
```

---

## 8. A Second Worked Example: A Dynamically Sized Grid

A function building a grid whose dimensions are only known once the program is running shows exactly why new[] earns its place over a fixed size stack array. The size genuinely cannot be known at compile time here.

```cpp
int* createGrid(int width, int height) {
    int* grid = new int[width * height]; // size decided entirely at runtime
    for (int i = 0; i < width * height; i++) grid[i] = 0;
    return grid;
}

int main() {
    int* myGrid = createGrid(50, 50);
    delete[] myGrid;
    return 0;
}
```

---

## 9. A Third Worked Example: Building a Small Linked Structure

Allocating individual nodes with new one at a time and connecting them through pointers shows new used the way real dynamic data structures actually build themselves up piece by piece rather than all at once.

```cpp
#include <iostream>
struct Node {
    int value;
    Node* next;
};

int main() {
    Node* first = new Node{1, nullptr};
    Node* second = new Node{2, nullptr};
    first->next = second;

    std::cout << first->value << " " << first->next->value << std::endl; // 1 2

    delete second;
    delete first;
    return 0;
}
```

---

## 10. Common Mistakes with new and delete

- Freeing an array allocated with new[] using plain delete instead of delete[].
- Forgetting to delete a heap allocation at all which is exactly what causes the memory leak the next topic covers.
- Using a pointer after delete has already run on it without setting it to nullptr first.
- Assuming new returns nullptr on failure the way some other allocation functions do rather than throwing an exception.

---

## 11. A Fourth Worked Example: Allocating an Array of Objects

new[] works for class types too not just built in types. Every element in the array gets its own constructor call automatically and every element needs its destructor called too which delete[] handles correctly in one line.

```cpp
#include <iostream>
class Car {
public:
    Car() { std::cout << "Car built" << std::endl; }
    ~Car() { std::cout << "Car destroyed" << std::endl; }
};

int main() {
    Car* fleet = new Car[3]; // three constructors run
    delete[] fleet;          // three destructors run
    return 0;
}
```

---

## 12. new and delete Are Operators Not Functions

Unlike malloc and free from C, new and delete are true C++ operators rather than ordinary library functions which is exactly why they can run constructors and destructors automatically. A class is even allowed to overload its own operator new and operator delete for advanced custom memory management though that sits well outside what this module needs.

---

## 13. A Fifth Worked Example: Resizing by Reallocating

C++ has no built in resize for a plain new[] array. Growing one means allocating a new larger array copying the old data over by hand and freeing the original, exactly the manual bookkeeping std::vector automates away once Module 19 introduces it.

```cpp
int* grow(int* oldArray, int oldSize, int newSize) {
    int* newArray = new int[newSize];
    for (int i = 0; i < oldSize; i++) newArray[i] = oldArray[i];
    delete[] oldArray;
    return newArray;
}
```

---

## 14. Common Mistakes with new and delete Revisited

- Calling delete twice on the same pointer which is undefined behavior covered fully in the next two topics.
- Mixing new with free or malloc with delete instead of always pairing new with delete and malloc with free consistently.

---

## 15. One Sentence Summary Worth Memorizing

Every new needs exactly one matching delete and every new[] needs exactly one matching delete[] no more and no less.

---

## 16. A Sixth Worked Example: Freeing in the Reverse Order of Allocation

While not strictly required by the language freeing heap objects in the reverse order they were allocated is a common defensive habit that mirrors the stack's own natural destruction order and tends to keep cleanup code easier to read and verify.

```cpp
int* a = new int(1);
int* b = new int(2);
int* c = new int(3);

delete c; // reverse order of allocation
delete b;
delete a;
```

---

## 17. This Topic Sets Up the Rest of Module 17

Every remaining topic in this module assumes a solid grasp of new and delete exactly as covered here. Memory leaks are what happens when delete is forgotten. Dangling pointers are what happens when a pointer is used after delete already ran. Smart pointers are the modern fix for both problems at once.

Getting comfortable with the raw mechanics here makes every one of those later topics click into place far more easily.

Keep this exact pairing rule in mind every single time new appears anywhere in a program.

---

## 18. Key Takeaways

- **new** allocates an object on the heap running its constructor and returns a pointer to it.
- **delete** runs an object's destructor and releases its heap memory back to the system.
- new followed by a bracketed size allocates an array on the heap whose size can be decided at runtime.
- An array allocated with new[] must always be freed with the matching delete[] not plain delete.
- A failed new throws std::bad_alloc by default rather than returning nullptr unless the nothrow version is used explicitly.
- After delete runs a pointer still holds its old address which is no longer valid. That state is exactly what the next topic covers in depth.
