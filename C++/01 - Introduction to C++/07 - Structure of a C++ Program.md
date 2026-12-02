# Structure of a C++ Program

*C++ › Introduction to C++*

Source: https://algorithmxlr8.io/languages/cpp/module-1-introduction-to-c/cpp-structure-of-a-c-program

You have now written, compiled, and commented a real C++ program, but every example so far has fit inside a single main function. Real programs grow well beyond that, and C++ has a consistent, predictable **structure** that every program, from a five line utility to a massive production codebase, follows at its core.

Learning this structure now, while your programs are still small, means you will instantly recognize the shape of every larger C++ file you encounter for the rest of this course, and in real production code.

---

## 1. The Typical Anatomy of a C++ File

A C++ source file is generally organized into a consistent sequence of sections, top to bottom. Not every program needs every section, but when a section is present, it almost always appears in this order.

![The typical top to bottom anatomy of a C++ source file](images/cpp-structure-of-a-c-program/1784626167645-262855659.png)

*A C++ file typically flows from preprocessor directives, through using declarations, function declarations, main, and finally other function bodies.*

- **Preprocessor directives**: #include lines at the very top, pulling in whatever standard library or other headers the file needs.
- **Using declarations or std:: prefixes**: either a using namespace std; line, or a decision to write std:: explicitly wherever needed (the next and final topic of this module covers this choice in depth).
- **Function declarations**: a preview of functions defined later in the file, so code above them can call them (covered in section 3 below).
- **The main function**: the mandatory entry point you met in the Writing First Program topic.
- **Function definitions**: the actual bodies of any helper functions your program uses, whether they appear before or after main.

![A C++ file read from top to bottom: includes, declarations, main, function bodies](images/cpp-structure-of-a-c-program/1784626169645-341335582.png)

*Reading a well organized C++ file from top to bottom naturally walks through includes, declarations, main, and the supporting function bodies.*

---

## 2. A Real Example With a Helper Function

Here is a complete, real program that follows this structure, computing the square of a number using a separate helper function rather than cramming everything into main.

```cpp
#include <iostream>

// Function declaration: a preview so main can call square before it is defined below
int square(int n);

int main() {
    int number = 6;
    int result = square(number);
    std::cout << number << " squared is " << result << std::endl;
    return 0;
}

// Function definition: the actual body that runs when square is called
int square(int n) {
    return n * n;
}
```

Notice main appears before square's definition in this file, yet the program compiles and works correctly, because the **declaration** above main already told the compiler that a function named square, taking an int and returning an int, exists somewhere in this file.

![Program flow calling a helper function from main](images/cpp-structure-of-a-c-program/1784626175364-443952179.png)

*Execution starts in main, calls out to square to do the actual computation, then continues in main with the result before returning.*

---

## 3. Function Declarations Versus Definitions

This distinction is genuinely important and worth being precise about. A **declaration** (sometimes called a **prototype**) tells the compiler a function's name, parameter types, and return type, essentially a promise that this function exists somewhere. A **definition** is the actual function body, the real code that runs when the function is called.

A function can be declared many times across a program, but it must be **defined exactly once**. This declare-then-define pattern is also exactly what the linker, from the compilation pipeline topic earlier in this module, relies on: the compiler trusts a declaration enough to keep compiling, and the linker later confirms a matching definition genuinely exists before producing the final executable.

![A function declaration as a promise versus a definition as the real body](images/cpp-structure-of-a-c-program/1784626171946-162686973.png)

*A declaration is a promise to the compiler that a function exists. A definition is the actual code that runs when it is called.*

| Concept | What it contains | How many allowed |
|---|---|---|
| Declaration | Function name, parameter types, return type, ending in a semicolon | As many as needed, they must all agree with each other |
| Definition | The full function body in curly braces | Exactly one |

> **A common beginner mistake**
>
> Forgetting a function's declaration when its definition appears after main will produce a compiler error the moment main tries to call it, since the compiler has not seen that name yet. Either declare it above main, as shown here, or simply define the entire function above main so no separate declaration is needed at all.

---

## 4. Why Organization Matters as Programs Grow

In a five line program, structure barely matters, you could write everything inside main and nobody would suffer for it. The moment a program grows to dozens or hundreds of lines, that stops being true. Splitting logic into well named, focused functions, and keeping a consistent file structure, pays off directly in how easy the code is to read, test, and change safely.

![One giant main function versus logic organized into separate functions](images/cpp-structure-of-a-c-program/1784626173744-578398814.png)

*Cramming everything into one giant main function becomes hard to read, reuse, and test. Splitting logic into focused functions keeps each piece manageable.*

> **This gets far more powerful later in the course**
>
> Right now, "organization" just means splitting logic into a few functions in one file. Later modules build on this same instinct at larger scale: grouping related functions and data into classes (the OOP modules), and eventually splitting a program across multiple files entirely (Header Files and Compilation Units, near the end of this course).

---

## 5. A Note on Ordering Multiple Includes

When a program needs more than one header, the includes at the top are usually grouped and ordered deliberately rather than listed at random. A common convention is standard library headers first, in roughly alphabetical order, since they rarely change and reading them first orients anyone new to the file.

```cpp
#include <iostream>
#include <string>
#include <vector>

int main() {
    std::vector<int> scores = {90, 85, 100};
    std::string label = "Scores";
    std::cout << label << std::endl;
    return 0;
}
```

> **Why this convention is worth adopting early**
>
> Consistent include ordering has no effect on how the compiler treats your program, it compiles identically either way. It matters purely for the humans reading the file afterward, a predictable order makes it faster to scan a large file and see exactly what it depends on.

---

## 6. Key Takeaways

- A C++ file typically flows in a consistent order: **preprocessor directives**, **using declarations or std:: prefixes**, **function declarations**, the **main function**, and other **function definitions**.
- A **declaration** is a promise to the compiler that a function exists; a **definition** is its actual body. A function can be declared many times but must be defined exactly once.
- Declaring a function before main lets main call it even though its real definition appears later in the file.
- Splitting logic into small, focused functions instead of one giant main keeps code readable, reusable, and testable as a program grows.
- This same organizational instinct scales up later in the course into classes and, eventually, splitting a program across multiple files.

The last topic of this module, Namespaces Basics, finally explains that std:: prefix you have been typing all along, what a namespace actually is, and the real tradeoff between using namespace std; and writing std:: explicitly everywhere.
