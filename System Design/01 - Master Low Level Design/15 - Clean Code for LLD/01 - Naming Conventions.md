# Naming Conventions

*Master Low Level Design › Clean Code for LLD*

Source: https://algorithmxlr8.io/lld/naming-conventions

Names are one of the most important parts of writing clean code. A good name acts as built-in documentation and helps developers understand code without opening method implementations or reading comments.

Unlike comments, which can become outdated over time, names appear everywhere the code is used. Because of this, names are often the most reliable form of documentation in a codebase.

The goal of naming is simple:** A reader should understand what something is, what it does, or what it stores just by reading its name.

---

## 1. Style Is Not the Same as Quality

Many developers think naming conventions are only about formatting rules such as **camelCase**, **PascalCase**, or **snake_case**. While consistency is important, formatting alone does not make a name meaningful.

Consider these two method names:

**java**

```java
processData(data)
```

**java**

```java
calculateDiscountedTotal(order)
```

Both follow proper naming conventions. However, the first name is vague and provides very little information. The second name clearly explains what the method does before you even read its implementation. This is the difference between a correctly formatted name and a high-quality name.

A good name should answer one of these questions immediately:

- What is this?
- What does it do?
- What value does it hold?

If the reader has to open the implementation to understand the purpose, the name is probably too vague.

---

## 2. The Five Qualities of a Genuinely Good Name

**1. A name is the most important piece of documentation in a codebase**

because it is seen every time the code is read, modified, or reviewed. Unlike comments, which can become outdated or be ignored entirely, names remain at every call site and continuously communicate meaning. A well-chosen name reduces cognitive effort and allows developers to understand code without needing additional explanations.

---

**2. The first quality of a good name is that it reveals intent.**

A reader should immediately understand why a variable, method, or class exists and what role it plays.

Names such as `elapsedTimeInDays` or `customerAccountBalance` provide meaningful context, whereas vague names like `d`, `temp`, or `value` force readers to investigate further before understanding the code.

---

**3. A good name must also avoid disinformation**.

Names create expectations, and misleading names create confusion. If a collection is implemented as a hash set, calling it `accountList` suggests ordering and indexing behavior that does not actually exist. Accurate names build trust, while inaccurate names make code harder to reason about and more prone to misuse.

---

**4. Another essential characteristic is pronounceability and searchability.**

Developers discuss code in meetings, code reviews, and debugging sessions, so names should be easy to say aloud. They should also be easy to locate through project-wide searches. Cryptic abbreviations, random acronyms, and single-letter identifiers make communication difficult and often lead to misunderstandings.

---

**5. Good names also match their scope**.

The amount of detail a name contains should be proportional to how broadly it is used. A short name like `i` works well inside a small loop because its purpose is immediately obvious.

However, a public method, shared utility, or domain object may be read by hundreds of developers over many years, and therefore requires a much more descriptive name that can stand on its own without additional context.

---

**6. Finally, good names make code read naturally**.

Method names should describe actions, and boolean names should read like questions whose answers are either true or false.

Names such as `isValid()`, `hasPermission()`, and `canRetry()` create code that reads almost like plain English. When names are chosen carefully, the code becomes self-explanatory, reducing the need for comments and making the entire system easier to understand, maintain, and evolve over time.

> In the end, naming is not a cosmetic activity it is a design activity. Every good name captures intent, communicates meaning, and makes the next developer's job easier. Clear naming turns complex code into understandable code, and understandable code is the foundation of maintainable software.

---

## 3. Per-language formatting conventions

Once the name itself is good, the formatting style is what makes it feel native to the language it's written in.

Mixing styles within one codebase or worse, within one file is its own kind of inconsistency that slows every reader down, even when each individual name is well chosen.

**1. Classes and interfaces: UpperCamelCase**

**java**

```java
public class Main {
    public static void main(String[] args) {
        BankAccount account = new BankAccount();
        System.out.println("Class: " + account.getClass().getSimpleName());
        System.out.println("Interface: " + PaymentGateway.class.getSimpleName());
    }
}

class BankAccount { }
interface PaymentGateway { }
```

**python**

```python
from abc import ABC


class BankAccount:
    pass


class PaymentGateway(ABC):
    pass


def main():
    account = BankAccount()
    print(f"Class: {type(account).__name__}")
    print(f"Interface: {PaymentGateway.__name__}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>

class BankAccount {};

// C++ has no "interface" keyword; an interface is just an abstract
// class with only pure virtual methods, but naming still uses UpperCamelCase
class PaymentGateway {};

int main() {
    BankAccount account;
    PaymentGateway gateway;
    (void)account;
    (void)gateway;
    std::cout << "Class: BankAccount" << std::endl;
    std::cout << "Interface: PaymentGateway" << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class BankAccount { }
interface PaymentGateway { }

class Program
{
    static void Main(string[] args)
    {
        BankAccount account = new BankAccount();
        Console.WriteLine("Class: " + account.GetType().Name);
        Console.WriteLine("Interface: " + typeof(PaymentGateway).Name);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"reflect"
)

type BankAccount struct{}

type PaymentGateway interface{}

func main() {
	account := BankAccount{}
	fmt.Println("Class: " + reflect.TypeOf(account).Name())
	fmt.Println("Interface: " + reflect.TypeOf((*PaymentGateway)(nil)).Elem().Name())
}
```

---

**2. Methods and variables: lowerCamelCase**

**java**

```java
public class Main {
    static double calculateInterest(double principal, double rate) {

        double annualInterest = principal * rate;
        return annualInterest;
    }

    public static void main(String[] args) {
        double principal = 1000.0;
        double rate = 0.05;
        double annualInterest = calculateInterest(principal, rate);
        System.out.println(String.format("Annual interest: %.2f", annualInterest));
    }
}
```

**python**

```python
def calculate_interest(principal, rate):
    annual_interest = principal * rate
    return annual_interest


def main():
    principal = 1000.0
    rate = 0.05
    annual_interest = calculate_interest(principal, rate)
    print(f"Annual interest: {annual_interest:.2f}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cstdio>

double calculateInterest(double principal, double rate) {

    double annualInterest = principal * rate;
    return annualInterest;
}

int main() {
    double principal = 1000.0;
    double rate = 0.05;
    double annualInterest = calculateInterest(principal, rate);
    std::printf("Annual interest: %.2f\n", annualInterest);
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static double CalculateInterest(double principal, double rate)
    {
        double annualInterest = principal * rate;
        return annualInterest;
    }

    static void Main(string[] args)
    {
        double principal = 1000.0;
        double rate = 0.05;
        double annualInterest = CalculateInterest(principal, rate);
        Console.WriteLine("Annual interest: " + annualInterest.ToString("F2", CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

func calculateInterest(principal float64, rate float64) float64 {
	annualInterest := principal * rate
	return annualInterest
}

func main() {
	principal := 1000.0
	rate := 0.05
	annualInterest := calculateInterest(principal, rate)
	fmt.Printf("Annual interest: %.2f\n", annualInterest)
}
```

---

**3. Constants: UPPER_SNAKE_CASE with static final**

**java**

```java
public class Main {
    static final int MAX_RETRY_ATTEMPTS = 3;

    static final double DEFAULT_TAX_RATE = 0.08;

    public static void main(String[] args) {
        System.out.println("Max retry attempts: " + MAX_RETRY_ATTEMPTS);
        System.out.println("Default tax rate: " + DEFAULT_TAX_RATE);
    }
}
```

**python**

```python
MAX_RETRY_ATTEMPTS = 3

DEFAULT_TAX_RATE = 0.08


def main():
    print(f"Max retry attempts: {MAX_RETRY_ATTEMPTS}")
    print(f"Default tax rate: {DEFAULT_TAX_RATE}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>

static const int MAX_RETRY_ATTEMPTS = 3;

static const double DEFAULT_TAX_RATE = 0.08;

int main() {
    std::cout << "Max retry attempts: " << MAX_RETRY_ATTEMPTS << std::endl;
    std::cout << "Default tax rate: " << DEFAULT_TAX_RATE << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    const int MaxRetryAttempts = 3;

    const double DefaultTaxRate = 0.08;

    static void Main(string[] args)
    {
        Console.WriteLine("Max retry attempts: " + MaxRetryAttempts);
        Console.WriteLine("Default tax rate: " + DefaultTaxRate.ToString(CultureInfo.InvariantCulture));
    }
}
```

**go**

```go
package main

import "fmt"

const maxRetryAttempts = 3

const defaultTaxRate = 0.08

func main() {
	fmt.Println("Max retry attempts:", maxRetryAttempts)
	fmt.Println("Default tax rate:", defaultTaxRate)
}
```

---

**4. Packages: all lowercase, reverse domain style**

**java**

```java
public class Main {
    static final String PACKAGE_NAME = "com.company.payments.gateway";

    public static void main(String[] args) {
        System.out.println("Package: " + PACKAGE_NAME);
        System.out.println("All lowercase: " + PACKAGE_NAME.equals(PACKAGE_NAME.toLowerCase()));
        String[] parts = PACKAGE_NAME.split("\\.");
        System.out.println("Reverse domain of: " + parts[1] + "." + parts[0]);
    }
}
```

**python**

```python
PACKAGE_NAME = "com.company.payments.gateway"


def main():
    print(f"Package: {PACKAGE_NAME}")
    print(f"All lowercase: {str(PACKAGE_NAME == PACKAGE_NAME.lower()).lower()}")
    parts = PACKAGE_NAME.split(".")
    print(f"Reverse domain of: {parts[1]}.{parts[0]}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <cctype>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

namespace company::payments::gateway {
    const std::string PACKAGE_NAME = "com.company.payments.gateway";
}

int main() {
    const std::string& packageName = company::payments::gateway::PACKAGE_NAME;
    bool allLowercase = true;
    for (char c : packageName) {
        if (std::isupper(static_cast<unsigned char>(c))) {
            allLowercase = false;
        }
    }
    std::vector<std::string> parts;
    std::stringstream stream(packageName);
    std::string part;
    while (std::getline(stream, part, '.')) {
        parts.push_back(part);
    }
    std::cout << "Package: " << packageName << std::endl;
    std::cout << "All lowercase: " << (allLowercase ? "true" : "false") << std::endl;
    std::cout << "Reverse domain of: " << parts[1] << "." << parts[0] << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

namespace com.company.payments.gateway
{
    class Program
    {
        static void Main(string[] args)
        {
            string packageName = typeof(Program).Namespace;
            Console.WriteLine("Package: " + packageName);
            Console.WriteLine("All lowercase: " + (packageName == packageName.ToLowerInvariant() ? "true" : "false"));
            string[] parts = packageName.Split('.');
            Console.WriteLine("Reverse domain of: " + parts[1] + "." + parts[0]);
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

const packageName = "com.company.payments.gateway"

func main() {
	fmt.Println("Package: " + packageName)
	fmt.Printf("All lowercase: %t\n", packageName == strings.ToLower(packageName))
	parts := strings.Split(packageName, ".")
	fmt.Println("Reverse domain of: " + parts[1] + "." + parts[0])
}
```

---

**5. boolean methods read as yes/no questions**

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        BankAccount savings = new BankAccount(-50.0);
        savings.addPendingTransaction("TXN-101");
        BankAccount current = new BankAccount(200.0);

        System.out.println("Savings overdrawn: " + savings.isOverdrawn());
        System.out.println("Savings has pending transactions: " + savings.hasPendingTransactions());
        System.out.println("Current overdrawn: " + current.isOverdrawn());
        System.out.println("Current has pending transactions: " + current.hasPendingTransactions());
    }
}

class BankAccount {
    private final double balance;
    private final List<String> pending = new ArrayList<>();

    BankAccount(double balance) {
        this.balance = balance;
    }

    void addPendingTransaction(String transactionId) {
        pending.add(transactionId);
    }

    boolean isOverdrawn() { return balance < 0; }

    boolean hasPendingTransactions() { return !pending.isEmpty(); }
}
```

**python**

```python
class BankAccount:
    def __init__(self, balance):
        self._balance = balance
        self._pending = []

    def add_pending_transaction(self, transaction_id):
        self._pending.append(transaction_id)

    def is_overdrawn(self):
        return self._balance < 0

    def has_pending_transactions(self):
        return len(self._pending) > 0


def as_text(value):
    return "true" if value else "false"


def main():
    savings = BankAccount(-50.0)
    savings.add_pending_transaction("TXN-101")
    current = BankAccount(200.0)

    print(f"Savings overdrawn: {as_text(savings.is_overdrawn())}")
    print(f"Savings has pending transactions: {as_text(savings.has_pending_transactions())}")
    print(f"Current overdrawn: {as_text(current.is_overdrawn())}")
    print(f"Current has pending transactions: {as_text(current.has_pending_transactions())}")


if __name__ == "__main__":
    main()
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>

class BankAccount {
public:
    explicit BankAccount(double balance) : balance(balance) {}

    void addPendingTransaction(const std::string& transactionId) {
        pending.push_back(transactionId);
    }

    bool isOverdrawn() { return balance < 0; }

    bool hasPendingTransactions() { return !pending.empty(); }

private:
    double balance;
    std::vector<std::string> pending;
};

int main() {
    BankAccount savings(-50.0);
    savings.addPendingTransaction("TXN-101");
    BankAccount current(200.0);

    std::cout << std::boolalpha;
    std::cout << "Savings overdrawn: " << savings.isOverdrawn() << std::endl;
    std::cout << "Savings has pending transactions: " << savings.hasPendingTransactions() << std::endl;
    std::cout << "Current overdrawn: " << current.isOverdrawn() << std::endl;
    std::cout << "Current has pending transactions: " << current.hasPendingTransactions() << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class BankAccount
{
    private readonly double balance;
    private readonly List<string> pending = new List<string>();

    public BankAccount(double balance)
    {
        this.balance = balance;
    }

    public void AddPendingTransaction(string transactionId)
    {
        pending.Add(transactionId);
    }

    public bool IsOverdrawn() { return balance < 0; }

    public bool HasPendingTransactions() { return pending.Count > 0; }
}

class Program
{
    static string AsText(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main(string[] args)
    {
        BankAccount savings = new BankAccount(-50.0);
        savings.AddPendingTransaction("TXN-101");
        BankAccount current = new BankAccount(200.0);

        Console.WriteLine("Savings overdrawn: " + AsText(savings.IsOverdrawn()));
        Console.WriteLine("Savings has pending transactions: " + AsText(savings.HasPendingTransactions()));
        Console.WriteLine("Current overdrawn: " + AsText(current.IsOverdrawn()));
        Console.WriteLine("Current has pending transactions: " + AsText(current.HasPendingTransactions()));
    }
}
```

**go**

```go
package main

import "fmt"

type BankAccount struct {
	balance float64
	pending []string
}

func NewBankAccount(balance float64) *BankAccount {
	return &BankAccount{balance: balance}
}

func (a *BankAccount) addPendingTransaction(transactionID string) {
	a.pending = append(a.pending, transactionID)
}

func (a *BankAccount) isOverdrawn() bool { return a.balance < 0 }

func (a *BankAccount) hasPendingTransactions() bool { return len(a.pending) > 0 }

func main() {
	savings := NewBankAccount(-50.0)
	savings.addPendingTransaction("TXN-101")
	current := NewBankAccount(200.0)

	fmt.Printf("Savings overdrawn: %t\n", savings.isOverdrawn())
	fmt.Printf("Savings has pending transactions: %t\n", savings.hasPendingTransactions())
	fmt.Printf("Current overdrawn: %t\n", current.isOverdrawn())
	fmt.Printf("Current has pending transactions: %t\n", current.hasPendingTransactions())
}
```

---

## 4. Where the languages genuinely disagree

![image.png](../images/naming-conventions/1781973529339-420683280.png)

The single most important thing to notice in that table is the "private signaling" row.

**In Java and C++,** marking something private is enforced by the compiler code outside the class genuinely cannot access it, no matter what it's named.

**In Python**, the leading underscore is purely a social convention between the author and anyone reading the code; nothing stops external code from reaching in and using`account._balance`directly.

Treating Python's underscore prefix as real protection, the way Java's`private`keyword is real protection, is a common and consequential misunderstanding.

---

## 5. What Good Names Look Like

Good names make code easier to understand without reading comments or implementations. Regardless of the programming language, the meaning should stay the same the only thing that changes is the naming style (camelCase, PascalCase, or snake_case).

### 1. Use Verbs for Actions

Methods and functions perform actions, so their names should be verbs.

Good examples include `calculateTotal`, `validateEmail`, and `sendNotification`.

When someone reads these names, they immediately understand what the function does without opening its implementation.

---

### 2. Use Nouns for Things

Classes, objects, and variables represent things, so their names should be nouns.

Examples include `BankAccount`, `Order`, `customerName`, and `retryCount`.

A noun tells the reader what the object or value represents.

---

### 3. Make Units Explicit

Whenever a value has a unit such as time, size, or distance, include the unit in the name.

Names like `timeoutMs`, `timeoutSeconds`, and `fileSizeMB` are much clearer than generic names such as `timeout` or `size`.

A clear unit prevents misunderstandings and avoids subtle bugs.

---

### 4. Be Consistent

Use the same name for the same concept throughout the codebase.

For example, if you choose `userId`, use `userId` everywhere instead of mixing it with names like `uid`, `userID`, or `customerId`.

Consistency reduces mental effort because developers do not have to translate between different names for the same concept.

---

## 6. Common Mistakes

**Mistake 1: Encoding the type in the name: **Avoid names like `accountList`, `userArray`, or `customerSet`. These names describe the implementation rather than the thing itself. If the underlying data structure changes later, the name becomes misleading.

Prefer names like `accounts`, `users`, or `customers`. The name should describe what the data represents, not how it is stored.

#### **Mistake 2: Using single-letter names outside small scopes**

A name like `i` is acceptable inside a short loop because its meaning is obvious and its scope is very small. Using names like `x`, `d`, or `u` for method parameters, class fields, or large functions makes code harder to understand.

Use descriptive names such as `user`, `distance`, or `totalAmount` so readers immediately know what the value represents.

#### **Mistake 3: Treating Python's underscore as real access control**

In Python, a name such as `_balance` does not make a field private. The underscore is only a convention that tells other developers the field is intended for internal use.

Unlike Java's `private` keyword, Python does not enforce access restrictions. Other code can still access `_balance` if it chooses to.

#### **Mistake 4: Naming booleans as nouns**

Names like `status`, `flag`, or `state` do not clearly indicate what `true` or `false` means. Readers often need to look up the definition to understand them.

Boolean names should read like questions. Names such as `isActive`, `hasExpired`, and `canRetry` make the meaning clear wherever they are used.

---

## 7. Quick Reference

**Reveal intent: **A good name should explain what something is or what it does without requiring the reader to inspect its implementation.

**Java naming: **

- Classes use `UpperCamelCase`.
- Methods and variables use `lowerCamelCase`.
- Constants use `UPPER_SNAKE_CASE`.

**C++ naming: **Classes commonly use `UpperCamelCase`. Functions often use `snake_case`. Member fields are frequently written with a trailing underscore.

**Python naming: **Classes use `UpperCamelCase`. Functions and variables use `snake_case`. A leading underscore indicates internal use by convention only.

**Booleans as questions: **Boolean names should clearly express a condition, such as `isValid`, `hasPermission`, or `canRetry`.

**Consistency over cleverness: **Use the same name for the same concept throughout the codebase. If something is called `user` in one place, avoid calling it `customer` or `client` elsewhere unless it truly represents a different concept.
