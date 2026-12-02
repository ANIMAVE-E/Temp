# Declaring and Defining Functions

*C++ › Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-7-functions/cpp-declaring-and-defining-functions

Every program so far has lived inside `main`. A **function** is a named, reusable block of code with its own parameters and its own return value, and it is the first real tool C++ gives you for organising a program into parts.  
  
C++ draws a distinction most beginners meet here for the first time: *declaring* a function and *defining* it are two separate things, and understanding why is what makes header files make sense later.

---

## 1. The Anatomy of a Function

A function has a **return type**, a **name**, a **parameter list** and a **body**. The return type states what kind of value comes back, the parameters state what has to be supplied, and together those three form the function's interface.

![The return type, name and parameter list forming the interface, with the body producing the returned value](images/cpp-declaring-and-defining-functions/1785588173333-58610235.png)

*The first three parts are what a caller sees. The body is the part they do not need to know about.*

```cpp
#include <iostream>
using namespace std;

int add(int a, int b) {
    return a + b;
}

double average(int total, int count) {
    return static_cast<double>(total) / count;
}

int main() {
    cout << add(3, 7) << endl;            // 10
    cout << average(17, 5) << endl;        // 3.4
    return 0;
}
```

Note the `static_cast` in `average`, which is the same technique from Module 2. Without it both operands are `int` and the division truncates.

---

## 2. Declaration Against Definition

A **declaration** gives the compiler the function's signature and ends with a semicolon. A **definition** gives the signature and a body. The compiler only needs the declaration to check a call; the linker needs the definition to find the actual code.

![A declaration providing only the signature so calls can be checked, and a definition providing the body the linker needs](images/cpp-declaring-and-defining-functions/1785588173335-600910643.png)

*One tells the compiler how to call it. The other provides the code to jump to.*

```cpp
#include <iostream>
using namespace std;

// declaration, also called a prototype
int add(int a, int b);

int main() {
    cout << add(3, 7) << endl;   // fine, the compiler knows the signature
    return 0;
}

// definition
int add(int a, int b) {
    return a + b;
}
```

Parameter names in a declaration are optional and are worth including anyway. `int add(int, int);` is legal and tells a reader nothing about what the two numbers mean.

---

## 3. It Must Be Known Before It Is Called

C++ processes a file from top to bottom. Calling a function the compiler has not seen yet is an error, which is why a program with several functions either orders them carefully or, far more commonly, puts prototypes at the top.

![A call before any declaration failing to compile, and a prototype at the top allowing the definition to appear anywhere](images/cpp-declaring-and-defining-functions/1785588173335-13038228.png)

*The prototype frees you from ordering the definitions around the call sites.*

```cpp
#include <iostream>
using namespace std;

// prototypes: order of the definitions below no longer matters
void printHeader();
void printBody();

int main() {
    printHeader();
    printBody();
    return 0;
}

void printBody()   { cout << "body" << endl; }
void printHeader() { cout << "header" << endl; }
```

> **This is exactly what a header file is**
>
> A .h file is a collection of declarations, included at the top of each source file so the compiler knows the signatures. The definitions live in .cpp files and the linker joins them up, which is covered fully in Module 25.

---

## 4. Functions That Return Nothing

`void` means the function returns no value. A `return;` with nothing after it is still allowed and exits the function early, which is how guard clauses work in a `void` function.

![A function with a return type having to return a value while a void function returns nothing but can still exit early](images/cpp-declaring-and-defining-functions/1785588173336-517906203.png)

*void does not mean no return statement, only no returned value.*

```cpp
#include <iostream>
#include <string>
using namespace std;

void greet(const string& name) {
    if (name.empty()) {
        cout << "No name given" << endl;
        return;                 // early exit, no value
    }
    cout << "Hello, " << name << endl;
}

int main() {
    greet("Asha");
    greet("");
    return 0;
}
```

Forgetting to return a value from a non-`void` function is undefined behaviour rather than a guaranteed error. Compiling with `-Wall` catches it, which is another reason to have warnings on.

---

## 5. What Makes a Good Function

The mechanics are simple. The judgement is about scope: a function should do **one identifiable thing**, be short enough to read at a glance, and be nameable without using the word *and*.

![A single clear job, a short body and no hidden side effects combining to make a function easy to name and test](images/cpp-declaring-and-defining-functions/1785588173336-267256589.png)

*If naming it is hard, it is usually doing more than one thing.*

```cpp
#include <iostream>
#include <vector>
using namespace std;

// does one thing, name says exactly what
bool isValidAge(int age) {
    return age >= 0 && age <= 120;
}

// does three things, the name has to lie about it
void processUser(int age) {
    if (age < 0) { cout << "bad" << endl; return; }
    saveToDatabase(age);
    sendWelcomeEmail(age);
}
```

- Prefer a body short enough to see without scrolling
- Return a value rather than printing, so the function can be tested and reused
- Take what it needs as parameters rather than reading globals
- Name it after what it produces, not how it works

---

## 6. Key Takeaways

- A function has a **return type, a name, a parameter list and a body**, and the first three form the interface a caller sees.
- A **declaration** is the signature alone and lets the compiler check calls. A **definition** adds the body the linker needs.
- A function must be **declared before it is called**, which is why prototypes go at the top and why header files exist.
- **void** means no value is returned, and a bare `return;` still exits early.
- A good function does **one identifiable thing** and can be named without the word and.

---
