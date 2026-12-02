# Keywords and Identifiers

*Java › Introduction to Java*

Source: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/keywords-and-identifiers

Every Java program is built from two kinds of words: a fixed set the language reserves for itself, and the names you invent yourself for classes, methods, and variables. Mixing these up is one of the very first walls almost every beginner hits.  
This topic covers exactly which words belong to Java, which names are legal for you to create, and the naming conventions the entire Java ecosystem quietly agrees on.

---

## 1. What Is a Keyword

A **keyword** is a word that has a fixed, special meaning to the Java language itself, built directly into its grammar. Keywords are **reserved**, meaning you can never use one as the name of a variable, method, class, or anything else you define.

![Java keywords group naturally into categories: data types, control flow, access modifiers, class related words, and exception handling](images/keywords-and-identifiers/1784203191238-717742901.png)

*There are fifty reserved keywords in total, grouping them by purpose like this makes them far easier to remember than a flat alphabetical list.*

| Category | Keywords |
|---|---|
| Primitive types | boolean, byte, char, short, int, long, float, double, void |
| Control flow | if, else, switch, case, default, for, while, do, break, continue, return |
| Access modifiers | public, private, protected |
| Class and object related | class, interface, extends, implements, new, this, super, instanceof, enum, package, import |
| Other modifiers | static, final, abstract, synchronized, volatile, transient, native, strictfp |
| Exception handling | try, catch, finally, throw, throws, assert |

> **Two keywords that do nothing at all**
>
> const and goto are both reserved keywords in Java, but neither one is actually used by the language. They were reserved specifically to prevent C and C++ developers from accidentally using them as identifiers out of habit.

> **true, false, and null are not keywords**
>
> Officially, true, false, and null are classified as reserved literals rather than keywords, but the practical effect is identical: none of the three can ever be used as an identifier.

---

## 2. What Is an Identifier

An **identifier** is any name you choose yourself: a variable name, a method name, a class name, or a package name. Everywhere you see a name in Java code that is not one of the reserved keywords above, that name is an identifier.

```java
public class Billing {
    static final double TAX_RATE = 0.18;   // TAX_RATE is an identifier

    public static void main(String[] args) {
        double totalAmount = 250.0;        // totalAmount is an identifier
        System.out.println(totalAmount);
    }
}
```

---

## 3. Legal vs Illegal Identifiers

Java enforces a small, strict set of rules about what an identifier is allowed to look like. Break any one of them and javac reports a compile error before anything else about your code is even considered.

![A legal identifier must start with a letter, underscore, or dollar sign, followed by any number of letters, digits, underscores, or dollar signs](images/keywords-and-identifiers/1784203193291-990763218.png)

*The very first character has a stricter rule than every character after it, a digit is only allowed once at least one valid starting character exists.*

![totalAmount, _count, and $price are all legal identifiers; 2ndPlace, my order, and class are all illegal](images/keywords-and-identifiers/1784203194870-426091093.png)

*class fails for a different reason than the other two, it is not a formatting problem, it is a reserved keyword.*

| Identifier | Legal? | Reason |
|---|---|---|
| totalAmount | Yes | Starts with a letter, rest are letters. |
| _count | Yes | Starts with an underscore, which is allowed. |
| $price | Yes | Starts with a dollar sign, which is allowed, though rarely used by convention. |
| employee2 | Yes | Digits are allowed anywhere except as the first character. |
| 2ndPlace | No | Cannot start with a digit. |
| my order | No | Identifiers cannot contain spaces. |
| class | No | class is a reserved keyword, not available as an identifier. |

> **Identifiers are case sensitive**
>
> total, Total, and TOTAL are three completely different identifiers to Java. Declaring all three as separate variables in the same scope is legal, though doing so on purpose would be a genuinely confusing choice.

---

## 4. Naming Conventions in Practice

None of the conventions below are enforced by the compiler, they are conventions the entire Java community follows so that code from any developer, anywhere, reads consistently. Breaking them will still compile, it just looks immediately unfamiliar to anyone else reading it.

![Variables and methods use camelCase, classes and interfaces use PascalCase, constants use UPPER_SNAKE_CASE, and type parameters use a single letter](images/keywords-and-identifiers/1784203196452-808197661.png)

*These conventions are visible throughout the standard library itself, ArrayList and calculateInterest were both named following exactly these rules.*

```java
public class Order {
    static final int MAX_ITEMS = 50;      // constant: UPPER_SNAKE_CASE

    private int itemCount;                // field: camelCase

    public void addItem(String itemName) {  // method and parameter: camelCase
        itemCount++;
    }
}

interface Shippable {                    // interface: PascalCase
    void ship();
}
```

| Construct | Convention | Example |
|---|---|---|
| Variable or method | camelCase | calculateInterest, totalAmount |
| Class or interface | PascalCase (UpperCamelCase) | BankAccount, Runnable |
| Constant (static final) | UPPER_SNAKE_CASE | MAX_RETRIES, DEFAULT_TIMEOUT |
| Package | All lowercase | com.algoxlr8.dsa |
| Generic type parameter | A single uppercase letter | T, E, K, V |

---

## 5. Reserved Words That Trip Up Beginners

A very common beginner mistake is reaching for a keyword as a variable name because it happens to describe exactly what the variable holds. Wanting to name a variable **class** to hold a Class object, or **new**, or **this**, is a mistake nearly everyone makes at least once.

![Declaring int class = 5 fails to compile with an identifier expected error, while int clazz = 5 compiles without any issue](images/keywords-and-identifiers/1784203198111-642559174.png)

*The fix is almost always the same trick: add or change a letter so the name is no longer an exact match for a reserved keyword.*

```java
// This does not compile: class is reserved
// int class = 5;

// javac reports: <identifier> expected

// The conventional workaround:
Class<?> clazz = String.class;
System.out.println(clazz.getName());
```

> **Where "clazz" comes from**
>
> Because class is reserved, Java developers who need a variable to hold an actual java.lang.Class object almost universally name it clazz instead. This is such a common convention that seeing clazz in someone else's code is instantly recognizable as exactly that situation.

| Word you might want | Why it fails | Common workaround |
|---|---|---|
| class | Reserved keyword for class declarations | clazz |
| new | Reserved keyword for object creation | newValue, freshItem |
| this | Reserved keyword referring to the current object | self is not idiomatic in Java, rename to something descriptive instead |
| static | Reserved modifier keyword | staticValue, or better, a more descriptive name entirely |

---

## 6. Contextual Keywords: The Exception to "Reserved Forever"

A small number of newer words in Java, including **var**, **yield**, **record**, and **sealed**, behave like keywords only in specific positions in the grammar. Java calls these **contextual keywords**, and unlike true reserved keywords, they can still legally be used as ordinary identifiers everywhere else.

![True reserved keywords like class and this can never be identifiers anywhere, while contextual keywords like var and record are only special in certain positions](images/keywords-and-identifiers/1784203199605-978635974.png)

*This distinction exists so that newer Java features could be added without breaking any existing code that already used words like record as a variable name.*

```java
int var = 10;          // legal, var is only special as a local variable type inference keyword
int record = 20;        // legal, record is only special in a record declaration
System.out.println(var + record);
```

> **Why this distinction was added deliberately**
>
> When Java introduced var for local variable type inference, the language designers deliberately made it a contextual rather than reserved keyword, specifically so that any existing codebase already using var as a variable name would not suddenly stop compiling.

---

## 7. Key Takeaways

- Java has fifty reserved **keywords**, words with a fixed meaning to the language that can never be used as identifiers, grouped roughly into data types, control flow, access modifiers, class related words, and exception handling.
- An **identifier** must start with a letter, underscore, or dollar sign, followed by any number of letters, digits, underscores, or dollar signs, and cannot be a reserved keyword.
- Identifiers are case sensitive, total, Total, and TOTAL are three different names.
- Convention, not compiler enforcement, drives camelCase for variables and methods, PascalCase for classes and interfaces, and UPPER_SNAKE_CASE for constants.
- Wanting to use a keyword like class as a variable name is a common beginner mistake, with clazz as the standard, widely recognized workaround.
- Contextual keywords like var, yield, and record are only special in specific grammar positions, unlike true reserved keywords they remain legal as ordinary identifiers elsewhere.
