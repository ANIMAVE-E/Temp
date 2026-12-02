# Writing First Program

*C++ › Introduction to C++*

Source: https://algorithmxlr8.io/languages/cpp/module-1-introduction-to-c/cpp-writing-first-program

Two topics ago you learned the full compilation pipeline: preprocessing, compilation, and linking. Now it is time to actually put that pipeline to work by writing a genuine, complete C++ program from scratch, compiling it, and running it.

Every programming course has a first program, and C++ is no exception. This topic writes the classic **Hello World** program, explains every single line of it in detail (nothing is "magic" here), and compiles and runs it exactly the way you will for every program in this course.

---

## 1. The Complete Program

Here is a full, real, compiling C++ program. Save this exact text into a file named **hello.cpp**.

```cpp
#include <iostream>

int main() {
    std::cout << "Hello, World!" << std::endl;
    return 0;
}
```

![The anatomy of a minimal C++ Hello World program](images/cpp-writing-first-program/1784625941999-938926149.png)

*A minimal C++ program has three parts: an include directive, the mandatory main function, and a statement inside it followed by a return.*

---

## 2. Including iostream and std::cout

The first line, **#include <iostream>**, is a preprocessor directive, exactly the kind you learned about in the previous topic. It tells the preprocessor to copy the entire contents of the **iostream** standard library header into your file before real compilation begins. iostream is where the tools for console input and output live.

The line **std::cout << "Hello, World!" << std::endl;** is the actual work of the program. **cout** ("character output") is an object representing the console's standard output stream, and it lives inside the **std** namespace, which is why it is written as std::cout here (the last topic of this module, Namespaces Basics, explains exactly what that std:: prefix means and why it exists).

![std::cout sending text to the console using the stream insertion operator](images/cpp-writing-first-program/1784625955374-216446976.png)

*The << operator sends whatever is on its right into the stream on its left, here sending text into std::cout, which prints it to the console.*

The **<<** symbol is called the **stream insertion operator**. Read the line left to right as "insert this text into cout, then insert std::endl into cout". **std::endl** both prints a newline and flushes the output stream, ensuring your text actually appears on screen immediately.

---

## 3. The Mandatory int main() Entry Point

Every single C++ program must have **exactly one function named main**, and it must be written as **int main()**. This is not a convention you can choose to skip, it is a hard requirement of the language: when your operating system runs your compiled executable, it looks specifically for main and starts executing your program there.

A file can contain many other functions, but if none of them is named main, the linker (from the previous topic's pipeline) will fail with an error, because it has nothing to designate as the program's actual starting point. The curly braces **{ }** after main() mark the beginning and end of everything that function does, called its **body**.

![Every C++ program requires exactly one main function as its entry point](images/cpp-writing-first-program/1784625951181-738726476.png)

*The operating system always looks specifically for a function named main to begin running your compiled program.*

> **A common early mistake**
>
> Misspelling main, for example writing Main with a capital M, is a genuine and common beginner error. C++ is case sensitive, so Main and main are completely different names to the compiler, and a program without a lowercase main will fail to link with an error about an undefined entry point.

---

## 4. Compiling with g++ and Running the Executable

With hello.cpp saved, open a terminal in the same folder and compile it using the g++ command you installed and verified two topics ago.

```bash
g++ hello.cpp -o hello
```

Here, **hello.cpp** is your source file, and **-o hello** tells g++ to name the output executable **hello** rather than g++'s default output name. Behind this single command, exactly as the previous topic described, g++ runs preprocessing, compilation, and linking, producing a native executable file named hello in the same folder.

```bash
./hello
```

The **./** before hello tells your terminal to run the executable sitting right here in the current folder, rather than searching your system's PATH for a program with that name. Run this and you should see exactly one line of output printed to your terminal.

![Compiling hello.cpp and running the resulting executable](images/cpp-writing-first-program/1784625946848-599023834.png)

*Compiling with g++ produces a native executable file, which you then run directly with ./hello.*

```bash
Hello, World!
```

---

## 5. The return 0 Statement

The last line inside main, **return 0;**, ends the function and hands a value called an **exit code** back to the operating system. This is not just a formality, other programs and scripts, including automated build systems and test runners, check this value to know whether your program succeeded.

By strong convention across essentially every operating system, **returning 0 means the program finished successfully**, and returning any non zero value signals that some kind of error occurred. Your program can choose which non zero number to return to distinguish between different failure reasons.

![What return 0 and a non zero return value signal to the operating system](images/cpp-writing-first-program/1784625952992-362907585.png)

*Returning 0 from main is the universal convention for success. Any non zero value signals to the operating system, and to scripts checking your program, that something went wrong.*

| Return value | Meaning |
|---|---|
| 0 | Program completed successfully |
| 1 (or any other non zero value) | Program encountered an error, the specific number can indicate which one |

> **main is special about this**
>
> main is actually the one function in C++ where omitting a return statement entirely is allowed as a special case, the compiler will assume return 0; automatically if execution reaches the closing brace. Writing it explicitly, as this course does, is still considered better practice because it makes your intent unambiguous to anyone reading the code.

---

## 6. Key Takeaways

- A minimal C++ program needs an **#include** directive for the library features it uses, a mandatory **int main()** function, and a return statement.
- **std::cout** combined with the **<<** stream insertion operator, from the iostream header, is the standard way to print text to the console.
- Every C++ program must have **exactly one main function**, it is the entry point the operating system looks for when running your compiled executable.
- Compile with **g++ hello.cpp -o hello**, then run the result with **./hello**.
- **return 0;** signals success to the operating system, any non zero return value signals an error occurred.

Now that you have a real, running program, the next topic covers how to annotate code like this with comments, and how those comments are actually handled during the preprocessing stage you learned about earlier.
