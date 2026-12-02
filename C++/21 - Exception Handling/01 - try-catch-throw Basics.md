# try-catch-throw Basics

*C++ › Exception Handling*

Source: https://algorithmxlr8.io/languages/cpp/module-21-exception-handling/cpp-try-catch-throw-basics

A running C++ program can hit a situation it was not written to handle directly. A file that will not open. A division that cannot be carried out. An index that goes past the end of an array. Without a plan for these moments the program either produces garbage output or crashes outright.

Exception handling gives a program a structured way to detect one of these moments and hand control to code that knows what to do about it. That handoff can happen across many function calls at once without every function in between needing to know or care.

---

## 1. What An Exception Actually Is

An exception is an object that represents something going wrong. It gets created and thrown at the point where the problem is discovered. Control then leaves the normal flow of the program and searches for code that agreed to catch that kind of object.

Nothing about this requires the object to be an error class from the standard library. Any type can be thrown. In practice most codebases throw types derived from std::exception because that gives callers a consistent interface to work with.

---

## 2. The Three Keywords Involved

Three keywords work together to make this mechanism function. throw creates and raises an exception object. try marks a block of code as one where an exception might occur. catch defines what to do when a matching exception shows up.

```cpp
try {
    // code that might throw
} catch (const std::exception& e) {
    // code that runs if it does
}
```

> **Three separate jobs**
>
> throw raises the problem. try marks where to watch for it. catch decides what happens next. Each keyword only does its own job and nothing else.

---

## 3. Throwing A Value

throw is followed by any expression. That expression is evaluated and a copy of the result becomes the exception object that gets thrown.

```cpp
#include <stdexcept>
int main() {
    int denominator = 0;
    if (denominator == 0) {
        throw std::runtime_error("cannot divide by zero");
    }
    return 0;
}
```

Once throw runs the line right after it never executes. Every remaining statement in the current function is skipped and control leaves immediately.

---

## 4. Catching What Was Thrown

A try block is followed by one or more catch blocks. Each catch block names the type of exception it is willing to handle.

```cpp
#include <iostream>
#include <stdexcept>
int main() {
    try {
        throw std::runtime_error("cannot divide by zero");
    } catch (const std::runtime_error& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    return 0;
}
```

what() is a member function every std::exception subclass provides. It returns a description of what went wrong as a C string.

---

## 5. Catching By Reference

A catch clause should almost always take its parameter by reference. Catching by value copies the exception object and if the actual thrown type is a subclass that copy slices away everything the subclass added.

```cpp
#include <iostream>
class BaseError : public std::exception {
public:
    const char* what() const noexcept override { return "base error"; }
};

class DetailedError : public BaseError {
public:
    const char* what() const noexcept override { return "detailed error with extra context"; }
};

int main() {
    try {
        throw DetailedError();
    } catch (BaseError e) { // caught by value, sliced
        std::cout << e.what() << std::endl; // prints "base error", the detail is gone
    }
    return 0;
}
```

```cpp
#include <iostream>
class BaseError : public std::exception {
public:
    const char* what() const noexcept override { return "base error"; }
};

class DetailedError : public BaseError {
public:
    const char* what() const noexcept override { return "detailed error with extra context"; }
};

int main() {
    try {
        throw DetailedError();
    } catch (const BaseError& e) { // caught by reference, no slicing
        std::cout << e.what() << std::endl; // prints "detailed error with extra context"
    }
    return 0;
}
```

> **Always catch by const reference**
>
> Catching by value slices derived exception types down to the base and also pays for an unnecessary copy. const T& is the standard idiom for every catch clause.

---

## 6. Catching More Than One Exception Type

A single try block can be followed by several catch blocks. Each one is checked in order from top to bottom and the first type that matches wins.

```cpp
#include <iostream>
#include <stdexcept>
int main() {
    try {
        throw std::out_of_range("index too large");
    } catch (const std::out_of_range& e) {
        std::cout << "Out of range: " << e.what() << std::endl;
    } catch (const std::runtime_error& e) {
        std::cout << "Runtime error: " << e.what() << std::endl;
    } catch (const std::exception& e) {
        std::cout << "Some other exception: " << e.what() << std::endl;
    }
    return 0;
}
```

> **Order matters**
>
> Put the most specific exception types first and the most general last. std::out_of_range derives from std::logic_error, which derives from std::exception. std::runtime_error is a separate branch under std::exception, so out_of_range never matches a runtime_error handler. If the general catch came first it would swallow every case below it and the specific handlers would never run.

---

## 7. Exception Propagation Across Stack Unwinding

When no catch block for the thrown type exists in the current function the search moves up to whoever called that function. This continues one call frame at a time until a matching handler is found or the program runs out of frames.

As execution leaves each frame on the way up every local object with a destructor gets that destructor called. This process is called stack unwinding and it is what keeps resource cleanup working correctly even when an error interrupts the normal flow.

![Flow of a try catch block including stack unwinding](images/cpp-try-catch-throw-basics/1789194400509-235822818.png)

*How control moves from throw through stack unwinding to a matching catch or to std::terminate*

---

## 8. What Happens With No Matching Handler Anywhere

If the search reaches the very top of the call stack with main itself and still finds no catch block that accepts the thrown type the standard library function std::terminate runs. That function ends the program immediately. It typically does so by calling std::abort.

> **This is not graceful**
>
> std::terminate does not run destructors for objects still alive further up the stack in the way a normal catch and return would. An uncaught exception is always worth treating as a bug to fix rather than a condition to rely on.

---

## 9. Throwing Types Other Than std::exception Subclasses

C++ allows throwing values of any type including plain integers strings or custom structs with no relation to std::exception at all.

```cpp
#include <iostream>
int main() {
    try {
        throw 42; // throwing a plain int
    } catch (int code) {
        std::cout << "Caught error code " << code << std::endl;
    }
    return 0;
}
```

```cpp
#include <iostream>
#include <string>
struct ParseError {
    std::string field;
    int line;
};

int main() {
    try {
        throw ParseError{"email", 17};
    } catch (const ParseError& e) {
        std::cout << "Bad field " << e.field << " on line " << e.line << std::endl;
    }
    return 0;
}
```

Even though this works it is rarely a good idea in a real codebase. A raw int or a one off struct gives every catch site no shared interface to call. Deriving from std::exception is what lets a caller write one catch(const std::exception&) and reasonably handle anything a library might throw.

---

## 10. Catching Every Exception Type At Once

catch(...) matches any exception regardless of its type. The three dots are literal syntax rather than a placeholder for something else.

```cpp
#include <iostream>
#include <string>
int main() {
    try {
        throw std::string("something went wrong");
    } catch (...) {
        std::cout << "Caught some exception, details unknown" << std::endl;
    }
    return 0;
}
```

> **Handle with care**
>
> Because catch(...) has no access to the actual object thrown it cannot log a meaningful message or make a decision based on what happened. It belongs at the very outer edge of a program such as inside main so nothing escapes uncaught. It is a poor substitute for handling specific exception types further down where the type is actually known.

---

## 11. Rethrowing An Exception

A catch block can log or partially handle a problem and then pass it on further up the call stack. A bare throw with no expression inside a catch block does exactly that. It rethrows the exact object that was originally caught.

```cpp
#include <iostream>
#include <stdexcept>
void loadConfig() {
    try {
        throw std::runtime_error("config file missing");
    } catch (const std::runtime_error& e) {
        std::cout << "Logging before rethrow: " << e.what() << std::endl;
        throw; // rethrows the same exception object
    }
}

int main() {
    try {
        loadConfig();
    } catch (const std::runtime_error& e) {
        std::cout << "Outer handler received: " << e.what() << std::endl;
    }
    return 0;
}
```

> **Do not throw e instead**
>
> Writing throw e; inside the catch block looks similar but it throws a new copy of e sliced down to whatever type the catch parameter declared. A bare throw; with no expression preserves the original type completely.

---

## 12. Nested try Blocks

A try block can appear inside another try block or inside a catch block. This is useful when one recovery step might itself fail and needs its own handling.

```cpp
#include <iostream>
#include <stdexcept>
int main() {
    try {
        try {
            throw std::runtime_error("inner failure");
        } catch (const std::logic_error& e) {
            std::cout << "Inner catch does not match, this never runs" << std::endl;
        }
    } catch (const std::runtime_error& e) {
        std::cout << "Outer catch handles it: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 13. Exceptions Compared To Returning Error Codes

Before exceptions became common practice functions signaled failure by returning a special value such as negative one or a null pointer. That approach still exists in plenty of C style APIs and it has real tradeoffs against throwing.

| Aspect | Error Codes | Exceptions |
|---|---|---|
| Easy to ignore by accident | Yes. A caller can skip checking the return value entirely | No. An uncaught exception forces the program to stop rather than continue silently wrong |
| Cost when nothing goes wrong | Essentially none | Essentially none in modern compilers |
| Cost when something does go wrong | Cheap | Noticeably more expensive due to stack unwinding |
| Carries rich detail | Limited to what the return type can hold | Can carry an entire object with as much context as needed |
| Works across many call layers automatically | No. Every layer must check and forward the code manually | Yes. Propagates upward on its own until handled |

Neither approach is universally correct. Error codes fit tight performance sensitive paths where failure is expected and frequent. Exceptions fit situations that are genuinely exceptional and where the surrounding code should not have to check for failure at every single step.

---

## 14. A Realistic Worked Example

Consider a function that looks up a user by id in a small in memory store and a caller that needs to react differently depending on what goes wrong.

```cpp
#include <iostream>
#include <string>
#include <map>
#include <stdexcept>
class UserNotFound : public std::runtime_error {
public:
    explicit UserNotFound(int id)
        : std::runtime_error("user not found: id " + std::to_string(id)) {}
};

class InvalidUserId : public std::runtime_error {
public:
    explicit InvalidUserId(int id)
        : std::runtime_error("invalid user id: " + std::to_string(id)) {}
};

std::string findUserName(int id) {
    if (id <= 0) {
        throw InvalidUserId(id);
    }
    std::map<int, std::string> users = {{1, "Asha"}, {2, "Ravi"}};
    auto it = users.find(id);
    if (it == users.end()) {
        throw UserNotFound(id);
    }
    return it->second;
}

int main() {
    int idsToCheck[] = {1, -5, 99};
    for (int id : idsToCheck) {
        try {
            std::cout << "User " << id << " is " << findUserName(id) << std::endl;
        } catch (const InvalidUserId& e) {
            std::cout << "Skipping. " << e.what() << std::endl;
        } catch (const UserNotFound& e) {
            std::cout << "Skipping. " << e.what() << std::endl;
        }
    }
    return 0;
}
```

Notice how the loop keeps running after each failure. Neither error stops the whole program because each one is caught right where it happened and the loop simply moves to the next id. This is the real benefit of exceptions over a crash. The program stays in control of what happens after something goes wrong instead of the failure deciding that for it.

---

## 15. A Second Worked Example With Cleanup

This example shows a resource being acquired before a risky operation and freed correctly whether or not that operation throws.

```cpp
#include <iostream>
#include <stdexcept>
class Connection {
public:
    Connection() { std::cout << "Connection opened" << std::endl; }
    ~Connection() { std::cout << "Connection closed" << std::endl; }
    void send(bool shouldFail) {
        if (shouldFail) {
            throw std::runtime_error("send failed");
        }
        std::cout << "Message sent" << std::endl;
    }
};

void sendMessage(bool shouldFail) {
    Connection conn; // destructor runs automatically no matter how this function exits
    conn.send(shouldFail);
}

int main() {
    try {
        sendMessage(true);
    } catch (const std::runtime_error& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    return 0;
}
```

The output shows Connection opened first. Then send failed. Then Connection closed happens before the catch block prints its own message. That ordering is stack unwinding in action. conn is destroyed the moment its enclosing function exits whether an exception was involved or not.

---

## 16. Common Mistakes

- Catching by value and losing derived class information through slicing
- Writing throw e; inside a catch block when a bare throw; was needed to preserve the original type
- Reaching for catch(...) as a first choice instead of catching specific types further down
- Putting the base class catch block before the derived class catch block so the derived one never runs
- Throwing raw ints or strings from library code instead of a type derived from std::exception
- Assuming a destructor will not run during stack unwinding and leaving cleanup code inside the try block instead of a destructor
- Using exceptions for routine control flow such as checking whether a key exists in a map
- Letting an exception escape a destructor which can trigger std::terminate immediately

---

## 17. When Not To Reach For Exceptions

Exceptions carry real runtime cost when they actually fire and they are not meant for situations that happen routinely as part of normal operation. Checking whether a key exists in a container is not exceptional. Looking up a file that is expected to sometimes be missing might be better served by a function that returns a boolean or an optional rather than throwing.

> **A useful rule of thumb**
>
> Reserve throw for situations the calling code cannot reasonably be expected to check for in advance and that genuinely prevent the function from doing its job.

---

## 18. Standard Exception Types Worth Knowing

The standard library ships a small hierarchy of exception types under std::exception so code rarely needs to invent its own for common situations.

| Type | Typically Thrown When |
|---|---|
| std::out_of_range | An index or key is valid in type but outside the bounds of the container. at() on a vector throws this |
| std::invalid_argument | A function received an argument that makes no sense for what it does |
| std::logic_error | The base type for errors that a careful caller could have avoided by checking beforehand |
| std::runtime_error | The base type for errors that only show up while the program is actually running |
| std::bad_alloc | new failed to obtain memory from the operating system |
| std::length_error | A requested size for a container or string exceeds what it is allowed to hold |

> **Prefer the closest matching type**
>
> Throwing std::invalid_argument instead of a generic std::runtime_error gives every catch site further up the chance to react specifically to that category of problem.

---

## 19. Key Takeaways

- throw raises an exception object. try marks code that might raise one. catch defines what happens when it does
- Always catch by const reference to avoid slicing and unnecessary copies
- Order catch blocks from most specific to most general since the first match wins
- Stack unwinding runs destructors for every local object between the throw and the matching catch
- An exception with no matching handler anywhere calls std::terminate and ends the program
- Any type can be thrown but deriving from std::exception gives callers a consistent way to catch it
- catch(...) sees that something was thrown but not what it was so it belongs only at the outermost edge of a program
- A bare throw; inside a catch block rethrows the original exception without slicing it
- Nested try blocks let a recovery step have its own error handling
- Exceptions suit genuinely exceptional situations while error codes still fit hot paths where failure is routine
