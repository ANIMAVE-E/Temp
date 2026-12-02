# Move Semantics and Rvalue References

*C++ › Modern C++ Features*

Source: https://algorithmxlr8.io/languages/cpp/module-23-modern-c-features/cpp-move-semantics-and-rvalue-references

Copying a large std::vector or std::string means allocating new memory and copying every single element over even when the original is about to be thrown away right after. Move semantics gives C++ a way to instead transfer ownership of that memory directly. The allocation and the copy get skipped entirely.

This single feature is behind a large share of the performance improvements that arrived with C++11 and it touches nearly every class that manages a resource.

---

## 1. What This Topic Means By Moving

Moving an object means taking its internal resources such as a heap buffer and handing them to a new object instead of duplicating them. The source object is left behind in a valid but unspecified state that is usually empty. The destination ends up owning exactly what the source used to own.

---

## 2. lvalues And rvalues

Every expression in C++ is either an lvalue or an rvalue. An lvalue refers to something with a name and a stable location such as a variable. An rvalue is a temporary that has no name of its own such as the direct result of a function call or a literal.

```cpp
#include <iostream>
int main() {
    int x = 5;      // x is an lvalue
    int y = x + 1;  // x + 1 is an rvalue, it has no name and exists only briefly
    std::cout << x << " " << y << std::endl;
    return 0;
}
```

> **Why this distinction matters here**
>
> Move semantics only makes sense for rvalues. Something about to disappear anyway is exactly the kind of object whose internals are safe to steal instead of copy since nothing will notice it being left empty afterward.

---

## 3. Rvalue References

T&& is an rvalue reference. It is a reference type that can only bind to an rvalue and lets a function or constructor be written specifically to receive a temporary and take its resources rather than copy them.

```cpp
#include <iostream>
void describe(int& x) { std::cout << "lvalue reference overload" << std::endl; }
void describe(int&& x) { std::cout << "rvalue reference overload" << std::endl; }

int main() {
    int a = 5;
    describe(a);       // calls the lvalue overload
    describe(10);       // calls the rvalue overload
    describe(a + 1);    // calls the rvalue overload, a + 1 is a temporary
    return 0;
}
```

---

## 4. The Move Constructor

A move constructor takes an rvalue reference to another object of the same type and transfers its internals directly instead of copying them. It then leaves the source in an empty state so its destructor has nothing left to clean up twice.

```cpp
#include <iostream>
class Buffer {
public:
    Buffer(size_t n) : size(n), data(new int[n]) {}

    ~Buffer() { delete[] data; }

    Buffer(Buffer&& other) noexcept
        : size(other.size), data(other.data) {
        other.data = nullptr; // source no longer owns this memory
        other.size = 0;
    }

    size_t size;
    int* data;
};

Buffer makeBuffer() {
    return Buffer(1000); // returned as a temporary, moved rather than copied
}

int main() {
    Buffer b = makeBuffer();
    std::cout << b.size << std::endl;
    return 0;
}
```

![What happens during a move](images/cpp-move-semantics-and-rvalue-references/1789232197276-408020347.png)

*Ownership of internal resources transfers directly instead of being duplicated*

---

## 5. The Move Assignment Operator

Move assignment does the same transfer as the move constructor but for an object that already exists and needs its old resources released first before taking on the new ones.

```cpp
#include <iostream>
#include <utility>
class Buffer {
public:
    Buffer(size_t n) : size(n), data(new int[n]) {}
    ~Buffer() { delete[] data; }

    Buffer& operator=(Buffer&& other) noexcept {
        if (this != &other) {
            delete[] data; // release what this object already owned
            size = other.size;
            data = other.data;
            other.data = nullptr;
            other.size = 0;
        }
        return *this;
    }

    size_t size;
    int* data;
};

int main() {
    Buffer a(10);
    Buffer b(20);
    a = std::move(b); // move assignment runs here
    std::cout << a.size << std::endl; // 20
    return 0;
}
```

> **The self assignment check still matters**
>
> if (this != &other) protects against a = std::move(a) accidentally deleting data right before trying to read it from the very same object. This same guard already appeared for copy assignment in earlier modules and it applies here too.

---

## 6. std::move

std::move does not move anything by itself. It simply casts its argument to an rvalue reference which makes the compiler consider the move overloads instead of the copy overloads for whatever happens next.

```cpp
#include <iostream>
#include <string>
#include <utility>
int main() {
    std::string a = "hello";
    std::string b = std::move(a); // a is cast to an rvalue, move constructor runs
    std::cout << "b: " << b << std::endl;
    std::cout << "a is now: \"" << a << "\"" << std::endl; // likely empty, but unspecified
    return 0;
}
```

> **std::move is just a cast**
>
> The actual name is a common source of confusion. All std::move does is tell the compiler to treat its argument as movable. Whether a move actually happens at all still depends on the receiving type having a move constructor or move assignment operator to call.

---

## 7. A Moved From Object Is Still Valid

After a move the source object is guaranteed to be in a valid state even though its exact contents are unspecified by the standard. It can still be destroyed safely and it can still be assigned a new value. It just should not be read from until something has been put back into it.

```cpp
#include <iostream>
#include <vector>
#include <utility>
int main() {
    std::vector<int> a = {1, 2, 3};
    std::vector<int> b = std::move(a);

    // a's contents are unspecified now, do not read from it
    a = {4, 5, 6}; // fine, assigning a fresh value is always safe
    std::cout << a.size() << " " << b.size() << std::endl;
    return 0;
}
```

---

## 8. Why The Compiler Does Not Move Automatically For A Named Variable

A named local variable is an lvalue even on the very last line before it goes out of scope. Passing it to a function or returning it does not automatically trigger a move just because it happens to be unused afterward. std::move is what tells the compiler this particular lvalue is safe to treat as movable.

```cpp
#include <vector>
#include <utility>
std::vector<int> process(std::vector<int> data) {
    // ... some work with data ...
    return data; // this is fine, the compiler usually moves or elides here automatically
}

void useUpBuffer(std::vector<int> v) { /* takes ownership */ }

int main() {
    std::vector<int> numbers = {1, 2, 3};
    useUpBuffer(numbers);            // copies, numbers is a named lvalue
    useUpBuffer(std::move(numbers)); // moves, explicitly requested
    return 0;
}
```

---

## 9. Return Value Optimization

Returning a local object by value often does not involve a move at all. The compiler is permitted and in many common cases required since C++17 to construct the returned object directly in the caller's memory. Both the copy and the move get skipped entirely.

```cpp
#include <iostream>
#include <vector>
std::vector<int> makeNumbers() {
    std::vector<int> result = {1, 2, 3};
    return result; // often constructed directly at the call site, no move needed
}

int main() {
    std::vector<int> numbers = makeNumbers();
    std::cout << numbers.size() << std::endl;
    return 0;
}
```

> **Move semantics is the fallback not the main mechanism here**
>
> Copy elision beats even a move since it skips constructing the temporary at all. Move semantics exists for the many cases elision cannot apply such as returning one of several different local variables depending on a condition.

---

## 10. The Rule Of Five

A class that manages a resource and needs a custom destructor almost always needs to declare all five special members together rather than only some of them: the destructor and copy constructor and copy assignment operator and move constructor and move assignment operator.

| Member | Job |
|---|---|
| Destructor | Releases the resource |
| Copy constructor | Creates an independent duplicate |
| Copy assignment operator | Replaces this object's resource with an independent duplicate of another's |
| Move constructor | Steals another object's resource directly |
| Move assignment operator | Replaces this object's resource by stealing another's |

> **Declaring one can silently disable another**
>
> Writing a custom destructor or copy constructor suppresses the compiler generated move constructor and move assignment operator entirely. Everything silently falls back to copying everywhere a move would have been possible. Declare all five explicitly once any one of them is needed.

---

## 11. The Rule Of Zero As The Preferred Alternative

A class built entirely from members that already manage their own resources such as std::string and std::vector and std::unique_ptr needs none of the five special members written by hand at all. This was already covered under RAII earlier in this course and move semantics is exactly why it works so well since every member already knows how to move itself correctly.

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <utility>
class Report {
public:
    Report(std::string t, std::vector<int> d) : title(std::move(t)), data(std::move(d)) {}
    // no destructor, no copy or move members written by hand, none needed
    std::string title;
    std::vector<int> data;
};

int main() {
    Report r(std::string("Sales"), std::vector<int>{10, 20, 30});
    Report moved = std::move(r); // compiler generated move constructor moves each member correctly
    std::cout << moved.title << std::endl;
    return 0;
}
```

---

## 12. Moving Into A Container

Passing std::move into a container's insertion function avoids copying the element on the way in whenever the source is no longer needed afterward.

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <utility>
int main() {
    std::vector<std::string> names;
    std::string name = "Asha Verma";

    names.push_back(std::move(name)); // moved in, no copy of the string's characters
    std::cout << names[0] << std::endl;
    std::cout << "name is now: \"" << name << "\"" << std::endl;
    return 0;
}
```

> **emplace_back goes one step further**
>
> push_back with std::move still constructs the string separately before moving it in. emplace_back can construct the element directly inside the container's storage with no separate object and no move at all. This is covered in the STL modules earlier in this course.

---

## 13. Perfect Forwarding In Brief

Template code that needs to pass its argument along to another function without losing whether it was an lvalue or an rvalue uses std::forward together with a special kind of parameter called a forwarding reference. This keeps generic wrapper functions from accidentally always copying.

```cpp
#include <iostream>
#include <string>
void innerFunction(const std::string& s) { std::cout << "lvalue path: " << s << std::endl; }
void innerFunction(std::string&& s) { std::cout << "rvalue path: " << s << std::endl; }

template<typename T>
void wrapper(T&& arg) {
    innerFunction(std::forward<T>(arg)); // preserves whether arg was an lvalue or rvalue
}

int main() {
    std::string name = "Asha";
    wrapper(name);            // takes the lvalue path
    wrapper(std::string("Ravi")); // takes the rvalue path
    return 0;
}
```

> **T&& here is not always an rvalue reference**
>
> Inside a template T&& on a deduced parameter is a forwarding reference rather than a plain rvalue reference. It can bind to either an lvalue or an rvalue and std::forward is what routes it correctly onward. This is a large enough topic on its own that it deserves deeper coverage in a dedicated templates module since this section only introduces the idea.

---

## 14. Swap And Move Go Together

A well written swap function moves rather than copies each piece being exchanged. This is exactly why swap functions were required to be noexcept back in the RAII and exception safety topic since a move only ever transfers ownership and can be made to never fail.

```cpp
#include <iostream>
#include <utility>
class Wallet {
public:
    Wallet(double b) : balance(b) {}

    friend void swap(Wallet& a, Wallet& b) noexcept {
        double temp = std::move(a.balance);
        a.balance = std::move(b.balance);
        b.balance = temp;
    }

    double balance;
};

int main() {
    Wallet a(100.0);
    Wallet b(50.0);
    swap(a, b);
    std::cout << a.balance << " " << b.balance << std::endl;
    return 0;
}
```

---

## 15. Common Mistakes

- Using a variable after moving from it as if it still holds its original value
- Writing std::move(x) and assuming that alone performs the move when the actual move depends on the receiving type having move members
- Declaring a custom destructor without also declaring move members and silently losing move optimization everywhere
- Marking a move constructor without noexcept and being surprised that std::vector falls back to copying during reallocation
- Calling std::move on a const object which silently falls back to a copy since a const object cannot be moved from
- Moving from a variable that is still needed later in the same function

---

## 16. Moving From A const Object Does Not Move

std::move on a const object produces a const rvalue reference which cannot bind to a move constructor's non const rvalue reference parameter. The compiler falls back to the copy constructor instead with no error or warning at all.

```cpp
#include <iostream>
#include <string>
#include <utility>
std::string makeConstString() {
    const std::string s = "hello";
    return std::move(s); // silently copies, s is const so it cannot actually be moved from
}

int main() {
    std::string result = makeConstString();
    std::cout << result << std::endl;
    return 0;
}
```

> **A subtle performance trap**
>
> This compiles cleanly and behaves correctly. It is simply slower than intended. Keeping a variable non const specifically because it will be moved from later is a deliberate tradeoff worth making when the move actually matters.

---

## 17. A Realistic Worked Example

A simple owning wrapper around a large array shows every piece from this topic working together: an explicit move constructor and move assignment operator plus a deleted copy to force move only usage plus std::move used at the call site.

```cpp
#include <iostream>
class LargeBuffer {
public:
    explicit LargeBuffer(size_t n) : size(n), data(new double[n]) {
        std::cout << "Allocated " << n << " doubles" << std::endl;
    }

    ~LargeBuffer() { delete[] data; }

    LargeBuffer(LargeBuffer&& other) noexcept : size(other.size), data(other.data) {
        other.data = nullptr;
        other.size = 0;
        std::cout << "Moved, no allocation happened" << std::endl;
    }

    LargeBuffer& operator=(LargeBuffer&& other) noexcept {
        if (this != &other) {
            delete[] data;
            size = other.size;
            data = other.data;
            other.data = nullptr;
            other.size = 0;
        }
        return *this;
    }

    LargeBuffer(const LargeBuffer&) = delete;
    LargeBuffer& operator=(const LargeBuffer&) = delete;

    size_t size;
    double* data;
};

LargeBuffer createBuffer() {
    return LargeBuffer(1000000);
}

int main() {
    LargeBuffer buffer = createBuffer();
    std::cout << "Final size: " << buffer.size << std::endl;
    return 0;
}
```

Deleting the copy constructor and copy assignment operator makes LargeBuffer move only. Any code that tries to copy it fails to compile instead of silently paying for an expensive duplication of a potentially enormous array.

---

## 18. Checking Move Support At Compile Time

std::is_move_constructible and std::is_nothrow_move_constructible from the type traits header can confirm at compile time whether a type supports moving at all and whether that move is safe enough for container optimizations to use.

```cpp
#include <iostream>
#include <type_traits>

class Movable {
public:
    Movable(Movable&&) noexcept = default;
};

class CopyOnly {
public:
    CopyOnly(const CopyOnly&) = default;
    CopyOnly(CopyOnly&&) = delete;
};

int main() {
    std::cout << std::boolalpha;
    std::cout << std::is_move_constructible<Movable>::value << std::endl;   // true
    std::cout << std::is_move_constructible<CopyOnly>::value << std::endl;  // false
    return 0;
}
```

> **Useful inside static_assert**
>
> A generic container or wrapper class can use these traits in a static_assert to fail the build early with a clear message rather than letting a confusing error surface much later from deep inside library code.

This kind of compile time check tends to matter most in library style code meant to be reused broadly across a codebase rather than in ordinary application logic.

> **Everyday code rarely needs these traits directly**
>
> Most application level classes never call std::is_move_constructible by name at all. Knowing it exists matters more for reading generic library code than for writing typical day to day classes.

Move semantics underpins several of the other modern features covered next in this module including how lambda captures and structured bindings behave under the hood.

---

## 19. Key Takeaways

- Moving transfers ownership of a resource directly instead of duplicating it
- An rvalue is a temporary with no name and rvalue references bind specifically to those temporaries
- std::move is just a cast to an rvalue reference and it does not perform a move by itself
- A moved from object stays valid to destroy or reassign but its exact contents are unspecified
- A named variable is always an lvalue even on its last use so it needs std::move to be treated as movable
- Return value optimization often skips both the copy and the move entirely when returning a local object
- The rule of five means declaring the destructor and both copy members and both move members together once any of them is needed
- The rule of zero avoids all five by building a class entirely from members that already manage themselves
- A move constructor should be marked noexcept whenever genuinely possible to unlock faster container behavior
- std::move on a const object silently falls back to a copy since a const object cannot be moved from
- std::forward inside a template preserves whether an argument was originally an lvalue or an rvalue
- std::is_move_constructible and related type traits can check move support at compile time
