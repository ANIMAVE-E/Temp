# Comments in C++

*C++ › Introduction to C++*

Source: https://algorithmxlr8.io/languages/cpp/module-1-introduction-to-c/cpp-comments-in-c

The Hello World program from the previous topic was short enough to understand at a glance. Real programs are not, and one of the simplest tools for keeping code understandable as it grows is the humble **comment**, text in your source file that the compiler completely ignores.

Comments exist purely for humans, they document intent, explain tricky decisions, and leave notes for whoever reads the code next, including your own future self. C++ supports two distinct comment styles, and this topic covers both, along with when to actually use them well.

---

## 1. Single Line Comments

A **single line comment** begins with two forward slashes, **//**, and extends to the end of that line only. Everything from the // to the end of the line is ignored, but the next line is treated as ordinary code again.

```cpp
#include <iostream>

int main() {
    // Print a greeting to the console
    std::cout << "Hello, World!" << std::endl;
    return 0; // exit code 0 means success
}
```

Single line comments can sit on their own line, as documentation above a piece of code, or trail at the end of a line of real code, as a short clarifying note. Both usages appear in the example above.

---

## 2. Multi Line Comments

A **multi line comment** begins with **/*** and ends with ***/**, and everything in between, even across many lines, is ignored by the compiler. This style is useful for longer explanations, or for temporarily disabling a block of code while you are debugging.

```cpp
/*
 * This function converts a temperature from Celsius to Fahrenheit.
 * Formula: F = C * 9/5 + 32
 */
double celsiusToFahrenheit(double celsius) {
    return celsius * 9.0 / 5.0 + 32.0;
}
```

![The two C++ comment styles: single line and multi line](images/cpp-comments-in-c/1784626057549-681445432.png)

*C++ has two comment styles: // for a single line, and /* */ for a block spanning as many lines as needed.*

| Style | Syntax | Extent |
|---|---|---|
| Single line | // comment text | From // to the end of that line only |
| Multi line | /* comment text */ | Everything between /* and */, across any number of lines |

> **A genuine pitfall: multi line comments do not nest**
>
> Putting a /* comment inside another /* comment does not work the way you might expect. The very first */ the compiler sees closes the entire comment, and anything after it is treated as real code again, which can produce confusing compiler errors far from where the actual mistake is.

![Multi line comments failing to nest correctly](images/cpp-comments-in-c/1784626062942-866447784.png)

*The first */ inside a nested attempt closes the whole comment early, leaving the rest of the intended comment text to be compiled as real code.*

---

## 3. Comments Are Stripped During Preprocessing

This connects directly back to the compilation pipeline topic earlier in this module: comments are removed entirely during the **preprocessing** stage, before the actual compiler ever analyzes your code's syntax or types. As far as the compiler is concerned, a comment might as well never have existed.

This has a practical consequence worth knowing: comments have **zero effect** on your compiled program's size or speed, no matter how many you write or how long they are. There is never a performance reason to avoid commenting your code, only a readability trade off if comments become excessive or outdated.

![Comments being removed during the preprocessing stage](images/cpp-comments-in-c/1784626059549-540687542.png)

*Comments never reach the real compiler at all. The preprocessor strips them out during the very first stage of the build pipeline.*

---

## 4. Writing Comments That Are Actually Useful

Not all comments are equally valuable, and experienced engineers develop a clear sense of when a comment is worth writing. The most useful comments explain **why** code does something, especially anything non obvious, rather than restating **what** the code already says plainly.

- Comment the reasoning behind a tricky or non obvious decision, not the mechanics of a simple line anyone can already read.
- Keep comments up to date. A comment that describes old behavior after the code has changed is worse than no comment at all, because it actively misleads.
- Prefer clear variable and function names over relying on comments to explain what a badly named piece of code does.
- Use comments to flag temporary workarounds or known limitations, so the next person, or future you, understands the context immediately.

```cpp
// Bad: just restates what the line already says
int age = 25; // set age to 25

// Good: explains a non obvious reason
int retryLimit = 3; // capped at 3 to avoid triggering the payment API's rate limit
```

![A comment that explains why versus a comment that just restates the code](images/cpp-comments-in-c/1784626061207-531109052.png)

*A comment explaining a non obvious reason stays useful over time. A comment that just restates the code adds noise and tends to go stale.*

> **A real world habit worth building now**
>
> Many professional style guides explicitly discourage comments that simply narrate obvious code, and instead ask for comments that would save a teammate real time during debugging or a code review. Building this habit from your very first programs pays off enormously once you work on larger, shared codebases.

---

## 5. Choosing Between the Two Styles

In practice, most working C++ developers reach for **//** almost all of the time, since most comments are short, single line notes attached to one piece of logic. The **/* */** block style tends to be reserved for two specific situations: a genuinely long explanation that would look awkward as a stack of many // lines, or a header block at the top of a file describing what the whole file is for.

![Choosing between a single line comment and a multi line comment block](images/cpp-comments-in-c/1784626064611-344349624.png)

*Most everyday comments use double slash. Reach for a slash star block only for longer explanations or a file level header comment.*

---

## 6. Key Takeaways

- C++ has two comment styles: **//** for a single line, and **/* */** for a block spanning multiple lines.
- Multi line comments do **not nest**, the first */ encountered ends the entire comment, which can silently turn intended comment text into real code.
- Comments are removed entirely during **preprocessing**, before the compiler ever sees your code, so they have zero effect on your program's compiled size or speed.
- The most valuable comments explain **why** code does something non obvious, rather than restating what the code already says.
- Keep comments accurate as code changes, a stale comment that no longer matches the code is actively misleading.

With comments covered, the next topic zooms out to look at the overall structure of a complete C++ program, showing how includes, comments, function declarations, and main all fit together as a program grows beyond a single function.
