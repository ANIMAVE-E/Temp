# Encapsulation

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/encapsulation

In the **Access Modifiers** topic, you learned the keywords (public, protected, private) that control visibility. **Encapsulation** is the bigger design idea those keywords exist to support: bundling an object’s data with the code that operates on it, and hiding that data behind a controlled, validated interface.

The word itself is a hint, "encapsulation" comes from "capsule", something wrapped in a protective shell so you only ever interact with it through a safe, defined opening.

---

## 1. Introduction & Why It Matters

**Encapsulation** means keeping an object’s internal state private, and exposing only a controlled set of public methods to read or change that state, methods that can validate every change before allowing it.

Without encapsulation, any code anywhere in a large program could set a BankAccount’s balance directly, to any value, including a negative one, with zero validation. As a codebase grows, that means the same "is this change even allowed" logic ends up scattered and duplicated everywhere the field is touched, instead of living in exactly one place.

---

## 2. Real-Life Analogy

![A medicine capsule protecting its ingredients behind a shell, accessed only by swallowing it](../images/encapsulation/1784884602286-21081037.png)

A medicine capsule hides its actual ingredients behind a shell. You never touch the raw powder directly, you interact with the medicine in exactly one sanctioned way: swallowing the capsule whole. The shell is not there to be annoying, it protects the contents and controls how they are used.

![A car dashboard exposing pedals and a steering wheel while hiding the engine internals](../images/encapsulation/1784884604121-468797908.png)

A car dashboard works the same way. As a driver, you press a pedal and turn a wheel, you never reach in and directly move the engine’s pistons yourself. The pedals and wheel are the **public interface**, the engine internals are hidden, and that separation is exactly what keeps the car safe to operate.

---

## 3. Problem It Solves & Definition

Encapsulation solves the problem of **uncontrolled, unvalidated state changes**. A class often has rules its data must always follow, an **invariant**, like "balance can never be negative." If any code anywhere can set that field directly, nothing enforces that rule, and the object can end up in an invalid, broken state.

> **Definition**
> 
> Encapsulation is the practice of bundling an object’s data with the methods that operate on it, and restricting direct access to that data so it can only be read or modified through a controlled, validating interface. In simple terms: hide the data, expose only safe, checked ways to change it.

---

## 4. Key Terminology

- **Encapsulation:** bundling data and behavior together, while hiding the data behind a controlled interface.
- **Information hiding:** the specific act of making internal details inaccessible from outside the class.
- **Invariant:** a rule about an object’s state that must always hold true, e.g. balance is never negative.
- **Getter:** a public method that returns a private field’s value in a controlled, read-only way.
- **Setter:** a public method that changes a private field’s value, ideally after validating the new value.
- **Validation:** checking that an incoming value or operation is legal before applying it to the object’s state.

---

## 5. Visual Diagram

![A BankAccount capsule with private balance hidden inside and only public methods reaching through the boundary](../images/encapsulation/1784884606137-703990315.png)

The balance field never leaves the boundary of the BankAccount capsule. The only way in or out is through deposit and withdraw, and both of those methods get to check whether a given change should be allowed before they let it happen.

---

## 6. Syntax & Code Example

Encapsulation itself has no special keyword, it is a pattern built from things you already know: a private field, plus public methods that validate before touching it.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Account account = new Account();
        account.deposit(100);
        account.deposit(-50); // rejected by validation
        System.out.println(account.getBalance());
    }
}

class Account {
    private double balance; // hidden state

    public void deposit(double amount) { // controlled entry point
        if (amount <= 0) return; // validation guards the invariant
        balance += amount;
    }

    public double getBalance() {
        return balance;
    }
}
```

**python**

```python
class Account:
    def __init__(self):
        self.__balance = 0.0  # hidden state

    def deposit(self, amount):  # controlled entry point
        if amount <= 0:
            return  # validation guards the invariant
        self.__balance += amount

    def get_balance(self):
        return self.__balance


if __name__ == "__main__":
    account = Account()
    account.deposit(100.0)
    account.deposit(-50.0)  # rejected by validation
    print(account.get_balance())
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

class Account {
private:
    double balance = 0; // hidden state

public:
    void deposit(double amount) { // controlled entry point
        if (amount <= 0) return; // validation guards the invariant
        balance += amount;
    }

    double getBalance() {
        return balance;
    }
};

int main() {
    Account account;
    account.deposit(100);
    account.deposit(-50); // rejected by validation
    cout << fixed << setprecision(1) << account.getBalance() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Account
{
    private double balance;

    public void Deposit(double amount)
    {
        if (amount <= 0) return;
        balance += amount;
    }

    public double GetBalance()
    {
        return balance;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Account account = new Account();
        account.Deposit(100);
        account.Deposit(-50);
        Console.WriteLine(account.GetBalance().ToString("0.0###############"));
    }
}
```

**go**

```go
package main

import "fmt"

type Account struct {
	balance float64
}

func (a *Account) Deposit(amount float64) {
	if amount <= 0 {
		return
	}
	a.balance += amount
}

func (a *Account) GetBalance() float64 {
	return a.balance
}

func main() {
	account := &Account{}
	account.Deposit(100)
	account.Deposit(-50)
	fmt.Printf("%.1f\n", account.GetBalance())
}
```

This example builds a BankAccount whose balance can never go negative, no matter what any caller tries to do:

**java**

```java
public class Main {
    public static void main(String[] args) {
        BankAccount account = new BankAccount(1000);

        account.deposit(500);   // valid: balance becomes 1500
        account.withdraw(2000); // invalid: exceeds balance, rejected
        account.withdraw(300);  // valid: balance becomes 1200

        System.out.println("Final balance: " + account.getBalance());
    }
}

// BankAccount enforces its own rules, nobody outside can bypass them
class BankAccount {
    private double balance; // hidden: cannot be touched directly from outside

    public BankAccount(double initialBalance) {
        if (initialBalance < 0) {
            throw new IllegalArgumentException("Initial balance cannot be negative");
        }
        this.balance = initialBalance;
    }

    public void deposit(double amount) {
        if (amount <= 0) { // reject nonsense input before it corrupts state
            System.out.println("Deposit rejected: amount must be positive");
            return;
        }
        balance += amount;
        System.out.println("Deposited " + amount + ", balance now " + balance);
    }

    public void withdraw(double amount) {
        if (amount > balance) { // the core invariant: balance can never go negative
            System.out.println("Withdrawal rejected: insufficient funds");
            return;
        }
        balance -= amount;
        System.out.println("Withdrew " + amount + ", balance now " + balance);
    }

    public double getBalance() {
        return balance; // read-only access, no public setter exists at all
    }
}
```

**python**

```python
class BankAccount:
    def __init__(self, initial_balance):
        if initial_balance < 0:
            raise ValueError("Initial balance cannot be negative")
        self.__balance = initial_balance  # hidden: name-mangled, not directly reachable

    def deposit(self, amount):
        if amount <= 0:  # reject nonsense input before it corrupts state
            print("Deposit rejected: amount must be positive")
            return
        self.__balance += amount
        print(f"Deposited {amount}, balance now {self.__balance}")

    def withdraw(self, amount):
        if amount > self.__balance:  # the core invariant: balance can never go negative
            print("Withdrawal rejected: insufficient funds")
            return
        self.__balance -= amount
        print(f"Withdrew {amount}, balance now {self.__balance}")

    def get_balance(self):
        return self.__balance  # read-only access, no public setter exists at all


if __name__ == "__main__":
    account = BankAccount(1000.0)

    account.deposit(500.0)    # valid: balance becomes 1500
    account.withdraw(2000.0)  # invalid: exceeds balance, rejected
    account.withdraw(300.0)   # valid: balance becomes 1200

    print("Final balance:", account.get_balance())
```

**cpp**

```cpp
#include <iostream>
#include <iomanip>
#include <stdexcept>
using namespace std;

// BankAccount enforces its own rules, nobody outside can bypass them
class BankAccount {
private:
    double balance; // hidden: cannot be touched directly from outside

public:
    BankAccount(double initialBalance) {
        if (initialBalance < 0) {
            throw invalid_argument("Initial balance cannot be negative");
        }
        balance = initialBalance;
    }

    void deposit(double amount) {
        if (amount <= 0) { // reject nonsense input before it corrupts state
            cout << "Deposit rejected: amount must be positive" << endl;
            return;
        }
        balance += amount;
        cout << "Deposited " << amount << ", balance now " << balance << endl;
    }

    void withdraw(double amount) {
        if (amount > balance) { // the core invariant: balance can never go negative
            cout << "Withdrawal rejected: insufficient funds" << endl;
            return;
        }
        balance -= amount;
        cout << "Withdrew " << amount << ", balance now " << balance << endl;
    }

    double getBalance() {
        return balance; // read-only access, no public setter exists at all
    }
};

int main() {
    cout << fixed << setprecision(1);
    BankAccount account(1000);

    account.deposit(500);   // valid: balance becomes 1500
    account.withdraw(2000); // invalid: exceeds balance, rejected
    account.withdraw(300);  // valid: balance becomes 1200

    cout << "Final balance: " << account.getBalance() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        BankAccount account = new BankAccount(1000);

        account.Deposit(500);
        account.Withdraw(2000);
        account.Withdraw(300);

        Console.WriteLine("Final balance: " + BankAccount.Format(account.GetBalance()));
    }
}

class BankAccount
{
    private double balance;

    public BankAccount(double initialBalance)
    {
        if (initialBalance < 0)
        {
            throw new ArgumentException("Initial balance cannot be negative");
        }
        this.balance = initialBalance;
    }

    public static string Format(double value)
    {
        return value.ToString("0.0###############");
    }

    public void Deposit(double amount)
    {
        if (amount <= 0)
        {
            Console.WriteLine("Deposit rejected: amount must be positive");
            return;
        }
        balance += amount;
        Console.WriteLine("Deposited " + Format(amount) + ", balance now " + Format(balance));
    }

    public void Withdraw(double amount)
    {
        if (amount > balance)
        {
            Console.WriteLine("Withdrawal rejected: insufficient funds");
            return;
        }
        balance -= amount;
        Console.WriteLine("Withdrew " + Format(amount) + ", balance now " + Format(balance));
    }

    public double GetBalance()
    {
        return balance;
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type BankAccount struct {
	balance float64
}

func NewBankAccount(initialBalance float64) (*BankAccount, error) {
	if initialBalance < 0 {
		return nil, errors.New("Initial balance cannot be negative")
	}
	return &BankAccount{balance: initialBalance}, nil
}

func (b *BankAccount) Deposit(amount float64) {
	if amount <= 0 {
		fmt.Println("Deposit rejected: amount must be positive")
		return
	}
	b.balance += amount
	fmt.Printf("Deposited %.1f, balance now %.1f\n", amount, b.balance)
}

func (b *BankAccount) Withdraw(amount float64) {
	if amount > b.balance {
		fmt.Println("Withdrawal rejected: insufficient funds")
		return
	}
	b.balance -= amount
	fmt.Printf("Withdrew %.1f, balance now %.1f\n", amount, b.balance)
}

func (b *BankAccount) GetBalance() float64 {
	return b.balance
}

func main() {
	account, err := NewBankAccount(1000)
	if err != nil {
		fmt.Println(err)
		return
	}

	account.Deposit(500)
	account.Withdraw(2000)
	account.Withdraw(300)

	fmt.Printf("Final balance: %.1f\n", account.GetBalance())
}
```

---

## 7. Code Breakdown

- **private double balance;** is completely inaccessible from outside BankAccount, there is no way to reach it except through the class’s own methods.
- **the constructor** validates initialBalance before ever assigning it, an invalid object can never even be created.
- **deposit(amount)** rejects non-positive amounts before touching balance at all.
- **withdraw(amount)** rejects any amount larger than the current balance, this single check is what guarantees the "never negative" invariant, and it lives in exactly one place.
- **getBalance()** is a getter with no matching public setter, callers can read the balance but can never assign it directly.

---

## 8. Dry Run & Invariant Enforcement

![Balance moving through a valid deposit, a rejected over-withdrawal, and a valid withdrawal](../images/encapsulation/1784884610099-64700439.png)

Here is exactly what happens at each step, and why the middle one gets rejected:

| Step | Call | Result |
|---|---|---|
| 1 | account.deposit(500) | balance: 1000 to 1500, allowed since amount is positive |
| 2 | account.withdraw(2000) | rejected: 2000 is greater than the current balance of 1500 |
| 3 | account.withdraw(300) | balance: 1500 to 1200, allowed since 300 is within balance |

Notice that step 2 never even reaches the subtraction, the validation check stops it before balance is touched at all, which is exactly why the invariant can never be violated.

![A private field alone is not enough, validation inside the methods is what actually enforces the invariant](../images/encapsulation/1784884611789-976637580.png)

---

## 9. Behind the Scenes (Why Private Alone Is Not Enough)

It is a common misunderstanding that marking a field private is, by itself, "encapsulation." Private only stops **direct** access, it says nothing about whether the class’s own methods behave safely.

---

### 9.1 A Class Can Be Private Yet Still Broken

If BankAccount’s withdraw method had no balance check at all, balance would still be private, but the object could still end up negative, just through a public method instead of direct field access. True encapsulation requires both: hidden data, AND methods that actually validate before mutating it.

---

### 9.2 Encapsulation Is a Design Discipline, Not Just a Keyword

The private keyword is enforced by the compiler (as covered in Access Modifiers), but writing correct validation logic inside your methods is entirely up to you as the class’s author, the language cannot check that your business rules are correct, only that outside code cannot bypass your methods.

---

## 10. Real-World Use Cases & Industry Examples

![Encapsulation protecting state changes across e-commerce, banking, social and gaming domains](../images/encapsulation/1784884613533-528423360.png)

- **E-commerce:** a cart’s total is recalculated only through addItem/removeItem methods, never set directly, so it can never drift out of sync with the actual items.
- **Banking:** exactly the BankAccount pattern above, every real banking system validates every balance change.
- **Social Media:** a post’s like count changes only through a likePost() method, which can enforce "one like per user" rules that a raw counter increment could never guarantee.
- **Gaming:** a character’s health changes only through takeDamage()/heal(), which can clamp health between 0 and a maximum, a public health field could easily be set to something impossible like negative health.

This same idea scales up to entire library APIs, not just single classes:

![The Java List interface hiding whether an ArrayList or a LinkedList is actually doing the work underneath](../images/encapsulation/1784884615214-252122550.png)

The **Java Collections** framework’s List interface is a form of encapsulation at the API level: code written against List never needs to know whether it is really backed by an ArrayList or a LinkedList internally, the internal implementation is free to change without breaking anything that depends on the interface.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Invariants are enforced in exactly one place, instead of duplicated everywhere a field is touched. | Adds a small amount of boilerplate, getters and setters instead of directly accessing a field. |
| Internal representation can change freely as long as the public methods keep working the same way. | Over-encapsulating trivial data (like a simple coordinate pair) can add ceremony with little real benefit. |
| Bugs caused by invalid state are caught immediately at the point of mutation, not discovered much later. | Poorly designed validation logic can still let bad states through, encapsulation only helps if the checks are actually correct. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

The most direct version of this mistake looks like this:

![Outside code reaching directly into a public field and setting it to an invalid, negative value](../images/encapsulation/1784884608485-229004498.png)

- Adding a public getter AND a public setter for every private field automatically, which quietly recreates the exact same "anyone can set anything" problem encapsulation was meant to prevent.
- Writing a setter that assigns the field with no validation at all, this is private in name only, it protects nothing.
- Forgetting to validate inside the constructor, letting an object start its life already in an invalid state.
- Exposing a mutable internal object (like a List field) directly through a getter, callers can then mutate it from outside without going through any of the class’s own methods.

### 12.2 Best Practices

- Only add a setter if external code genuinely needs to change that value, and always validate inside it.
- Prefer meaningful behavior methods (deposit, withdraw) over generic setBalance(), behavior methods can enforce rules that a raw setter cannot.
- Validate as early as possible, ideally in the constructor, so invalid objects can never be created in the first place.
- When returning a mutable field from a getter, consider returning a copy so callers cannot silently corrupt the original.

---

## 13. Key Takeaways & Cheat Sheet

- Encapsulation bundles data with the behavior that operates on it, and hides that data behind a validating interface.
- Private alone is not encapsulation, the class’s own methods must actually validate before mutating state.
- An invariant (like "balance is never negative") should be enforced in exactly one place: inside the class itself.
- Getters expose read access, setters (when they exist at all) should validate every incoming change.
- Encapsulation lets internal implementation change freely, as long as the public interface’s behavior stays the same.

| Term | One-line meaning |
|---|---|
| Encapsulation | Hiding data, exposing only a validated interface to it |
| Information hiding | Making internal details inaccessible from outside |
| Invariant | A rule about state that must always hold true |
| Getter | Controlled, read-only access to a private field |
| Setter | Controlled, validated write access to a private field |

> **Interview tip**
> 
> If asked "isn’t a private field with a public getter and setter just the same as a public field," the fastest correct answer is: no, because the setter can validate the incoming value and reject anything that would break the object’s invariants, a public field can be set to literally anything with zero checks.
