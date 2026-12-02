# History and Evolution of C++

*C++ › Introduction to C++*

Source: https://algorithmxlr8.io/languages/cpp/module-1-introduction-to-c/cpp-history-and-evolution-of-c

In the previous topic you saw that C++ began in 1979 as Bjarne Stroustrup's "C with Classes". What that topic did not cover is that **C++ is not one fixed language**, it is a language that has been formally revised roughly every three years for the last decade and a half, with each revision called a **standard**.

Knowing this history is not just trivia. It directly affects the code you will read in real jobs: a ten year old codebase and a brand new one can look like different languages, because in a meaningful sense they were written against different rules. This topic gives you the timeline and, more importantly, explains why the exact version of C++ a project uses genuinely matters in practice.

---

## 1. From C with Classes to the First Standard

Stroustrup's original 1979 experiment, **C with Classes**, was never an official language standard, it was one person's extension of C compiled through a tool that translated it back into plain C. As adoption grew through the 1980s under the new name **C++**, the lack of a single official specification became a real problem: different vendors' compilers started disagreeing on details of the language.

That problem was solved in 1998, when the **ISO** standards committee published the first official C++ standard, universally referred to as **C++98**. For the first time, "C++" meant one precise, documented set of rules that any compiler vendor could implement and be checked against. A small follow up revision, **C++03**, mostly fixed defects in C++98 rather than adding real new features.

![Timeline of C++ standards from 1979 to C++23](images/cpp-history-and-evolution-of-c/1784625583069-732023299.png)

*C++ moved from an unofficial 1979 prototype to a formally standardized language in 1998, then through a series of major revisions up to C++23.*

---

## 2. C++11: The Major Modernization Point

For thirteen years after C++98, the language changed very little. Then in 2011, the committee released **C++11**, a revision so large that it is widely considered the point where "modern C++" begins. Code written before C++11 and code written after it can look almost like different languages.

- **auto**: lets the compiler infer a variable's type from its initializer, instead of you spelling it out explicitly every time.
- **Lambda expressions**: small, inline, unnamed functions you can define right where you need them, instead of writing a separate named function.
- **Smart pointers**: types like unique_ptr and shared_ptr that automatically free memory for you, dramatically reducing manual memory bugs (you will meet these properly in the Memory Management module later in this course).
- **Move semantics**: a new way to transfer ownership of a resource between objects without an expensive copy, which is foundational to how efficient modern C++ code is written.

![C++11 introducing auto, lambdas, smart pointers, and move semantics](images/cpp-history-and-evolution-of-c/1784625589982-924305156.png)

*C++11 is treated as the true starting point of modern C++, bundling four features that changed how the language is written day to day.*

> **Why this course keeps mentioning "modern C++"**
>
> When any C++ course or job listing says "modern C++", they almost always mean C++11 or later. Code that only uses features available before 2011 is often called "C++98 style" or, less kindly, "C with Classes style", even if it technically still compiles.

---

## 3. The Regular Three Year Cadence: C++14, 17, 20, 23

After the huge jump in C++11, the committee settled into a predictable rhythm: a new standard roughly every three years. **C++14** was a smaller refinement release that polished rough edges left by C++11. **C++17** added meaningful new library and language features and is, as of today, one of the two most widely adopted standards in real production codebases.

**C++20** was another large release, adding features like concepts, ranges, and coroutines. **C++23** continues refining the language further. This predictable cadence means C++ is not a stagnant, "finished" language, it is actively maintained and modernized, closer in spirit to how languages like Java or Python release regular updates than to a language that stopped evolving decades ago.

![C++11 through C++23 released roughly every three years](images/cpp-history-and-evolution-of-c/1784625591964-279387243.png)

*Since C++11, the ISO committee has shipped a new standard on a predictable roughly three year cadence.*

| Standard | Year | Significance |
|---|---|---|
| C++98 | 1998 | First official ISO standard, the language finally had one precise definition |
| C++03 | 2003 | Minor defect fixes on top of C++98 |
| C++11 | 2011 | Major modernization: auto, lambdas, smart pointers, move semantics |
| C++14 | 2014 | Smaller refinement release polishing C++11 |
| C++17 | 2017 | Widely adopted in production, meaningful library additions |
| C++20 | 2020 | Large release: concepts, ranges, coroutines, modules |
| C++23 | 2023 | Continued refinement on the C++20 foundation |

---

## 4. Why "Which Standard" Matters in Practice

It is tempting to treat "C++" as a single fixed target, but in real engineering work the specific standard a project targets has direct, practical consequences. Older codebases, sometimes decades old, are still compiled deliberately with older standards, either because rewriting millions of lines of working code is not worth the risk, or because some legacy compiler in the build pipeline does not support anything newer.

As a developer, you tell the compiler exactly which standard to use with a compiler flag. For the g++ compiler, this looks like **-std=c++17** on the command line. Get this wrong and code using a newer feature, like structured bindings from C++17, will simply fail to compile against an older standard, with an error that can be confusing if you do not know the standard flag is the cause.

![A compiler flag selecting which C++ standard governs compilation](images/cpp-history-and-evolution-of-c/1784625593621-818517623.png)

*The -std flag tells the compiler exactly which C++ standard rules to enforce for a given build.*

```bash
g++ -std=c++17 hello.cpp -o hello
```

> **A real pitfall**
>
> If you write code using a C++17 feature but your build script (or an IDE's default settings) is still compiling with an older -std flag, you will get compiler errors that look like the feature "does not exist", when the real problem is simply the wrong standard flag. Always check the -std flag before debugging a mysterious compile error involving a newer language feature.

---

## 5. What This Course Targets

This course teaches **modern C++**, targeting **C++17 and C++20** idioms wherever they make code clearer or safer. That means you will see auto used for type inference, range based for loops, and smart pointers introduced as the default way to manage dynamically allocated memory once that module is reached.

At the same time, this course does not skip the foundational, C style basics: raw pointers, manual new and delete, and array indexing are all taught honestly and in depth, because understanding them is what makes the modern, safer alternatives actually make sense rather than feeling like magic. You cannot appreciate why a smart pointer is useful until you have felt the pain of a manually managed raw pointer.

![This course teaching foundational C style basics alongside modern C++17 and C++20 idioms](images/cpp-history-and-evolution-of-c/1784625595359-578953386.png)

*This course is honest about foundational, C style mechanics while targeting modern C++17 and C++20 idioms as the default style once each concept is introduced.*

---

## 6. Key Takeaways

- C++ began as the unofficial 1979 prototype "C with Classes", and only became a precisely defined language with the first ISO standard, **C++98**, in 1998.
- **C++11** is the major modernization point, introducing auto, lambda expressions, smart pointers, and move semantics, and is treated as the real start of "modern C++".
- Since C++11, a new standard has shipped roughly every three years: **C++14, C++17, C++20, C++23**.
- The compiler flag **-std=c++17** (or whichever standard you target) determines which language rules and features are actually available at compile time.
- This course targets modern **C++17 and C++20** idioms as the default style, while still teaching foundational C style basics like raw pointers honestly, because they are the foundation modern features build on.

With the timeline and the target standard settled, the next topic gets your hands on an actual compiler, installing and verifying g++ on macOS, Linux, and Windows so you can start compiling the code you write in this course.
