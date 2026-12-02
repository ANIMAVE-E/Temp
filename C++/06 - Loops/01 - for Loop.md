# for Loop

*C++ › Loops*

Source: https://algorithmxlr8.io/languages/cpp/module-6-loops/cpp-for-loop

Module 5 covered making decisions. This module covers **repetition**, and the `for` loop is the form you will write most often.  
  
What makes it distinctive is that it gathers the three things every counted loop needs, a starting point, a stopping condition and a step, into one line at the top. Everything you need to know about how many times the loop runs is visible in a single place.

---

## 1. The Three Parts

A `for` loop header has three sections separated by semicolons. The **initialiser** runs once before anything else. The **condition** is tested before every iteration, including the first. The **update** runs after each iteration, just before the condition is tested again.

![The initialiser running once, then the condition, body and update cycling until the condition becomes false](images/cpp-for-loop/1785587862575-835107740.png)

*Init once, then condition, body and update in a cycle until the condition fails.*

```cpp
#include <iostream>
using namespace std;

int main() {
    for (int i = 0; i < 5; i++) {
        cout << i << " ";
    }
    cout << endl;    // 0 1 2 3 4

    // counting down
    for (int i = 5; i > 0; i--) {
        cout << i << " ";
    }
    cout << endl;    // 5 4 3 2 1

    // stepping by two
    for (int i = 0; i < 10; i += 2) {
        cout << i << " ";
    }
    cout << endl;    // 0 2 4 6 8

    return 0;
}
```

Note that the condition is checked *before* the first iteration, so a loop whose condition is false at the start runs zero times.

---

## 2. The Counter's Scope

A variable declared in the initialiser exists only inside the loop. Once the loop finishes, the name is gone, which means you can use `i` again in the next loop without any conflict.

![A counter declared in the loop header existing only within the loop and disappearing afterwards](images/cpp-for-loop/1785587862577-920113808.png)

*The counter's lifetime matches the loop that needs it, which is exactly right.*

```cpp
#include <iostream>
using namespace std;

int main() {
    for (int i = 0; i < 3; i++) {
        cout << i;
    }
    // cout << i;   // error, i does not exist here

    for (int i = 0; i < 3; i++) {   // fine, a completely new i
        cout << i;
    }

    // declare it outside if you need the value afterwards
    int j;
    for (j = 0; j < 10 && j * j < 50; j++) { }
    cout << "\nstopped at " << j << endl;

    return 0;
}
```

This is the same scoping principle from Module 2. Keeping a variable in the smallest block that needs it is one of the most reliable habits in C++.

---

## 3. Off-by-One Errors

The single most common loop bug is a condition using `<=` where it should use `<`. Starting at 0 and running while `i < n` gives exactly `n` iterations with indices 0 to `n - 1`, which matches how arrays are indexed.

![A condition using less than running the correct number of times compared with less than or equal running one extra and going out of bounds](images/cpp-for-loop/1785587862577-72502157.png)

*One character decides whether the last index is valid or one past the end.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[5] = {10, 20, 30, 40, 50};

    // correct, indices 0 to 4
    for (int i = 0; i < 5; i++) {
        cout << arr[i] << " ";
    }

    // wrong, also touches index 5 which does not exist
    // for (int i = 0; i <= 5; i++) {
    //     cout << arr[i] << " ";
    // }

    return 0;
}
```

> **Out of bounds is not an error in C++**
>
> Reading arr[5] on a five element array does not throw and does not crash reliably. It reads whatever happens to be in memory there, so the program often appears to work and fails somewhere unrelated later.

---

## 4. Any Part Can Be Left Out

All three sections are optional. Omitting the condition means it is treated as permanently true, which produces a deliberate infinite loop that must be exited with `break`. This is the idiomatic way to write a loop whose exit condition is checked in the middle.

![A for loop with all three sections empty producing an infinite loop that requires a break to exit](images/cpp-for-loop/1785587862577-360944706.png)

*An empty condition is treated as true, so the loop only ends at a break.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int total = 0;

    for (;;) {                    // infinite, exits via break
        int value;
        if (!(cin >> value)) break;
        total += value;
    }

    // initialiser omitted, counter declared outside
    int i = 0;
    for (; i < 5; i++) { }

    // update omitted, done inside the body instead
    for (int j = 0; j < 5;) {
        j += 2;
    }

    cout << total << endl;
    return 0;
}
```

---

## 5. The Stray Semicolon

Putting a semicolon immediately after the loop header makes the body an **empty statement**. The loop then runs to completion doing nothing, and the block that follows executes exactly once. It compiles cleanly and the behaviour is completely wrong.

![A semicolon after the loop header creating an empty body, so the loop spins and the following block runs once](images/cpp-for-loop/1785587862578-556459278.png)

*The braces that look like the body are simply the next statement after the loop.*

```cpp
#include <iostream>
using namespace std;

int main() {
    // bug: prints 5 once, not 0 1 2 3 4
    for (int i = 0; i < 5; i++);
    {
        cout << "runs once" << endl;
    }

    // correct
    for (int i = 0; i < 5; i++) {
        cout << i << " ";
    }

    return 0;
}
```

> **Compilers can catch this**
>
> Building with -Wall on GCC or Clang produces a warning about an empty body in a for statement. It is one of several reasons to have warnings on from your very first program.

---

## 6. Key Takeaways

- A **for loop** puts the initialiser, condition and update in one header, so the whole shape of the repetition is visible at a glance.
- The **initialiser runs once**, the condition is tested before every iteration including the first, and the update runs after each body.
- A counter declared in the header is **scoped to the loop** and disappears afterwards.
- Use `i < n` rather than `i <= n` for arrays. Going out of bounds in C++ is undefined behaviour, not an error.
- All three sections are **optional**, and a stray semicolon after the header creates an empty body that compiles cleanly and does the wrong thing.

---
