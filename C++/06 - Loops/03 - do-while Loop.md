# do-while Loop

*C++ › Loops*

Source: https://algorithmxlr8.io/languages/cpp/module-6-loops/cpp-do-while-loop

A `while` loop tests before running, so it can execute zero times. The **do-while** loop inverts that: it runs the body first and tests afterwards, which guarantees *at least one* iteration.  
  
It is the least used of the three loop forms, and for one specific shape of problem it is clearly the right one.

---

## 1. Run First, Test After

The body executes, then the condition is evaluated. If it is `true`, the body runs again. The important consequence is that the condition may depend on something the body produces, which is impossible in a `while` loop without duplicating code.

![The body running first and the condition being tested afterwards, repeating while the condition holds](images/cpp-do-while-loop/1785587863093-17277430.png)

*The test happens at the bottom, which is why the body always runs at least once.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int i = 0;

    do {
        cout << i << " ";
        i++;
    } while (i < 5);
    cout << endl;      // 0 1 2 3 4

    return 0;
}
```

---

## 2. At Least Once, Always

Even when the condition is false from the start, the body still runs one time. That is the entire distinguishing feature and it is what makes `do-while` suitable for anything that must happen before you can decide whether to repeat.

![A while loop running zero or more times compared with a do-while running one or more times](images/cpp-do-while-loop/1785587863094-664876410.png)

*Zero or more against one or more is the whole difference.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 100;

    while (x < 5) {
        cout << "while body" << endl;    // never runs
    }

    do {
        cout << "do-while body" << endl;  // runs once
    } while (x < 5);

    return 0;
}
```

---

## 3. Input Validation

The natural fit is asking for input and repeating until it is acceptable. You must ask at least once before you can possibly know whether the answer is valid, which is exactly the shape `do-while` expresses.

![A prompt and read happening first, with the loop repeating only while the input is invalid](images/cpp-do-while-loop/1785587863095-374575677.png)

*You cannot test the input before you have asked for it, so the test belongs at the bottom.*

```cpp
#include <iostream>
#include <limits>
using namespace std;

int main() {
    int age;

    do {
        cout << "Enter your age (1-120): ";
        cin >> age;

        if (cin.fail()) {
            cin.clear();
            cin.ignore(numeric_limits<streamsize>::max(), '\n');
            age = -1;
        }
    } while (age < 1 || age > 120);

    cout << "Thank you" << endl;
    return 0;
}
```

Writing this as a `while` loop requires either duplicating the prompt before the loop or using a `while (true)` with a `break`. Both work and both say less clearly what is going on.

---

## 4. Menu Loops

The same reasoning applies to a menu. The menu must be shown and a choice read before the program can know whether the user picked quit, so the test naturally belongs at the bottom.

![A menu displayed and a choice read each time, with the loop repeating until the quit option is selected](images/cpp-do-while-loop/1785587863094-521471163.png)

*Show, read, then decide whether to go round again.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int choice;

    do {
        cout << "1. Add\n2. Remove\n3. List\n0. Quit\n> ";
        cin >> choice;

        switch (choice) {
            case 1: cout << "Adding" << endl; break;
            case 2: cout << "Removing" << endl; break;
            case 3: cout << "Listing" << endl; break;
            case 0: cout << "Goodbye" << endl; break;
            default: cout << "Unknown option" << endl;
        }
    } while (choice != 0);

    return 0;
}
```

---

## 5. The Required Semicolon

A `do-while` is the only loop that needs a semicolon after it. The closing `while (condition)` is part of the statement rather than the start of a new one, so it must be terminated like any other statement.

![A do-while ending with a semicolon compiling correctly while one without it fails](images/cpp-do-while-loop/1785587863095-368773752.png)

*It is a statement, so it needs its terminator, unlike for and while.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int i = 0;

    do {
        i++;
    } while (i < 5);       // semicolon is required

    // while (i < 10) {
    //     i++;
    // }                    // no semicolon here

    return 0;
}
```

> **Use it sparingly**
>
> A do-while is genuinely clearer for validation and menus. Everywhere else, a for or while loop is more familiar to read, and putting the condition at the bottom means someone scanning the code sees the body before they know what governs it.

---

## 6. Key Takeaways

- A **do-while loop** runs its body first and tests the condition afterwards, guaranteeing at least one iteration.
- That guarantee is the whole difference: `while` runs **zero or more** times, `do-while` runs **one or more**.
- It fits naturally where the test depends on something the body produces, such as **input validation** and **menu loops**.
- It is the only loop that requires a **semicolon** after the closing condition.
- Prefer `for` or `while` elsewhere, because a condition at the bottom is harder to spot when reading.

---
