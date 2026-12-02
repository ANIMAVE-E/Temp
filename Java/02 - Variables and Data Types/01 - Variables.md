# Variables

*Java › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/java/module-2-variables-and-data-types/variables

Every Java program that does anything useful needs somewhere to keep track of data while it runs: a score, a username, a temperature reading.  
That somewhere is a **variable**. Understanding exactly what a variable is, and how Java actually treats one in memory, is the foundation everything else in this module builds on.

---

## 1. What a Variable Actually Is

A **variable** is a named location in memory that holds a value your program can read and change while it runs. Think of it as a labeled box: the label is the variable's name, and the box holds whatever value you put inside it.  
Once you give Java a variable name like **age**, you can refer to that name anywhere the variable is visible, and Java takes care of finding the right memory location behind the scenes.

![A labeled box named age holding the value 25](images/variables/1784202827242-739457160.png)

*A variable is just a name attached to a piece of memory that stores a value.*

Every variable in Java has three defining properties: a **type** (what kind of value it can hold, like a whole number or text), a **name** (how you refer to it in code), and a **value** (what is currently stored). Java is a **statically typed** language, which means you must commit to a variable's type up front, and that type can never change later.

---

## 2. Declaration vs Initialization

Beginners often use "declaring" and "initializing" a variable interchangeably, but Java treats them as two distinct steps, and the difference matters.  
**Declaration** tells the compiler a variable exists and reserves memory for it, by stating its type and name. **Initialization** is the separate act of putting an actual value into that reserved memory for the first time.

![Declaration reserves memory with a default, then initialization stores the real value](images/variables/1784202829326-616871305.png)

*Declaring int age; reserves space. Only age = 25; actually stores a usable value in it.*

```java
int age;        // declaration only, no usable value yet
age = 25;       // initialization: the first real value is stored

int score = 100; // declaration and initialization combined in one line
```

You can declare a variable without initializing it, but for **local variables**, the compiler will refuse to let you read that variable until it has been given a value. This is a deliberate safety net: Java will not let you accidentally use garbage data.

> **A compile error you will see constantly as a beginner**
>
> Trying to use a local variable before assigning it a value produces "variable age might not have been initialized". This is the compiler protecting you, not a bug. Always assign a starting value before you read a local variable.

---

## 3. How Memory Allocation Actually Works

When a method runs, Java sets aside a region of memory called a **stack frame** for that method call. Every local variable declared inside the method lives inside that frame, tagged with its type and current value.  
You do not need to manage this memory yourself, unlike languages such as C. Java's runtime allocates it automatically when the method starts, and reclaims it automatically the moment the method finishes.

![A stack frame for main holding three local variables: age, price, and ready, each with a type and value](images/variables/1784202831313-18481748.png)

*Each local variable occupies a small labeled slot inside the stack frame of the method that declared it.*

This intuition, "declaring a variable reserves a labeled slot of memory that disappears when the method ends", is enough to reason correctly about primitive variables for the rest of this course. Non-primitive types add one more layer, the heap, which the next topic covers in detail.

---

## 4. Assigning and Reassigning Values

Once a variable is declared, you can change its value as many times as you like using the assignment operator **=**, as long as the new value matches the variable's declared type. Each reassignment simply overwrites whatever was previously stored in that memory location, the old value is gone.

![score starts at 10, gets reassigned to 20, and the old value 10 is overwritten](images/variables/1784202835625-648412659.png)

*Reassignment does not create a new variable, it replaces the value inside the existing one.*

```java
int score = 10;
System.out.println(score); // 10

score = 20;
System.out.println(score); // 20, the 10 is gone
```

---

## 5. Naming Variables

Java enforces a small set of hard rules for variable names, and a much larger set of conventions that every professional codebase follows even though the compiler does not require them.  
The hard rules: a name must start with a letter, an underscore **_**, or a dollar sign **$**, followed by any combination of letters, digits, underscores, or dollar signs. Names cannot contain spaces, and cannot be one of Java's reserved keywords like **class** or **int**.

![Four rules for naming a variable: valid starting characters, no spaces or keywords, case sensitivity, camelCase convention](images/variables/1784202833460-248911220.png)

*Java is strict about what a legal identifier looks like, and equally strict conventions govern what a good one looks like.*

| Example | Valid? | Why |
|---|---|---|
| totalScore | Yes | Starts with a letter, follows camelCase convention. |
| _count | Yes | Starts with an underscore, legal but uncommon style. |
| 2ndPlace | No | Cannot start with a digit. |
| user name | No | Spaces are never allowed in an identifier. |
| class | No | class is a reserved keyword, not usable as a name. |

> **Naming convention that every Java codebase expects**
>
> Variable names use **camelCase**: lowercase for the first word, capitalized first letter for each following word, like **totalPrice** or **isReady**. Names should also be descriptive, prefer **userAge** over a bare **a**, since code is read far more often than it is written.

Java is also **case sensitive**, meaning **age**, **Age**, and **AGE** are three completely different variable names to the compiler. This trips up beginners coming from languages that are more forgiving about case.

---

## 6. A Real Example: Tracking a Shopping Cart Total

Here is a small, concrete example that uses everything covered so far: declaring variables with meaningful names, initializing them, and updating one as the program runs.

```java
public class Cart {
    public static void main(String[] args) {
        double itemPrice = 499.0;   // declared and initialized together
        int quantity = 3;
        double total;                // declared, not yet initialized

        total = itemPrice * quantity; // first real value assigned
        System.out.println("Total: " + total);

        quantity = 4;                 // reassignment
        total = itemPrice * quantity; // total is recomputed
        System.out.println("Updated total: " + total);
    }
}
```

Notice **total** is declared before it has a value, then assigned once **itemPrice** and **quantity** are both known. This pattern, declare first and assign once you have computed the real value, is extremely common in everyday Java code.

---

## 7. Variable Lifetime

A local variable's **lifetime** is the span of time it actually exists in memory: it begins the moment its declaration executes, and it ends the moment the enclosing method finishes running (or, more precisely, when the block it was declared in exits). This is different from **scope**, which is about where in the code a variable's name is visible, covered in depth later in this module.

![A variable is declared, initialized, used or updated, then goes out of scope and its memory is reclaimed](images/variables/1784202837380-32007882.png)

*A local variable is created, used, and automatically cleaned up, all within a single method call.*

> **Why this matters in practice**
>
> Because a method's local variables are recreated fresh on every call, you never need to manually reset them between calls the way you might in a language with persistent global state. Each call to a method gets its own brand new stack frame.

---

## 8. Key Takeaways

- A **variable** is a named memory location that holds a value of a specific, fixed type.
- **Declaration** reserves memory and states the type and name. **Initialization** is the separate act of storing the first real value.
- Local variables must be initialized before they are read, the compiler enforces this at compile time.
- Reassigning a variable overwrites its previous value, it does not create a new variable.
- Names must start with a letter, underscore, or dollar sign, and Java is case sensitive. The professional convention is **camelCase**.
- A local variable's lifetime runs from its declaration until the enclosing method or block finishes, at which point its memory is automatically reclaimed.
