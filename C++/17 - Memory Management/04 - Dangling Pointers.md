# Dangling Pointers

*C++ › Memory Management*

Source: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-dangling-pointers

The previous topic covered forgetting to free memory. This topic covers the opposite and arguably more dangerous problem: using a pointer after its memory has already been freed. A **dangling pointer** is a pointer that still holds an old address but no longer points to anything valid at all.

---

## 1. How a Pointer Becomes Dangling After delete

The moment delete runs on a pointer the memory it was pointing at is released back to the system. The pointer variable itself still holds that same old address in memory but that address no longer belongs to a valid object. Using the pointer after this point is undefined behavior.

![delete releasing carPtr's memory while carPtr itself still holds the old now invalid address making it a dangling pointer](images/cpp-dangling-pointers/1788934358291-136043980.png)

*A pointer becomes dangling the instant delete runs since it still holds an address that no longer points to anything valid.*

```cpp
Car* carPtr = new Car();
carPtr->speed = 60;
delete carPtr;           // memory freed, carPtr is now dangling
carPtr->speed = 100;      // undefined behavior, using a dangling pointer
std::cout << carPtr->speed << std::endl; // undefined behavior, could print anything or crash
```

---

## 2. Why This Is Genuinely Dangerous

Using a dangling pointer does not reliably crash right away which is exactly what makes it so dangerous. The freed memory might still coincidentally hold the old data for a while making the bug appear to work fine during testing before failing unpredictably later once that memory gets reused for something else entirely.

---

## 3. The Fix: Set the Pointer to nullptr After delete

Setting a pointer to nullptr immediately after deleting it turns a silent dangling pointer bug into an immediate easy to diagnose crash the next time it is accidentally used since dereferencing nullptr fails loudly and consistently rather than behaving unpredictably.

```cpp
Car* carPtr = new Car();
delete carPtr;
carPtr = nullptr; // defensive habit, turns future misuse into an obvious crash

if (carPtr != nullptr) { // this check now correctly catches the problem
    carPtr->speed = 100;
}
```

> **nullptr does not fix the bug, it just makes the bug loud**
>
> Setting a pointer to nullptr after delete does not prevent the underlying logic error of trying to use freed memory. It simply changes how that error manifests from silent unpredictable behavior into an immediate crash on the next dereference which is far easier to catch during testing.

---

## 4. Double Delete Is a Related and Equally Serious Bug

Calling delete twice on the same pointer is undefined behavior for the exact same underlying reason as using a dangling pointer since the second delete operates on memory that has already been released once. Setting a pointer to nullptr after the first delete also protects against this specific mistake since delete on a nullptr is explicitly safe and does nothing.

```cpp
Car* carPtr = new Car();
delete carPtr;
delete carPtr; // undefined behavior, double delete

carPtr = nullptr; // if this line had run after the first delete
delete carPtr;    // this second delete would be perfectly safe, deleting nullptr does nothing
```

---

## 5. Dangling Pointers From Returning a Stack Address

The Stack vs Heap Memory topic already showed this exact bug from a different angle. Returning the address of a local stack variable produces a dangling pointer the instant the function returns since that stack memory is reclaimed automatically the moment the function's scope ends.

```cpp
#include <iostream>
int* createDangling() {
    int localValue = 42;
    return &localValue; // dangling the instant this function returns
}

int main() {
    int* ptr = createDangling();
    std::cout << *ptr << std::endl; // undefined behavior, dereferencing a dangling pointer
    return 0;
}
```

---

## 6. Multiple Pointers to the Same Object Can All Go Dangling at Once

If two separate pointers both point at the exact same heap object deleting through either one makes both pointers dangling simultaneously even though only one of them was actually used in the delete call. Nothing about the other pointer changes to reflect that its target is now gone.

```cpp
Car* ptr1 = new Car();
Car* ptr2 = ptr1; // both point at the same object

delete ptr1; // frees the memory
ptr1 = nullptr;
// ptr2 is now dangling too even though it was never directly deleted
// ptr2->speed = 10; // undefined behavior
```

> **This is exactly the problem smart pointers solve**
>
> A shared_ptr covered later in this module tracks exactly how many pointers currently reference an object and only frees it once the very last one goes away which completely avoids the multiple dangling pointer scenario shown here.

---

## 7. A Second Worked Example: A Dangling Pointer in a Container of Pointers

A vector holding several Car pointers where one gets deleted but not removed from the vector shows a realistic scenario where a dangling pointer can hide inside a larger data structure rather than as an obvious standalone variable.

```cpp
std::vector<Car*> fleet;
fleet.push_back(new Car());
fleet.push_back(new Car());

delete fleet[0];
fleet[0] = nullptr; // important, otherwise fleet[0] stays dangling inside the vector

for (Car* c : fleet) {
    if (c != nullptr) { // this check is now essential
        std::cout << c->speed << std::endl;
    }
}
```

---

## 8. Common Mistakes with Dangling Pointers

- Using a pointer after delete has already run on it without checking whether it was set to nullptr first.
- Calling delete twice on the same pointer when setting it to nullptr after the first delete would have prevented the mistake entirely.
- Forgetting that copying a pointer creates a second reference to the same object that can independently go dangling.
- Leaving a deleted pointer inside a container without also clearing that specific slot to nullptr.

---

## 9. A Third Worked Example: A Dangling Pointer From a Container Resize

Module 19's std::vector can reallocate its entire internal storage when it grows which invalidates any raw pointer taken into its old storage beforehand. This is a subtler dangling pointer scenario worth knowing about ahead of time before that topic arrives.

```cpp
std::vector<int> numbers = {1, 2, 3};
int* firstPtr = &numbers[0];
numbers.push_back(4); // may reallocate internally
// firstPtr can now be dangling depending on whether reallocation happened
```

---

## 10. One Sentence Summary Worth Memorizing

A dangling pointer is any pointer still holding the address of memory that is no longer valid and the safest defense is nulling it out the instant that memory is released.

---

## 11. A Fourth Worked Example: A Dangling Reference From a Returned Local

References suffer from the exact same problem raw pointers do. Returning a reference to a local variable produces a dangling reference the instant the function returns and this is often even easier to misuse accidentally since a reference looks just like an ordinary variable at the call site.

```cpp
#include <iostream>
int& getDanglingReference() {
    int localValue = 10;
    return localValue; // dangling the instant this function returns
}

int main() {
    int& ref = getDanglingReference();
    std::cout << ref << std::endl; // undefined behavior
    return 0;
}
```

---

## 12. How Compilers Help Catch Some of These Bugs

> **Warnings are worth reading carefully**
>
> Many modern compilers can detect and warn about an obvious case of returning the address or reference of a local variable directly at compile time. The subtler cases such as the vector reallocation example or a dangling pointer stored inside a larger data structure usually still require careful manual review or a dedicated sanitizer tool to catch.

---

## 13. Common Mistakes with Dangling Pointers Revisited

- Returning a reference to a local variable which dangles just as surely as returning its address would.
- Holding a raw pointer into a vector's storage across a call that might cause the vector to reallocate.

---

## 14. A Fifth Worked Example: A Safe Pattern Using a Boolean Flag

Before smart pointers arrive later in this module a simple defensive pattern pairs a raw pointer with a boolean tracking whether it is still valid and checked before every single use which is exactly the kind of manual bookkeeping smart pointers automate away entirely.

```cpp
Car* carPtr = new Car();
bool isValid = true;

delete carPtr;
carPtr = nullptr;
isValid = false;

if (isValid) {
    carPtr->speed = 10; // never reached once isValid correctly tracks the deletion
}
```

---

## 15. Dangling Pointers and Undefined Behavior Recap

It is worth being explicit about what undefined behavior actually means here since the term shows up constantly throughout this module. The C++ standard makes no guarantee whatsoever about what happens when a dangling pointer is used. A program might crash immediately or print garbage or appear to work correctly or behave differently every single time it runs.

---

## 16. Where This Module Goes Next

The next three topics introduce unique_ptr shared_ptr and weak_ptr which are the modern tools that make both memory leaks and dangling pointers far less likely by tying an object's lifetime directly to the pointer that owns it.

---

## 17. A Quick Self Check

Before using any pointer that was obtained more than a few lines ago it is worth pausing to confirm the memory it points to genuinely still exists. That single habit prevents the overwhelming majority of dangling pointer bugs before they ever run.

---

## 18. One Sentence Summary Worth Memorizing

A dangling pointer is memory that outlived its own validity in the eyes of the program and the fix is always confirming a pointer still points somewhere real before trusting it.

---

## 19. Key Takeaways

- A **dangling pointer** holds an address that no longer refers to a valid object usually right after that memory was freed.
- Using a dangling pointer is undefined behavior that can appear to work fine during testing yet fail unpredictably later.
- Setting a pointer to nullptr right after delete turns a silent dangling pointer bug into an immediate obvious crash.
- Calling delete twice on the same pointer is a closely related bug that setting the pointer to nullptr also protects against.
- Two pointers referencing the same heap object can both go dangling at once when either one is used to delete that object.
- Smart pointers covered later in this module solve the multiple dangling pointer problem by tracking references automatically.
