# Function Overloading

*C++ › Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-7-functions/cpp-function-overloading

C++ allows several functions to share one name, as long as they take different parameters. This is **overloading**, and it is why `cout <<` works for every type without you choosing a different operator each time.  
  
The selection happens entirely at compile time. By the time the program runs, each call has already been bound to exactly one function, so there is no cost at all.

---

## 1. One Name, Several Functions

Overloads must differ in their **parameter list**, either in the number of parameters or in their types. The compiler decides which one a given call means by looking at the arguments.

![Several functions sharing one name and being distinguished by their parameter types at the call site](images/cpp-function-overloading/1785588174132-679213736.png)

*The name is shared. The parameter list is what actually identifies each function.*

```cpp
#include <iostream>
#include <string>
using namespace std;

void print(int n)            { cout << "int: " << n << endl; }
void print(double x)         { cout << "double: " << x << endl; }
void print(const string& s)  { cout << "string: " << s << endl; }
void print(int a, int b)     { cout << "two ints: " << a << "," << b << endl; }

int main() {
    print(42);          // int
    print(3.14);        // double
    print("hello");     // string
    print(1, 2);        // two ints
    return 0;
}
```

---

## 2. The Return Type Is Not Part of the Signature

Two functions that differ **only** in their return type are not overloads, they are a redefinition error. This follows from how calls are resolved: the compiler looks at the arguments, and a call whose result is discarded gives it nothing to go on.

![Differing parameter types producing a valid overload while differing only in return type is a compile error](images/cpp-function-overloading/1785588174132-778351815.png)

*Arguments select the overload, so a difference the arguments cannot express is no difference at all.*

```cpp
#include <iostream>
using namespace std;

int    getValue(int n)    { return n; }
double getValue(double x) { return x; }   // fine, parameters differ

// error: differs only in return type
// int    compute(int n);
// double compute(int n);

int main() {
    cout << getValue(5) << endl;
    return 0;
}
```

---

## 3. How the Compiler Chooses

Overload resolution works through a ranked sequence. An **exact match** wins outright. Failing that, a **promotion** such as `float` to `double` is preferred over a **standard conversion** such as `double` to `int`. If no single candidate is best, the call is ambiguous.

![Overload resolution preferring an exact match, then a promotion, then a conversion, and failing if no single candidate is best](images/cpp-function-overloading/1785588174133-636824106.png)

*The ranking is fixed, and a tie is an error rather than an arbitrary choice.*

```cpp
#include <iostream>
using namespace std;

void f(int n)    { cout << "int" << endl; }
void f(double x) { cout << "double" << endl; }

int main() {
    f(42);        // exact match, int
    f(3.14);      // exact match, double
    f(3.14f);     // float promotes to double
    f('a');       // char promotes to int
    return 0;
}
```

---

## 4. Ambiguous Calls

When two candidates require conversions of equal rank, neither is better and the compiler refuses to guess. This is a compile error rather than a silent choice, which is the right behaviour and produces error messages that take a moment to read.

![Two overloads each requiring an equally ranked conversion, so neither can be preferred and the call fails](images/cpp-function-overloading/1785588174133-437027102.png)

*Equal ranks means no winner, and C++ reports it rather than picking one.*

```cpp
#include <iostream>
using namespace std;

void f(int n)   { cout << "int" << endl; }
void f(float x) { cout << "float" << endl; }

int main() {
    // f(3.14);          // error: double converts to either, equally badly
    f(static_cast<int>(3.14));    // say which you meant
    f(3.14f);                      // or give it an exact match
    return 0;
}
```

> **Overloading on int and unsigned is a common trap**
>
> A negative literal, a character or a size_t can each convert to several of these, and small changes to a call site suddenly select a different overload. Keep overload sets small and their types clearly distinct.

---

## 5. It Is Free at Runtime

Resolution happens entirely during compilation. The generated code contains a direct call to one specific function, with no lookup, no branching and no indirection. This is *compile time* polymorphism, and it is quite different from the runtime kind covered in Module 15.

![Overload resolution being performed during compilation so the running program pays no cost](images/cpp-function-overloading/1785588174133-892767806.png)

*The decision is made once, by the compiler, and never again.*

```cpp
#include <iostream>
using namespace std;

void print(int n)    { cout << n << endl; }
void print(double x) { cout << x << endl; }

int main() {
    print(42);      // compiles to a direct call to print(int)
    print(3.14);    // compiles to a direct call to print(double)
    return 0;
}
```

This is also why the compiler mangles function names internally. Each overload gets a distinct symbol encoding its parameter types, which is what lets the linker tell them apart.

---

## 6. Key Takeaways

- **Overloading** lets several functions share a name as long as their parameter lists differ in number or type.
- The **return type is not part of the signature**, so two functions differing only there are an error.
- Resolution prefers an **exact match**, then a **promotion**, then a **conversion**.
- When two candidates are equally good the call is **ambiguous** and the compiler refuses rather than guessing.
- All of this happens at **compile time**, so overloading costs nothing at runtime.

---
