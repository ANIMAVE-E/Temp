# switch Statement

*C++ › Conditional Statements*

Source: https://algorithmxlr8.io/languages/cpp/module-5-conditional-statements/cpp-switch-statement

An else-if ladder that compares one variable against a series of constants is common enough that C++ has a dedicated construct for it. The **switch statement** evaluates an expression once and jumps directly to the matching case.  
  
It is not merely shorter than a ladder. It compiles differently, it has a genuinely surprising default behaviour, and it accepts a narrower set of types, all of which this topic covers.

---

## 1. Evaluate Once, Jump Straight There

The expression in the parentheses is evaluated a single time, and control transfers directly to the matching `case` label. With a dense set of values the compiler can build a jump table, making the cost independent of how many cases there are.

![A switch evaluating its expression once and jumping directly to the matching case, running until a break](images/cpp-switch-statement/1785587444199-625154207.png)

*Unlike a ladder, no earlier conditions are tested on the way to the match.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int day = 3;

    switch (day) {
        case 1:
            cout << "Monday" << endl;
            break;
        case 2:
            cout << "Tuesday" << endl;
            break;
        case 3:
            cout << "Wednesday" << endl;
            break;
        default:
            cout << "Another day" << endl;
    }

    return 0;
}
```

---

## 2. Fall-through, the Behaviour Everyone Trips Over

A `case` label is a **jump target, not a block**. Once execution lands there, it keeps going through every following case until it meets a `break` or reaches the end of the switch. Omitting a `break` does not end the case, it runs the next one too.

![A missing break causing execution to continue through the following cases until a break or the end of the switch](images/cpp-switch-statement/1785587444199-419879408.png)

*The cases are labels in one block, not separate blocks, which is why execution continues.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int day = 1;

    switch (day) {
        case 1:
            cout << "Monday" << endl;      // runs
        case 2:
            cout << "Tuesday" << endl;     // also runs, no break above
        case 3:
            cout << "Wednesday" << endl;   // also runs
            break;
        default:
            cout << "Other" << endl;       // not reached
    }

    return 0;
}
```

> **A missing break is a silent bug**
>
> Nothing warns you by default and the program runs happily, producing extra output or extra side effects. Compiling with -Wimplicit-fallthrough turns accidental fall-through into a warning, and [[fallthrough]]; marks the deliberate cases.

---

## 3. Using Fall-through Deliberately

Because execution continues, several `case` labels can be stacked to share one block. This is the one genuinely useful application of fall-through and it is completely idiomatic.

![Several case labels stacked together sharing a single block of code followed by one break](images/cpp-switch-statement/1785587444200-70383142.png)

*Stacked labels are the intended way to give several values the same behaviour.*

```cpp
#include <iostream>
using namespace std;

int main() {
    char grade = 'B';

    switch (grade) {
        case 'A':
        case 'B':
        case 'C':
            cout << "Pass" << endl;
            break;
        case 'D':
        case 'F':
            cout << "Fail" << endl;
            break;
        default:
            cout << "Invalid grade" << endl;
    }

    return 0;
}
```

---

## 4. What You Can Switch On

The expression must be an **integral or enumeration type**. That covers `int`, `char`, `bool`, `short`, `long` and any `enum`. It does not cover `std::string`, `double` or any class type, and each case label must be a compile time constant.

![Integral and enum types being allowed in a switch while strings, doubles and ranges are not](images/cpp-switch-statement/1785587444200-408224063.png)

*The restriction exists because a jump table needs discrete compile time constants.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    // fine
    char c = 'x';
    switch (c) { case 'x': break; }

    enum Colour { Red, Green, Blue };
    Colour col = Green;
    switch (col) { case Green: break; default: break; }

    // will not compile
    // string s = "hello";
    // switch (s) { case "hello": break; }

    // ranges are not allowed either, use an else-if ladder
    // switch (score) { case >= 90: ... }

    return 0;
}
```

This is why the grading example from the previous topic has to stay an else-if ladder. Ranges cannot be expressed as case labels, and no amount of restructuring changes that.

---

## 5. default and Declarations Inside Cases

`default` catches every value no case matched. It is optional, and leaving it out means an unexpected value produces no output at all. There is also a rule worth knowing about declarations: a variable declared inside a case needs its own braces, otherwise its scope spans the whole switch and later cases can jump over its initialisation.

![A switch with no matching case falling through to default when present and doing nothing when absent](images/cpp-switch-statement/1785587444200-924001209.png)

*Without a default, an unhandled value is silent, which is much harder to notice than a wrong answer.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int code = 2;

    switch (code) {
        case 1: {
            int result = 10;             // braces give it its own scope
            cout << result << endl;
            break;
        }
        case 2: {
            int result = 20;             // fine, different scope
            cout << result << endl;
            break;
        }
        default:
            cout << "Unhandled code: " << code << endl;
    }

    return 0;
}
```

---

## 6. Key Takeaways

- A **switch** evaluates its expression once and jumps directly to the matching case, which can compile to a jump table.
- Cases are **labels, not blocks**. Without a `break`, execution falls through into the following cases.
- Deliberate fall-through with **stacked case labels** is the idiomatic way to give several values one behaviour.
- Only **integral and enum types** can be switched on, with compile time constant labels. Strings, doubles and ranges need an else-if ladder.
- **default** catches unmatched values, and variables declared inside a case need their own braces.

---
