# Ternary Operator

*C++ › Operators*

Source: https://algorithmxlr8.io/languages/cpp/module-3-operators/cpp-ternary-operator

Every earlier topic in this module dealt with computing or combining values. The **ternary operator**, sometimes called the conditional operator, is the one operator in C++ that actually chooses **which** of two values an expression should produce, based on a condition, all packed into a single expression rather than a full if-else statement.  
  
It is the only operator in the entire language that takes **three** operands, which is exactly where its name comes from. Used well it makes short, simple choices genuinely more compact and readable, used poorly, especially nested inside itself, it becomes one of the more notorious readability anti-patterns in C++ code.

---

## 1. The Syntax: condition ? a : b

The ternary operator's syntax is condition **?** valueIfTrue **:** valueIfFalse. The condition is evaluated first, exactly like an if statement's condition, and the whole expression then evaluates to valueIfTrue when the condition is true, or valueIfFalse when it is false. Only one of the two value expressions is ever actually evaluated, the other is skipped entirely, similar in spirit to the short-circuit evaluation covered for logical operators earlier in this module.

![A condition being tested, producing the value before the colon when true and the value after the colon when false](images/cpp-ternary-operator/1784628009451-217536839.png)

*The ternary operator evaluates its condition once and then produces exactly one of its two possible values.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int age = 20;

    string category = (age >= 18) ? "adult" : "minor";
    cout << "category: " << category << endl; // adult

    return 0;
}
```

---

## 2. Ternary vs a Full if-else

A ternary expression and a full if-else statement can express the exact same decision, but they are used for different purposes. A ternary is an **expression** that directly produces a value, ideal when that value is immediately going to be assigned, returned, or passed along. A full if-else is a **statement**, better suited when each branch needs to do more than compute one value, such as running several lines of logic or calling multiple functions.

![A ternary expression fitting on one line and directly producing a value, compared with a full if else spanning several lines and assigning inside each branch, both reaching the same outcome](images/cpp-ternary-operator/1784628014571-712678323.png)

*A ternary and an equivalent if else reach the same result, the ternary is more compact when only a value needs choosing.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int score = 72;

    // Ternary: compact, appropriate because only a value is being chosen
    string result1 = (score >= 60) ? "pass" : "fail";

    // Equivalent full if-else: more verbose for this same simple case
    string result2;
    if (score >= 60) {
        result2 = "pass";
    } else {
        result2 = "fail";
    }

    cout << result1 << " " << result2 << endl; // pass pass

    return 0;
}
```

> **Use the one that matches what the branches actually do**
>
> A useful rule of thumb: reach for a ternary when the entire purpose of the decision is producing one value to use immediately, and reach for a full if-else the moment either branch needs more than that single expression, such as printing a message, updating multiple variables, or calling a function with a side effect.

---

## 3. The Type Rule: Both Branches Must Be Compatible

A real C++ specific rule worth knowing: the two value expressions in a ternary, valueIfTrue and valueIfFalse, must have **compatible types**, because the overall ternary expression itself has exactly one type, determined by combining the two branches. If both branches are int, the result is int. If one branch is int and the other is double, the same usual arithmetic conversions from the Arithmetic Operators topic apply, and the int branch is converted up to double so the whole expression consistently has type double.  
  
If the two branches produce genuinely unrelated types with no sensible common type between them, the code simply fails to compile, this is enforced by the compiler, not left as a runtime surprise.

![Two branches of the same type compiling fine, an int branch and a double branch being converted to a common double, and two wildly unrelated types producing a compile error](images/cpp-ternary-operator/1784628019751-946008040.png)

*The compiler must be able to find one consistent type for a ternary expression from its two branches, or the code will not compile.*

```cpp
#include <iostream>
using namespace std;

int main() {
    bool useDouble = true;

    // Both branches are numeric, common type ends up double
    double value = useDouble ? 3 : 4.5; // 3 is converted to double here
    cout << "value: " << value << endl;

    // This would not compile, an int and a string have no common type:
    // auto broken = useDouble ? 3 : string("four");

    return 0;
}
```

---

## 4. Readability Limits: Do Not Nest Ternaries

A genuine anti-pattern worth calling out directly: writing a ternary **inside** another ternary's branch, such as a ? b : (c ? d : e). This compiles and runs fine, but reads left to right with no visual structure showing which condition controls which outcome, and adding a third or fourth level makes it dramatically worse. Code like this is a common source of real, confusing bugs during later maintenance, when someone has to work out which branch actually fires under which condition.  
  
A plain if-else ladder, covered in the upcoming Conditional Statements module, or a switch statement for a fixed set of cases, is almost always clearer than a nested ternary once more than one decision is genuinely involved. Save the ternary for a single, simple, one-level choice.

![A ternary nested inside another ternary reading left to right with no clear structure, compared with a plain if else ladder being far clearer for the same decision](images/cpp-ternary-operator/1784628017096-849312466.png)

*Nesting ternaries inside each other is a real readability anti-pattern, a plain if else ladder communicates the same logic far more clearly.*

```cpp
// Anti-pattern, avoid writing this, hard to read at a glance:
// string grade = (score >= 90) ? "A" : (score >= 80) ? "B" : (score >= 70) ? "C" : "F";

#include <iostream>
using namespace std;

int main() {
    int score = 85;
    string grade;

    // Clearer, even though it is a few lines longer:
    if (score >= 90) {
        grade = "A";
    } else if (score >= 80) {
        grade = "B";
    } else if (score >= 70) {
        grade = "C";
    } else {
        grade = "F";
    }

    cout << "grade: " << grade << endl;
    return 0;
}
```

> **One level is fine, two or more is a warning sign**
>
> A single, unnested ternary used to pick between two clearly related values is genuinely good, idiomatic C++. The moment a second ternary shows up nested inside either branch of the first, that is a strong signal to switch to an if-else ladder or a switch statement instead, both covered in full in the next few modules of this course.

---

## 5. A Real Use Case

A pass/fail check against a passing mark is a natural, everyday fit for a ternary, exactly one condition, exactly two possible outcomes, and the result is used immediately.

![A score compared against a passing mark, producing pass when it meets or exceeds the mark and fail otherwise](images/cpp-ternary-operator/1784628023088-943632228.png)

*A single clean condition with exactly two outcomes is precisely the situation the ternary operator was designed for.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int score = 58;
    int passingMark = 60;

    cout << "Result: " << (score >= passingMark ? "Pass" : "Fail") << endl; // Fail

    return 0;
}
```

---

## 6. Key Takeaways

- The **ternary operator**, condition ? valueIfTrue : valueIfFalse, is the only operator in C++ that takes three operands, and it directly produces a value rather than executing a block of statements.
- Prefer a ternary when only a **value** needs choosing, prefer a full if-else when either branch needs to do more than that.
- The two branches of a ternary must have a **compatible type**, the compiler determines one overall type for the whole expression, or the code fails to compile.
- **Nesting a ternary inside another ternary** is a genuine anti-pattern, it compiles but reads poorly and is a common source of maintenance bugs, an if-else ladder or switch is almost always clearer once more than one decision is involved.
- A ternary is at its best for exactly one clean condition with exactly two outcomes, used immediately, such as a simple pass or fail check.
