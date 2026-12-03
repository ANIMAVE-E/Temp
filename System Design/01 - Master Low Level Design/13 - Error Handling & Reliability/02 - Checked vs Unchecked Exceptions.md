# Checked vs Unchecked Exceptions

*Master Low Level Design › Error Handling & Reliability*

Source: https://algorithmxlr8.io/lld/checked-vs-unchecked-exceptions

When your code encounters something it cannot handle a file that doesn't exist, a network that dropped, a **number divided by zero** it throws an exception. But not all exceptions are equal. Some demand that you acknowledge them at compile time.

Others fly past silently until they crash your program at runtime. Understanding the difference is one of the most important judgment calls in software design.

> This lesson covers what checked and unchecked exceptions are, how the three major languages handle them, when to use each, and the mistakes that show up most often in real codebases.

### 

## 1. The core idea

A checked exception is one the compiler forces you to deal with. You must either catch it or declare that your method might throw it.

An unchecked exception is one the compiler ignores it may or may not be caught, and the program only finds out at runtime if something goes wrong.

Think of it this way: checked exceptions say "**this failure is expected and you must plan for it.**" Unchecked exceptions say "**this failure represents a bug or an environment you cannot recover from.**"

Java exception hierarchy only Java has a formal compiler-enforced checked/unchecked split

---

## 2. Checked exceptions

A checked exception must be handled at compile time. The compiler refuses to build your program if you call a method that declares it throws a checked exception and you neither catch it nor re-declare it in your own method's signature.

**The intent is good:** it forces the caller to think about failure modes they would otherwise forget.

**javascript**

```javascript
import java.io.*;

class FileReader {

    // declares it may throw — caller MUST handle or re-declare

    static String readFile(String path) throws IOException {
        try (BufferedReader br = new BufferedReader(new java.io.FileReader(path))) {
            return br.readLine();
        }
    }
}

public class Main {

    public static void main(String[] args) {
        try {

            String line = FileReader.readFile("data.txt");
            System.out.println(line);

        } catch (IOException e) {

            System.out.println("File error: " + e.getMessage());
        }
        // removing the try-catch is a COMPILE ERROR — not a runtime surprise
    }
}
```

**python**

```python
def read_file(path):
    with open(path, "r") as f:
        return f.readline()


if __name__ == "__main__":
    with open("data.txt", "w") as f:
        f.write("hello")

    try:
        line = read_file("data.txt")
        print(line)
    except OSError as e:
        print(f"File error: {e}")
    # Python does not enforce this catch at compile time, unlike Java's checked exceptions;
    # omitting the try/except here would only fail at runtime, not compile time
```

**java**

```java
import java.io.*;

public class Main {

    public static void main(String[] args) throws IOException {
        try (BufferedWriter writer = new BufferedWriter(new java.io.FileWriter("data.txt"))) {
            writer.write("hello");
        }

        try {

            String line = FileReader.readFile("data.txt");
            System.out.println(line);

        } catch (IOException e) {

            System.out.println("File error: " + e.getMessage());
        }
        // removing the try-catch is a COMPILE ERROR, not a runtime surprise
    }
}

class FileReader {

    // declares it may throw, caller MUST handle or re-declare

    static String readFile(String path) throws IOException {
        try (BufferedReader br = new BufferedReader(new java.io.FileReader(path))) {
            return br.readLine();
        }
    }
}
```

**cpp**

```cpp
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

string readFile(const string& path) {
    ifstream file(path);
    if (!file.is_open()) {
        throw runtime_error("could not open file: " + path);
    }
    string line;
    getline(file, line);
    return line;
}

int main() {
    ofstream out("data.txt");
    out << "hello";
    out.close();

    try {
        string line = readFile("data.txt");
        cout << line << endl;
    } catch (const runtime_error& e) {
        cout << "File error: " << e.what() << endl;
    }
    // C++ has no checked exceptions either, the compiler never forces this catch block
    return 0;
}
```

**csharp**

```csharp
using System;
using System.IO;

public class Program
{
    static void Main(string[] args)
    {
        File.WriteAllText("data.txt", "hello");

        try
        {
            string line = FileReader.ReadFile("data.txt");
            Console.WriteLine(line);
        }
        catch (IOException e)
        {
            Console.WriteLine("File error: " + e.Message);
        }
    }
}

class FileReader
{
    public static string ReadFile(string path)
    {
        using (StreamReader reader = new StreamReader(path))
        {
            return reader.ReadLine();
        }
    }
}
```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"os"
)

func readFile(path string) (string, error) {
	file, err := os.Open(path)
	if err != nil {
		return "", err
	}
	defer file.Close()
	scanner := bufio.NewScanner(file)
	if scanner.Scan() {
		return scanner.Text(), nil
	}
	return "", scanner.Err()
}

func main() {
	if err := os.WriteFile("data.txt", []byte("hello"), 0644); err != nil {
		fmt.Println("File error: " + err.Error())
		return
	}

	line, err := readFile("data.txt")
	if err != nil {
		fmt.Println("File error: " + err.Error())
		return
	}
	fmt.Println(line)
}
```

Java is the only mainstream language with compiler-enforced checked exceptions. C++ and Python treat every exception as unchecked catching is always optional, and only documentation or testing reveals what a function might throw.

---

## 3. Unchecked exceptions

An unchecked exception is one the compiler does not require you to handle. It propagates up the call stack until something catches it, or it crashes the program.

These typically represent programming mistakes accessing a null reference, going out of array bounds, **dividing by zero** where recovery at the call site rarely makes sense.

**javascript**

```javascript
class BankAccount {
    double balance;

    BankAccount(double balance) {

        if (balance < 0)
            // unchecked — extends RuntimeException
            throw new IllegalArgumentException("Balance cannot be negative");
        this.balance = balance;
    }

    void withdraw(double amount) {

        if (amount > balance)
            throw new IllegalStateException("Insufficient funds");
        balance -= amount;
    }
}

// No throws declaration needed. No try-catch required.
// Compiler will not complain if you skip the catch.

BankAccount acc = new BankAccount(500);
acc.withdraw(1000);   // crashes at runtime with IllegalStateException
```

**python**

```python
class InsufficientFundsError(Exception):
    pass


class BankAccount:
    def __init__(self, balance):
        if balance < 0:
            raise ValueError("Balance cannot be negative")
        self.balance = balance

    def withdraw(self, amount):
        if amount > self.balance:
            raise InsufficientFundsError("Insufficient funds")
        self.balance -= amount


# Python has no separate "unchecked" category, every exception behaves this way,
# nothing forces the caller to catch anything at all

if __name__ == "__main__":
    acc = BankAccount(500)
    try:
        acc.withdraw(1000)   # crashes at runtime with InsufficientFundsError
    except InsufficientFundsError as e:
        print(f"Caught unchecked exception: {e}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        BankAccount acc = new BankAccount(500);
        try {
            acc.withdraw(1000);   // crashes at runtime with IllegalStateException
        } catch (IllegalStateException e) {
            System.out.println("Caught unchecked exception: " + e.getMessage());
        }
    }
}

class BankAccount {
    double balance;

    BankAccount(double balance) {

        if (balance < 0)
            // unchecked, extends RuntimeException
            throw new IllegalArgumentException("Balance cannot be negative");
        this.balance = balance;
    }

    void withdraw(double amount) {

        if (amount > balance)
            throw new IllegalStateException("Insufficient funds");
        balance -= amount;
    }
}

// No throws declaration needed. No try-catch required.
// Compiler will not complain if you skip the catch.
```

**cpp**

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class BankAccount {
public:
    double balance;

    BankAccount(double balance) {
        if (balance < 0)
            throw invalid_argument("Balance cannot be negative");
        this->balance = balance;
    }

    void withdraw(double amount) {
        if (amount > balance)
            throw runtime_error("Insufficient funds");
        balance -= amount;
    }
};

// C++ has no checked/unchecked distinction either, nothing forces a catch block

int main() {
    BankAccount acc(500);
    try {
        acc.withdraw(1000);   // throws at runtime
    } catch (const runtime_error& e) {
        cout << "Caught unchecked exception: " << e.what() << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        BankAccount acc = new BankAccount(500);
        try
        {
            acc.Withdraw(1000);
        }
        catch (InvalidOperationException e)
        {
            Console.WriteLine("Caught unchecked exception: " + e.Message);
        }
    }
}

class BankAccount
{
    public double Balance;

    public BankAccount(double balance)
    {
        if (balance < 0)
            throw new ArgumentException("Balance cannot be negative");
        Balance = balance;
    }

    public void Withdraw(double amount)
    {
        if (amount > Balance)
            throw new InvalidOperationException("Insufficient funds");
        Balance -= amount;
    }
}
```

**go**

```go
package main

import "fmt"

type IllegalStateException struct {
	message string
}

func (e *IllegalStateException) Error() string {
	return e.message
}

type IllegalArgumentException struct {
	message string
}

func (e *IllegalArgumentException) Error() string {
	return e.message
}

type BankAccount struct {
	balance float64
}

func NewBankAccount(balance float64) *BankAccount {
	if balance < 0 {
		panic(&IllegalArgumentException{"Balance cannot be negative"})
	}
	return &BankAccount{balance: balance}
}

func (b *BankAccount) withdraw(amount float64) {
	if amount > b.balance {
		panic(&IllegalStateException{"Insufficient funds"})
	}
	b.balance -= amount
}

func main() {
	acc := NewBankAccount(500)
	func() {
		defer func() {
			if r := recover(); r != nil {
				if e, ok := r.(*IllegalStateException); ok {
					fmt.Println("Caught unchecked exception: " + e.Error())
					return
				}
				panic(r)
			}
		}()
		acc.withdraw(1000)
	}()
}
```

---

## 4. Catching and re-throwing

Catching an exception lets you react to the failure log it, clean up resources, return a fallback, or wrap it in a higher-level exception that makes more sense to the caller. Re-throwing means you handle what you can and let the rest propagate.

**javascript**

```javascript
class PaymentService {
    void process(String file) throws PaymentException {
        try {
            String data = FileReader.readFile(file);
            parseAndPay(data);
        } catch (IOException e) {
            // wrap low-level I/O detail in a domain exception
            throw new PaymentException("Could not read payment file", e);
        } catch (NumberFormatException e) {
            // unchecked — catch only what you can handle meaningfully
            throw new PaymentException("Malformed payment data", e);
        } finally {
            cleanupResources();   // always runs
        }
    }
}
```

**python**

```python
class PaymentException(Exception):
    def __init__(self, message, cause=None):
        super().__init__(message)
        self.__cause__ = cause


class PaymentService:
    def process(self, file):
        try:
            data = self._read_file(file)
            self._parse_and_pay(data)
        except OSError as e:
            # wrap low-level I/O detail in a domain exception
            raise PaymentException("Could not read payment file", e)
        except ValueError as e:
            # Python has no unchecked/checked split, but the same idea applies:
            # catch only the specific errors you can meaningfully handle
            raise PaymentException("Malformed payment data", e)
        finally:
            self._cleanup_resources()   # always runs

    def _read_file(self, path):
        return "42"

    def _parse_and_pay(self, data):
        int(data)
        print(f"Paid amount: {data}")

    def _cleanup_resources(self):
        print("Resources cleaned up")


if __name__ == "__main__":
    PaymentService().process("payment.txt")
```

**java**

```java
public class Main {
    public static void main(String[] args) throws PaymentException {
        new PaymentService().process("payment.txt");
    }
}

class PaymentException extends Exception {
    PaymentException(String message, Throwable cause) {
        super(message, cause);
    }
}

class PaymentService {
    void process(String file) throws PaymentException {
        try {
            String data = readFile(file);
            parseAndPay(data);
        } catch (java.io.IOException e) {
            // wrap low-level I/O detail in a domain exception
            throw new PaymentException("Could not read payment file", e);
        } catch (NumberFormatException e) {
            // unchecked, catch only what you can handle meaningfully
            throw new PaymentException("Malformed payment data", e);
        } finally {
            cleanupResources();   // always runs
        }
    }

    String readFile(String path) throws java.io.IOException {
        return "42";
    }

    void parseAndPay(String data) {
        Integer.parseInt(data);
        System.out.println("Paid amount: " + data);
    }

    void cleanupResources() {
        System.out.println("Resources cleaned up");
    }
}
```

**cpp**

```cpp
#include <exception>
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

class PaymentException : public exception {
    string message;
public:
    PaymentException(const string& msg, const exception* cause = nullptr) {
        message = msg;
        if (cause) message += " (caused by: " + string(cause->what()) + ")";
    }
    const char* what() const noexcept override { return message.c_str(); }
};

class PaymentService {
public:
    void process(const string& file) {
        try {
            try {
                string data = readFile(file);
                parseAndPay(data);
            } catch (const runtime_error& e) {
                throw PaymentException("Could not read payment file", &e);
            } catch (const invalid_argument& e) {
                throw PaymentException("Malformed payment data", &e);
            }
        } catch (...) {
            // C++ has no finally keyword; RAII (destructor based cleanup) is the
            // idiomatic replacement, this catch-and-rethrow just simulates "always runs"
            cleanupResources();
            throw;
        }
        cleanupResources();
    }

private:
    string readFile(const string& path) { return "42"; }
    void parseAndPay(const string& data) { stoi(data); cout << "Paid amount: " << data << endl; }
    void cleanupResources() { cout << "Resources cleaned up" << endl; }
};

int main() {
    PaymentService().process("payment.txt");
    return 0;
}
```

**csharp**

```csharp
using System;
using System.IO;

public class Program
{
    static void Main(string[] args)
    {
        new PaymentService().Process("payment.txt");
    }
}

class PaymentException : Exception
{
    public PaymentException(string message, Exception cause) : base(message, cause)
    {
    }
}

class PaymentService
{
    public void Process(string file)
    {
        try
        {
            string data = ReadFile(file);
            ParseAndPay(data);
        }
        catch (IOException e)
        {
            throw new PaymentException("Could not read payment file", e);
        }
        catch (FormatException e)
        {
            throw new PaymentException("Malformed payment data", e);
        }
        finally
        {
            CleanupResources();
        }
    }

    string ReadFile(string path)
    {
        return "42";
    }

    void ParseAndPay(string data)
    {
        int.Parse(data);
        Console.WriteLine("Paid amount: " + data);
    }

    void CleanupResources()
    {
        Console.WriteLine("Resources cleaned up");
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"os"
	"strconv"
)

type PaymentException struct {
	message string
	cause   error
}

func (e *PaymentException) Error() string {
	return e.message
}

func (e *PaymentException) Unwrap() error {
	return e.cause
}

type PaymentService struct{}

func (s *PaymentService) process(file string) error {
	defer s.cleanupResources()
	data, err := s.readFile(file)
	if err != nil {
		return &PaymentException{"Could not read payment file", err}
	}
	if err := s.parseAndPay(data); err != nil {
		return &PaymentException{"Malformed payment data", err}
	}
	return nil
}

func (s *PaymentService) readFile(path string) (string, error) {
	return "42", nil
}

func (s *PaymentService) parseAndPay(data string) error {
	if _, err := strconv.Atoi(data); err != nil {
		return err
	}
	fmt.Println("Paid amount: " + data)
	return nil
}

func (s *PaymentService) cleanupResources() {
	fmt.Println("Resources cleaned up")
}

func main() {
	service := &PaymentService{}
	if err := service.process("payment.txt"); err != nil {
		fmt.Println(err.Error())
		os.Exit(1)
	}
}
```

The pattern of catching a low-level exception and re-throwing a domain-specific one is called exception translation.

The caller of `PaymentService` should not have to know that the failure was an `IOException` at the file layer it only needs to know the payment failed and why.

Wrapping preserves the original cause for logging and debugging while keeping the API clean.

---

## 5. Creating custom exceptions

Custom exceptions let you name failures in terms that make sense for your domain rather than leaking implementation details to callers. In Java you choose whether to make them checked or unchecked by which class you extend.

**javascript**

```javascript
// Checked — extends Exception directly
class InsufficientFundsException extends Exception {
    private final double shortfall;

    InsufficientFundsException(double shortfall) {
        super("Short by $" + shortfall);
        this.shortfall = shortfall;
    }
    double getShortfall() { return shortfall; }
}

// Unchecked — extends RuntimeException
class InvalidAmountException extends RuntimeException {
    InvalidAmountException(String msg) { super(msg); }
}

// usage
void withdraw(double amount) throws InsufficientFundsException {
    if (amount <= 0) throw new InvalidAmountException("Amount must be positive");
    if (amount > balance) throw new InsufficientFundsException(amount - balance);
    balance -= amount;
}
```

**python**

```python
class InsufficientFundsError(Exception):
    def __init__(self, shortfall):
        super().__init__(f"Short by ${shortfall}")
        self.shortfall = shortfall


class InvalidAmountError(Exception):
    pass


class Account:
    def __init__(self):
        self.balance = 100.0

    def withdraw(self, amount):
        if amount <= 0:
            raise InvalidAmountError("Amount must be positive")
        if amount > self.balance:
            raise InsufficientFundsError(amount - self.balance)
        self.balance -= amount


# Python has no checked/unchecked split, both exception types behave identically here

if __name__ == "__main__":
    account = Account()
    try:
        account.withdraw(150)
    except InsufficientFundsError as e:
        print(f"Checked exception caught: {e}, short by {e.shortfall}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Account account = new Account();
        try {
            account.withdraw(150);
        } catch (InsufficientFundsException e) {
            System.out.println("Checked exception caught: " + e.getMessage() + ", short by " + e.getShortfall());
        }
    }
}

class InsufficientFundsException extends Exception {
    private final double shortfall;

    InsufficientFundsException(double shortfall) {
        super("Short by $" + shortfall);
        this.shortfall = shortfall;
    }
    double getShortfall() { return shortfall; }
}

class InvalidAmountException extends RuntimeException {
    InvalidAmountException(String msg) { super(msg); }
}

class Account {
    double balance = 100;

    void withdraw(double amount) throws InsufficientFundsException {
        if (amount <= 0) throw new InvalidAmountException("Amount must be positive");
        if (amount > balance) throw new InsufficientFundsException(amount - balance);
        balance -= amount;
    }
}
```

**cpp**

```cpp
#include <exception>
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

string formatDouble(double value) {
    ostringstream out;
    if (value == (long long)value) out << (long long)value << ".0";
    else out << value;
    return out.str();
}

class InsufficientFundsException : public exception {
    string message;
    double shortfall;
public:
    InsufficientFundsException(double shortfall) : shortfall(shortfall) {
        message = "Short by $" + formatDouble(shortfall);
    }
    const char* what() const noexcept override { return message.c_str(); }
    double getShortfall() const { return shortfall; }
};

class InvalidAmountException : public exception {
    string message;
public:
    InvalidAmountException(const string& msg) : message(msg) {}
    const char* what() const noexcept override { return message.c_str(); }
};

class Account {
public:
    double balance = 100;

    void withdraw(double amount) {
        if (amount <= 0) throw InvalidAmountException("Amount must be positive");
        if (amount > balance) throw InsufficientFundsException(amount - balance);
        balance -= amount;
    }
};

// C++ has no checked/unchecked split either, the compiler never forces a catch here

int main() {
    Account account;
    try {
        account.withdraw(150);
    } catch (const InsufficientFundsException& e) {
        cout << "Checked exception caught: " << e.what() << ", short by " << formatDouble(e.getShortfall()) << endl;
    }
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void Main(string[] args)
    {
        Account account = new Account();
        try
        {
            account.Withdraw(150);
        }
        catch (InsufficientFundsException e)
        {
            Console.WriteLine("Checked exception caught: " + e.Message + ", short by " + Formatter.FormatDouble(e.Shortfall));
        }
    }
}

static class Formatter
{
    public static string FormatDouble(double value)
    {
        if (value == Math.Floor(value))
            return ((long)value).ToString() + ".0";
        return value.ToString(System.Globalization.CultureInfo.InvariantCulture);
    }
}

class InsufficientFundsException : Exception
{
    private readonly double shortfall;

    public InsufficientFundsException(double shortfall) : base("Short by $" + Formatter.FormatDouble(shortfall))
    {
        this.shortfall = shortfall;
    }

    public double Shortfall
    {
        get { return shortfall; }
    }
}

class InvalidAmountException : Exception
{
    public InvalidAmountException(string msg) : base(msg)
    {
    }
}

class Account
{
    public double Balance = 100;

    public void Withdraw(double amount)
    {
        if (amount <= 0) throw new InvalidAmountException("Amount must be positive");
        if (amount > Balance) throw new InsufficientFundsException(amount - Balance);
        Balance -= amount;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
	"strconv"
)

func formatDouble(value float64) string {
	if value == math.Floor(value) {
		return strconv.FormatFloat(value, 'f', 1, 64)
	}
	return strconv.FormatFloat(value, 'f', -1, 64)
}

type InsufficientFundsException struct {
	shortfall float64
}

func (e *InsufficientFundsException) Error() string {
	return "Short by $" + formatDouble(e.shortfall)
}

func (e *InsufficientFundsException) getShortfall() float64 {
	return e.shortfall
}

type InvalidAmountException struct {
	message string
}

func (e *InvalidAmountException) Error() string {
	return e.message
}

type Account struct {
	balance float64
}

func (a *Account) withdraw(amount float64) error {
	if amount <= 0 {
		panic(&InvalidAmountException{"Amount must be positive"})
	}
	if amount > a.balance {
		return &InsufficientFundsException{amount - a.balance}
	}
	a.balance -= amount
	return nil
}

func main() {
	account := &Account{balance: 100}
	if err := account.withdraw(150); err != nil {
		if e, ok := err.(*InsufficientFundsException); ok {
			fmt.Println("Checked exception caught: " + e.Error() + ", short by " + formatDouble(e.getShortfall()))
		}
	}
}
```

### 

## 6. Checked vs unchecked: when to use which

**Use checked when**

- The failure is expected and the caller can reasonably recover file not found, network timeout, invalid user input
- The failure is part of the contract the caller must acknowledge it exists
- You are writing a library and want to force consumers to handle failure paths
- Java only: `IOException`, `SQLException`, `ParseException`

**Use unchecked when**

- The failure represents a programming mistake null pointer, bad argument, out of bounds
- Recovery at the call site does not make sense you'd just log and exit anyway
- You are using C++ or Python (no choice all exceptions are unchecked)
- Propagating checked exceptions would pollute every method signature in the call chain

---

## 7. How the three languages differ

- Java:** Only language with compiler-enforced checked exceptions. Extends Exception for checked, RuntimeException for unchecked. finally block always runs. Use try-with-resources for Auto Close able objects.
- C++:** No checked exceptions. Old throw()specs deprecated in C++11 and removed in C++17. Use no except to mark functions that never throw. No finally use RAII (destructors) for cleanup. Catch byconst ref.
- Python:** No checked exceptions. All exceptions are unchecked. User aise X from Y to chain causes. finally and else blocks ontry. Convention: exception class names end inError. Built-ins like Value Error, Type Error cover most cases.

---

## 8. Access rules and propagation

- Catch a parent type: **catching`Exception`catches all checked exceptions; catching`RuntimeException`catches all unchecked ones but be specific when possible
- Multi-catch (Java 7+):**`catch (IOException | SQLException e)`handles two unrelated checked types in one block without duplicating the handler
- Swallowing exceptions silently: **an empty catch block discards the failure entirely future debugging becomes nearly impossible without even a log line
- Catching `Exception` or `Throwable` broadly: **swallows errors like`OutOfMemoryError`you cannot recover from catch the narrowest type that makes sense
- Checked exceptions and lambdas (Java): **functional interfaces like`Runnable`declare no checked exceptions wrapping a checked call inside a lambda requires an explicit try-catch or a custom functional interface
- C++ catch by const reference: **always write`catch (const std::exception& e) `catching by value slices the object and loses the derived type's information

---

## 9. Common mistakes

**Mistake 1: empty catch block **Catching an exception and doing nothing with it is worse than not catching it at all. The failure disappears silently and the bug becomes invisible until it causes a much harder-to-trace problem downstream. At minimum, log the exception.

**Mistake 2: converting unchecked to checked unnecessarily (Java) **Wrapping every`RuntimeException`in a checked exception forces every caller up the stack to add try-catch, adding noise without adding safety. If the failure is a programming mistake, leave it unchecked.

**Mistake 3: using exceptions for normal control flow **Throwing an exception to signal "item not found" or "list is empty" is expensive and misleading. Exceptions are for unexpected failures. Use a return value, an`Optional`, or a null for expected absence.

**Mistake 4: losing the original cause (Python) **Writing`raise PaymentError("failed")`inside an except block discards the original traceback. Use`raise PaymentError("failed") from e`to chain the cause so it appears in the traceback and can be inspected in production logs.

**Mistake 5: not using RAII / try-with-resources for cleanup (C++ / Java) **Relying on a try-finally to close a file or release a lock works until an exception is thrown before the finally is reached. C++ destructors and Java's`try-with-resources`guarantee cleanup regardless of how the block exits.

---

## 10. Quick reference

1. Checked: Java only**Compiler enforced. Caller must catch or declare. Use for recoverable external failures:`IOException`,`SQLException`
2. Unchecked: all languages**Compiler ignores. Propagates until caught or crash. Use for programming mistakes: null, bad args, out of bounds
3. Exception translation **Catch low-level, throw domain-specific. Preserve the cause with chaining (`from e`, constructor arg)
4. Custom exceptions **Name failures in domain terms. In Java: extend`Exception`(checked) or`RuntimeException`(unchecked)
5. finally / RAII **Always-run cleanup. Java:`finally`or try-with-resources. C++: destructors. Python:`finally`or context managers
6. Propagation **If you cannot handle it meaningfully at the current level, let it propagate or wrap it and re-throw with context

---

## 11. The debate: were checked exceptions a good idea

Java shipped checked exceptions in 1996 with a clear goal: force programmers to confront failure instead of ignoring it. Three decades later, the feature is one of the most argued-about design choices in language history, and almost every language designed since has deliberately left it out.

#### The case against checked exceptions

| Argument | Explanation |
|---|---|
| Boilerplate without safety | Developers under deadline pressure often add a catch block that only logs and swallows, or a throws clause that just forwards the problem, satisfying the compiler without actually improving reliability |
| Breaks encapsulation across versions | Adding a new checked exception to a method is a source incompatible change, every caller in the codebase must be updated to catch or declare it, which discourages library authors from evolving their error handling later |
| Does not compose with functional interfaces | A checked exception cannot be thrown from inside a standard Java lambda passed to map, filter, or forEach without extra wrapping, which pushes people toward unchecked exceptions purely to keep the code compiling |
| No mainstream successor kept it | C#, Kotlin, Scala, Go, Rust, Python, and JavaScript all shipped after Java and none of them chose to enforce a compiler level checked and unchecked split the way Java does |

#### The case for checked exceptions

The feature is not without defenders. A checked exception on a public method is a form of documentation the compiler enforces, unlike a comment or a wiki page, it cannot go stale. It also makes a library boundary explicit: anyone integrating a payment gateway or a file parser is told, at compile time, exactly which failures they must plan for before the code ships.

> Checked exceptions were meant to make software more reliable by making failure impossible to ignore. In practice, many teams treat them as paperwork to satisfy the compiler, catching and immediately rethrowing without ever truly deciding how to recover.

The honest middle ground most experienced Java teams reach today: use checked exceptions sparingly, at a small number of well chosen boundaries where the caller genuinely needs to make a decision, and let everything else, especially internal bugs, be unchecked.

---

## 12. Practical guidance: choosing checked or unchecked for your own exceptions

When you design a system, you are not just choosing between two Java base classes, you are deciding what your API promises to the people who call it. The questions below apply even outside Java, since every language needs a convention for which failures a caller must plan for.

#### Questions to ask before creating a custom exception

| Question | Why it matters |
|---|---|
| Can the immediate caller do something useful with this failure | If the answer is retry, show a message, or pick a fallback, the failure is a candidate for a checked, explicitly declared exception |
| Does this represent a bug rather than an external condition | A null where a value was guaranteed, or an index that should have already been validated, is a programming error, not something a caller should be forced to catch |
| Is this a public API boundary or purely internal | Public boundaries benefit from explicit, checked contracts, internal implementation details rarely do |
| Will declaring this exception add real value or just noise | If every caller up the chain will only rethrow it unchanged, forcing a declaration adds boilerplate without adding safety |
| What do the frameworks I already depend on do | Mixing conventions inconsistently, checked here, unchecked there, for the same kind of failure, confuses anyone reading the code later |

#### Hierarchy design mistakes to avoid

> **Common pitfalls**
> 
> Making every exception in a hierarchy checked forces callers at every level to add a try-catch that only rethrows, adding noise without adding safety. Making everything unchecked, including genuinely expected business failures, removes the compiler help entirely and it becomes easy to forget a catch. Building deep hierarchies with a new subclass for every minor variation, when a small number of types with a reason code field would communicate the same information with far less code to maintain. Naming a class so it ends in Exception without documenting whether callers actually need to catch it, the name alone does not tell anyone which category it belongs to.

---

## 13. Worked example: an exception hierarchy for a payment processor

Consider a payment processor that talks to an external card gateway. Some failures are ordinary parts of doing business, a card gets declined, a refund is attempted twice. Other failures are bugs, an order reaching the charge method with a zero amount should never happen if validation upstream is correct. The hierarchy below keeps those two categories visibly separate.

#### Requirements for the hierarchy

- Expected business failures, a declined card, an already refunded transaction, a gateway timeout, are checked so every integration point is forced to explicitly decide how to handle them
- Programming errors, an order amount that should already be positive, a missing configuration value, are unchecked so they surface immediately during development instead of being silently caught and hidden
- All payment specific checked exceptions share one abstract base class, so a single catch block can log and alert on anything payment related if that is ever needed
- Each exception carries a structured error code so calling code can branch on the failure type without parsing a free text message

**javascript**

```javascript
// Base class for anything related to payment processing
abstract class PaymentException extends Exception {
    private final String errorCode;

    protected PaymentException(String errorCode, String message) {
        super(message);
        this.errorCode = errorCode;
    }

    protected PaymentException(String errorCode, String message, Throwable cause) {
        super(message, cause);
        this.errorCode = errorCode;
    }

    public String getErrorCode() { return errorCode; }
}

// Checked: expected, recoverable business failures
class CardDeclinedException extends PaymentException {
    CardDeclinedException(String reason) {
        super("CARD_DECLINED", reason);
    }
}

class PaymentAlreadyRefundedException extends PaymentException {
    PaymentAlreadyRefundedException(String transactionId) {
        super("ALREADY_REFUNDED", "Transaction " + transactionId + " was already refunded");
    }
}

class GatewayTimeoutException extends PaymentException {
    GatewayTimeoutException(Throwable cause) {
        super("GATEWAY_TIMEOUT", "Payment gateway did not respond in time", cause);
    }
}

// Unchecked: programming errors and invalid internal state
class InvalidTransactionStateException extends RuntimeException {
    InvalidTransactionStateException(String message) {
        super(message);
    }
}

class PaymentServiceMisconfiguredException extends RuntimeException {
    PaymentServiceMisconfiguredException(String message) {
        super(message);
    }
}

class PaymentProcessor {

    void charge(Order order) throws CardDeclinedException, PaymentAlreadyRefundedException, GatewayTimeoutException {

        if (order.getAmount() <= 0) {
            // an order should never reach here with a non positive amount, that is a bug
            throw new InvalidTransactionStateException("Order amount must be positive: " + order.getAmount());
        }

        try {
            GatewayResponse response = gateway.charge(order);
            if (response.isDeclined()) {
                throw new CardDeclinedException(response.getDeclineReason());
            }
        } catch (SocketTimeoutException e) {
            throw new GatewayTimeoutException(e);
        }
    }
}

// calling code decides how to react to each expected business failure
try {
    processor.charge(order);
} catch (CardDeclinedException e) {
    notifyCustomer(e.getMessage());
} catch (PaymentAlreadyRefundedException e) {
    logAndFlagForReview(e);
} catch (GatewayTimeoutException e) {
    scheduleRetry(order);
}
```

**python**

```python
class PaymentException(Exception):
    def __init__(self, error_code, message, cause=None):
        super().__init__(message)
        self.error_code = error_code
        self.__cause__ = cause


# Checked vs unchecked is a Java only distinction; in Python every exception
# is handled the same way, the split below is purely by NAMING convention

class CardDeclinedException(PaymentException):
    def __init__(self, reason):
        super().__init__("CARD_DECLINED", reason)


class PaymentAlreadyRefundedException(PaymentException):
    def __init__(self, transaction_id):
        super().__init__("ALREADY_REFUNDED", f"Transaction {transaction_id} was already refunded")


class GatewayTimeoutException(PaymentException):
    def __init__(self, cause):
        super().__init__("GATEWAY_TIMEOUT", "Payment gateway did not respond in time", cause)


class InvalidTransactionStateException(Exception):
    pass


class Order:
    def __init__(self, amount):
        self.amount = amount


class GatewayResponse:
    def __init__(self, declined, decline_reason):
        self.declined = declined
        self.decline_reason = decline_reason


class Gateway:
    def charge(self, order):
        return GatewayResponse(order.amount > 1000, "amount over limit")


class PaymentProcessor:
    def __init__(self):
        self.gateway = Gateway()

    def charge(self, order):
        if order.amount <= 0:
            # an order should never reach here with a non positive amount, that is a bug
            raise InvalidTransactionStateException(f"Order amount must be positive: {order.amount}")

        response = self.gateway.charge(order)
        if response.declined:
            raise CardDeclinedException(response.decline_reason)


def notify_customer(msg):
    print(f"Notify customer: {msg}")


def log_and_flag_for_review(e):
    print(f"Flagged for review: {e}")


def schedule_retry(order):
    print(f"Retry scheduled for order of ${order.amount}")


if __name__ == "__main__":
    processor = PaymentProcessor()
    order = Order(1500)

    # calling code decides how to react to each expected business failure
    try:
        processor.charge(order)
    except CardDeclinedException as e:
        notify_customer(str(e))
    except PaymentAlreadyRefundedException as e:
        log_and_flag_for_review(e)
    except GatewayTimeoutException as e:
        schedule_retry(order)
```

**java**

```java
import java.net.SocketTimeoutException;

public class Main {
    static void notifyCustomer(String msg) { System.out.println("Notify customer: " + msg); }
    static void logAndFlagForReview(Exception e) { System.out.println("Flagged for review: " + e.getMessage()); }
    static void scheduleRetry(Order order) { System.out.println("Retry scheduled for order of $" + order.getAmount()); }

    public static void main(String[] args) {
        PaymentProcessor processor = new PaymentProcessor();
        Order order = new Order(1500);

        // calling code decides how to react to each expected business failure
        try {
            processor.charge(order);
        } catch (CardDeclinedException e) {
            notifyCustomer(e.getMessage());
        } catch (PaymentAlreadyRefundedException e) {
            logAndFlagForReview(e);
        } catch (GatewayTimeoutException e) {
            scheduleRetry(order);
        }
    }
}

// Base class for anything related to payment processing
abstract class PaymentException extends Exception {
    private final String errorCode;

    protected PaymentException(String errorCode, String message) {
        super(message);
        this.errorCode = errorCode;
    }

    protected PaymentException(String errorCode, String message, Throwable cause) {
        super(message, cause);
        this.errorCode = errorCode;
    }

    public String getErrorCode() { return errorCode; }
}

// Checked: expected, recoverable business failures
class CardDeclinedException extends PaymentException {
    CardDeclinedException(String reason) {
        super("CARD_DECLINED", reason);
    }
}

class PaymentAlreadyRefundedException extends PaymentException {
    PaymentAlreadyRefundedException(String transactionId) {
        super("ALREADY_REFUNDED", "Transaction " + transactionId + " was already refunded");
    }
}

class GatewayTimeoutException extends PaymentException {
    GatewayTimeoutException(Throwable cause) {
        super("GATEWAY_TIMEOUT", "Payment gateway did not respond in time", cause);
    }
}

// Unchecked: programming errors and invalid internal state
class InvalidTransactionStateException extends RuntimeException {
    InvalidTransactionStateException(String message) {
        super(message);
    }
}

class Order {
    private double amount;
    Order(double amount) { this.amount = amount; }
    double getAmount() { return amount; }
}

class GatewayResponse {
    private boolean declined;
    private String declineReason;
    GatewayResponse(boolean declined, String declineReason) {
        this.declined = declined;
        this.declineReason = declineReason;
    }
    boolean isDeclined() { return declined; }
    String getDeclineReason() { return declineReason; }
}

class Gateway {
    GatewayResponse charge(Order order) throws SocketTimeoutException {
        return new GatewayResponse(order.getAmount() > 1000, "amount over limit");
    }
}

class PaymentProcessor {
    private Gateway gateway = new Gateway();

    void charge(Order order) throws CardDeclinedException, PaymentAlreadyRefundedException, GatewayTimeoutException {

        if (order.getAmount() <= 0) {
            // an order should never reach here with a non positive amount, that is a bug
            throw new InvalidTransactionStateException("Order amount must be positive: " + order.getAmount());
        }

        try {
            GatewayResponse response = gateway.charge(order);
            if (response.isDeclined()) {
                throw new CardDeclinedException(response.getDeclineReason());
            }
        } catch (SocketTimeoutException e) {
            throw new GatewayTimeoutException(e);
        }
    }
}
```

**cpp**

```cpp
#include <exception>
#include <iostream>
#include <string>
using namespace std;

// Base class for anything related to payment processing
class PaymentException : public exception {
    string errorCode;
    string message;
public:
    PaymentException(const string& errorCode, const string& message) : errorCode(errorCode), message(message) {}
    const char* what() const noexcept override { return message.c_str(); }
    string getErrorCode() const { return errorCode; }
};

class CardDeclinedException : public PaymentException {
public:
    CardDeclinedException(const string& reason) : PaymentException("CARD_DECLINED", reason) {}
};

class PaymentAlreadyRefundedException : public PaymentException {
public:
    PaymentAlreadyRefundedException(const string& transactionId)
        : PaymentException("ALREADY_REFUNDED", "Transaction " + transactionId + " was already refunded") {}
};

class GatewayTimeoutException : public PaymentException {
public:
    GatewayTimeoutException() : PaymentException("GATEWAY_TIMEOUT", "Payment gateway did not respond in time") {}
};

// C++ has no checked/unchecked split either; nothing here is enforced by the compiler
class InvalidTransactionStateException : public exception {
    string message;
public:
    InvalidTransactionStateException(const string& msg) : message(msg) {}
    const char* what() const noexcept override { return message.c_str(); }
};

class Order {
public:
    double amount;
    Order(double amount) : amount(amount) {}
};

class GatewayResponse {
public:
    bool declined;
    string declineReason;
    GatewayResponse(bool declined, string declineReason) : declined(declined), declineReason(declineReason) {}
};

class Gateway {
public:
    GatewayResponse charge(const Order& order) {
        return GatewayResponse(order.amount > 1000, "amount over limit");
    }
};

class PaymentProcessor {
    Gateway gateway;
public:
    void charge(const Order& order) {
        if (order.amount <= 0) {
            // an order should never reach here with a non positive amount, that is a bug
            throw InvalidTransactionStateException("Order amount must be positive: " + to_string(order.amount));
        }

        GatewayResponse response = gateway.charge(order);
        if (response.declined) {
            throw CardDeclinedException(response.declineReason);
        }
    }
};

void notifyCustomer(const string& msg) { cout << "Notify customer: " << msg << endl; }
void logAndFlagForReview(const exception& e) { cout << "Flagged for review: " << e.what() << endl; }
void scheduleRetry(const Order& order) { cout << "Retry scheduled for order of $" << order.amount << endl; }

int main() {
    PaymentProcessor processor;
    Order order(1500);

    // calling code decides how to react to each expected business failure
    try {
        processor.charge(order);
    } catch (const CardDeclinedException& e) {
        notifyCustomer(e.what());
    } catch (const PaymentAlreadyRefundedException& e) {
        logAndFlagForReview(e);
    } catch (const GatewayTimeoutException& e) {
        scheduleRetry(order);
    }
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    static void NotifyCustomer(string msg) { Console.WriteLine("Notify customer: " + msg); }
    static void LogAndFlagForReview(Exception e) { Console.WriteLine("Flagged for review: " + e.Message); }
    static void ScheduleRetry(Order order) { Console.WriteLine("Retry scheduled for order of $" + order.Amount); }

    static void Main(string[] args)
    {
        PaymentProcessor processor = new PaymentProcessor();
        Order order = new Order(1500);

        try
        {
            processor.Charge(order);
        }
        catch (CardDeclinedException e)
        {
            NotifyCustomer(e.Message);
        }
        catch (PaymentAlreadyRefundedException e)
        {
            LogAndFlagForReview(e);
        }
        catch (GatewayTimeoutException e)
        {
            ScheduleRetry(order);
        }
    }
}

abstract class PaymentException : Exception
{
    private readonly string errorCode;

    protected PaymentException(string errorCode, string message) : base(message)
    {
        this.errorCode = errorCode;
    }

    protected PaymentException(string errorCode, string message, Exception cause) : base(message, cause)
    {
        this.errorCode = errorCode;
    }

    public string ErrorCode
    {
        get { return errorCode; }
    }
}

class CardDeclinedException : PaymentException
{
    public CardDeclinedException(string reason) : base("CARD_DECLINED", reason)
    {
    }
}

class PaymentAlreadyRefundedException : PaymentException
{
    public PaymentAlreadyRefundedException(string transactionId)
        : base("ALREADY_REFUNDED", "Transaction " + transactionId + " was already refunded")
    {
    }
}

class GatewayTimeoutException : PaymentException
{
    public GatewayTimeoutException(Exception cause)
        : base("GATEWAY_TIMEOUT", "Payment gateway did not respond in time", cause)
    {
    }
}

class InvalidTransactionStateException : Exception
{
    public InvalidTransactionStateException(string message) : base(message)
    {
    }
}

class Order
{
    private readonly double amount;

    public Order(double amount)
    {
        this.amount = amount;
    }

    public double Amount
    {
        get { return amount; }
    }
}

class GatewayResponse
{
    private readonly bool declined;
    private readonly string declineReason;

    public GatewayResponse(bool declined, string declineReason)
    {
        this.declined = declined;
        this.declineReason = declineReason;
    }

    public bool IsDeclined
    {
        get { return declined; }
    }

    public string DeclineReason
    {
        get { return declineReason; }
    }
}

class Gateway
{
    public GatewayResponse Charge(Order order)
    {
        return new GatewayResponse(order.Amount > 1000, "amount over limit");
    }
}

class PaymentProcessor
{
    private readonly Gateway gateway = new Gateway();

    public void Charge(Order order)
    {
        if (order.Amount <= 0)
        {
            throw new InvalidTransactionStateException("Order amount must be positive: " + order.Amount);
        }

        try
        {
            GatewayResponse response = gateway.Charge(order);
            if (response.IsDeclined)
            {
                throw new CardDeclinedException(response.DeclineReason);
            }
        }
        catch (TimeoutException e)
        {
            throw new GatewayTimeoutException(e);
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

type PaymentException struct {
	errorCode string
	message   string
	cause     error
}

func (e *PaymentException) Error() string {
	return e.message
}

func (e *PaymentException) Unwrap() error {
	return e.cause
}

func (e *PaymentException) getErrorCode() string {
	return e.errorCode
}

type CardDeclinedException struct {
	PaymentException
}

func NewCardDeclinedException(reason string) *CardDeclinedException {
	return &CardDeclinedException{PaymentException{errorCode: "CARD_DECLINED", message: reason}}
}

type PaymentAlreadyRefundedException struct {
	PaymentException
}

func NewPaymentAlreadyRefundedException(transactionID string) *PaymentAlreadyRefundedException {
	return &PaymentAlreadyRefundedException{PaymentException{errorCode: "ALREADY_REFUNDED", message: "Transaction " + transactionID + " was already refunded"}}
}

type GatewayTimeoutException struct {
	PaymentException
}

func NewGatewayTimeoutException(cause error) *GatewayTimeoutException {
	return &GatewayTimeoutException{PaymentException{errorCode: "GATEWAY_TIMEOUT", message: "Payment gateway did not respond in time", cause: cause}}
}

type InvalidTransactionStateException struct {
	message string
}

func (e *InvalidTransactionStateException) Error() string {
	return e.message
}

type Order struct {
	amount float64
}

func (o *Order) getAmount() float64 {
	return o.amount
}

type GatewayResponse struct {
	declined      bool
	declineReason string
}

func (r *GatewayResponse) isDeclined() bool {
	return r.declined
}

func (r *GatewayResponse) getDeclineReason() string {
	return r.declineReason
}

type Gateway struct{}

func (g *Gateway) charge(order *Order) (*GatewayResponse, error) {
	return &GatewayResponse{order.getAmount() > 1000, "amount over limit"}, nil
}

type PaymentProcessor struct {
	gateway *Gateway
}

func (p *PaymentProcessor) charge(order *Order) error {
	if order.getAmount() <= 0 {
		panic(&InvalidTransactionStateException{"Order amount must be positive: " + strconv.FormatFloat(order.getAmount(), 'f', -1, 64)})
	}

	response, err := p.gateway.charge(order)
	if err != nil {
		return NewGatewayTimeoutException(err)
	}
	if response.isDeclined() {
		return NewCardDeclinedException(response.getDeclineReason())
	}
	return nil
}

func notifyCustomer(msg string) {
	fmt.Println("Notify customer: " + msg)
}

func logAndFlagForReview(e error) {
	fmt.Println("Flagged for review: " + e.Error())
}

func scheduleRetry(order *Order) {
	fmt.Println("Retry scheduled for order of $" + strconv.FormatFloat(order.getAmount(), 'f', 1, 64))
}

func main() {
	processor := &PaymentProcessor{gateway: &Gateway{}}
	order := &Order{amount: 1500}

	err := processor.charge(order)
	switch e := err.(type) {
	case *CardDeclinedException:
		notifyCustomer(e.Error())
	case *PaymentAlreadyRefundedException:
		logAndFlagForReview(e)
	case *GatewayTimeoutException:
		scheduleRetry(order)
	}
}
```

#### How the hierarchy is used in practice

The abstract PaymentException carries the shared errorCode field and constructor logic, but it is never thrown directly, only its concrete subclasses are. Because CardDeclinedException, PaymentAlreadyRefundedException, and GatewayTimeoutException are all checked, the compiler forces charge to declare throws for each of them, and forces every caller to either catch each one or propagate it further up. InvalidTransactionStateException and PaymentServiceMisconfiguredException, by contrast, need no declaration at all, they are allowed to crash straight through to a global error handler because no caller could have done anything sensible with them anyway.

> 🧪 **Tracing one request through the hierarchy**
> 
> A customer submits an order for 49.99. The gateway responds that the card was declined for insufficient funds. PaymentProcessor.charge throws a checked CardDeclinedException carrying the error code CARD_DECLINED, and because the exception is checked, the calling controller cannot compile unless it decides what to do, so a decline can never be silently dropped on the way to the customer facing response. Now contrast that with a bug where the order total was somehow computed as zero before reaching charge. That should never happen if validation ran correctly, so it throws the unchecked InvalidTransactionStateException, which propagates straight to the on call engineer instead of being caught and quietly retried.

| Class | Checked or unchecked | Thrown when |
|---|---|---|
| PaymentException | Checked, abstract base | Never thrown directly, parent for every expected payment failure |
| CardDeclinedException | Checked | The gateway reports that the card was declined |
| PaymentAlreadyRefundedException | Checked | A refund is attempted on a transaction that was already refunded |
| GatewayTimeoutException | Checked | The payment gateway does not respond within the timeout window |
| InvalidTransactionStateException | Unchecked | An order reaches the processor in a state validation should have already prevented |
| PaymentServiceMisconfiguredException | Unchecked | A required configuration value, such as an API key, is missing at startup |

This hierarchy keeps the two concerns visibly separate. Checked subclasses of PaymentException model business outcomes that every caller must plan for: declines, duplicate refunds, timeouts. Unchecked subclasses of RuntimeException model bugs, an amount that should already have been validated, a configuration that should already have been checked, that no caller should be expected to recover from at the point of the call.
