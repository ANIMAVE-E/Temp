# Exception Hierarchy

*C++ › Exception Handling*

Source: https://algorithmxlr8.io/languages/cpp/module-21-exception-handling/cpp-exception-hierarchy

Every exception type the standard library throws fits somewhere in a single tree of classes rooted at std::exception. Understanding that tree is what makes it possible to write one catch block that handles a whole family of related failures instead of listing every exact type by hand.

This topic looks at how that tree is shaped and how to use it deliberately rather than by accident.

---

## 1. What This Topic Means By Hierarchy

A class hierarchy is just a set of classes connected by inheritance. std::out_of_range inherits from std::logic_error which inherits from std::exception. That chain means an std::out_of_range object is also usable anywhere an std::logic_error or std::exception is expected.

---

## 2. The Root Type

std::exception sits at the top of the tree. It defines almost nothing on its own. Its entire public interface is a virtual what() member function that returns a description as a C string and a virtual destructor.

```cpp
class std::exception {
public:
    virtual const char* what() const noexcept;
    virtual ~exception();
};
```

> **Deliberately minimal**
>
> Keeping the base interface small means any type in the whole hierarchy can be caught and described with the exact same two lines of code no matter how deep it sits in the tree.

![Standard exception class hierarchy](images/cpp-exception-hierarchy/1789194586871-924090701.png)

*The main branches under std::exception including logic_error and runtime_error and their common subclasses*

---

## 3. The Two Main Branches

Almost every exception the standard library throws lands under one of two direct children of std::exception. std::logic_error covers mistakes that a careful caller could have detected before the call ever happened such as passing an invalid argument. std::runtime_error covers problems that only reveal themselves while the program is actually executing since a caller could not have fully ruled them out in advance.

| Branch | Meaning | Example |
|---|---|---|
| std::logic_error | Preventable by checking arguments and state before calling | Calling at() with an index you could have validated first |
| std::runtime_error | Depends on conditions only known at execution time | A file that is missing when the program tries to open it |

---

## 4. Subclasses Under logic_error

Four commonly used types sit directly under std::logic_error.

- std::invalid_argument for an argument that does not make sense for what the function does
- std::domain_error for a mathematical domain violation such as passing a negative number to a function that expects a non negative one
- std::length_error for a requested size that exceeds what a container or string is allowed to hold
- std::out_of_range for an index or key that is a valid type but falls outside the bounds of what is actually there

```cpp
#include <iostream>
#include <vector>
#include <stdexcept>
int main() {
    std::vector<int> numbers = {1, 2, 3};
    try {
        numbers.at(10); // valid size_t but out of bounds
    } catch (const std::out_of_range& e) {
        std::cout << "Out of range: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 5. Subclasses Under runtime_error

std::runtime_error has its own set of common subclasses that describe more specific runtime failures.

- std::range_error for a computed result that falls outside a representable range
- std::overflow_error for an arithmetic operation that produced a result too large to store
- std::underflow_error for an arithmetic operation that produced a result too small to store
- std::system_error for a failure reported by the operating system such as a failed thread or file system call

```cpp
#include <iostream>
#include <stdexcept>
int main() {
    try {
        throw std::overflow_error("computation exceeded representable range");
    } catch (const std::runtime_error& e) { // catches the subclass through the base
        std::cout << "Runtime error: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 6. Types That Sit Directly Under exception

Not everything funnels through logic_error or runtime_error. A handful of types connect straight to std::exception because they come from language level operations rather than from a function explicitly deciding to throw.

- std::bad_alloc when new cannot obtain the memory it asked for
- std::bad_cast when a dynamic_cast on a reference fails
- std::bad_typeid when typeid is applied through a null pointer
- std::bad_function_call when an empty std::function is invoked

```cpp
#include <iostream>
#include <stdexcept>
int main() {
    try {
        // extremely large allocation, likely to fail on most systems
        int* huge = new int[1000000000000];
        delete[] huge;
    } catch (const std::bad_alloc& e) {
        std::cout << "Allocation failed: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 7. Catching At Different Levels Of The Tree

The same thrown object can be caught by a handler written for its exact type. It can also be caught by a handler for any ancestor type in the tree or for std::exception itself. Which level to choose depends on how specifically the calling code needs to react.

```cpp
#include <iostream>
#include <string>
#include <map>
#include <stdexcept>
std::string classify(int id) {
    if (id < 0) throw std::invalid_argument("id cannot be negative");
    std::map<int, std::string> table = {{1, "Asha"}, {2, "Ravi"}};
    return table.at(id); // throws std::out_of_range if id is missing
}

int main() {
    int ids[] = {1, -3, 99};
    for (int id : ids) {
        try {
            std::cout << classify(id) << std::endl;
        } catch (const std::invalid_argument& e) {
            std::cout << "Bad input, skipping: " << e.what() << std::endl;
        } catch (const std::out_of_range& e) {
            std::cout << "Not found, skipping: " << e.what() << std::endl;
        } catch (const std::exception& e) {
            std::cout << "Unexpected failure: " << e.what() << std::endl;
        }
    }
    return 0;
}
```

Each catch block here reacts differently even though both invalid_argument and out_of_range eventually inherit from the same std::exception root. The final catch(const std::exception&) is a safety net that would still handle anything else classify might someday throw without needing to be updated.

---

## 8. Why Catching By Base Class Works

A catch clause matches based on what the thrown object actually is rather than on the exact type written after the throw keyword. Because std::out_of_range is an std::exception through inheritance any handler written for std::exception is eligible to catch it.

> **Same rule as function parameters**
>
> This is exactly the same substitution rule that lets a Derived object be passed to a function expecting a Base reference. Exception matching in catch clauses follows ordinary inheritance rules rather than a separate mechanism of its own.

---

## 9. The Danger Of Catching Too Broadly Too Early

Placing a catch(const std::exception&) block before more specific catch blocks in the same try statement makes those specific blocks unreachable since the broader one always matches first.

```cpp
#include <iostream>
#include <stdexcept>
int main() {
    try {
        throw std::out_of_range("bad index");
    } catch (const std::exception& e) { // matches first, always
        std::cout << "Generic: " << e.what() << std::endl;
    } catch (const std::out_of_range& e) { // unreachable, compiler warns about this
        std::cout << "Specific: " << e.what() << std::endl;
    }
    return 0;
}
```

> **Compilers usually catch this**
>
> Most compilers emit a warning when a catch block can never be reached because an earlier one already matches everything it would match. Treat that warning as a real bug and reorder the catch blocks from most specific to most general.

---

## 10. Extending The Hierarchy With A Custom Branch

A codebase is free to grow its own branch off any point in the standard tree. Deriving a custom type from std::logic_error or std::runtime_error instead of straight from std::exception means existing handlers written for those branches keep working without any changes.

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
class ConfigError : public std::runtime_error {
public:
    explicit ConfigError(const std::string& msg) : std::runtime_error(msg) {}
};

class MissingKeyError : public ConfigError {
public:
    explicit MissingKeyError(const std::string& key)
        : ConfigError("missing config key: " + key) {}
};

int main() {
    try {
        throw MissingKeyError("database_url");
    } catch (const std::runtime_error& e) { // catches it two levels up
        std::cout << "Config problem: " << e.what() << std::endl;
    }
    return 0;
}
```

MissingKeyError is a ConfigError which is a std::runtime_error which is a std::exception. Any handler at any of those four levels can catch it. Existing code that already catches std::runtime_error automatically gains the ability to handle this brand new type with zero changes.

---

## 11. Diamond Shaped Hierarchies Do Not Happen Here

Unlike some inheritance situations covered elsewhere in this course the standard exception tree is a strict single path hierarchy. Every type has exactly one parent all the way up to std::exception. There is no multiple inheritance to reason about when working with these types which keeps catch resolution simple and predictable.

---

## 12. Finding The Exact Type Inside A Broad catch Block

A catch(const std::exception&) block only knows it received something derived from std::exception. typeid can still report the exact runtime type of the object for logging or debugging purposes.

```cpp
#include <iostream>
#include <stdexcept>
#include <typeinfo>

int main() {
    try {
        throw std::out_of_range("bad index");
    } catch (const std::exception& e) {
        std::cout << "Caught type: " << typeid(e).name() << std::endl;
        std::cout << "Message: " << e.what() << std::endl;
    }
    return 0;
}
```

> **Name output is compiler specific**
>
> typeid(e).name() returns an implementation defined string. It is useful for a developer reading a log but should not be parsed or compared against a fixed string in program logic.

---

## 13. Why This Structure Survives Library Updates

Code that catches std::exception or one of the two main branches keeps working correctly even if a future standard library version adds a brand new subclass somewhere in the tree. The new type still satisfies the same inheritance chain so existing handlers written years earlier catch it without ever being touched.

> **This is the entire point of catching by base class**
>
> A hierarchy that new code can extend without breaking old handlers is what makes catching by std::exception or by a branch type a durable choice rather than a shortcut.

---

## 14. Testing Whether A Type Belongs To A Branch

std::is_base_of from the type traits header can check at compile time whether one exception class is an ancestor of another. This is mostly useful for writing generic utility code rather than everyday exception handling.

```cpp
#include <iostream>
#include <stdexcept>
#include <type_traits>

int main() {
    bool result = std::is_base_of<std::exception, std::out_of_range>::value;
    std::cout << std::boolalpha << result << std::endl; // true
    return 0;
}
```

---

## 15. Which Standard Functions Throw Which Type

Recognizing which branch a given standard library call belongs to makes it much easier to write the right catch block without guessing or checking documentation every time.

| Call | Exception Type Thrown | Branch |
|---|---|---|
| vector::at with a bad index | std::out_of_range | logic_error |
| string::substr with a bad position | std::out_of_range | logic_error |
| std::stoi on text that is not a number | std::invalid_argument | logic_error |
| std::stoi on a number too large for int | std::out_of_range | logic_error |
| new when memory cannot be obtained | std::bad_alloc | direct child of exception |
| std::thread constructor when the OS cannot create a thread | std::system_error | runtime_error |

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
int main() {
    try {
        int value = std::stoi("not a number");
    } catch (const std::invalid_argument& e) {
        std::cout << "Could not parse: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 16. Catching An Entire Branch At Once

Writing a single catch(const std::logic_error&) block groups together every mistake a caller could have avoided by checking beforehand regardless of which exact subclass fired. This trades precision for a shorter and more maintainable handler when the calling code plans to react the same way to all of them anyway.

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <stdexcept>
std::string lookup(int id, const std::vector<std::string>& names) {
    if (id < 0) throw std::invalid_argument("id cannot be negative");
    return names.at(id); // may throw std::out_of_range
}

int main() {
    std::vector<std::string> names = {"Asha", "Ravi"};
    int ids[] = {0, -1, 5};
    for (int id : ids) {
        try {
            std::cout << lookup(id, names) << std::endl;
        } catch (const std::logic_error& e) { // catches both possible failures here
            std::cout << "Bad request, skipping: " << e.what() << std::endl;
        }
    }
    return 0;
}
```

> **A tradeoff not a free win**
>
> Grouping catch blocks by branch reads cleaner but the handler loses the ability to react differently to std::invalid_argument versus std::out_of_range. Choose branch level catching only when the calling code genuinely treats every case in that branch the same way.

---

## 17. A Realistic Worked Example Spanning Both Branches

A configuration loader is a natural place to see both branches show up together. Bad input from a human editing the file fits std::logic_error. A missing file on disk fits std::runtime_error since it depends on the state of the file system at the moment the program runs.

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
int parsePort(const std::string& text) {
    int port = std::stoi(text); // throws std::invalid_argument on bad text
    if (port < 1 || port > 65535) {
        throw std::domain_error("port out of valid range");
    }
    return port;
}

void openConfigFile(bool exists) {
    if (!exists) {
        throw std::runtime_error("config file not found on disk");
    }
}

int main() {
    try {
        openConfigFile(false);
        int port = parsePort("8080");
        std::cout << "Listening on " << port << std::endl;
    } catch (const std::logic_error& e) {
        std::cout << "Fix the configuration content: " << e.what() << std::endl;
    } catch (const std::runtime_error& e) {
        std::cout << "Fix the environment: " << e.what() << std::endl;
    }
    return 0;
}
```

The two catch blocks map directly onto two different kinds of fixes a person reading the error would need to make. One points at editing the config file content. The other points at checking whether the file exists at all. That mapping is possible specifically because the two failures live in different branches of the hierarchy.

---

## 18. Common Mistakes

- Ordering catch blocks from most general to most specific so the specific ones never run
- Assuming every possible exception in a codebase must be a subclass of std::runtime_error when std::logic_error is often the better fit
- Writing a brand new exception hierarchy from scratch when std::invalid_argument or std::out_of_range already say exactly what happened
- Treating std::bad_alloc the same as an ordinary application error when it usually signals the whole process is nearly out of memory and recovery options are limited
- Forgetting that catch(const std::exception&) will also catch types the code never expected including ones added later by a library upgrade

---

## 19. Choosing Where In The Hierarchy To Throw From

When deciding which standard exception type fits a new piece of code the two branch types are usually the right starting question. Ask whether the caller could have avoided this by validating input first. If yes it likely belongs under std::logic_error. If the failure genuinely depends on runtime conditions outside the caller's control it belongs under std::runtime_error.

| Situation | Best Fit |
|---|---|
| A negative value passed where only positive makes sense | std::invalid_argument |
| An index past the end of a container | std::out_of_range |
| A network request that timed out | std::runtime_error or std::system_error |
| A memory allocation that failed | std::bad_alloc, usually thrown by the runtime itself |
| A custom domain specific failure with no close standard match | A custom type derived from std::runtime_error or std::logic_error |

---

## 20. Key Takeaways

- std::exception sits at the root of the standard exception tree and defines just what() and a virtual destructor
- std::logic_error covers mistakes a caller could have prevented by checking beforehand
- std::runtime_error covers failures that depend on conditions only known while the program runs
- std::out_of_range and std::invalid_argument and std::domain_error and std::length_error sit under logic_error
- std::range_error and std::overflow_error and std::underflow_error and std::system_error sit under runtime_error
- std::bad_alloc and std::bad_cast and std::bad_typeid and std::bad_function_call connect straight to std::exception
- A catch clause matches based on the actual thrown type's inheritance chain not the literal type written after throw
- Order catch blocks from most specific to most general in every try statement
- Prefer an existing standard exception type over inventing a new one whenever the meaning already matches
- std::is_base_of can check inheritance relationships between exception types at compile time
