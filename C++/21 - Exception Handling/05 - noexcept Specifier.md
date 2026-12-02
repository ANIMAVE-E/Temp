# noexcept Specifier

*C++ › Exception Handling*

Source: https://algorithmxlr8.io/languages/cpp/module-21-exception-handling/cpp-noexcept-specifier

Every function in C++ either promises never to let an exception escape it or makes no such promise. noexcept is how that promise gets written directly into a function's signature so both the compiler and any code calling it can rely on it.

This is a stronger statement than simply not throwing anywhere in a function's own body. It is a guarantee about everything the function calls too.

---

## 1. What This Topic Means By noexcept

noexcept is a specifier placed after a function's parameter list that tells the compiler this function is not allowed to let an exception propagate out of it. It replaces the older and now removed throw() exception specification syntax from before C++11.

---

## 2. Basic Syntax

The plain keyword with no parentheses means the same thing as noexcept(true).

```cpp
#include <iostream>
#include <stdexcept>
void alwaysSafe() noexcept {
    // this function promises never to throw
}

void mightThrow() {
    // no promise made either way, this is the default for an ordinary function
    throw std::runtime_error("something happened");
}

int main() {
    alwaysSafe();
    try {
        mightThrow();
    } catch (const std::exception& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 3. What Happens If A noexcept Function Throws Anyway

If an exception does try to leave a function marked noexcept the program calls std::terminate right at that point. There is no search up the call stack for a matching catch block first. This is a hard stop rather than a normal exception being caught somewhere unexpected.

```cpp
#include <iostream>
#include <stdexcept>
void promisesTooMuch() noexcept {
    throw std::runtime_error("broke the promise");
}

int main() {
    try {
        promisesTooMuch(); // std::terminate runs before this catch ever gets a chance
    } catch (const std::exception& e) {
        std::cout << "This line never runs" << std::endl;
    }
    return 0;
}
```

> **The compiler does not stop this at compile time**
>
> Marking a function noexcept and then writing code inside it that can throw is not a compile error. The mismatch only shows up if that code path actually runs. At that point the program ends immediately through std::terminate.

![What happens when an exception tries to leave a noexcept function](images/cpp-noexcept-specifier/1789195284179-26595216.png)

*std::terminate runs immediately with no search for a catch block*

---

## 4. Destructors Are noexcept By Default

Every destructor in C++11 and later is treated as noexcept automatically unless it is explicitly declared otherwise. This lines up with the rule from the RAII topic that a destructor should never let an exception escape.

```cpp
class Widget {
public:
    ~Widget() {
        // implicitly noexcept, throwing here would call std::terminate
    }
};

int main() {
    Widget w;
    return 0;
}
```

---

## 5. The noexcept Operator

noexcept also exists as a compile time operator with a different job than the specifier. Written as noexcept(expression) it checks whether that expression is known not to throw and produces a plain bool without ever actually evaluating the expression.

```cpp
#include <iostream>
void safeFunc() noexcept {}
void riskyFunc() {}

int main() {
    std::cout << std::boolalpha;
    std::cout << noexcept(safeFunc()) << std::endl;  // true
    std::cout << noexcept(riskyFunc()) << std::endl; // false
    return 0;
}
```

> **Same word two different jobs**
>
> noexcept after a function's parameter list is the specifier that makes a promise. noexcept(expression) used as an operator is a query that checks whether a promise already exists somewhere. Reading which form appears in context tells you which job it is doing.

---

## 6. Conditional noexcept For Generic Code

Template code often cannot know in advance whether the type it is working with has throwing or non throwing operations. Combining the specifier and the operator lets a template function's own noexcept status depend on the type it was instantiated with.

```cpp
#include <iostream>
#include <utility>
template<typename T>
void genericSwap(T& a, T& b) noexcept(noexcept(std::swap(a, b))) {
    std::swap(a, b);
}

int main() {
    int x = 1, y = 2;
    genericSwap(x, y); // noexcept(std::swap(int&, int&)) is true, so this is noexcept
    std::cout << x << " " << y << std::endl;
    return 0;
}
```

genericSwap inherits its own noexcept status directly from whatever std::swap does for the specific type T it was called with. If T's swap can throw genericSwap honestly reports that it can throw too instead of making a false promise.

---

## 7. Why Move Constructors Need noexcept

std::vector has to decide during reallocation whether to move existing elements into the new buffer or copy them. Moving is faster but if a move constructor throws partway through then elements already moved and elements not yet moved would be left in an inconsistent state with no way back to the original buffer. Copying instead guarantees the strong exception safety guarantee since the original buffer is left untouched until every copy succeeds.

```cpp
#include <iostream>
#include <type_traits>

class SafeToMove {
public:
    SafeToMove(SafeToMove&& other) noexcept { /* ... */ }
};

class RiskyToMove {
public:
    RiskyToMove(RiskyToMove&& other) { /* no noexcept, might throw */ }
};

int main() {
    std::cout << std::boolalpha;
    std::cout << std::is_nothrow_move_constructible<SafeToMove>::value << std::endl;  // true
    std::cout << std::is_nothrow_move_constructible<RiskyToMove>::value << std::endl; // false
    return 0;
}
```

> **The practical effect**
>
> std::vector only uses SafeToMove's move constructor during reallocation. For RiskyToMove it silently falls back to copying every element instead even though a move constructor exists. That happens purely because that move constructor did not promise noexcept.

---

## 8. std::move_if_noexcept

This standard library helper picks between moving and copying automatically using exactly the same reasoning std::vector applies internally. It returns an rvalue reference if the type's move constructor is noexcept and a plain lvalue reference otherwise which forces a copy.

```cpp
#include <iostream>
#include <string>
template<typename T>
T moveOrCopy(T value) {
    T result = std::move_if_noexcept(value);
    return result;
}

int main() {
    std::string s = "hello";
    std::string result = moveOrCopy(s);
    std::cout << result << std::endl;
    return 0;
}
```

---

## 9. noexcept And Virtual Functions

Since C++17 noexcept is officially part of a function's type rather than just documentation. This means an override can add noexcept compared to the function it overrides but it cannot remove a noexcept promise the base class already made.

```cpp
class Base {
public:
    virtual void process() noexcept {}
    virtual ~Base() = default;
};

class Derived : public Base {
public:
    void process() noexcept override {} // fine, keeps the same promise
};

int main() {
    Derived d;
    Base& ref = d;
    ref.process();
    return 0;
}
```

> **The reverse would not compile**
>
> A Derived class trying to override process() without noexcept when Base declared it noexcept fails to compile since C++17. The override would be weakening a promise callers of Base are relying on.

---

## 10. noexcept On Function Pointers

A noexcept function pointer type and a non noexcept function pointer type are considered different types since C++17. A noexcept function can be assigned to either kind of pointer but a non noexcept function can only be assigned to the non noexcept pointer type.

```cpp
void safeOp() noexcept {}
void riskyOp() {}

int main() {
    void (*p1)() noexcept = safeOp; // fine
    void (*p2)() = safeOp;          // also fine, a noexcept function fits a less strict pointer
    void (*p3)() = riskyOp;         // fine
    // void (*p4)() noexcept = riskyOp; // would not compile, riskyOp does not keep the promise
    return 0;
}
```

---

## 11. The Old throw() Syntax

Before C++11 a function could list the exact exception types it was allowed to throw using a syntax like void f() throw(std::runtime_error). That entire mechanism called a dynamic exception specification was deprecated in C++11 and removed completely from the language in C++17.

| Old Syntax | Meaning | Modern Replacement |
|---|---|---|
| throw() | Promises not to throw anything | noexcept |
| throw(SomeType) | Promises to only throw SomeType | No direct replacement, this level of detail was rarely enforced correctly anyway |
| No specification at all | Might throw anything | Still the default today, simply omit noexcept |

> **Why the detailed version disappeared**
>
> Listing every exact exception type a function could throw was difficult to keep accurate as code changed and violating it also called std::terminate which made it nearly as strict as noexcept while being much more work to maintain correctly.

---

## 12. noexcept Does Not Automatically Make Code Faster

A common misconception is that marking a function noexcept makes the compiler generate faster machine code for that function's own body. Modern C++ exception handling already imposes close to zero cost on the path where nothing is thrown whether or not noexcept is present. The real performance benefit shown earlier comes from library code such as std::vector choosing a cheaper move over a copy specifically because a type made an honest noexcept promise.

> **Think of it as an API contract first**
>
> The most valuable reason to add noexcept is telling callers and library code what a function guarantees. Any performance benefit follows indirectly from other code being able to trust that guarantee rather than from the noexcept keyword itself compiling into faster instructions.

---

## 13. A Realistic Worked Example

A small fixed size buffer type shows every piece from this topic working together. Its move operations are noexcept which lets it participate correctly in a std::vector while its ordinary methods make no such promise since they genuinely can fail.

```cpp
#include <iostream>
#include <vector>
#include <stdexcept>
class FixedBuffer {
public:
    explicit FixedBuffer(size_t n) : size(n), data(new int[n]) {}

    ~FixedBuffer() { delete[] data; }

    FixedBuffer(FixedBuffer&& other) noexcept
        : size(other.size), data(other.data) {
        other.data = nullptr;
        other.size = 0;
    }

    FixedBuffer& operator=(FixedBuffer&& other) noexcept {
        if (this != &other) {
            delete[] data;
            size = other.size;
            data = other.data;
            other.data = nullptr;
            other.size = 0;
        }
        return *this;
    }

    void set(size_t index, int value) { // not noexcept, this can throw
        if (index >= size) throw std::out_of_range("index out of range");
        data[index] = value;
    }

    FixedBuffer(const FixedBuffer&) = delete;
    FixedBuffer& operator=(const FixedBuffer&) = delete;

    size_t size;
    int* data;
};

int main() {
    std::vector<FixedBuffer> buffers;
    buffers.reserve(1);
    buffers.emplace_back(4);
    buffers.emplace_back(8); // reallocation moves the first buffer safely, no throw possible
    buffers[0].set(0, 42);
    std::cout << buffers[0].data[0] << std::endl;
    return 0;
}
```

set() is exactly the kind of function that should not be noexcept since it genuinely needs to report an invalid index by throwing. The move constructor and move assignment operator are the opposite case where the operation is simple enough to guarantee it never fails which is exactly what unlocks safe use inside a std::vector.

---

## 14. A Second Worked Example Combining noexcept With Copy And Swap

The copy and swap idiom from the RAII topic depends on its swap function being noexcept to deliver the strong exception safety guarantee. Without that promise the final step of the assignment operator could itself throw which would defeat the entire point of the pattern.

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <utility>
class Playlist {
public:
    Playlist(std::vector<std::string> initial) : songs(std::move(initial)) {}

    Playlist& operator=(Playlist other) {
        swap(*this, other);
        return *this;
    }

    friend void swap(Playlist& a, Playlist& b) noexcept {
        std::swap(a.songs, b.songs); // std::swap on a vector is itself noexcept
    }

    std::vector<std::string> songs;
};

int main() {
    Playlist a({"Song A", "Song B"});
    Playlist b({"Song C"});
    a = b;
    std::cout << a.songs.size() << std::endl;
    return 0;
}
```

> **Why swap needing noexcept matters here**
>
> If swap could throw the assignment operator could fail after already committing to the swap partway through leaving *this in a mixed state. Marking swap noexcept is what makes the entire copy and swap idiom trustworthy.

---

## 15. A Worked Example Showing The Reallocation Difference

Watching std::vector's actual behavior with a noexcept move constructor versus one without it makes the earlier explanation concrete rather than theoretical.

```cpp
#include <iostream>
#include <vector>
struct LoudMove {
    int id;
    LoudMove(int i) : id(i) {}
    LoudMove(LoudMove&& other) noexcept : id(other.id) {
        std::cout << "Moved " << id << std::endl;
    }
    LoudMove(const LoudMove& other) : id(other.id) {
        std::cout << "Copied " << id << std::endl;
    }
};

int main() {
    std::vector<LoudMove> items;
    items.reserve(1);
    items.emplace_back(1);
    items.emplace_back(2); // triggers reallocation, existing element gets moved not copied
    return 0;
}
```

Because LoudMove's move constructor is marked noexcept the console output shows Moved rather than Copied when the vector outgrows its initial capacity and has to relocate its existing elements into a larger buffer.

---

## 16. Checking A Whole Class At Once

The type traits header offers several is_nothrow variants beyond just the move constructor check shown earlier. These are especially useful inside static_assert statements to catch a broken promise at compile time instead of discovering it during a code review.

```cpp
#include <iostream>
#include <type_traits>

class MustBeFast {
public:
    MustBeFast(MustBeFast&&) noexcept = default;
};

static_assert(std::is_nothrow_move_constructible<MustBeFast>::value,
              "MustBeFast must have a noexcept move constructor");

int main() {
    std::cout << "Compiled successfully" << std::endl;
    return 0;
}
```

> **Catching regressions early**
>
> If a future change to MustBeFast accidentally adds a member whose move constructor can throw this static_assert fails the build immediately instead of silently causing std::vector to start copying instead of moving.

---

## 17. Common Mistakes

- Marking a function noexcept without checking that everything it calls also cannot throw
- Assuming noexcept prevents a program from compiling code that could throw when it only affects runtime behavior
- Leaving a move constructor without noexcept and being surprised that std::vector falls back to copying during reallocation
- Confusing the noexcept specifier that makes a promise with the noexcept operator that checks one
- Trying to widen a noexcept promise made by a base class virtual function in an override which does not compile since C++17
- Wrapping an entire large function in noexcept just to silence a warning without verifying every code path inside it truly cannot throw

---

## 18. When To Reach For noexcept

Destructors get it automatically. Move constructors and move assignment operators should almost always be marked noexcept whenever the operations inside them genuinely cannot throw since that unlocks faster behavior in the standard containers. Swap functions should be noexcept for the same reason. Beyond those specific cases add it deliberately rather than everywhere since a false promise is worse than no promise at all.

| Function Kind | Should It Be noexcept |
|---|---|
| Destructor | Yes, this is the default and should stay that way |
| Move constructor and move assignment | Yes whenever genuinely possible, this is the single most valuable place to add it |
| swap function | Yes, swap should essentially never throw |
| A function doing file or network I/O | Usually no, these operations can fail for reasons outside the function's control |
| An ordinary getter that only returns a stored value | Often yes since it truly cannot throw |

---

## 19. noexcept On Lambdas

A lambda expression can carry its own noexcept specifier immediately after its parameter list just like an ordinary function.

```cpp
#include <iostream>
int main() {
    auto add = [](int a, int b) noexcept { return a + b; };
    std::cout << add(2, 3) << std::endl;
    std::cout << std::boolalpha << noexcept(add(2, 3)) << std::endl; // true
    return 0;
}
```

---

## 20. Key Takeaways

- noexcept as a specifier makes a promise that a function will never let an exception escape it
- Breaking that promise at runtime calls std::terminate immediately with no search for a catch block
- The compiler does not reject code inside a noexcept function that could theoretically throw
- Destructors are noexcept by default since C++11
- noexcept as an operator checks at compile time whether an expression is known not to throw
- Conditional noexcept lets template code report an honest promise based on the type it was instantiated with
- std::vector only moves elements during reallocation when the move constructor is marked noexcept and otherwise it copies
- std::move_if_noexcept automates that same choice for generic code
- Since C++17 noexcept is part of a function's type and overrides cannot weaken a base class's noexcept promise
- Mark move constructors and move assignment operators and swap functions noexcept whenever they genuinely qualify
