# const Correctness

*C++ › Advanced Topics*

Source: https://algorithmxlr8.io/languages/cpp/module-25-advanced-topics/cpp-const-correctness

A function signature that takes a plain reference tells a caller almost nothing about whether that function intends to change the object passed in. Marking a parameter const turns that uncertainty into a compiler enforced promise. It gets checked automatically every single time the code compiles rather than relying on a comment or careful reading.

const correctness means applying that promise consistently everywhere it genuinely applies: on variables and parameters and member functions alike. The type system itself then documents which parts of a program can and cannot modify a given piece of data.

---

## 1. What This Topic Means By const Correctness

A codebase is const correct when everything that should not modify an object is actually marked const and nothing that is marked const ever needs to modify anything. Getting this right lets the compiler catch an entire category of accidental mutation bugs before the program ever runs.

---

## 2. const Variables As A Quick Recap

```cpp
#include <iostream>
int main() {
    const int maxAttempts = 3;
    // maxAttempts = 4; // would not compile, maxAttempts is const

    std::cout << maxAttempts << std::endl;
    return 0;
}
```

---

## 3. Top Level Const Versus Low Level Const With Pointers

A pointer has two separate things that can independently be const: the pointer itself and the thing it points to. Reading the declaration from right to left is the reliable way to tell which one const is actually attached to in a given declaration.

```cpp
int main() {
    int value = 10;
    int other = 20;

    const int* p1 = &value;  // pointer to a const int, p1 itself can be reassigned
    p1 = &other;             // fine
    // *p1 = 30;             // would not compile, cannot modify through p1

    int* const p2 = &value;  // a const pointer to a plain int
    *p2 = 30;                 // fine, allowed to modify the int
    // p2 = &other;          // would not compile, p2 itself cannot be reassigned

    const int* const p3 = &value; // both are const
    // *p3 = 40; // would not compile
    // p3 = &other; // would not compile

    return 0;
}
```

> **The reading trick that always works**
>
> Read the declaration starting from the variable name and moving outward. int* const p2 reads as p2 is a const pointer to an int. const int* p1 reads as p1 is a pointer to a const int. This mechanical trick removes any ambiguity no matter how the const and asterisks get arranged.

![How a const parameter gets enforced](images/cpp-const-correctness/1789236333029-408962081.png)

*The compiler rejects any attempt to modify a const parameter and catches the mistake before the program ever runs*

---

## 4. const References As The Default Parameter Choice

Passing a non trivial type like std::string or std::vector by value copies the entire object for no reason if the function only needs to read it. const T& avoids that copy while the const half of the promise guarantees the function cannot accidentally modify the caller's actual object.

```cpp
#include <iostream>
#include <string>
void printName(const std::string& name) { // no copy, cannot modify name
    std::cout << name << std::endl;
}

int main() {
    std::string person = "Asha";
    printName(person);
    return 0;
}
```

> **Why this is the default rather than the exception**
>
> const T& is the standard starting point for any parameter of a type larger than a couple of machine words that the function does not need to modify or take ownership of. Plain T by value stays appropriate for small cheap to copy types like int or for cases where a genuine independent copy is actually needed.

---

## 5. const Member Functions

A member function marked const promises not to modify the object it is called on. This matters beyond just documentation since a const object or a const reference to an object can only call member functions that are themselves marked const.

```cpp
#include <iostream>
class Account {
public:
    Account(double b) : balance(b) {}

    double getBalance() const { // promises not to modify the Account
        return balance;
    }

    void deposit(double amount) { // not const, genuinely modifies balance
        balance += amount;
    }

private:
    double balance;
};

void printBalance(const Account& acc) {
    std::cout << acc.getBalance() << std::endl; // fine, getBalance is const
    // acc.deposit(100); // would not compile, deposit is not const
}

int main() {
    Account acc(500.0);
    printBalance(acc);
    return 0;
}
```

> **A const object without const member functions is nearly unusable**
>
> Without getBalance marked const printBalance above could not call it at all since acc arrives as a const reference. Forgetting const on a read only member function is one of the most common const correctness mistakes and it shows up immediately as a compile error the moment someone tries to call it through a const reference.

---

## 6. Overloading On Constness

A class can provide two versions of the same member function: one const and one not. The compiler then automatically picks whichever one matches the constness of the object it is called through. This is exactly how operator[] on standard containers works.

```cpp
#include <iostream>
#include <vector>
class Buffer {
public:
    Buffer(size_t n) : data(n, 0) {}

    int& operator[](size_t i) { // non const version, allows modification
        return data[i];
    }

    const int& operator[](size_t i) const { // const version, read only
        return data[i];
    }

    std::vector<int> data;
};

void modify(Buffer& b) {
    b[0] = 42; // calls the non const overload
}

void inspect(const Buffer& b) {
    std::cout << b[0] << std::endl; // calls the const overload
}

int main() {
    Buffer buf(5);
    modify(buf);
    inspect(buf);
    return 0;
}
```

> **The compiler chooses automatically based on the object's own constness**
>
> Calling operator[] through a plain Buffer& selects the non const overload and allows modification. Calling it through a const Buffer& selects the const overload and returns a reference that cannot be used to modify the underlying data. Both overloads share the same name and parameters and differ only in constness.

---

## 7. mutable For Genuine Exceptions

mutable already appeared under mutex handling earlier in this course where it let a const member function still modify a specific member such as a mutex used purely for internal locking. The same idea applies to caching a computed value inside an otherwise logically read only function.

```cpp
#include <iostream>
class ExpensiveCalculator {
public:
    int compute() const {
        if (!cached) {
            cachedValue = slowComputation();
            cached = true;
        }
        return cachedValue;
    }

private:
    int slowComputation() const { return 42; }
    mutable bool cached = false;
    mutable int cachedValue = 0;
};

int main() {
    ExpensiveCalculator calc;
    std::cout << calc.compute() << std::endl; // computes and caches
    std::cout << calc.compute() << std::endl; // returns the cached value
    return 0;
}
```

> **Logical constness versus bitwise constness**
>
> From the outside compute() genuinely behaves as read only since calling it repeatedly always returns the same answer and never changes anything a caller can observe. Internally it does modify cachedValue and cached which is exactly the gap mutable exists to bridge between the object's true bitwise state and its externally observable logical state.

---

## 8. Returning A Reference Correctly

A const member function that returns a reference to internal data must return a const reference. Otherwise it would hand out a way to modify the object's internals despite promising not to modify anything itself.

```cpp
#include <iostream>
#include <string>
#include <utility>
class Wallet {
public:
    Wallet(std::string owner) : ownerName(std::move(owner)) {}

    const std::string& getOwner() const { // const reference out, matches the const promise
        return ownerName;
    }

private:
    std::string ownerName;
};

int main() {
    Wallet w("Asha");
    const std::string& name = w.getOwner();
    // name += "!"; // would not compile, name is a const reference
    std::cout << name << std::endl;
    return 0;
}
```

> **A common way const correctness accidentally breaks**
>
> If getOwner() above returned a plain std::string& instead calling code could modify ownerName through that reference even though getOwner() itself never touches it. That quietly defeats the entire point of marking the Wallet object const in the first place.

---

## 9. const_cast And Why It Is Rarely The Right Answer

const_cast strips const away from a reference or pointer and lets code modify something that was declared const. It exists mainly for narrow legacy interop situations and reaching for it to work around a const correctness error usually signals the actual design needs fixing instead.

```cpp
void legacyApi(char* buffer) { /* some old C style API that does not modify buffer */ }

int main() {
    const char* text = "hello";
    legacyApi(const_cast<char*>(text)); // only acceptable if legacyApi truly never modifies buffer
    return 0;
}
```

> **Using it on a genuinely const object is undefined behavior**
>
> const_cast can remove the const qualifier from the type system's point of view. If the underlying object was actually declared const modifying it through the cast pointer is undefined behavior regardless of what the compiler allowed to compile. It only offers a real guarantee when the object was not actually const to begin with such as a non const object being passed through a poorly typed legacy function.

---

## 10. const And Overload Resolution

When both a const and non const overload exist the compiler picks based purely on the constness of the object the call happens through rather than on how the result gets used afterward. This can occasionally produce a surprising choice if code is not paying attention to which reference type it actually holds.

```cpp
#include <iostream>
#include <string>
class Logger {
public:
    void log(const std::string& msg) const {
        std::cout << "const version: " << msg << std::endl;
    }
    void log(const std::string& msg) {
        std::cout << "non const version: " << msg << std::endl;
    }
};

int main() {
    Logger a;
    const Logger b;

    a.log("hello"); // non const version, a is not const
    b.log("hello"); // const version, b is const
    return 0;
}
```

---

## 11. Const Correctness Across A Chain Of Calls

A const member function can only call other const member functions on the same object. If it tries to call a non const one the compiler rejects it. This forces const correctness to propagate consistently through an entire call chain rather than being an isolated per function decision.

```cpp
#include <iostream>
class Engine {
public:
    void start() { running = true; } // not const, changes state
    bool isRunning() const { return running; } // const, only reads

private:
    bool running = false;
};

class Car {
public:
    bool checkStatus() const {
        return engine.isRunning(); // fine, isRunning is const
        // engine.start(); // would not compile inside a const function
    }

private:
    Engine engine;
};

int main() {
    Car car;
    std::cout << car.checkStatus() << std::endl;
    return 0;
}
```

> **This is the compiler doing exactly its job**
>
> checkStatus() promises not to modify Car including everything Car owns. Trying to call engine.start() from inside it would let a supposedly read only function change engine's state. That is precisely the violation const correctness exists to prevent.

---

## 12. Common Mistakes

- Forgetting const on a member function that only reads the object's state
- Passing a non trivial type by value instead of by const reference when the function only needs to read it
- Returning a non const reference to internal data from a const member function
- Reaching for const_cast to silence a compile error instead of fixing the actual design issue
- Confusing a const pointer with a pointer to const data or forgetting which one a given declaration actually means
- Overusing mutable for members that genuinely represent the object's real logical state rather than internal caching

---

## 13. A Realistic Worked Example

A small read only view class shows const correctness applied consistently across an entire interface. Every member function that only reads data is marked const and every returned reference respects that promise.

```cpp
#include <iostream>
class Rectangle {
public:
    Rectangle(double w, double h) : width(w), height(h) {}

    double getWidth() const { return width; }
    double getHeight() const { return height; }
    double area() const { return width * height; }

    void resize(double newWidth, double newHeight) { // genuinely modifies, not const
        width = newWidth;
        height = newHeight;
    }

private:
    double width;
    double height;
};

void describe(const Rectangle& r) {
    std::cout << "Area: " << r.area() << std::endl; // fine, area is const
    // r.resize(10, 20); // would not compile, resize is not const
}

int main() {
    Rectangle rect(4.0, 5.0);
    describe(rect);
    return 0;
}
```

Every function that only reads Rectangle's state is marked const. That is exactly what lets describe() accept its parameter as a const reference and still call getWidth or getHeight or area freely while resize stays correctly off limits.

---

## 14. const With Function Return Values

Marking a function's return value const for a plain returned by value type such as int adds little since the caller already gets an independent copy that cannot affect the original. It matters far more when the return type is a reference or a pointer since const then controls what the caller is allowed to do with what they got back.

```cpp
#include <iostream>
int getValue() { return 42; } // const on the return here would add almost nothing

class Container {
public:
    const int& peek() const { return value; } // const reference, caller cannot modify through it
private:
    int value = 10;
};

int main() {
    Container c;
    const int& v = c.peek();
    // v = 20; // would not compile
    std::cout << v << std::endl;
    return 0;
}
```

---

## 15. Passing By const Pointer Versus const Reference

Both a const pointer parameter and a const reference parameter prevent modification through them. A reference cannot be null and does not need a separate check while a pointer can legitimately be null and communicates that the argument is genuinely optional.

```cpp
#include <iostream>
void printIfPresent(const int* value) { // pointer, nullptr is a valid and meaningful input
    if (value) {
        std::cout << *value << std::endl;
    } else {
        std::cout << "no value provided" << std::endl;
    }
}

void printAlways(const int& value) { // reference, caller must have a real int to pass
    std::cout << value << std::endl;
}

int main() {
    int x = 5;
    printIfPresent(&x);
    printIfPresent(nullptr);
    printAlways(x);
    return 0;
}
```

> **Choosing based on whether absence is meaningful**
>
> Reach for a const reference when the argument is always required and a const pointer specifically when the argument might legitimately not exist. std::optional covered in the STL portion of this course is often an even clearer alternative to a pointer for expressing genuine absence.

---

## 16. Why const Correctness Is Worth The Extra Typing

Marking things const does add a small amount of extra typing throughout a codebase. What it buys in return is a category of bugs the compiler catches immediately rather than bugs that would otherwise only surface much later as confusing incorrect output somewhere far away from the actual mistake.

| Without const correctness | With const correctness |
|---|---|
| A function might silently modify an argument the caller expected untouched | The compiler rejects any accidental modification at compile time |
| Read only intent lives only in comments or documentation | Read only intent is enforced directly by the type system |
| A bug from unexpected mutation surfaces at runtime, possibly far from its actual cause | The same bug is caught immediately at the exact line that tries to mutate |

> **A habit worth building early**
>
> Marking every parameter and member function const from the very first draft is far easier than retrofitting const correctness onto a large codebase later. Adding const usually requires nothing more than typing the word while removing it later after other code has come to rely on mutation can mean a much larger refactor.

This closes out const correctness. The next topic moves on to type casting which covers the tools available when a value genuinely needs to change type despite const or any other safety mechanism getting in the way.

> **A connection worth noticing**
>
> const_cast covered earlier in this topic is actually one of the four named casts the next topic covers in full. Seeing it here first in the context of const correctness makes its narrow legitimate purpose much clearer.

Type casting brings its own set of tradeoffs and safety considerations worth understanding just as thoroughly as const correctness itself.

> **Where const fits into the bigger picture**
>
> Every safety mechanism covered across this course so far including const correctness exists to shift a category of bug from a runtime surprise into a compile time error. Type casting is where some of those safety mechanisms can be deliberately and carefully bypassed when genuinely necessary.

Understanding const correctness thoroughly first makes it much easier to recognize exactly when a cast is bypassing something that should stay protected.

> **A short summary before moving on**
>
> const correctness gives a program a way to state its intentions clearly. Type casting gives it a way to deliberately override those intentions in the rare cases where that is genuinely the right call.

Both topics together round out a complete picture of how C++ balances strong compile time guarantees with the deliberate flexibility to step outside them when a specific situation genuinely calls for it.

> **One last practical reminder**
>
> Any time a function parameter or a member function is being written fresh pausing to ask whether it should be const is a small habit that pays for itself many times over across the life of a codebase.

With that habit in place reading through unfamiliar code becomes noticeably easier too since a glance at a function signature already tells a reader what can and cannot change.

---

## 17. Key Takeaways

- const on a parameter or member function is a compiler enforced promise rather than just documentation
- A pointer has two independently const parts: the pointer itself and what it points to
- const T& is the standard default for passing a non trivial type that does not need to be copied or modified
- A const member function can be called on a const object while a non const member function cannot
- Overloading on constness lets a single member name behave differently for const and non const objects the same way operator[] does on standard containers
- mutable bridges the gap between an object's true internal state and its externally observable logical constness
- A const member function returning a reference must return a const reference to avoid quietly breaking its own promise
- const_cast should be reserved for narrow legacy interop situations rather than as a way to silence a design problem
- Applying const consistently across an entire class interface catches accidental mutation bugs at compile time
- A const member function can only call other const member functions which forces correctness to propagate through a call chain
- A const pointer parameter fits an optional argument while a const reference fits one that is always required
- Overload resolution between a const and non const member function depends purely on the constness of the object the call goes through
- Marking things const from the first draft is far easier than retrofitting const correctness onto existing code later
- The next topic on type casting builds directly on the narrow legitimate role const_cast plays here
- const T& and const pointer parameters remain the two standard ways to pass read only access without copying
- This habit pays for itself many times over across the life of a real codebase
