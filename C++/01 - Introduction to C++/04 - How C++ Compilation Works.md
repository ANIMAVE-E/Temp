# How C++ Compilation Works

*C++ › Introduction to C++*

Source: https://algorithmxlr8.io/languages/cpp/module-1-introduction-to-c/cpp-how-c-compilation-works

You already have a working compiler installed from the previous topic, and you have run **g++ --version** to confirm it. But when you actually compile a real C++ file, g++ is not doing one single step, it is running an entire **pipeline** of distinct stages, each with a specific job.

Understanding this pipeline is not academic trivia, it directly explains error messages you will see throughout this course. A missing header produces a different kind of error than a missing function definition, and knowing why makes debugging dramatically faster. This topic walks through the real, complete journey from source code to a runnable program.

---

## 1. The Three Stage Pipeline

When you run a command like g++ hello.cpp -o hello, g++ is acting as a driver program that invokes three distinct stages in sequence: **preprocessing**, **compilation**, and **linking**. Each stage takes the previous stage's output as its input.

![The three stage C++ build pipeline from source file to executable](images/cpp-how-c-compilation-works/1784625868406-88339955.png)

*A single g++ command actually runs three distinct stages behind the scenes: preprocessing, compilation, and linking.*

| Stage | Input | Output | Job |
|---|---|---|---|
| Preprocessing | Source file (.cpp) | Expanded source text | Handle directives like #include and #define |
| Compilation | Expanded source text | Object file (.o) | Translate C++ into machine instructions |
| Linking | One or more object files | Executable | Combine object files and libraries into one program |

---

## 2. Stage One: Preprocessing

The **preprocessor** runs first, and it does not understand C++ syntax at all, it works purely on text. Its job is to handle every line in your file that begins with a **#**, called a directive, before the real compiler ever sees your code.

The two directives you will use constantly are **#include**, which literally copies the entire contents of another file (like a standard library header) into yours at that exact point, and **#define**, which performs simple text substitution wherever a defined name appears. The preprocessor also strips out every comment in your file, since comments carry no meaning for the compiler at all (the next topic in this module, Comments in C++, covers this directly).

![The preprocessor expanding includes, macros, and stripping comments](images/cpp-how-c-compilation-works/1784625871109-351467754.png)

*Before real compilation begins, the preprocessor expands every #include and #define directive and removes all comments, purely as text substitution.*

```cpp
#include <iostream>   // preprocessor copies the entire iostream header in here
#define PI 3.14159      // preprocessor will replace every later "PI" with 3.14159

int main() {
    // this comment is stripped entirely before compilation
    std::cout << PI << std::endl;
    return 0;
}
```

> **A dedicated topic later covers this in depth**
>
> The Advanced Topics module later in this course has a full topic, Preprocessor Directives, dedicated to macros, conditional compilation, and include guards. This topic only covers enough to understand where preprocessing fits in the overall pipeline.

---

## 3. Stage Two: Compilation

Once the preprocessor has produced a fully expanded block of pure C++ source text, the real **compiler** takes over. This is where your code is actually checked against the rules of the C++ language: every type is verified, every function call is matched against a declaration, and any syntax error is reported here.

If your code is valid, the compiler translates it into **object code**, machine instructions specific to your processor, but not yet a complete, runnable program. Each source file is compiled independently into its own **object file**, conventionally named with a .o extension on macOS and Linux.

![The compiler checking syntax and producing an object file](images/cpp-how-c-compilation-works/1784625872974-363737830.png)

*The compiler is the stage that actually understands C++ grammar and types, translating validated source into raw machine instructions in an object file.*

> **Contrast with an interpreted approach**
>
> This ahead of time translation into machine code is a meaningfully different approach from a language that reads and executes source line by line at run time. C++ pays the translation cost once, upfront, at compile time, in exchange for a program that runs at full native speed every time it executes afterward.

---

## 4. Stage Three: Linking

A real program is rarely just one source file. It might include several .cpp files you wrote yourself, plus code from the standard library, like the implementation behind std::cout that you will use in the very next topic. The **linker** is the stage that stitches all of these separately compiled object files, and any needed libraries, into a single, complete executable.

Concretely, linking resolves every function call that was only declared (promised to exist) during compilation, by finding its actual machine code definition, wherever that definition lives, and wiring the call to point at it. If a function is called but its definition can never be found anywhere, linking fails with what is called a **linker error**, distinct from a compiler error, and a common early source of confusion for beginners.

![The linker combining multiple object files and the standard library into one executable](images/cpp-how-c-compilation-works/1784625875192-211105609.png)

*The linker combines your own object files with standard library code into the single executable file you actually run.*

---

## 5. Why This Produces a Native Executable

The end result of this entire pipeline is a **native executable**, a file containing real machine instructions for your specific processor and operating system. This has a genuinely important practical consequence: running a compiled C++ program requires nothing extra to be installed on the machine that runs it.

This is a real, practical difference from platforms that rely on a runtime being present. A compiled C++ executable runs directly against the operating system and hardware the moment you launch it, there is no virtual machine to start up and no interpreter reading your source line by line at run time.

![Running a native C++ executable versus a runtime dependent program](images/cpp-how-c-compilation-works/1784625877087-642736412.png)

*A native C++ executable runs directly, needing nothing installed on the target machine beyond the operating system itself.*

> **A real practical trade off**
>
> This is also why distributing a C++ program means shipping a binary built for a specific operating system and processor architecture, a Linux executable will not run on Windows. Portability has to be handled by recompiling for each target, unlike platforms designed around a shared runtime.

---

## 6. Seeing the Whole Pipeline in One Command

In everyday use, you never invoke preprocessing, compilation, and linking as three separate commands, g++ runs all three automatically when you give it a source file and an output name. The next topic writes and runs an actual program this way, but it is worth seeing the full command here, now that you know what it is really doing under the hood.

![A single g++ command running the full three stage pipeline](images/cpp-how-c-compilation-works/1784625878785-253789881.png)

*A single g++ command silently runs preprocessing, compilation, and linking in sequence, producing one native executable you can run directly.*

```bash
g++ hello.cpp -o hello
./hello
```

---

## 7. Key Takeaways

- Compiling a C++ file is really **three stages**: preprocessing, compilation, and linking, run automatically by g++ in sequence.
- The **preprocessor** works purely on text, expanding #include and #define directives and stripping comments, before real compilation begins.
- The **compiler** checks your code's syntax and types, then translates it into machine instructions stored in an object file.
- The **linker** combines one or more object files with library code into a single, complete executable, resolving every function call to its actual definition.
- The end result is a **native executable** that runs directly against the operating system, with no virtual machine or interpreter needed at run time, a real practical difference from managed runtime platforms.

With the full pipeline understood, the next topic finally writes and compiles a real, complete program: a classic Hello World using iostream and std::cout.
