# Access Modifiers

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/access-modifiers

In the earlier **Classes** and **Objects** topics, you saw private fields like balance protected from outside code. But how does the language actually enforce that protection, and why are there four different levels of it instead of just one "hidden" switch?

**Access modifiers** are the keywords, public, protected, package-private (the default, no keyword at all), and private, that control exactly who is allowed to see or touch a field, method, or class.

---

## 1. Introduction & Why It Matters

An **access modifier** is a keyword placed before a field, method, or class that controls which other pieces of code are allowed to access it. Java gives you four levels, from most open to most restrictive: **public**, **protected**, **package-private** (no keyword), and **private**.

Without access modifiers, every field and method in every class would be reachable from anywhere. A BankAccount’s balance field could be directly overwritten by completely unrelated code with no validation at all, no insufficient-funds check, no audit trail, nothing. Access modifiers are what make **encapsulation** (introduced in the Classes topic) actually enforceable by the compiler, rather than just a polite suggestion.

---

## 2. Real-Life Analogy

![A house showing four zones of privacy from the open front yard to a locked private diary](../images/access-modifiers/1784847709135-520216383.png)

Think of your own house. The **front yard** is visible to literally anyone walking by, that is **public**. The **shared hallway** inside an apartment building is open to everyone living in that building, but not to strangers off the street, that is **package-private**. The **family room** is open to your immediate family and close relatives even if they live elsewhere, that is **protected**. And your **locked personal diary** is for you and only you, that is **private**.

![The four access levels narrowing from public down to private](../images/access-modifiers/1784847707197-176566819.png)

Each level is strictly narrower than the one before it. Public is the widest circle, private is the smallest, and every level in between trades off some visibility for some protection.

---

## 3. Problem It Solves & Definition

Access modifiers solve the problem of **uncontrolled access to a class’s internals**. Every class has some details that are safe to expose (a public deposit method) and some that are dangerous to expose directly (the raw balance field). Without a language-enforced boundary, there would be nothing stopping any code, anywhere in a large codebase, from reaching in and corrupting an object’s internal state.

> **Definition**
> 
> An access modifier is a keyword (public, protected, or private, or the absence of one for package-private) applied to a class, field, method, or constructor that defines the scope from which it can be legally referenced, enforced by the compiler at compile time and re-checked by the JVM at class-loading time.

---

## 4. Key Terminology

- **public:** accessible from any class, in any package.
- **protected:** accessible within the same package, plus any subclass in a different package.
- **package-private (default):** accessible only within the same package, no keyword needed, this is what you get if you write no modifier at all.
- **private:** accessible only within the exact same class that declares it.
- **Encapsulation:** the broader design goal (from the Classes topic) that access modifiers are the enforcement mechanism for.
- **API surface:** the subset of a class (usually its public members) that other code is meant to depend on.
- **Information hiding:** deliberately keeping implementation details inaccessible so they can change later without breaking other code.

---

## 5. Visual Diagram

![A BankAccount class with one field and methods spread across three different access levels](../images/access-modifiers/1784847711163-319209453.png)

Notice that a single class routinely mixes access levels: balance stays private so nothing outside the class can corrupt it directly, deposit and withdraw are public because that is the intended way for other code to interact with the account, and getBalanceForAudit is protected so only trusted subclasses can peek at the raw value.

---

## 6. Syntax & Code Example

The modifier keyword always comes first, right before the field or method type. Leaving the keyword out entirely gives you package-private, there is no explicit keyword for that one:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Wallet wallet = new Wallet();
        wallet.deposit(50);
        System.out.println(wallet.getBalanceForAudit());
    }
}

class Wallet {
    private double balance = 100; // only this class can touch it directly

    public void deposit(double amount) { // any class can call this
        balance += amount;
    }

    protected double getBalanceForAudit() { // same package, plus subclasses
        return balance;
    }

    double someHelper() { // no keyword at all: package-private
        return balance / 2;
    }
}
```

**python**

```python
class Wallet:
    def __init__(self):
        self.__balance = 100.0  # only this class can touch it directly (name-mangled)

    def deposit(self, amount):  # any code can call this
        self.__balance += amount

    def _get_balance_for_audit(self):
        return self.__balance

    def some_helper(self):  # public by default in Python
        return self.__balance / 2


if __name__ == "__main__":
    wallet = Wallet()
    wallet.deposit(50)
    print(wallet._get_balance_for_audit())
```

**cpp**

```cpp
#include <cmath>
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

string fmt(double v) {
    ostringstream out;
    if (v == floor(v) && fabs(v) < 1e7) {
        out.setf(ios::fixed);
        out.precision(1);
    } else {
        out.precision(15);
    }
    out << v;
    return out.str();
}

class Wallet {
private:
    double balance = 100; // only this class can touch it directly

public:
    void deposit(double amount) { // any code can call this
        balance += amount;
    }

    double getBalanceForAudit() {
        return balance;
    }

    double someHelper() { // public here; C++ protected has no package-level equivalent
        return balance / 2;
    }
};

int main() {
    Wallet wallet;
    wallet.deposit(50);
    cout << fmt(wallet.getBalanceForAudit()) << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class Wallet
{
    private double balance = 100;

    public void Deposit(double amount)
    {
        balance += amount;
    }

    protected internal double GetBalanceForAudit()
    {
        return balance;
    }

    internal double SomeHelper()
    {
        return balance / 2;
    }
}

public class Program
{
    static string Fmt(double v)
    {
        string s = v.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf('.') < 0 && s.IndexOf('E') < 0)
        {
            s += ".0";
        }
        return s;
    }

    public static void Main(string[] args)
    {
        Wallet wallet = new Wallet();
        wallet.Deposit(50);
        Console.WriteLine(Fmt(wallet.GetBalanceForAudit()));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(v float64) string {
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type Wallet struct {
	balance float64
}

func NewWallet() *Wallet {
	return &Wallet{balance: 100}
}

func (w *Wallet) Deposit(amount float64) {
	w.balance += amount
}

func (w *Wallet) getBalanceForAudit() float64 {
	return w.balance
}

func (w *Wallet) someHelper() float64 {
	return w.balance / 2
}

func main() {
	wallet := NewWallet()
	wallet.Deposit(50)
	fmt.Println(formatDouble(wallet.getBalanceForAudit()))
}
```

- **private** fields are the safest default for any piece of state a class needs to protect.
- **public** methods form the class’s real "contract" with the rest of the program.
- **protected** sits between package-private and public, specifically to support inheritance across packages.

This example builds a BankAccount with a private balance, public deposit/withdraw methods, and a protected helper that only a subclass (SavingsAccount) can use:

**java**

```java
public class Main {
    public static void main(String[] args) {
        SavingsAccount account = new SavingsAccount(1000, 0.05);
        account.deposit(500);
        account.withdraw(200);
        account.applyInterest();

        // account.balance;              // would NOT compile: balance is private to BankAccount
        // account.getBalanceForAudit();  // would NOT compile here: Main is not a subclass
    }
}

class BankAccount {
    private double balance; // private: only THIS class can touch it directly

    BankAccount(double initialBalance) { // package-private constructor
        this.balance = initialBalance;
    }

    public void deposit(double amount) { // public: anyone holding a reference can call this
        balance += amount;
        System.out.println("Deposited " + amount + ", balance now " + balance);
    }

    public void withdraw(double amount) {
        if (amount > balance) {
            System.out.println("Withdrawal denied, insufficient funds");
            return;
        }
        balance -= amount;
        System.out.println("Withdrew " + amount + ", balance now " + balance);
    }

    protected double getBalanceForAudit() { // protected: visible to subclasses too
        return balance;
    }
}

class SavingsAccount extends BankAccount {
    private double interestRate;

    SavingsAccount(double initialBalance, double interestRate) {
        super(initialBalance);
        this.interestRate = interestRate;
    }

    public void applyInterest() {
        // getBalanceForAudit() is protected, visible here because SavingsAccount IS a subclass
        double interest = getBalanceForAudit() * interestRate;
        deposit(interest);
    }
}
```

**python**

```python
class BankAccount:
    def __init__(self, initial_balance):
        self.__balance = float(initial_balance)  # name-mangled, private by convention

    def deposit(self, amount):
        self.__balance += amount
        print(f"Deposited {float(amount)}, balance now {self.__balance}")

    def withdraw(self, amount):
        if amount > self.__balance:
            print("Withdrawal denied, insufficient funds")
            return
        self.__balance -= amount
        print(f"Withdrew {float(amount)}, balance now {self.__balance}")

    def _get_balance_for_audit(self):  # single underscore: protected by convention
        return self.__balance


class SavingsAccount(BankAccount):
    def __init__(self, initial_balance, interest_rate):
        super().__init__(initial_balance)
        self.interest_rate = interest_rate

    def apply_interest(self):
        interest = self._get_balance_for_audit() * self.interest_rate
        self.deposit(interest)


if __name__ == "__main__":
    account = SavingsAccount(1000, 0.05)
    account.deposit(500)
    account.withdraw(200)
    account.apply_interest()
```

**cpp**

```cpp
#include <cmath>
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

string fmt(double v) {
    ostringstream out;
    if (v == floor(v) && fabs(v) < 1e7) {
        out.setf(ios::fixed);
        out.precision(1);
    } else {
        out.precision(15);
    }
    out << v;
    return out.str();
}

class BankAccount {
private:
    double balance; // private: only THIS class can touch it directly

public:
    BankAccount(double initialBalance) : balance(initialBalance) {}

    void deposit(double amount) { // public: anyone holding the object can call this
        balance += amount;
        cout << "Deposited " << fmt(amount) << ", balance now " << fmt(balance) << endl;
    }

    void withdraw(double amount) {
        if (amount > balance) {
            cout << "Withdrawal denied, insufficient funds" << endl;
            return;
        }
        balance -= amount;
        cout << "Withdrew " << fmt(amount) << ", balance now " << fmt(balance) << endl;
    }

protected:
    double getBalanceForAudit() { // protected: visible to subclasses too
        return balance;
    }
};

class SavingsAccount : public BankAccount {
private:
    double interestRate;

public:
    SavingsAccount(double initialBalance, double interestRate)
        : BankAccount(initialBalance), interestRate(interestRate) {}

    void applyInterest() {
        double interest = getBalanceForAudit() * interestRate;
        deposit(interest);
    }
};

int main() {
    SavingsAccount account(1000, 0.05);
    account.deposit(500);
    account.withdraw(200);
    account.applyInterest();

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Globalization;

class BankAccount
{
    private double balance;

    internal BankAccount(double initialBalance)
    {
        this.balance = initialBalance;
    }

    public void Deposit(double amount)
    {
        balance += amount;
        Console.WriteLine("Deposited " + Program.Fmt(amount) + ", balance now " + Program.Fmt(balance));
    }

    public void Withdraw(double amount)
    {
        if (amount > balance)
        {
            Console.WriteLine("Withdrawal denied, insufficient funds");
            return;
        }
        balance -= amount;
        Console.WriteLine("Withdrew " + Program.Fmt(amount) + ", balance now " + Program.Fmt(balance));
    }

    protected double GetBalanceForAudit()
    {
        return balance;
    }
}

class SavingsAccount : BankAccount
{
    private double interestRate;

    internal SavingsAccount(double initialBalance, double interestRate) : base(initialBalance)
    {
        this.interestRate = interestRate;
    }

    public void ApplyInterest()
    {
        double interest = GetBalanceForAudit() * interestRate;
        Deposit(interest);
    }
}

public class Program
{
    internal static string Fmt(double v)
    {
        string s = v.ToString("R", CultureInfo.InvariantCulture);
        if (s.IndexOf('.') < 0 && s.IndexOf('E') < 0)
        {
            s += ".0";
        }
        return s;
    }

    public static void Main(string[] args)
    {
        SavingsAccount account = new SavingsAccount(1000, 0.05);
        account.Deposit(500);
        account.Withdraw(200);
        account.ApplyInterest();
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func formatDouble(v float64) string {
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

type BankAccount struct {
	balance float64
}

func newBankAccount(initialBalance float64) BankAccount {
	return BankAccount{balance: initialBalance}
}

func (b *BankAccount) Deposit(amount float64) {
	b.balance += amount
	fmt.Println("Deposited " + formatDouble(amount) + ", balance now " + formatDouble(b.balance))
}

func (b *BankAccount) Withdraw(amount float64) {
	if amount > b.balance {
		fmt.Println("Withdrawal denied, insufficient funds")
		return
	}
	b.balance -= amount
	fmt.Println("Withdrew " + formatDouble(amount) + ", balance now " + formatDouble(b.balance))
}

func (b *BankAccount) getBalanceForAudit() float64 {
	return b.balance
}

type SavingsAccount struct {
	BankAccount
	interestRate float64
}

func NewSavingsAccount(initialBalance, interestRate float64) *SavingsAccount {
	return &SavingsAccount{BankAccount: newBankAccount(initialBalance), interestRate: interestRate}
}

func (s *SavingsAccount) ApplyInterest() {
	interest := s.getBalanceForAudit() * s.interestRate
	s.Deposit(interest)
}

func main() {
	account := NewSavingsAccount(1000, 0.05)
	account.Deposit(500)
	account.Withdraw(200)
	account.ApplyInterest()
}
```

---

## 7. Code Breakdown

- **private double balance;** cannot be read or written from outside BankAccount at all, not even from SavingsAccount directly, only through the methods BankAccount itself provides.
- **public void deposit(...) / withdraw(...)** are the intended entry points, Main can call these freely because they are public.
- **protected double getBalanceForAudit()** is invisible to Main (a completely unrelated class), but visible to SavingsAccount specifically because SavingsAccount extends BankAccount.
- **applyInterest()** inside SavingsAccount calls getBalanceForAudit(), this compiles only because of the protected relationship granted by inheritance.
- The two commented-out lines at the bottom of Main are left in deliberately to show what would fail to compile, not to actually run.

---

## 8. Dry Run & Access Enforcement

![Balance moving through deposit, withdraw and an interest application that relies on protected access](../images/access-modifiers/1784847712841-635996993.png)

Here is exactly what happens at each step:

| Step | Call | Result |
|---|---|---|
| 1 | account.deposit(500) | balance: 1000 to 1500 |
| 2 | account.withdraw(200) | balance: 1500 to 1300 |
| 3 | account.applyInterest() | internally calls the protected getBalanceForAudit(), reads 1300 |
| 4 | interest = 1300 times 0.05 | interest computed as 65, then deposit(65) runs: balance becomes 1365 |

All of this only works because the compiler is silently checking every single access along the way:

![The compiler checking every access modifier before allowing code to compile](../images/access-modifiers/1784847714520-623344353.png)

If you uncommented account.balance in Main, the compiler would reject the program before it ever runs, private access violations are caught at **compile time**, not at runtime like a null check would be.

---

## 9. Behind the Scenes (Compiler and Bytecode Verification)

![Access checked twice: once by javac, once again by the JVM bytecode verifier](../images/access-modifiers/1784847715982-145898473.png)

Access control is not just a courtesy performed by the compiler. When javac compiles your source, it checks every field and method access against its declared modifier and refuses to compile violations.

---

### 9.1 A Second Check at Class-Loading Time

Separately, when the JVM loads compiled .class files, its **bytecode verifier** independently re-checks access rules again, this exists specifically to guard against someone hand-crafting or tampering with .class files to bypass the compiler’s checks. Access control is enforced at two separate layers, not just one.

---

## 10. Real-World Use Cases & Industry Examples

![Access modifiers protecting sensitive internals across e-commerce, banking, social and gaming domains](../images/access-modifiers/1784847717673-57939733.png)

- **E-commerce:** internal pricing/discount calculation logic stays private, only a public getFinalPrice() method is exposed.
- **Banking:** the raw balance field stays private, exactly like the BankAccount example above.
- **Social Media:** a stored password hash stays private, only public methods like verifyPassword() are exposed, the hash itself is never directly reachable.
- **Gaming:** a character’s health field stays private, changed only through a public takeDamage() method that can enforce rules like a minimum of zero.

![A private field exposed only through a stable public getter/setter API](../images/access-modifiers/1784847719308-850479000.png)

Nearly every class in the **Java standard library** follows this exact convention: private fields, public getters and setters. This is precisely what lets libraries change their internal field layout across versions without breaking code that depends on them, the public API stays stable even when private internals change.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Enforces encapsulation at the language level, not just by convention. | Overusing public can quietly turn a class’s entire internal state into a permanent, hard-to-change contract. |
| Lets a class change its private internals freely without breaking other code. | protected is easy to misuse, since it leaks state to any future subclass, even ones you cannot predict today. |
| Catches accidental misuse at compile time instead of at runtime. | Package-private can be too restrictive across large codebases split into many packages by feature rather than by trust boundary. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Making every field public "to save time," which quietly deletes all the protection encapsulation was supposed to provide.
- Using protected as a default "just in case a subclass needs it," when package-private or private would have been safer.
- Forgetting that package-private has nothing to do with folder structure, it is tied to the declared Java package name, not the file’s location on disk.
- Assuming protected members are hidden from unrelated classes in the same package, they are not, package-private access already covers that.

### 12.2 Best Practices

- Start every field as private by default, and only widen access when there is a concrete, justified reason to.
- Expose behavior through public methods (like deposit()) rather than raw public fields, so validation rules stay enforceable.
- Reserve protected specifically for members genuinely meant to support future subclassing, not as a lazy middle ground.
- Keep a class’s public surface small and intentional, it is effectively a promise to every piece of code that depends on it.

---

## 13. Key Takeaways & Cheat Sheet

- Access modifiers control who can see or touch a field, method, or class: public, protected, package-private, or private, from widest to narrowest.
- private is the safest default, it protects a class’s internals so only the class itself can touch them directly.
- protected specifically supports inheritance across packages, package-private supports trust within one package.
- Access is enforced twice: once by the compiler at compile time, and again by the JVM’s bytecode verifier at class-loading time.
- A small, intentional public API surface is what lets a class’s internals evolve safely over time.

| Modifier | Visible from |
|---|---|
| public | Anywhere, any package |
| protected | Same package, plus subclasses in other packages |
| package-private (default) | Same package only |
| private | Same class only |

> **Interview tip**
> 
> If asked "what is the difference between protected and package-private," the fastest correct answer is: package-private is visible only within the same package, protected extends that same-package visibility to also include subclasses declared in other packages.
