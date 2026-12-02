# Custom Exceptions

*C++ › Exception Handling*

Source: https://algorithmxlr8.io/languages/cpp/module-21-exception-handling/cpp-custom-exceptions

The standard library ships a solid set of exception types but they cannot describe every failure specific to a given piece of software. A banking application needs a way to say a withdrawal failed because the account did not have enough money. A parser needs a way to say which line and column a syntax error happened on. Custom exceptions exist for exactly this.

A custom exception is simply a class that plugs into the same throw and catch mechanism already covered while carrying whatever information the situation actually calls for.

---

## 1. What This Topic Means By A Custom Exception

Writing a custom exception means defining a new type that either inherits from std::exception directly or from one of its subclasses. The new type then gets thrown and caught using the exact same throw and try and catch keywords already covered for the built in types.

---

## 2. The Simplest Version

A minimal custom exception only needs to override what() so callers can get a description of the failure.

```cpp
#include <iostream>
class SimpleError : public std::exception {
public:
    const char* what() const noexcept override {
        return "something went wrong";
    }
};

int main() {
    try {
        throw SimpleError();
    } catch (const std::exception& e) {
        std::cout << e.what() << std::endl;
    }
    return 0;
}
```

> **Three things every override needs**
>
> const on the member function since what() is const in the base. noexcept since the base declares it noexcept. override so the compiler checks the signature actually matches the base rather than silently declaring an unrelated function.

---

## 3. The Message Storage Problem

Real failures usually need a message built at the moment they happen rather than a fixed string. That message has to live somewhere for as long as the exception object exists since what() returns a raw pointer that must stay valid.

```cpp
#include <iostream>
#include <string>
class BadFileError : public std::exception {
public:
    explicit BadFileError(const std::string& filename) {
        message = "could not open file: " + filename;
    }
    const char* what() const noexcept override {
        return message.c_str();
    }
private:
    std::string message;
};

int main() {
    try {
        throw BadFileError("settings.json");
    } catch (const std::exception& e) {
        std::cout << e.what() << std::endl;
    }
    return 0;
}
```

> **Why a member variable and not a local**
>
> message.c_str() only stays valid as long as the std::string that owns it is alive. Storing it as a member keeps it alive for exactly as long as the exception object itself lives which is exactly how long a catch block needs it.

---

## 4. The Preferred Shortcut Inheriting From runtime_error

std::runtime_error already solved the message storage problem shown above. Its constructor takes a string and stores it internally and its what() already returns that string safely. Inheriting from it instead of straight from std::exception removes the need to repeat that work.

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
class BadFileError : public std::runtime_error {
public:
    explicit BadFileError(const std::string& filename)
        : std::runtime_error("could not open file: " + filename) {}
};

int main() {
    try {
        throw BadFileError("settings.json");
    } catch (const std::exception& e) {
        std::cout << e.what() << std::endl;
    }
    return 0;
}
```

> **The idiomatic pattern**
>
> Most custom exceptions in real codebases look exactly like this. A small class with a constructor that builds a message and forwards it straight to std::runtime_error's constructor with no need to override what() at all.

![A project specific exception hierarchy built on runtime_error](images/cpp-custom-exceptions/1789194805098-556863958.png)

*Custom exception classes for a banking feature and a networking feature each rooted at std::runtime_error*

---

## 5. Choosing Between logic_error And runtime_error As The Parent

The same question from the exception hierarchy topic still applies when picking a parent for a custom type. A failure the caller could have prevented by checking input first fits under std::logic_error. A failure that depends on conditions only known while running fits under std::runtime_error.

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
class InvalidEmailError : public std::invalid_argument {
public:
    explicit InvalidEmailError(const std::string& email)
        : std::invalid_argument("invalid email format: " + email) {}
};

int main() {
    try {
        throw InvalidEmailError("not-an-email");
    } catch (const std::logic_error& e) { // caught two levels up
        std::cout << e.what() << std::endl;
    }
    return 0;
}
```

---

## 6. Carrying Extra Data Beyond A Message

A custom exception is a regular class so it can hold any additional fields the situation needs. This is the real reason to write a custom type instead of just throwing a std::runtime_error with a longer message. Structured data lets a catch block make decisions based on the actual numbers involved instead of parsing text.

```cpp
#include <iostream>
#include <stdexcept>
class InsufficientFundsError : public std::runtime_error {
public:
    InsufficientFundsError(double balance, double requested)
        : std::runtime_error("insufficient funds"),
          accountBalance(balance),
          requestedAmount(requested) {}

    double accountBalance;
    double requestedAmount;
};

void withdraw(double balance, double amount) {
    if (amount > balance) {
        throw InsufficientFundsError(balance, amount);
    }
    std::cout << "Withdrew " << amount << std::endl;
}

int main() {
    try {
        withdraw(100.0, 250.0);
    } catch (const InsufficientFundsError& e) {
        std::cout << "Short by " << (e.requestedAmount - e.accountBalance) << std::endl;
    }
    return 0;
}
```

The catch block above computes exactly how much more money was needed. That calculation would be much harder to do reliably if the only thing available was a formatted sentence inside what().

---

## 7. Keeping The Base Message Useful Too

Even when a custom exception carries structured fields it is still worth building a readable message for the base class in case some catch block further up only knows how to call what().

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
class InsufficientFundsError : public std::runtime_error {
public:
    InsufficientFundsError(double balance, double requested)
        : std::runtime_error(
              "insufficient funds: balance " + std::to_string(balance) +
              " requested " + std::to_string(requested)),
          accountBalance(balance),
          requestedAmount(requested) {}

    double accountBalance;
    double requestedAmount;
};

int main() {
    try {
        throw InsufficientFundsError(100.0, 250.0);
    } catch (const std::exception& e) { // only has what() available here
        std::cout << e.what() << std::endl;
    }
    return 0;
}
```

> **Serve both audiences**
>
> A handler that knows the exact custom type can read the structured fields directly. A handler that only knows std::exception still gets a useful sentence through what(). Writing both means the same exception type works well at every level it might be caught at.

---

## 8. Building A Small Custom Hierarchy Of Your Own

Nothing stops a custom exception from having its own custom subclasses. A shared base for one feature area lets calling code choose whether to catch broadly at the feature level or narrowly at the exact failure level.

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
class BankingError : public std::runtime_error {
public:
    explicit BankingError(const std::string& msg) : std::runtime_error(msg) {}
};

class InsufficientFundsError : public BankingError {
public:
    explicit InsufficientFundsError(double shortBy)
        : BankingError("insufficient funds, short by " + std::to_string(shortBy)) {}
};

class AccountFrozenError : public BankingError {
public:
    explicit AccountFrozenError() : BankingError("account is frozen") {}
};

void process(int accountState) {
    if (accountState == 1) throw AccountFrozenError();
    if (accountState == 2) throw InsufficientFundsError(50.0);
}

int main() {
    try {
        process(1);
    } catch (const BankingError& e) { // catches either subclass
        std::cout << "Banking issue: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 9. A Parser Error With Position Information

Compilers and parsers are a classic place to see custom exceptions carrying more than a message. Knowing the line and column where a problem was found is what actually helps a person fix the input.

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
class ParseError : public std::runtime_error {
public:
    ParseError(int lineNum, int columnNum, const std::string& reason)
        : std::runtime_error(
              "line " + std::to_string(lineNum) + " column " + std::to_string(columnNum) + ": " + reason),
          lineNumber(lineNum),
          columnNumber(columnNum) {}

    int lineNumber;
    int columnNumber;
};

void parseLine(const std::string& text, int lineNum) {
    if (text.empty()) {
        throw ParseError(lineNum, 1, "unexpected empty line");
    }
}

int main() {
    try {
        parseLine("", 42);
    } catch (const ParseError& e) {
        std::cout << "Failed at " << e.lineNumber << ":" << e.columnNumber << std::endl;
        std::cout << "Full message: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 10. Custom Exceptions Should Stay Cheap To Copy

Exception objects can be copied during the propagation process depending on how a compiler implements throwing. Keeping a custom exception's members limited to things like a std::string and a couple of numbers keeps that copy cheap. Avoid storing large containers or expensive resources directly inside an exception type.

> **If more context is truly needed**
>
> Store a std::shared_ptr to the larger data instead of the data itself. Copying a shared_ptr is always cheap regardless of how big the thing it points to is.

---

## 11. A Static Factory Method For Common Cases

When the same kind of custom exception gets constructed the same way in many places a static factory method can keep the message wording consistent and save the caller from repeating string building logic.

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
class HttpError : public std::runtime_error {
public:
    explicit HttpError(int statusCode, const std::string& msg)
        : std::runtime_error(msg), status(statusCode) {}

    static HttpError notFound(const std::string& path) {
        return HttpError(404, "not found: " + path);
    }

    static HttpError unauthorized() {
        return HttpError(401, "unauthorized");
    }

    int status;
};

int main() {
    try {
        throw HttpError::notFound("/api/users/42");
    } catch (const HttpError& e) {
        std::cout << "HTTP " << e.status << ": " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 12. Custom Exceptions Across A Larger Codebase

Different areas of a real system tend to grow their own small exception families rather than sharing one giant list of types. This keeps each area's errors easy to find and reason about without one shared file becoming a dumping ground.

| Area | Example Custom Exception | Typical Parent |
|---|---|---|
| Database access | RecordNotFoundError | std::runtime_error |
| Input validation | ValidationError | std::invalid_argument |
| Networking | ConnectionTimeoutError | std::runtime_error |
| File parsing | ParseError | std::runtime_error |
| Authorization | PermissionDeniedError | std::logic_error |

---

## 13. Translating A Lower Level Exception Into A Domain Specific One

A layer of code often calls into something lower level such as a database driver or a networking library that throws its own exception types. Catching that low level exception and throwing a custom domain specific one in its place keeps the calling code from needing to know anything about the lower layer's internal error types.

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
class DatabaseError : public std::runtime_error {
public:
    explicit DatabaseError(const std::string& msg) : std::runtime_error(msg) {}
};

void rawDriverQuery(bool shouldFail) {
    if (shouldFail) {
        throw std::runtime_error("driver socket closed unexpectedly");
    }
}

void queryUser(int id) {
    try {
        rawDriverQuery(true);
    } catch (const std::runtime_error& lowLevel) {
        throw DatabaseError(std::string("failed to query user: ") + lowLevel.what());
    }
}

int main() {
    try {
        queryUser(42);
    } catch (const DatabaseError& e) {
        std::cout << "Application level error: " << e.what() << std::endl;
    }
    return 0;
}
```

> **Nothing about the driver leaks upward**
>
> Code calling queryUser only ever needs to know about DatabaseError. If the underlying driver library is replaced later the public exception type this function throws does not need to change at all.

---

## 14. Documenting What A Function Can Throw

C++ removed dynamic exception specifications from the language so there is no compiler enforced list of what a function is allowed to throw. The convention that replaced it is a plain comment above the function declaration naming the specific exception types callers should be ready to catch.

```cpp
// Throws InvalidEmailError if email is malformed.
// Throws DatabaseError if the write fails.
void registerUser(const std::string& email);
```

> **noexcept is the only enforced signal left**
>
> The next topic covers noexcept which the compiler does check. A throws comment is documentation for a human reader while noexcept is a promise the compiler actively verifies.

---

## 15. Verifying A Custom Exception Actually Gets Thrown

A test for code that is supposed to throw needs to confirm both that an exception was thrown and that it was the expected type. A try block with a catch for the expected type followed by a catch(...) that fails the test covers both checks at once.

```cpp
#include <iostream>
#include <stdexcept>
class InsufficientFundsError : public std::runtime_error {
public:
    InsufficientFundsError(double balance, double requested)
        : std::runtime_error("insufficient funds"), accountBalance(balance), requestedAmount(requested) {}
    double accountBalance;
    double requestedAmount;
};

void withdraw(double balance, double amount) {
    if (amount > balance) {
        throw InsufficientFundsError(balance, amount);
    }
}

bool testWithdrawThrowsOnInsufficientFunds() {
    try {
        withdraw(100.0, 250.0);
        return false; // did not throw at all, test fails
    } catch (const InsufficientFundsError&) {
        return true; // exactly the exception expected
    } catch (...) {
        return false; // threw something but not the right type
    }
}

int main() {
    std::cout << std::boolalpha << testWithdrawThrowsOnInsufficientFunds() << std::endl;
    return 0;
}
```

> **Real test frameworks do this for you**
>
> Frameworks like Catch2 or Google Test provide macros such as REQUIRE_THROWS_AS that wrap this exact pattern so individual tests do not need to write it out by hand every time.

---

## 16. Naming Convention For Exception Classes

Most C++ codebases end every exception class name with the word Error or Exception. Following that convention consistently makes it obvious at a glance which classes in a codebase are meant to be thrown rather than used as ordinary data types.

```cpp
class InsufficientFundsError : public std::runtime_error { /* ... */ }; // clear from the name alone
class Funds { /* a regular data class, not thrown */ };
```

> **A small habit with a real payoff**
>
> Reviewers and future maintainers can tell a thrown type apart from a plain value type without opening the class definition at all.

---

## 17. Common Mistakes

- Forgetting const noexcept override on a hand written what() and having it silently not override the base version
- Returning a pointer or reference into a local std::string inside what() instead of a member that lives as long as the exception object
- Reinventing message storage instead of inheriting from std::runtime_error or std::logic_error and forwarding the message to their constructor
- Throwing a pointer with new instead of throwing the object itself by value
- Letting an exception escape from inside the custom exception's own constructor which can leave the program in an unclear state
- Adding data members to a custom exception but never exposing a readable base message for handlers that only call what()

---

## 18. A Second Worked Example A Validation Library

A form validation layer is another natural fit for a small custom hierarchy since different fields can fail for genuinely different reasons that a caller might want to react to differently.

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
class ValidationError : public std::invalid_argument {
public:
    ValidationError(const std::string& field, const std::string& reason)
        : std::invalid_argument(field + ": " + reason), fieldName(field) {}
    std::string fieldName;
};

class RequiredFieldMissing : public ValidationError {
public:
    explicit RequiredFieldMissing(const std::string& field)
        : ValidationError(field, "is required") {}
};

class FieldTooLong : public ValidationError {
public:
    FieldTooLong(const std::string& field, int maxLength)
        : ValidationError(field, "exceeds max length of " + std::to_string(maxLength)) {}
};

void validateUsername(const std::string& name) {
    if (name.empty()) throw RequiredFieldMissing("username");
    if (name.size() > 20) throw FieldTooLong("username", 20);
}

int main() {
    try {
        validateUsername("");
    } catch (const ValidationError& e) {
        std::cout << "Field " << e.fieldName << " failed: " << e.what() << std::endl;
    }
    return 0;
}
```

Catching at the ValidationError level here reads fieldName directly regardless of which specific subclass actually fired. A caller that needs to react differently to a missing field versus a field that is too long could instead catch RequiredFieldMissing and FieldTooLong separately.

---

## 19. Should Every Project Write Its Own Exception Types

Not automatically. A one off error that will only ever be thrown and caught in one small function rarely needs a dedicated class. A failure that many different parts of a codebase need to recognize and react to consistently is where a custom type earns its keep.

| Situation | Reasonable Choice |
|---|---|
| One function fails in a way nothing else needs to distinguish | throw std::runtime_error with a clear message |
| Several call sites need to react differently based on the failure | A dedicated custom exception type |
| The failure needs to carry structured data for the caller to act on | A custom exception with data members |
| A whole feature area has several related failure modes | A small custom hierarchy rooted at one shared base |

---

## 20. Key Takeaways

- A custom exception is a class that plugs into the same throw try catch mechanism as any built in exception type
- Inheriting from std::runtime_error or std::logic_error avoids reimplementing safe message storage
- A hand written what() must be const and noexcept and marked override to actually replace the base version
- Custom exceptions can carry structured data members beyond a plain text message
- Keep a readable base message available too since some handlers only know how to call what()
- A custom exception can itself have subclasses forming a small project specific hierarchy
- Choose the parent type the same way as for built in exceptions by asking whether the caller could have prevented the failure
- Reserve a dedicated custom type for failures that multiple call sites need to recognize or that carry data a caller needs to act on
- Never store a pointer into a temporary inside what() since it must remain valid for the lifetime of the exception object
