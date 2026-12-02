# Storage Classes (auto, static, extern, register)

*C++ › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/cpp/module-2-variables-and-data-types/cpp-storage-classes-auto-static-extern-register

Every variable discussed in this module so far has been described in terms of its **type** and its **scope**, covered in the previous topic. This final topic of the module introduces a third, related idea: **storage class specifiers**, keywords that control a variable's lifetime, its visibility to other files, and, historically, exactly where the compiler was asked to physically keep it.  
  
The four storage class specifiers covered here, auto, static, extern, and register, have wildly different levels of relevance in modern C++. One of them means something completely different today than it once did, a genuinely important distinction to get straight from the start.

---

## 1. What a Storage Class Specifier Is

A **storage class specifier** is a keyword placed alongside a variable's declaration that affects something beyond its type, most commonly how long the variable lives and where it can be linked to or seen from. C++ inherited four of these from C: auto, static, extern, and register.

![The four storage class specifiers, auto, static, extern, and register, each affecting a variable differently](images/cpp-storage-classes-auto-static-extern-register/1784627189270-224977194.png)

*These four keywords all sit in the same historical category, storage class specifiers, but as this topic shows, they have aged in very different ways.*

---

## 2. auto: A Word That Changed Meaning Entirely

This is the single most important disambiguation in this topic. Historically, in C and pre-2011 C++, **auto** was a storage class specifier meaning exactly what a local variable already meant by default: automatically created when its scope was entered, automatically destroyed when its scope ended. Because it was the default, it was almost never actually typed out in real code, writing auto int age was legal but pointless next to plain int age.  
  
Starting with **C++11**, the C++ standards committee repurposed this same keyword entirely. Modern auto no longer refers to storage duration at all, it now means **type inference**: let the compiler figure out a variable's type automatically from the value used to initialize it.

```cpp
// Historical meaning (pre C++11), auto here just meant "ordinary local variable",
// and was almost always left out since it was the default anyway
auto int oldStyleAge = 25; // legal historically, but pointless and now unusual to write

// Modern meaning (C++11 onward), auto means "infer the type from the value"
auto modernAge = 25;      // the compiler infers this is an int
auto price = 19.99;       // the compiler infers this is a double
auto initial = 'A';       // the compiler infers this is a char
```

![auto meaning an ordinary local variable historically, versus auto meaning inferred type in modern C++](images/cpp-storage-classes-auto-static-extern-register/1784627194329-684611132.png)

*The exact same keyword means two unrelated things depending on which C plus plus era the code was written for, this is a genuinely important thing to know rather than assume.*

> **Full coverage comes later in the course**
>
> Modern auto's type inference behavior, including its many genuinely useful applications with iterators and complex types, is covered in full depth in its own auto Keyword topic in the Modern C++ Features module later in this course. This topic's job is only to flag clearly that the word's meaning changed, so the historical storage class sense does not cause confusion when reading older C++ material.

---

## 3. static: Persisting a Local Variable's Value

Applied to a variable declared inside a function, **static** changes its lifetime completely. An ordinary local variable is recreated fresh, and reinitialized, on every single call. A static local variable is created and initialized only **once**, the very first time that line runs, and it then keeps its value across every subsequent call to that same function, for the entire life of the program.

```cpp
#include <iostream>
using namespace std;

void countCalls() {
    static int counter = 0; // initialized only once, ever
    counter = counter + 1;
    cout << "This function has been called " << counter << " times" << endl;
}

int main() {
    countCalls(); // prints: called 1 times
    countCalls(); // prints: called 2 times
    countCalls(); // prints: called 3 times
    return 0;
}
```

![A static local counter remembering its value across three separate calls to the same function](images/cpp-storage-classes-auto-static-extern-register/1784627197867-407311320.png)

*Unlike an ordinary local variable, a static local variable is initialized only on the first call and quietly remembers its value on every call after that.*

> **A real, practical use case**
>
> A static local variable is a genuinely common way to implement a simple call counter, a cache of an expensive first-time computation, or a one-time setup flag inside a function, without needing a global variable and all the visibility risk that a true global carries, since a static local variable still only has local scope, no other function can read or modify it directly.

---

## 4. static for Internal Linkage at File Scope

static means something related but distinct when applied to a variable declared at the **global, file scope level** rather than inside a function. There, static restricts that global variable's **linkage**, it confines the variable to being visible only within the single file it was declared in, other files in the same program cannot see it or link to it at all, even if they try to declare it extern.

```cpp
// helper.cpp
static int internalCache = 0; // only visible inside helper.cpp itself

void updateCache() {
    internalCache = internalCache + 1;
}

// main.cpp cannot see internalCache at all, even with an extern
// declaration, static at file scope specifically blocks that
```

![A static variable in one file remaining invisible to a second file, even with an extern declaration](images/cpp-storage-classes-auto-static-extern-register/1784627201231-446572865.png)

*static at file scope is the opposite of extern's sharing, it deliberately walls a global variable off from every other file in the program.*

| Where static is applied | Effect |
|---|---|
| On a local variable inside a function | The variable is initialized once and keeps its value across every call |
| On a global variable at file scope | The variable becomes invisible to every other file, confined to internal linkage |

---

## 5. extern: Declaring a Variable Defined Elsewhere

**extern** does close to the opposite of file-scope static, it lets one file **declare** that a global variable exists and is defined somewhere else, typically in a different source file, without creating a second, separate variable. This is what genuinely allows one global variable to be shared safely across multiple files in a larger, multi-file program.

```cpp
// config.cpp
int appVersion = 3; // the one real definition of appVersion

// main.cpp
extern int appVersion; // a declaration, not a new variable, points at config.cpp's

#include <iostream>
using namespace std;

int main() {
    cout << "App version: " << appVersion << endl; // prints 3
    return 0;
}
```

![Two files sharing the same global variable through one definition and one extern declaration](images/cpp-storage-classes-auto-static-extern-register/1784627204781-974723922.png)

*config dot cpp defines appVersion once, main dot cpp uses extern to tell the compiler that same variable is defined elsewhere rather than creating a new one.*

> **extern is a declaration, not a definition**
>
> The extern line itself does not reserve any new memory, it is only a promise to the compiler that a real definition exists somewhere else in the program, resolved when the program is finally linked together. Leaving out the real definition entirely produces a linker error, not a compiler error, a genuinely useful distinction when debugging a multi-file build.

---

## 6. register: A Legacy Hint Modern Compilers Ignore

**register** is the oldest and, honestly, the least relevant of these four keywords today. It originally suggested to the compiler that a variable be kept in a fast CPU register rather than ordinary memory, for speed, on the hardware and compilers of decades ago. Modern optimizing compilers are dramatically better at deciding this on their own than any hand-written hint could be, and the C++17 standard formally removed register's ability to actually request this behavior, it is now accepted purely for backward compatibility and has no real effect.

```cpp
register int i; // legal to write, but modern compilers simply ignore this hint
                 // and decide register usage entirely on their own
```

![The register keyword being ignored by a modern compiler, which decides register usage on its own](images/cpp-storage-classes-auto-static-extern-register/1784627209270-801337275.png)

*Where register once genuinely influenced generated code, modern compilers now make this decision entirely themselves, the keyword survives only for old code that already uses it.*

> **No reason to write it in new code**
>
> There is no practical reason to write register in code targeting modern C++, it adds nothing and modern style guides do not recommend it. It is worth recognizing only because older C and C++ code, still very much in circulation, does sometimes contain it.

---

## 7. Key Takeaways

- A **storage class specifier** is a keyword that affects a variable's lifetime or linkage beyond its plain type, C++ inherited four from C: auto, static, extern, and register.
- **auto** historically meant an ordinary local variable, and is almost never seen in that sense today, since C++11 it means something entirely different, inferring a variable's type automatically.
- **static** on a local variable makes it initialize only once and keep its value across every call to that function, a real, practical way to build a persistent counter or cache.
- **static** on a file scope global instead restricts that variable to internal linkage, hiding it from every other file in the program.
- **extern** declares that a global variable is defined in another file, letting multiple files safely share the exact same variable.
- **register** is a legacy hint from an earlier era of compilers, modern compilers ignore it entirely and decide register usage on their own. This wraps up Module 2, Variables and Data Types, from declaring a plain variable through fundamental types, modifiers, casting, constants, sizeof, scope, and now storage classes.
