# Scope of Variables

*Java › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/java/module-2-variables-and-data-types/scope-of-variables

Not every variable in a Java program is visible everywhere. A variable declared inside one method is completely invisible to another method, and a variable declared inside an if block disappears the moment that block ends.  
The region of code where a variable's name can actually be used is called its **scope**. Understanding scope precisely, and where Java draws its boundaries, prevents a whole category of "cannot find symbol" compiler errors and subtle bugs from shadowed names.

---

## 1. The Three Main Kinds of Scope

Java variables fall into three broad scope categories depending on where they are declared: **local scope** for variables declared inside a method or block, **instance scope** for non-static fields declared directly in a class, and **static (class) scope** for fields marked **static** in a class.

![Three scope categories: local inside a method or block, instance as a non-static field, static as a class-level field](images/scope-of-variables/1784203366218-510728105.png)

*Every variable in Java belongs to one of these three scopes, determined entirely by where it is declared.*

---

## 2. Local Scope

A **local variable** is declared inside a method (or a constructor, or a block), and its scope is limited to that exact method or block. It does not exist before its declaration line runs, and it stops existing the moment the enclosing method returns.

![A local variable total is declared inside calculateTotal, usable for the rest of the method, and ceases to exist once the method ends](images/scope-of-variables/1784203368465-322822631.png)

*A local variable is created fresh every time its method runs, and is completely gone once that method call finishes.*

```java
public class Order {
    public int calculateTotal(int price, int quantity) {
        int total = price * quantity; // local variable, scoped to this method
        return total;
    }

    public void printSomething() {
        // System.out.println(total); // compile error: total is not visible here
    }
}
```

> **Local variables from different methods never collide**
>
> Because local scope is limited to a single method, two completely different methods can each declare their own local variable named **total** with no conflict whatsoever. They are entirely separate variables that simply happen to share a name.

---

## 3. Instance Scope (Instance Fields)

A variable declared directly inside a class, but outside any method, and without the **static** keyword, is an **instance field**. Its scope is the entire class, every method in the class can read and modify it, but critically, every **object (instance)** of that class gets its own independent copy.

![An instance field balance declared in BankAccount, with account1 and account2 each holding their own separate copy](images/scope-of-variables/1784203370535-436999.png)

*Each object created from the class gets a completely independent copy of every instance field, changing one object never affects another.*

```java
public class BankAccount {
    double balance; // instance field, scoped to the whole class

    void deposit(double amount) {
        balance += amount; // visible from any method in this class
    }
}

BankAccount account1 = new BankAccount();
BankAccount account2 = new BankAccount();
account1.deposit(100);
System.out.println(account1.balance); // 100.0
System.out.println(account2.balance); // 0.0, a completely separate copy
```

---

## 4. Static (Class) Scope

A field marked **static** belongs to the **class itself**, not to any individual object. There is exactly one copy of a static field, shared by every object of that class, and it exists as soon as the class is loaded, even before any object has been created with **new**.

![A static field accountCount belongs to the class itself, shared by every BankAccount object rather than duplicated per object](images/scope-of-variables/1784203372070-89425000.png)

*A static field is one single shared value for the entire class, not a per-object copy like an instance field.*

```java
public class BankAccount {
    static int accountCount = 0; // one shared copy, belongs to the class
    double balance;

    BankAccount() {
        accountCount++; // every new account increments the one shared counter
    }
}

new BankAccount();
new BankAccount();
System.out.println(BankAccount.accountCount); // 2, shared across all objects
```

| Scope | Declared where | Belongs to | Copies |
|---|---|---|---|
| Local | Inside a method or block | That single method call | A fresh one, every call |
| Instance | In a class, no static keyword | Each individual object | One copy per object |
| Static (class) | In a class, with static keyword | The class itself | Exactly one, shared by all |

---

## 5. Block Scope

Java also enforces scope at the level of individual **blocks**, any region of code wrapped in curly braces **{ }**, such as an if statement, a for loop, or a while loop. A variable declared inside a block is only visible from its declaration to the closing brace of that block, even within the same method.

![A variable x declared inside an if block is visible only inside those braces, and does not exist once the block ends](images/scope-of-variables/1784203374013-807659131.png)

*Block scope is stricter than method scope, a variable declared inside an inner block disappears at that block's closing brace, well before the method itself ends.*

```java
public void checkScore(int score) {
    if (score >= 90) {
        String grade = "A"; // block scoped to this if statement
        System.out.println(grade);
    }
    // System.out.println(grade); // compile error, grade does not exist out here

    for (int i = 0; i < 3; i++) {
        int doubled = i * 2; // block scoped to this loop body
    }
    // System.out.println(doubled); // compile error, doubled does not exist out here
    // System.out.println(i);       // compile error, i does not exist out here either
}
```

> **The for loop counter is itself block scoped**
>
> A common surprise for beginners: the loop variable in **for (int i = 0; ...)** is scoped to the loop itself, including its body. It is not accessible after the loop ends, unlike languages where the loop counter leaks into the surrounding scope.

---

## 6. Variable Shadowing

**Shadowing** happens when a variable declared in an inner scope has the exact same name as a variable in an outer scope, most commonly a local variable (or a method parameter) sharing a name with an instance field. Inside that inner scope, the inner variable "wins", temporarily hiding the outer one.

![An instance field count and a local variable of the same name count inside a method, where the local one shadows the field](images/scope-of-variables/1784203375649-934968021.png)

*While the local variable is in scope, referring to its name refers to the local variable, not the instance field it shares a name with.*

```java
public class Counter {
    int count = 10; // instance field

    void resetLocally() {
        int count = 99; // shadows the instance field within this method
        System.out.println(count); // 99, the local variable
    }

    void printField() {
        System.out.println(count); // 10, no shadowing here, refers to the instance field
    }
}
```

> **Use this to disambiguate a shadowed field**
>
> When a constructor parameter deliberately shares a name with an instance field, a very common and idiomatic pattern, use **this.fieldName** to explicitly refer to the field instead of the shadowing parameter: **this.balance = balance;**.

```java
public class Account {
    double balance;

    Account(double balance) { // parameter shadows the field
        this.balance = balance; // this.balance is the field, balance is the parameter
    }
}
```

---

## 7. Scope vs Lifetime

It is easy to conflate **scope** with **lifetime**, but they answer different questions. **Scope** is about visibility: where in the source code can this variable's name legally be referenced. **Lifetime** is about existence in memory: how long does the variable actually occupy memory while the program runs.

![Scope answers where a name is visible in the code, lifetime answers how long the variable exists in memory, two different concepts](images/scope-of-variables/1784203377176-845754859.png)

*A variable's scope and its lifetime usually align closely for local variables, but they are conceptually distinct questions.*

For a local variable, scope and lifetime happen to coincide closely: it becomes visible and comes into existence at its declaration, and both end together when its enclosing block finishes. But for an instance field referenced through an object, the object (and its fields) can outlive any single method's scope, as long as some other reference to that object still exists elsewhere.

---

## 8. Key Takeaways

- Java variables have three main scopes: **local** (inside a method or block), **instance** (a non-static class field, one copy per object), and **static** (a class field, one copy shared by all objects).
- A local variable exists only from its declaration to the end of its enclosing method or block, it is created fresh on every call.
- A block, any region inside curly braces such as an if or for statement, has its own scope nested inside the enclosing method scope.
- **Shadowing** occurs when an inner-scope variable shares a name with an outer-scope one, the inner variable temporarily hides the outer one. Use **this.fieldName** to reach a shadowed instance field.
- **Scope** (where a name is visible in code) and **lifetime** (how long a variable exists in memory) are related but distinct concepts.
