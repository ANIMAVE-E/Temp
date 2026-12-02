# Variables in C++

*C++ › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/cpp/module-2-variables-and-data-types/cpp-variables-in-c

Every C++ program that does anything meaningful needs to store data somewhere while it runs, a user's age, a product's price, the result of a calculation. A **variable** is the basic tool C++ gives you to do exactly that: a named location in memory that holds a value you can read and change while the program runs.  
  
This topic is the true starting point of this module and much of the rest of the course. Every data type, every operator, and every function parameter covered later ultimately comes down to variables: how they are declared, what type they hold, and how carefully they are initialized.

Coming from a language like Python, where you can write x equals 5 and simply start using x, C++ asks for one extra piece of information every single time: what **type** of value x is allowed to hold. This is not extra ceremony for its own sake, it is what lets the compiler catch entire categories of mistakes before your program ever runs, and it is the first real difference this course covers between how C++ and Python think about data.

---

## 1. Declaring a Variable

A variable declaration in C++ has two required parts: a **type** and a **name**. The type tells the compiler how much memory to set aside and how to interpret the bits stored there, the name is how your code refers to that memory afterward.  
  
Once a variable is declared with a given type, that type is fixed for the variable's entire lifetime, it can never later hold a value of a different, incompatible type without an explicit conversion.

```cpp
int age;      // an int named age, no value yet
double price; // a double named price, no value yet
char grade;   // a char named grade, no value yet
```

![A variable as a labeled memory box with a type, a name, and a value](images/cpp-variables-in-c/1784626496630-207447743.png)

*Declaring a variable reserves a named box in memory with a fixed type. The value slot is still empty at this point.*

In Python, by contrast, a name is just a label you attach to whatever value you assign it, and that same name can be reattached to a value of a completely different type later without the language objecting at all. C++ does not allow this: once age is declared as an int, it can only ever hold whole numbers for the rest of its lifetime.

| Aspect | C plus plus | Python |
|---|---|---|
| Type declaration | Required explicitly at declaration | Inferred automatically from the assigned value |
| Changing type later | Not allowed, a variable keeps its declared type for its lifetime | Allowed, a name can be rebound to a value of a different type |
| When type mismatches are caught | At compile time, before the program ever runs | At run time, only when the mismatched line actually executes |

> **Why the extra typing pays off**
>
> Requiring an explicit type up front feels like more work at first, but it lets the compiler reject an enormous number of mistakes, like accidentally treating a price as text, before the program ever runs. This tradeoff, more upfront structure in exchange for earlier error detection, shows up again and again throughout C++.

---

## 2. Declaration vs Initialization

**Declaration** and **initialization** are two distinct steps that C++ lets you perform separately or combined into one line. Declaration reserves the named memory and fixes its type. Initialization is the act of giving that memory its first real value.

```cpp
int age;       // declaration only, no value yet
age = 25;      // separate assignment, now age holds 25

int score = 100; // declaration and initialization combined, the common style
```

![A timeline showing a variable being declared, then later initialized](images/cpp-variables-in-c/1784626498471-107055477.png)

*Declaring age and initializing it are two separate moments. Combining them into one line, as with score above, is the style used throughout this course.*

Writing the declaration and the initialization on the same line, as with score above, is generally the better habit. It removes the awkward window between declaration and the first assignment, a window that, as the next section shows, is genuinely risky in C++.

---

## 3. Uninitialized Variables: A Real Danger

This is one of C++'s most important, and most honestly dangerous, behaviors to understand early. When you declare a local variable of a fundamental type like int or double without giving it a value, C++ does **not** automatically set it to zero. The memory location simply contains whatever bits happened to be left there by whatever used that memory before, effectively a random, unpredictable value.  
  
This is different from Java, where every field is automatically zero-initialized, and where the compiler outright refuses to compile code that reads a local variable before it has definitely been assigned. C++ offers no such safety net for local variables of fundamental types, it trusts the programmer completely.

```cpp
#include <iostream>
using namespace std;

int main() {
    int score; // declared, but never initialized
    cout << "Uninitialized score: " << score << endl;
    // undefined behavior: this could print 0, a huge random number,
    // a negative number, or anything else, depending on what was
    // in that memory location before
    return 0;
}
```

![A memory cell for an uninitialized variable containing leftover, unpredictable bits](images/cpp-variables-in-c/1784626500288-631800122.png)

*An uninitialized local variable in C plus plus does not start at zero. It holds whatever leftover bits were already sitting in that memory location.*

> **This is undefined behavior, not a feature**
>
> Reading an uninitialized variable is classified as undefined behavior by the C plus plus standard, meaning the language makes no promise at all about what happens. In practice it usually just prints a strange number, but in principle anything is allowed, including a crash. Never rely on an uninitialized value for anything, and always give a variable a starting value at the point you declare it.

> **A cheap habit that prevents real bugs**
>
> The fix costs nothing: always write int score = 0; instead of int score;. Getting into this habit early avoids an entire category of bugs that are notoriously hard to track down later, since the exact garbage value can differ between runs, machines, or compiler optimization levels.

---

## 4. Naming Rules and Conventions

A C++ variable name, formally called an **identifier**, must follow a few strict rules. It can contain letters, digits, and underscores, but it cannot start with a digit. It cannot be one of C++'s reserved keywords, like int or float or return, since those words already mean something fixed to the compiler. Names are also case-sensitive, so score and Score are two completely different variables.

| Name | Valid | Why |
|---|---|---|
| totalPrice | Yes | Starts with a letter, uses standard camelCase |
| _count | Yes | Starts with an underscore, which is allowed |
| 2ndPlace | No | Starts with a digit, not allowed |
| float | No | float is a reserved keyword, already meaningful to the compiler |
| user-id | No | A hyphen is not a valid identifier character |

![Examples of valid and invalid C plus plus variable names](images/cpp-variables-in-c/1784626502042-474407049.png)

*Valid names start with a letter or underscore and avoid reserved keywords. Invalid names either start with a digit or collide with a keyword the compiler already understands.*

> **Pick a style and stay consistent**
>
> C plus plus itself does not enforce a naming style beyond the rules above. camelCase, like totalScore, and snake_case, like total_score, are both extremely common in real codebases. What actually matters is consistency: pick one convention for a given project and use it everywhere.

---

## 5. Assigning and Reassigning Values

A variable that is not declared with const, a keyword covered in detail in the Constants and Literals topic later in this module, can be reassigned as many times as the program needs. The variable's type never changes, only the value stored in it does.

```cpp
int score = 10;
score = 45;           // score now holds 45, overwriting 10
score = score - 5;    // score now holds 40, computed from its own old value
```

![The same variable holding three different values over time as it is reassigned](images/cpp-variables-in-c/1784626503575-376005497.png)

*Reassignment overwrites the value stored in the same named box. The type stays fixed, only the value changes.*

---

## 6. A Real Example: Tracking a Shopping Cart Total

Putting declaration, initialization, and reassignment together, here is a small, realistic program that tracks a running total as items are added to a shopping cart, a genuine use case for ordinary variables.

```cpp
#include <iostream>
using namespace std;

int main() {
    double cartTotal = 0.0;   // declared and initialized to zero, a good habit
    double itemOne = 19.99;
    double itemTwo = 8.50;

    cartTotal = cartTotal + itemOne;  // add the first item
    cartTotal = cartTotal + itemTwo;  // add the second item

    cout << "Cart total: " << cartTotal << endl;
    return 0;
}
```

Notice that cartTotal starts at 0.0 rather than being left uninitialized, exactly the safe habit the previous section recommended. Each addition simply reassigns cartTotal to a new value computed from its own previous value.

---

## 7. Key Takeaways

- A **variable** is a named memory location with a fixed **type**, declared with that type up front, unlike Python's dynamic typing.
- **Declaration** reserves the memory and fixes the type, **initialization** gives it its first value, and combining both on one line is the safer habit.
- An uninitialized local variable of a fundamental type in C plus plus holds an unpredictable leftover value, reading it is undefined behavior, always initialize explicitly.
- Identifiers must start with a letter or underscore, cannot start with a digit, cannot be a reserved keyword, and are case-sensitive.
- A variable without const can be reassigned freely, its type never changes, only its stored value does.
- The next topic, Fundamental Data Types, looks closely at exactly what int, double, char, and the other built-in types actually are and how large a value each can hold.

![Declare, initialize, use, and reassign as the four core steps of working with a variable](images/cpp-variables-in-c/1784626505078-761655671.png)

*The full lifecycle of a variable in C plus plus: declare it with a type, give it an initial value, use it in expressions, and reassign it as the program needs.*
