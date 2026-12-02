# Access Modifiers

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/access-modifiers

Every field and method in Java carries a decision about who is allowed to see it. That decision is made with an **access modifier**, one of four keywords, or the deliberate absence of one, that controls exactly which other classes are permitted to reach in and use a given member.

This topic covers all four access levels, public, protected, default (package-private), and private, a complete visibility matrix showing exactly what each one allows across the same class, the same package, a subclass, and a completely unrelated class, a real example of the compile error you get from breaking the rules, and guidance on choosing the most restrictive modifier that still gets the job done.

---

## 1. What Are Access Modifiers

An **access modifier** is a keyword placed before a class, field, method, or constructor that controls which other code is allowed to reference it directly. Java defines four levels, ordered here from the most restrictive to the least: **private**, **default**, also called package-private, **protected**, and **public**.

Choosing between them is not a minor formality. It directly shapes how much of a class's internals the rest of the program is allowed to depend on, which is exactly the mechanism the Encapsulation topic relies on to protect an object's internal state from uncontrolled outside interference.

| Modifier | Keyword Used | Basic Idea |
|---|---|---|
| private | private | Visible only inside the declaring class itself |
| default | None, simply omit a modifier | Visible to every class in the same package |
| protected | protected | Visible in the same package, plus subclasses anywhere |
| public | public | Visible from any class, in any package |

![private is the narrowest scope, then default, then protected, then public as the widest scope](images/access-modifiers/1784275172545-445317520.png)

*Each step outward widens who is allowed to see the member.*

---

## 2. private and default: The Two Most Restrictive Modifiers

A **private** member is visible only inside the exact class where it is declared, not even a subclass in the same file can reach it directly. It is the tightest scope Java offers, and it is the standard choice for a field whose value should only ever change through the class's own controlled methods.

A **default** member, sometimes called package-private, has no modifier keyword at all, its absence is the signal. It is visible to every class that shares the exact same package, but completely invisible outside it, including to subclasses declared in a different package.

```java
package com.bank;

public class Account {
    private double balance;   // accessible only inside Account itself
    double branchCode;        // default, package-private: accessible anywhere in com.bank
}
```

```java
package com.bank;

class BranchReport {
    void printBranch(Account account) {
        System.out.println(account.branchCode); // allowed: same package
        // System.out.println(account.balance); // compile error: balance is private
    }
}
```

![balance is private and only reachable inside Account, while branchCode is default and reachable anywhere in the same package](images/access-modifiers/1784275174343-494666140.png)

*private stops at the class boundary, default stops at the package boundary.*

> **default is a modifier by omission, not a keyword**
>
> There is no default keyword in Java. Simply writing a field or method with no access modifier at all is what produces package-private visibility. This trips up plenty of developers coming from languages where every member must declare an explicit access level.

---

## 3. protected and public: The Two More Permissive Modifiers

A **protected** member is visible to the same package, exactly like default, plus one important extra case: any subclass can access it too, even if that subclass lives in a completely different package. This makes protected the natural choice for members a class wants its own subclasses to build on, without exposing them to unrelated code.

A **public** member has no restriction at all. Any class, in any package, that can reach the containing class in the first place can also reach a public member on it directly.

```java
package com.bank;

public class Account {
    protected String accountType;   // visible to subclasses, even outside com.bank
    public String accountId;        // visible from anywhere
}
```

```java
package com.bank.savings;

import com.bank.Account;

class SavingsAccount extends Account {
    void printType() {
        System.out.println(accountType); // allowed: SavingsAccount is a subclass, even in a different package
    }
}
```

![accountType is protected and reachable by subclasses even outside the package, while accountId is public and reachable from anywhere](images/access-modifiers/1784275177318-684950070.png)

*protected extends visibility to subclasses specifically, public removes every restriction.*

> **Protected access across packages only works through inheritance**
>
> A subclass in another package can reach an inherited protected member through itself or its own instances, but it still cannot reach that same protected member on an arbitrary Account object passed in from elsewhere. The access is granted through the is-a relationship, not through holding any Account reference at all.

---

## 4. The Full Visibility Matrix

Putting all four modifiers side by side against every possible calling context produces the single most useful reference for this entire topic. Read across any row to see exactly how far that modifier's visibility actually reaches.

| Modifier | Same Class | Same Package | Subclass, Different Package | Different Package, Non Subclass |
|---|---|---|---|---|
| private | Yes | No | No | No |
| default | Yes | Yes | No | No |
| protected | Yes | Yes | Yes | No |
| public | Yes | Yes | Yes | Yes |

---

## 5. A Real Example: What Breaks When You Access a Private Field

Consider Account with a private balance field, and a completely unrelated class, BankApp, sitting in a different package, that tries to read it directly. This fails to compile, and the exact error message is worth seeing once, so it is instantly recognizable the next time it shows up.

```java
package com.bank;

public class Account {
    private double balance = 1000.0;
}
```

```java
package com.bank.app;

import com.bank.Account;

public class BankApp {
    public static void main(String[] args) {
        Account account = new Account();
        System.out.println(account.balance); // compile error: balance has private access in Account
    }
}
```

![Code inside Account can access balance directly, while BankApp, an entirely different class, is blocked with a compile error](images/access-modifiers/1784275178853-294984532.png)

*private draws a hard line at the class boundary, and the compiler enforces it every time.*

> **The fix is a public method, never a wider field modifier**
>
> Widening balance to public just to make BankApp compile would remove all protection over how it changes. The correct fix is to keep balance private and add a public method, such as getBalance(), that returns the value through a controlled path instead.

---

## 6. Choosing the Most Restrictive Modifier That Works

A reliable rule of thumb cuts through most access modifier decisions: start every field and method as private, and widen it only when something outside that scope genuinely needs to reach it. Widening later, when a real need shows up, is easy. Narrowing later, after outside code has already come to depend on broader access, often is not.

This is precisely the discipline the Encapsulation topic builds on: keeping fields private and exposing only the specific, intentional public methods a class actually wants the rest of the program to use, such as a getter that returns a value without ever handing out direct write access to it.

```java
public class Account {
    private double balance = 1000.0;

    public double getBalance() {
        return balance;
    }
}
```

![A decision flow starting from private and widening only as far as an actual need requires, ending at default, protected, or public](images/access-modifiers/1784275180235-431658452.png)

*Default to the narrowest modifier, and widen only when a genuine need forces it.*

---

## 7. Key Takeaways

- Java offers four access levels, from most to least restrictive: **private**, **default** (package-private), **protected**, and **public**.
- **private** limits visibility to the declaring class alone, and **default** extends that to every class sharing the same package.
- **protected** adds subclasses in other packages on top of same package access, while **public** removes every restriction entirely.
- The visibility matrix, same class, same package, subclass in a different package, and unrelated different package, is the fastest way to check what any modifier actually allows.
- Accessing a private field from an unrelated class fails at compile time with a private access error, and the correct fix is a public method, never a wider field modifier.
- Start every member as private and widen it only when a genuine need appears, keeping each class's internals as protected as possible at all times.
