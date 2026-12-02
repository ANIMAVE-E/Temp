# What is C++?

*C++ › Introduction to C++*

Source: https://algorithmxlr8.io/languages/cpp/module-1-introduction-to-c/cpp-what-is-c

**C++** is a compiled, statically typed, multi paradigm programming language that gives you direct control over memory and hardware while still letting you write high level, organized code.  
It was created by **Bjarne Stroustrup** at Bell Labs, starting in 1979, as an extension of the C language, and it has remained one of the most important languages in computing for more than four decades.

If you have used Java or Python on this platform before, C++ will feel like a different kind of tool. Those languages hide memory management behind a garbage collector or automatic reference counting so you can focus purely on logic. C++ hands that responsibility back to you, in exchange for a level of speed and control that a managed language cannot match. Understanding that trade off is the single most important idea in this entire course, and this topic is where it starts.

---

## 1. C++ Is a Compiled, Statically Typed Language

When you write a C++ program, you do not run your source file directly. A **compiler** translates your entire program, ahead of time, into native **machine code** that your specific processor can execute directly.  
This is fundamentally different from an interpreted language, where a runtime reads and executes your source line by line, or a language like Java that compiles to an intermediate bytecode and needs a virtual machine present to run it.

C++ is also **statically typed**, meaning every variable's type is fixed at compile time and checked before the program ever runs. If you try to assign a string into a variable declared to hold an integer, the compiler rejects your program immediately, it never reaches a user as a runtime surprise. This upfront strictness is a big part of why C++ programs, once they compile, tend to be extremely fast and predictable.

![Source code compiling directly into native machine code](images/cpp-what-is-c/1784625485393-344745837.png)

*A C++ program compiles once into machine code that runs directly on the CPU, no runtime translation step required.*

---

## 2. Created by Bjarne Stroustrup as an Extension of C

C++ did not start from a blank page. Bjarne Stroustrup was working with the C language at Bell Labs and wanted the raw performance and low level control that C offered, combined with the organizational tools of object oriented languages he had used in his academic research, particularly the idea of **classes**.

His first version of this idea, released in 1979, was literally called **"C with Classes"**. It took the C language almost entirely as is, and layered classes, stronger type checking, and a few other features on top. The name changed to **C++** in 1983, a small programmer joke: **++** is C's own increment operator, so C++ literally means "one step beyond C".

![C with Classes evolving into C++](images/cpp-what-is-c/1784625483304-268248090.png)

*C++ began life in 1979 as an experimental extension of C called C with Classes, and was renamed C++ in 1983.*

> **Backward compatibility with C**
>
> Because C++ grew directly out of C, most valid C code is also valid C++ code. This is not an accident, it was a deliberate design goal so that the huge existing body of C libraries and systems code could be reused directly from C++.

---

## 3. Multi Paradigm: Procedural, Object Oriented, and Generic

Many languages force you into one style of thinking. C++ deliberately supports several, and lets you mix them within the same program depending on what a given problem needs.

- **Procedural programming**: writing a program as a sequence of functions that operate on data, the same style you would use in plain C. Good for straightforward, step by step logic.
- **Object oriented programming**: modeling a program as a set of interacting **classes** and **objects** that bundle data with the functions that operate on it. Good for organizing large, evolving codebases.
- **Generic programming**: writing code that works across many types without rewriting it for each one, using **templates**. The C++ standard library itself is built almost entirely this way.

![C++ supporting procedural, object oriented, and generic programming](images/cpp-what-is-c/1784625481384-697108865.png)

*C++ does not force a single style. The same language supports plain procedural functions, class based object orientation, and generic templates.*

```cpp
#include <iostream>
using namespace std;

// Procedural style: a plain function operating on data
int square(int n) {
    return n * n;
}

int main() {
    cout << "5 squared is " << square(5) << endl;
    return 0;
}
```

---

## 4. Performance and Control: C++ Core Value Proposition

If there is one sentence that summarizes why C++ still matters in 2026, it is this: C++ trades convenience for **performance** and **control**.  
Other languages taught on this platform make a different trade. Java runs on a virtual machine and cleans up unused memory automatically through a garbage collector. Python manages memory for you almost entirely invisibly. Both of those approaches remove a huge category of bugs, but they also add a layer between your code and the hardware, and that layer costs time and predictability.

C++ removes that layer. When you write C++, you decide exactly when memory is allocated and exactly when it is freed, using tools like **new** and **delete** (covered in depth later in this course, in the Memory Management module). Nothing runs behind your back that you did not ask for. This is exactly why C++ is chosen for software where every microsecond or every byte genuinely matters.

![C++ core value proposition of performance through direct control](images/cpp-what-is-c/1784625488771-257685585.png)

*C++ gives you direct control over memory and hardware in exchange for the responsibility of managing it yourself.*

![Comparison of memory management responsibility across C++, Java, and Python](images/cpp-what-is-c/1784625491696-785789348.png)

*In C++ you manage memory yourself. Java and Python both do it automatically for you, at some runtime cost.*

| Aspect | C++ | Managed languages like Java or Python |
|---|---|---|
| Memory management | Manual, programmer controlled | Automatic, garbage collected |
| Execution | Compiles to native machine code | Bytecode plus virtual machine, or interpreted |
| Runtime overhead | Minimal, no VM required | Virtual machine or interpreter always present |
| Typical trade off | More control, more responsibility | Faster to write safely, less low level control |

> **Not a verdict, a trade off**
>
> Neither approach is "better" in general. A managed language is usually the right choice for a typical web backend where developer speed matters most. C++ is the right choice when you need to squeeze out every bit of performance or need direct access to hardware, which is exactly the space this course is going to take you into.

---

## 5. Where C++ Is Used Today

C++ is often assumed to be an "old" language that has been replaced by newer options. In practice it remains one of the most important languages in the industry, precisely because nothing else has matched its combination of performance and control at this scale.

![Five real world domains where C++ is used in production today](images/cpp-what-is-c/1784625494701-640983483.png)

*C++ powers operating systems, game engines, trading systems, embedded devices, and most competitive programming platforms.*

- **Systems programming**: large parts of Windows, and significant portions of Linux tooling and macOS, are written in C++.
- **Game engines**: Unreal Engine, and the core engines behind most AAA games, are written in C++ for direct control over rendering and memory.
- **High frequency trading**: firms that need to execute trades in microseconds rely on C++ because every layer of abstraction costs time they cannot afford to lose.
- **Embedded systems**: firmware for everything from routers to medical devices to spacecraft is commonly written in C++, where hardware resources are limited and predictability matters.
- **Competitive programming**: C++ is the dominant language on platforms like Codeforces and in contests like ICPC, largely because of its raw execution speed and the power of its standard library.

---

## 6. Key Takeaways

- C++ is a **compiled, statically typed**, multi paradigm language, supporting procedural, object oriented, and generic programming in the same codebase.
- It was created by **Bjarne Stroustrup** in 1979 as "C with Classes", an extension of C, and renamed **C++** in 1983.
- Because it grew out of C, most valid C code is also valid C++ code.
- Its core value proposition is **performance and control**: you manage memory yourself with tools like new and delete, rather than relying on a garbage collector or automatic memory management.
- C++ remains dominant in systems programming, game engines, high frequency trading, embedded systems, and competitive programming, exactly the domains where that control matters most.

The next topic traces how C++ evolved from that first 1979 prototype through C++98, the major C++11 modernization, and the regular release cadence that continues today, so you understand exactly which "version" of C++ this course teaches.
