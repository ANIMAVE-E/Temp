# C++

*skill roadmap* · about 300 hours · Languages / Platforms, Game Development

> Step by step guide to becoming a C++ developer in 2026

Source: https://roadmap.algorithmxlr8.io/cpp

C++ is a general purpose language used where speed and control matter: game engines, browsers, databases, trading systems, embedded devices and high performance computing. It lets you work close to the hardware while still using high level abstractions.
This roadmap focuses on modern C++ as written in 2026 with C++20 and C++23: smart pointers, ranges, concepts, modules and std::expected. Raw new and delete are treated as legacy.

## 1. Toolchain Setup

### Overview *(rec)*

Get a compiler, an editor and a way to build before writing real code.

Lesson: https://algorithmxlr8.io/languages/cpp/module-1-introduction-to-c/cpp-installing-a-c-compiler

- *official*: [Get started with C++](https://isocpp.org/get-started)

### Compilers

GCC, Clang and MSVC. Learn to read their warnings and errors.

Lesson: https://algorithmxlr8.io/languages/cpp/module-1-introduction-to-c/cpp-how-c-compilation-works

- *official*: [GCC](https://gcc.gnu.org/)

### Clang *(alt)*

LLVM based compiler with great diagnostics.

- *official*: [Clang](https://clang.llvm.org/)

### Compiler flags

Use warnings, optimization levels and the standard flag.

### Editors and IDEs

VS Code, CLion and Visual Studio with clangd.

- *official*: [clangd](https://clangd.llvm.org/)

### Compiler Explorer

See assembly output and try snippets in many compilers.

- *tool*: [Compiler Explorer](https://godbolt.org/)

## 2. Language Basics

### Overview *(rec)*

The syntax that everything else builds on.

Lesson: https://algorithmxlr8.io/languages/cpp/module-1-introduction-to-c/cpp-what-is-c

- *official*: [C++ reference](https://en.cppreference.com/w/cpp)
- *course*: [learncpp.com](https://www.learncpp.com/)

### Types and variables

Fundamental types, auto, const and constexpr.

Lesson: https://algorithmxlr8.io/languages/cpp/module-2-variables-and-data-types/cpp-variables-in-c

### Operators and control flow

if, switch, loops and range for.

Lesson: https://algorithmxlr8.io/languages/cpp/module-3-operators/cpp-arithmetic-operators

### Functions

Overloads, default arguments and pass by value or reference.

Lesson: https://algorithmxlr8.io/languages/cpp/module-7-functions/cpp-declaring-and-defining-functions

### Strings

std::string and std::string_view.

Lesson: https://algorithmxlr8.io/languages/cpp/module-11-strings/cpp-std-string-basics

### Input and output

iostream, std::print and std::format.

Lesson: https://algorithmxlr8.io/languages/cpp/module-4-input-and-output/cpp-cout-and-console-output

### References and pointers

How they differ and when each is used.

Lesson: https://algorithmxlr8.io/languages/cpp/module-10-references/cpp-references-vs-pointers

### Namespaces and headers

Organize code and avoid name clashes.

Lesson: https://algorithmxlr8.io/languages/cpp/module-1-introduction-to-c/cpp-namespaces-basics

## 3. Memory and RAII

### Overview *(rec)*

The central idea of safe C++.

Lesson: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-stack-vs-heap-memory

- *official*: [C++ Core Guidelines](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines)

### Stack and heap

Where objects live and how long.

Lesson: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-stack-vs-heap-memory

### RAII

Tie resource lifetime to object lifetime.

Lesson: https://algorithmxlr8.io/languages/cpp/module-21-exception-handling/cpp-raii-and-exception-safety

### Smart pointers

unique_ptr, shared_ptr and weak_ptr replace manual new and delete.

Lesson: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-unique-ptr

- *official*: [Smart pointers](https://en.cppreference.com/w/cpp/memory)

### Move semantics

rvalue references, std::move and the rule of five.

Lesson: https://algorithmxlr8.io/languages/cpp/module-23-modern-c-features/cpp-move-semantics-and-rvalue-references

### Rule of zero

Let members manage themselves.

### Allocators and pools *(opt)*

Custom memory strategies for performance.

### Undefined behavior *(opt)*

Learn the common causes so you can avoid them.

Lesson: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-dangling-pointers

- *article*: [Undefined behavior](https://en.wikipedia.org/wiki/Undefined_behavior)

### More

#### checkpoint

Checkpoint: Safe basics. You can write programs that manage resources without leaks.

## 4. Classes and OOP

### Overview *(rec)*

Model data and behavior together.

Lesson: https://algorithmxlr8.io/languages/cpp/module-13-oop-classes-and-objects/cpp-classes-and-objects

- *article*: [Classes](https://en.cppreference.com/w/cpp/language/classes)

### Classes and structs

Members, access control and constructors.

Lesson: https://algorithmxlr8.io/languages/cpp/module-12-structures-and-unions/cpp-struct-vs-class

### Inheritance and virtual

Polymorphism with virtual functions and override.

Lesson: https://algorithmxlr8.io/languages/cpp/module-15-oop-polymorphism/cpp-virtual-functions

### Operator overloading

Make custom types feel natural.

Lesson: https://algorithmxlr8.io/languages/cpp/module-15-oop-polymorphism/cpp-operator-overloading

### Special member functions

Copy, move and destructor rules.

Lesson: https://algorithmxlr8.io/languages/cpp/module-13-oop-classes-and-objects/cpp-constructors

### Enums and enum class

Strongly typed enumerations.

Lesson: https://algorithmxlr8.io/lld/enums

### Composition over inheritance

Prefer small parts combined together.

Lesson: https://algorithmxlr8.io/lld/inheritance-vs-composition

### Design patterns *(opt)*

Strategy, Observer and Factory in modern C++.

Lesson: https://algorithmxlr8.io/lld/what-are-design-patterns

## 5. Templates and Generics

### Overview *(rec)*

Write code that works for many types.

Lesson: https://algorithmxlr8.io/languages/cpp/module-18-templates/cpp-function-templates

- *article*: [Templates](https://en.cppreference.com/w/cpp/language/templates)

### Function and class templates

Type parameters and deduction.

Lesson: https://algorithmxlr8.io/languages/cpp/module-18-templates/cpp-class-templates

### Concepts

C++20 constraints give readable errors and clear intent.

- *article*: [Constraints and concepts](https://en.cppreference.com/w/cpp/language/constraints)

### Variadic templates

Functions and types with any number of arguments.

Lesson: https://algorithmxlr8.io/languages/cpp/module-18-templates/cpp-multiple-template-parameters

### constexpr and consteval

Compute at compile time.

Lesson: https://algorithmxlr8.io/languages/cpp/module-23-modern-c-features/cpp-constexpr

### Type traits

Query and transform types.

### Template metaprogramming *(opt)*

Advanced techniques, used sparingly.

Lesson: https://algorithmxlr8.io/languages/cpp/module-18-templates/cpp-template-specialization

## 6. Standard Library

### Overview *(rec)*

Prefer the standard tools to hand written ones.

Lesson: https://algorithmxlr8.io/languages/cpp/module-19-stl-containers/cpp-introduction-to-stl

- *official*: [Standard library](https://en.cppreference.com/w/cpp/header)

### Containers

vector, array, map, unordered_map, set and deque.

Lesson: https://algorithmxlr8.io/languages/cpp/module-19-stl-containers/cpp-vector

### Algorithms

sort, find, transform and friends.

Lesson: https://algorithmxlr8.io/languages/cpp/module-20-stl-algorithms-and-iterators/cpp-sort-and-common-algorithms

- *official*: [Algorithms library](https://en.cppreference.com/w/cpp/algorithm)

### Iterators

The glue between containers and algorithms.

Lesson: https://algorithmxlr8.io/languages/cpp/module-20-stl-algorithms-and-iterators/cpp-iterators-basics

### Ranges and views

C++20 pipelines with lazy views.

- *official*: [Ranges library](https://en.cppreference.com/w/cpp/ranges)

### Utilities

optional, variant, tuple and expected.

### Time and filesystem

chrono and std::filesystem.

Lesson: https://algorithmxlr8.io/languages/cpp/module-22-file-handling/cpp-ifstream-and-reading-files

### Text and formatting *(opt)*

std::format and std::print.

Lesson: https://algorithmxlr8.io/languages/cpp/module-4-input-and-output/cpp-formatting-output-with-iomanip

## 7. Error Handling

### Overview *(rec)*

Pick one strategy and be consistent.

Lesson: https://algorithmxlr8.io/languages/cpp/module-21-exception-handling/cpp-try-catch-throw-basics

### Exceptions

throw, catch and exception safety guarantees.

Lesson: https://algorithmxlr8.io/languages/cpp/module-21-exception-handling/cpp-exception-hierarchy

### std

optional and std::expected :: Return values that may fail without exceptions.

- *official*: [std::expected](https://en.cppreference.com/w/cpp/utility/expected)

### noexcept

Document and enforce functions that do not throw.

Lesson: https://algorithmxlr8.io/languages/cpp/module-21-exception-handling/cpp-noexcept-specifier

### Assertions

Contracts and static_assert for invariants.

### Error codes *(opt)*

Used in systems and embedded code.

## 8. Modern C++ Features

### Overview *(rec)*

What changed from C++11 to C++23.

Lesson: https://algorithmxlr8.io/languages/cpp/module-23-modern-c-features/cpp-auto-keyword

- *official*: [C++ compiler support](https://en.cppreference.com/w/cpp/compiler_support)

### C++11 and 14

auto, lambdas, move and smart pointers.

Lesson: https://algorithmxlr8.io/languages/cpp/module-23-modern-c-features/cpp-lambda-expressions-deep-dive

### C++17

structured bindings, optional, variant and string_view.

Lesson: https://algorithmxlr8.io/languages/cpp/module-23-modern-c-features/cpp-structured-bindings

### C++20

concepts, ranges, coroutines, modules and spaceship operator.

### C++23

std::expected, std::print, deducing this and more.

### Modules

Replace headers for faster builds, as tool support matures.

### Reflection and contracts *(opt)*

Features being added in upcoming standards.

### More

#### checkpoint

Checkpoint: Modern C++. You can write clean C++20 code with ranges, concepts and smart pointers.

## 9. Build Systems

### Overview *(rec)*

Compile real projects with many files.

Lesson: https://algorithmxlr8.io/languages/cpp/module-25-advanced-topics/cpp-header-files-and-compilation-units

- *official*: [CMake](https://cmake.org/documentation/)

### CMake

The de facto build system generator.

### Dependency management

vcpkg or Conan fetch third party libraries.

- *official*: [vcpkg](https://vcpkg.io/)
- *official*: [Conan](https://conan.io/)

### Ninja and Make

Fast build backends.

### Static and shared libraries

Link and export code properly.

### Bazel *(alt)*

Scalable builds for very large repos.

- *official*: [Bazel](https://bazel.build/)

### Precompiled headers and ccache *(opt)*

Speed up builds.

## 10. Concurrency

### Overview *(rec)*

Use many cores correctly.

Lesson: https://algorithmxlr8.io/concurrency/introduction-to-concurrency

- *official*: [Concurrency support](https://en.cppreference.com/w/cpp/thread)

### Threads

std::thread and std::jthread.

Lesson: https://algorithmxlr8.io/languages/cpp/module-24-multithreading/cpp-std-thread-basics

### Mutexes and locks

lock_guard, scoped_lock and condition variables.

Lesson: https://algorithmxlr8.io/languages/cpp/module-24-multithreading/cpp-mutex-and-locks

### Atomics and memory model

Lock free operations and ordering.

Lesson: https://algorithmxlr8.io/concurrency/cpp-cpp-memory-model

### Futures and async

Task style parallelism.

Lesson: https://algorithmxlr8.io/languages/cpp/module-24-multithreading/cpp-std-async-and-futures

### Parallel algorithms

Execution policies for the standard algorithms.

### Coroutines

C++20 coroutines for async code.

### Thread pools *(opt)*

Reuse threads for many tasks.

Lesson: https://algorithmxlr8.io/concurrency/thread-pool-pattern

## 11. Testing and Debugging

### Overview *(rec)*

Find bugs before users do.

Lesson: https://algorithmxlr8.io/lld/unit-testing-and-testability

### GoogleTest

A widely used unit testing framework.

- *official*: [GoogleTest](https://google.github.io/googletest/)

### Catch2 *(alt)*

A header friendly test framework.

- *official*: [Catch2](https://github.com/catchorg/Catch2)

### Debuggers

gdb, lldb and IDE debuggers.

### Sanitizers

AddressSanitizer and UndefinedBehaviorSanitizer catch memory bugs.

Lesson: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-memory-leaks

- *official*: [Sanitizers](https://github.com/google/sanitizers)

### Valgrind

Memory error and leak detection.

Lesson: https://algorithmxlr8.io/languages/cpp/module-17-memory-management/cpp-memory-leaks

- *official*: [Valgrind](https://valgrind.org/)

### Static analysis *(opt)*

clang tidy and cppcheck.

- *official*: [clang-tidy](https://clang.llvm.org/extra/clang-tidy/)

### Benchmarking *(opt)*

Google Benchmark for micro benchmarks.

## 12. Performance

### Overview *(rec)*

Make it fast after making it correct.

### Profiling

perf, VTune and flame graphs.

### Cache and data layout

Contiguous data beats pointer chasing.

- *article*: [CPU cache](https://en.wikipedia.org/wiki/CPU_cache)

### Compiler optimizations

O2, O3, LTO and PGO.

### SIMD

Vectorize hot loops.

### Inline assembly *(opt)*

Rarely needed but sometimes valuable.

## 13. Libraries and Domains

### Overview *(rec)*

Where C++ is used.

### Boost

A large collection of peer reviewed libraries.

- *official*: [Boost](https://www.boost.org/)

### Networking

Asio for async sockets.

- *official*: [Asio](https://think-async.com/Asio/)

### Game development

Unreal Engine and SDL.

- *official*: [Unreal Engine](https://dev.epicgames.com/documentation/en-us/unreal-engine)

### Graphics

Vulkan, OpenGL and DirectX.

- *official*: [Vulkan](https://www.vulkan.org/)

### Qt

Cross platform GUI applications.

- *official*: [Qt](https://doc.qt.io/)

### Embedded *(opt)*

Microcontrollers and real time systems.

### Competitive programming *(opt)*

Practice algorithms with the STL.

Lesson: https://algorithmxlr8.io/dsa-topic/which-language-for-dsa

### More

#### checkpoint

Checkpoint: Real projects. You can build, test and profile a multi file C++ application.

## FAQ

**Should I learn C first?**

No. Modern C++ is taught best on its own. Knowing some C helps with pointers and memory, but starting with C habits can teach you patterns that modern C++ avoids.

**Which standard should I target?**

C++20 is widely supported and a safe baseline. Use C++23 features where your compiler supports them. Check cppreference for compiler support tables.

**Why does C++ have a reputation for being hard?**

It has many features, a long history and few guard rails. Following modern guidelines such as RAII, smart pointers and the standard library removes most of the pain.

**Is Rust replacing C++?**

Rust is growing in new systems code, but the existing C++ code base is enormous and C++ remains dominant in games, finance and scientific computing. Jobs are plentiful for people who write safe, modern C++.

## Related roadmaps

- [game-developer](game-developer.md)
- [rust](rust.md)
- [datastructures-and-algorithms](datastructures-and-algorithms.md)

