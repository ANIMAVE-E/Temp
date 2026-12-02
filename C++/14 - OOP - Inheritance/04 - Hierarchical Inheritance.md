# Hierarchical Inheritance

*C++ › OOP - Inheritance*

Source: https://algorithmxlr8.io/languages/cpp/module-14-oop-inheritance/cpp-hierarchical-inheritance

Multilevel inheritance chained classes one after another. **Hierarchical inheritance** instead branches: a single base class acts as the direct base for several independent derived classes at the same time. Car Motorcycle and Truck can all derive from the same Vehicle base class without any of them being related to each other directly.

---

## 1. One Base Many Independent Children

Every class deriving from the shared base gets the same inherited members but each derived class remains completely independent from its siblings. Car and Motorcycle both inherit from Vehicle but Car knows nothing about Motorcycle and neither one needs to know the other even exists.

![A single Vehicle base class with three independent derived classes Car Motorcycle and Truck branching from it](images/cpp-hierarchical-inheritance/1788861355968-821858436.png)

*Hierarchical inheritance branches from one shared base into several independent derived classes.*

```cpp
#include <iostream>
#include <string>
class Vehicle {
public:
    std::string brand;
    void honk() { std::cout << "Beep" << std::endl; }
};

class Car : public Vehicle {
public:
    int numDoors = 4;
};

class Motorcycle : public Vehicle {
public:
    bool hasSidecar = false;
};

class Truck : public Vehicle {
public:
    double cargoCapacityTons = 0;
};

int main() {
    Car myCar;
    Motorcycle myBike;
    myCar.brand = "Toyota";  // inherited independently
    myBike.brand = "Honda";  // inherited independently, unrelated to myCar
    return 0;
}
```

---

## 2. Each Branch Can Also Extend Further

Hierarchical inheritance and multilevel inheritance are not mutually exclusive. One branch of a hierarchy can itself grow into its own multilevel chain while the other branches stay shallow. A Square branching off Shape alongside Circle could itself become the base for a Cube without affecting Circle at all.

![A Shape base class branching into Circle and Square where Square itself becomes the base for a further Cube class](images/cpp-hierarchical-inheritance/1788861356552-757357430.png)

*One branch of a hierarchy can extend into its own multilevel chain without affecting the other branches at all.*

```cpp
class Shape { public: std::string name; };

class Circle : public Shape {};       // one branch, stays shallow
class Square : public Shape {};       // another branch

class Cube : public Square {};        // that branch extends further, Circle is unaffected
```

---

## 3. Siblings Cannot See Each Other's Added Members

Car adding numDoors does not make numDoors available on a Motorcycle object even though both inherit from the same Vehicle. Each sibling branch only ever sees what its own base class and its own declarations provide. This independence is exactly what makes hierarchical inheritance safe to extend: adding a new sibling branch can never break an existing one.

```cpp
int main() {
    Car myCar;
    myCar.numDoors = 4; // fine, Car declared this itself

    Motorcycle myBike;
    // myBike.numDoors = 2; // error, Motorcycle never declared numDoors
    return 0;
}
```

---

## 4. Adding a New Branch Later Is Safe

One of hierarchical inheritance's biggest practical strengths is how safely it grows. Adding a fourth sibling such as Bicycle deriving from Vehicle requires touching nothing about Car Motorcycle or Truck at all. Each sibling branch is fully isolated from the others which makes this one of the lowest risk ways to extend an existing design.

```cpp
class Bicycle : public Vehicle { // added later, touches nothing else
public:
    int gearCount = 21;
};
```

---

## 5. Why This Shape Is So Common

Hierarchical inheritance models exactly the kind of category tree that shows up constantly in real designs: one general concept with several specific variations that all share the same foundation but differ from each other. A Shape base class with Circle Square and Triangle derived classes is another everyday example of the exact same pattern.

---

## 6. A Second Worked Example: Employee Branching Into Roles

A workplace themed hierarchy shows Employee acting as a shared base for Engineer Salesperson and Manager all at once each adding a role specific member without any of the three roles knowing about each other.

```cpp
#include <string>
class Employee {
public:
    std::string name;
};

class Engineer : public Employee {
public:
    std::string programmingLanguage;
};

class Salesperson : public Employee {
public:
    double commissionRate = 0;
};

class Manager : public Employee {
public:
    int teamSize = 0;
};

int main() {
    Engineer eng;
    eng.name = "Kabir";
    eng.programmingLanguage = "C++";
    return 0;
}
```

---

## 7. A Third Worked Example: Media Branching Into Types

A Media base class branching into Book Movie and Song shows hierarchical inheritance used for a content categorization system where every type shares common fields like a title while each type also carries its own type specific details.

```cpp
class Media {
public:
    std::string title;
};

class Book : public Media {
public:
    int pageCount = 0;
};

class Movie : public Media {
public:
    int runtimeMinutes = 0;
};

class Song : public Media {
public:
    int durationSeconds = 0;
};
```

---

## 8. Siblings Can Still Share Something New Through a Common Base

> **Reach for a shared base rather than inheriting sibling to sibling**
>
> If Car and Motorcycle both later need some shared behavior that Vehicle should not have the honest fix is adding it to Vehicle itself if every vehicle genuinely needs it or introducing another shared base in between if only some siblings need it. Making one sibling inherit from another to borrow its behavior would misrepresent the real relationship between them and was already warned against in the Single Inheritance topic.

---

## 9. Common Mistakes with Hierarchical Inheritance

- Making one sibling inherit from another sibling to reuse its behavior instead of introducing a proper shared base or using composition.
- Assuming a member added by one sibling is somehow available on another sibling just because they share a common base.
- Overloading the shared base class with members that only one or two siblings actually need instead of keeping those members in the specific branch that needs them.
- Forgetting that each sibling branch is fully independent which means a bug introduced in one branch cannot be the cause of unexpected behavior in another.

---

## 10. Hierarchical Inheritance and Constructor Independence

Since every sibling branch has its own separate relationship with the shared base each sibling's constructor only ever needs to worry about the base directly above it. Car's constructor calling Vehicle's constructor has no effect whatsoever on how Motorcycle's constructor calls that same Vehicle constructor since they are entirely separate derived objects.

```cpp
class Vehicle {
public:
    Vehicle(std::string b) : brand(b) {}
    std::string brand;
};

class Car : public Vehicle {
public:
    Car(std::string b) : Vehicle(b) {}
};

class Motorcycle : public Vehicle {
public:
    Motorcycle(std::string b) : Vehicle(b) {} // completely independent of Car's constructor
};
```

---

## 11. A Fourth Worked Example: A Notification System

A Notification base class branching into EmailNotification SmsNotification and PushNotification shows hierarchical inheritance modeling a family of related behaviors that a real messaging system would genuinely need to support side by side.

```cpp
#include <string>
class Notification {
public:
    std::string message;
};

class EmailNotification : public Notification {
public:
    std::string emailAddress;
};

class SmsNotification : public Notification {
public:
    std::string phoneNumber;
};

class PushNotification : public Notification {
public:
    std::string deviceId;
};

int main() {
    EmailNotification email;
    email.message = "Your order shipped";
    email.emailAddress = "user@example.com";
    return 0;
}
```

---

## 12. Hierarchical Inheritance in Real Frameworks

> **A pattern you have likely already seen without naming it**
>
> Many UI frameworks build a Widget or Component base class with Button TextBox and Checkbox all branching from it as siblings which is hierarchical inheritance in its most common real world form. Recognizing this shape in a framework's documentation makes the framework's own class hierarchy much easier to navigate.

---

## 13. Choosing Between Hierarchical and Multilevel for a New Branch

When adding a new class to an existing design the right question is whether the new class specializes an existing sibling further which suggests multilevel or whether it represents a brand new independent variation of the shared base which suggests another hierarchical branch. A SportsCar specializing Car further is multilevel. A Bicycle branching independently off Vehicle is hierarchical.

---

## 14. A Fifth Worked Example: Payment Methods

A PaymentMethod base class branching into CreditCard BankTransfer and DigitalWallet shows hierarchical inheritance modeling a family of alternatives where exactly one sibling gets chosen at a time depending on how a given transaction is being paid for.

```cpp
#include <string>
class PaymentMethod {
public:
    double amount = 0;
};

class CreditCard : public PaymentMethod {
public:
    std::string cardNumber;
};

class BankTransfer : public PaymentMethod {
public:
    std::string accountNumber;
};

class DigitalWallet : public PaymentMethod {
public:
    std::string walletId;
};

int main() {
    CreditCard payment;
    payment.amount = 49.99;
    payment.cardNumber = "1234";
    return 0;
}
```

---

## 15. Hierarchical Inheritance Sets Up Runtime Polymorphism

> **A preview worth having in mind**
>
> A hierarchy like PaymentMethod branching into several siblings becomes especially powerful once Module 15 introduces virtual functions and runtime polymorphism. That lets one function work correctly across every sibling through a single PaymentMethod pointer without needing to know which specific sibling it is handling. This topic gives that upcoming idea its structural foundation.

---

## 16. A Sixth Worked Example: File System Entries

A FileSystemEntry base class branching into TextFile ImageFile and Directory shows hierarchical inheritance modeling exactly the kind of category system a file explorer needs where every entry shares a name but each type carries its own type specific detail.

```cpp
#include <string>
class FileSystemEntry { public: std::string name; };
class TextFile : public FileSystemEntry { public: int lineCount = 0; };
class ImageFile : public FileSystemEntry { public: int widthPixels = 0; };
class Directory : public FileSystemEntry { public: int itemCount = 0; };

int main() {
    TextFile file;
    file.name = "notes.txt";
    file.lineCount = 42;
    return 0;
}
```

---

## 17. Recognizing When a Sibling List Is Getting Too Long

A base class with a dozen or more direct siblings is not automatically wrong but it is worth pausing on. Sometimes a subset of those siblings actually share enough in common to justify their own intermediate base introducing a second level of hierarchy rather than leaving every sibling flat against the same original base.

---

## 18. Hierarchical Inheritance Pairs Naturally With an Abstract Base

A shared base at the top of a hierarchy is very often made abstract once Module 15 covers pure virtual functions meaning the base itself is never meant to be created directly and only exists to define what every sibling must provide. Vehicle Shape and PaymentMethod from this topic are all realistic candidates for that treatment once that tool is available.

---

## 19. Key Takeaways

- **Hierarchical inheritance** is a single base class acting as the direct base for several independent derived classes.
- Every derived class in the hierarchy inherits from the same base but stays completely independent from its sibling classes.
- One branch of a hierarchy can extend into its own multilevel chain without affecting the other branches.
- A member one sibling adds is never available on another sibling even though both share the same base class.
- Adding a new sibling branch later is safe since it never needs to touch the existing branches at all.
- This shape models a general concept with several specific variations that all share one common foundation.
