# Header Files and Compilation Units

*C++ › Advanced Topics*

Source: https://algorithmxlr8.io/languages/cpp/module-25-advanced-topics/cpp-header-files-and-compilation-units

Every C++ program compiled throughout this course has technically gone through the exact same pipeline. Source files get preprocessed and compiled separately and then linked together into one program. A small single file example hides most of that pipeline. A real project with multiple files depends on understanding it directly.

This topic covers how header files and source files divide a program's declarations from its definitions and exactly what rules keep that division from breaking the build.

---

## 1. What This Topic Means By A Compilation Unit

A translation unit is also called a compilation unit. It is a single source file after the preprocessor has finished expanding every include and macro inside it. Each .cpp file in a project becomes its own translation unit and gets compiled independently into its own object file before the linker combines everything into one program.

![How multiple source files become one program](images/cpp-header-files-and-compilation-units/1789238001025-389308039.png)

*Each .cpp file compiles independently into an object file and then the linker combines every object file into the final executable*

---

## 2. Declarations Versus Definitions As The Foundation

A declaration tells the compiler a name exists and what its type or signature is. A definition provides the actual implementation or allocates the actual storage. A header file conventionally holds declarations so multiple source files can share them while exactly one source file holds the matching definition.

```cpp
// declaration, tells the compiler this function exists somewhere
int addTwo(int x);

int main() {
    // addTwo can be called here even though it is only declared, not yet defined
    return 0;
}

int addTwo(int x) { // the actual definition, could live in a separate file instead
    return x + 2;
}
```

---

## 3. A Typical Header And Source File Pair

Splitting a class across a header and a source file is the standard C++ project structure. The header declares what the class looks like from the outside. The source file provides the actual implementation and gets compiled exactly once.

```cpp
// Point.h
#pragma once

class Point {
public:
    Point(double x, double y);
    double distanceFromOrigin() const;

private:
    double x;
    double y;
};
```

```cpp
// Point.cpp
#include "Point.h"
#include <cmath>

Point::Point(double xVal, double yVal) : x(xVal), y(yVal) {}

double Point::distanceFromOrigin() const {
    return std::sqrt(x * x + y * y);
}
```

```cpp
// main.cpp
#include "Point.h"
#include <iostream>

int main() {
    Point p(3.0, 4.0);
    std::cout << p.distanceFromOrigin() << std::endl; // 5
    return 0;
}
```

> **Point.cpp compiles exactly once no matter how many files include Point.h**
>
> Every file that includes Point.h gets the class declaration it needs to use Point. The actual member function bodies still live in exactly one place. This is what keeps the build from trying to define Point's constructor more than once.

---

## 4. The One Definition Rule

The One Definition Rule is often called the ODR. It states that any given function or variable must have exactly one definition across an entire program even though it can be declared many times across many files. Violating it produces a linker error about a symbol being defined more than once.

> **This is why header guards from the preprocessor topic matter here specifically**
>
> Without a header guard or pragma once a header included by more than one file that itself gets included into the same translation unit would define the same thing twice within that one translation unit alone. That triggers an ODR violation before the linker even gets involved.

---

## 5. Why A Header Guard Alone Does Not Prevent Every ODR Violation

A header guard only prevents one specific header from being processed twice inside the same translation unit. It does nothing to stop a plain non inline function defined directly inside a header from being compiled once per translation unit that includes it. That still violates the ODR the moment two different .cpp files both include that header.

```cpp
// BadHeader.h
#pragma once

int addTwo(int x) { // defined directly in the header, this is the actual bug
    return x + 2;
}
```

> **The header guard does not save this**
>
> Even with pragma once if two separate .cpp files both include BadHeader.h each one compiles its own copy of addTwo into its own object file. The linker then sees two definitions of the same function across the whole program and refuses to link. That is an entirely different problem than the header guard was ever meant to solve.

---

## 6. inline Solves This For A Header Defined Function

Marking a function inline is an explicit exception the ODR carves out specifically for this situation. It permits the exact same definition to appear in multiple translation units as long as every copy is identical. This is what makes it safe to define a small function directly inside a header.

```cpp
// GoodHeader.h
#pragma once

inline int addTwo(int x) { // safe now, inline permits multiple identical definitions
    return x + 2;
}

int main() {
    return addTwo(5);
}
```

> **inline no longer means what it originally suggested**
>
> Historically inline hinted to the compiler that a function's body should be pasted directly at each call site instead of a real function call happening. Modern compilers make that decision on their own regardless of the keyword. inline today is really about this ODR exception rather than about actual inlining.

---

## 7. Class Member Functions Defined Inside The Class Body Are Implicitly inline

A member function written directly inside a class definition right there in the header is automatically treated as inline without needing the keyword written explicitly. This is exactly why so many small getter style member functions get written directly inside the class body without causing any ODR trouble.

```cpp
class Counter {
public:
    int getValue() const { return value; } // implicitly inline, safe in a header

private:
    int value = 0;
};

int main() {
    Counter c;
    return c.getValue();
}
```

---

## 8. Templates Must Live In Headers

A template is not actual code until the compiler sees a specific type used with it and generates real code for that specific type. That process is covered in more depth in the templates modules earlier in this course. That generation has to happen in every translation unit that actually uses the template with a given type. Template definitions almost always need to be fully visible in a header rather than hidden away in a separate source file.

```cpp
// Box.h
#pragma once

template<typename T>
class Box {
public:
    Box(T v) : value(v) {}
    T get() const { return value; }
private:
    T value;
};

int main() {
    Box<int> b(42);
    return b.get();
}
```

> **Why the STL's headers are so large**
>
> Nearly every standard library container and algorithm is a template. That is exactly why their entire implementation lives inside header files that get included and reprocessed by every translation unit that uses them rather than being split into separate compiled source files the way an ordinary class typically would be.

---

## 9. Forward Declarations To Reduce Dependencies

A forward declaration tells the compiler a class exists without providing its full definition. That is enough for a pointer or a reference to that class or a function signature mentioning it but not enough to actually use any of its members or create an instance of it.

```cpp
class Engine; // forward declaration, no full definition needed yet

class Car {
public:
    void setEngine(Engine* e) { engine = e; } // fine, only needs a pointer

private:
    Engine* engine; // fine, a pointer does not need the full Engine definition
};

int main() {
    Car car;
    car.setEngine(nullptr);
    return 0;
}
```

> **When a forward declaration is not enough**
>
> Car above could not hold an Engine by value or call any of Engine's own member functions without the full class definition being visible. Only #include "Engine.h" would provide that. A forward declaration only works for pointers and references and function signatures that never need to know the type's actual size or members.

---

## 10. Why Forward Declarations Speed Up Builds

Including a full header pulls in everything that header itself includes too. That can cascade into a large amount of code the compiler has to reprocess for every single file that includes it. A forward declaration avoids that entire cascade whenever only a pointer or reference is actually needed. That can meaningfully shrink build times on a large real project.

---

## 11. Common Linker Errors And What They Mean

| Error | What It Actually Means |
|---|---|
| undefined reference to X | X was declared and called somewhere but never actually defined anywhere in the linked program |
| multiple definition of X | X was defined more than once across the linked program, an ODR violation, often from a non inline function accidentally defined in a header |
| undefined reference to vtable for X | A polymorphic class is missing the definition of one of its own declared virtual functions somewhere |

---

## 12. Common Mistakes

- Defining a plain non inline function directly inside a header instead of only declaring it there
- Forgetting a header guard or pragma once and triggering a redefinition error within a single translation unit
- Splitting a template's implementation into a separate .cpp file the same way an ordinary class would be split
- Reaching for a full #include when a forward declaration would have been enough
- Circular includes between two headers that each try to include the other
- Putting using namespace in a header is a mistake already covered in the namespaces topic and becomes even more costly across a large multi file project

---

## 13. A Realistic Worked Example

A small three file project combining a forward declaration and a header guard and the class split between declaration and definition shows the complete pattern this topic has been building toward.

```cpp
// Logger.h
#pragma once
#include <string>

class Logger {
public:
    void log(const std::string& message);
};
```

```cpp
// Logger.cpp
#include "Logger.h"
#include <iostream>

void Logger::log(const std::string& message) {
    std::cout << "[LOG] " << message << std::endl;
}
```

```cpp
// Task.h
#pragma once

class Logger; // forward declaration, Task only ever uses a reference to Logger

class Task {
public:
    Task(Logger& l) : logger(l) {}
    void run();

private:
    Logger& logger;
};
```

```cpp
// Task.cpp
#include "Task.h"
#include "Logger.h" // full definition needed here to actually call logger.log

void Task::run() {
    logger.log("Task running");
}
```

```cpp
// main.cpp
#include "Logger.h"
#include "Task.h"

int main() {
    Logger logger;
    Task task(logger);
    task.run();
    return 0;
}
```

Task.h only needs a forward declaration of Logger since it only stores a reference. Task.cpp needs the full Logger.h include since it actually calls logger.log(). Each header is guarded and each function is defined exactly once and the whole project compiles as five separate translation units linked together into one program.

---

## 14. How This Ties Together Everything Else In This Module

Namespaces organize names. The preprocessor controls what text the compiler ever sees. const correctness and type casting shape what the compiler allows a given piece of code to do. Header files and compilation units are the structural layer underneath all of that and control how a program built from many files becomes one working executable in the first place.

---

## 15. static Linkage As An Alternative To Anonymous Namespaces

Before anonymous namespaces existed C used the static keyword at file scope to give a function or variable internal linkage limited to its own translation unit. This still works in C++ today and older codebases still use it even though the anonymous namespace from the namespaces topic is the more modern idiom.

```cpp
static int helperCounter = 0; // internal linkage, only this translation unit can see it

static int nextId() { // also internal linkage
    return ++helperCounter;
}

int main() {
    return nextId();
}
```

> **Two ways to reach the same goal**
>
> static at file scope and an anonymous namespace both produce internal linkage. Anonymous namespaces additionally work for classes and templates which static alone at file scope cannot restrict the same way.

---

## 16. extern For Sharing A Global Variable Across Files

A genuinely shared global variable needs to be defined in exactly one .cpp file and declared as extern in a header so every other file that needs it can see the declaration without each one defining its own separate copy.

```cpp
// Config.h
#pragma once
extern int globalRetryLimit; // declaration only, no storage allocated here
```

```cpp
// Config.cpp
#include "Config.h"
int globalRetryLimit = 3; // the one actual definition, storage allocated here
```

> **Forgetting extern silently breaks this**
>
> Without extern each file including Config.h would define its own separate globalRetryLimit variable. That is an ODR violation the linker would catch as a multiple definition error the moment more than one .cpp file included that header.

---

## 17. Circular Includes Between Two Headers

Two headers that each try to include the other create a genuine problem. Header guards stop the infinite loop from actually hanging the compiler but one of the two classes ends up seeing an incomplete definition of the other. Breaking the cycle with a forward declaration on at least one side is the standard fix.

> **A sign of a deeper design question worth asking**
>
> Two classes that each seem to need the other's full definition often point at a missing third class or a genuine redesign opportunity rather than just a technical problem to route around with a forward declaration.

This is the final topic of Module 25 and of the entire C++ course covered from Module 13 onward. Everything from classes and objects at the start through header files and compilation units here now fits together as one connected picture of how C++ programs are actually built.

> **A closing thought for the whole course**
>
> Language features like classes and templates and exceptions decide what a program can express. Header files and compilation units decide how that expression actually turns into a working piece of software built from many cooperating files.

Every technique from separate compilation shown in this topic scales directly up to real projects with hundreds of files built the exact same way as the small three file example shown here.

> **End of Module 25**
>
> Namespaces and the preprocessor and const correctness and type casting and header files together close out the advanced topics that round out this entire C++ course.

---

## 18. Key Takeaways

- A translation unit is one source file after the preprocessor has finished expanding every include and macro
- A header conventionally holds declarations while exactly one source file holds the matching definition
- The One Definition Rule requires exactly one definition of a given function or variable across the entire linked program
- A header guard prevents a header from being reprocessed twice inside one translation unit but does not by itself prevent an ODR violation across separate files
- inline permits a function's identical definition to safely appear in more than one translation unit which is what makes defining a function directly in a header safe
- A member function written inside a class body is implicitly inline
- Templates generally must be fully defined in a header since the compiler needs to see the full definition wherever the template actually gets used
- A forward declaration is enough for a pointer or a reference or a function signature but not for a value member or calling the type's own methods
- undefined reference means something declared was never defined while multiple definition means something was defined more than once across the program
- extern lets a header declare a global variable that exactly one source file actually defines
- Circular includes between two headers usually need a forward declaration to break the cycle
- static at file scope predates anonymous namespaces and still achieves the same internal linkage for a function or variable
