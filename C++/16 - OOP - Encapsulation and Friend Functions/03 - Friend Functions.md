# Friend Functions

*C++ › OOP - Encapsulation and Friend Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-16-oop-encapsulation-and-friend-functions/cpp-friend-functions

Module 15's operator<< overload needed to reach a Point's private members from outside the class entirely which is something private is specifically designed to prevent. C++ offers one deliberate narrow escape hatch for exactly this situation: the **friend** keyword.

---

## 1. Declaring a Friend Function

A class can declare a specific non member function as its friend by writing friend followed by that function's declaration inside the class body. That one named function then gets full access to the class's private and protected members even though it is not a member function itself and is never called through the dot operator on an object.

![A Point class declaring the free standing operator<< function as a friend which grants it access to Point's private x and y members](images/cpp-friend-functions/1788862849963-236234004.png)

*A friend declaration grants one specific outside function access to a class's private members without making that function a member itself.*

```cpp
#include <iostream>
class Point {
public:
    Point(int px, int py) : x(px), y(py) {}

    friend std::ostream& operator<<(std::ostream& out, const Point& p); // friend declaration

private:
    int x, y;
};

std::ostream& operator<<(std::ostream& out, const Point& p) { // defined outside, still a friend
    out << "(" << p.x << " " << p.y << ")"; // reaches private x and y directly
    return out;
}

int main() {
    Point point1(3, 4);
    std::cout << point1 << std::endl; // (3 4)
    return 0;
}
```

---

## 2. A Friend Declaration Can Sit Anywhere in the Class Body

Unlike an ordinary member a friend declaration does not belong to any particular access section. Writing it inside a private: section or a public: section makes no difference at all to how it behaves since friend grants access from outside the class entirely regardless of where the declaration line itself happens to sit.

---

## 3. Friendship Is Not Mutual and Not Inherited

Declaring a function a friend of Point does not make Point a friend of anything in return and friendship never flows automatically to a derived class either. If SportsCar needed the same private access to some other class that access would need its own separate friend declaration entirely.

```cpp
class Base {
    friend void reachInto(Base& b);
};

class Derived : public Base {}; // Derived does NOT automatically inherit this friendship

void reachInto(Base& b) { /* can reach Base's private members */ }
// reachInto still cannot reach Derived's own private members without its own separate friend declaration
```

---

## 4. A Member Function of One Class Can Be a Friend of Another

friend is not limited to free standing functions. A specific member function belonging to a completely different class can also be declared a friend which is useful when only one particular operation on another class genuinely needs private access rather than every function that class has.

```cpp
class Engine; // forward declaration, needed since Car mentions Engine before it is fully defined

class Car {
public:
    void inspectEngine(Engine& e);
};

class Engine {
    friend void Car::inspectEngine(Engine& e); // only this one specific Car function is a friend

private:
    int horsepower = 300;
};

void Car::inspectEngine(Engine& e) {
    std::cout << e.horsepower << std::endl; // fine, this specific function was granted friendship
}
```

---

## 5. Use It Sparingly

friend deliberately breaks the wall encapsulation builds so it should be reached for only when genuinely needed such as an operator overload that cannot be written as a member function at all. Reaching for friend just to avoid writing a proper getter is generally considered poor style since it quietly widens a class's real interface beyond what its public section shows.

> **A narrow well justified exception rather than a workaround**
>
> The operator<< case shown here is close to the textbook justification for friend: the function genuinely cannot be a member since the left hand operand has to be the stream not the class yet it still needs to print the object's actual data. That is a much stronger justification than simply wanting to skip writing getX() functions.

---

## 6. A Second Worked Example: A Friend Function Comparing Two Objects

A free standing areEqual function declared as a friend of Money shows friend used for a comparison that needs to reach two private values at once from outside the class in a way that reads more naturally as a plain function than as a member.

```cpp
class Money {
    friend bool areEqual(const Money& a, const Money& b);

public:
    Money(int cents) : totalCents(cents) {}

private:
    int totalCents;
};

bool areEqual(const Money& a, const Money& b) {
    return a.totalCents == b.totalCents; // reaches both objects' private data
}
```

---

## 7. Common Mistakes with Friend Functions

- Reaching for friend to avoid writing a getter when a proper getter would have been the more honest and more encapsulated choice.
- Assuming a friend function is automatically also a friend of a derived class which it is not.
- Forgetting that a friend function still needs to be declared with the exact matching signature both inside the class and in its own definition.
- Overusing friend across many unrelated functions until a class's real private boundary becomes hard to track at all.

---

## 8. A Third Worked Example: A Friend Function for Vector Length

A free standing magnitude function declared as a friend of Vector2D reads more naturally as a standalone mathematical operation than as a member function called on the vector itself, similar in spirit to how a real math library is usually organized.

```cpp
#include <iostream>
#include <cmath>
class Vector2D {
    friend double magnitude(const Vector2D& v);

public:
    Vector2D(double xVal, double yVal) : x(xVal), y(yVal) {}

private:
    double x, y;
};

double magnitude(const Vector2D& v) {
    return std::sqrt(v.x * v.x + v.y * v.y); // reaches private x and y directly
}

int main() {
    Vector2D v(3, 4);
    std::cout << magnitude(v) << std::endl; // 5
    return 0;
}
```

---

## 9. Forward Declarations and Friend Functions

A friend function that takes two objects of the same class as parameters such as areEqual from the earlier Money example does not need any forward declaration trickery since the class itself is already fully defined by the time the friend line inside it is reached. Forward declarations only become necessary once two different classes need to reference each other the way the Car and Engine friend member example showed earlier in this topic.

---

## 10. One Sentence Summary Worth Memorizing

friend grants one specific outside function private access without making that function a member and it should be reached for only when a member function genuinely could not do the same job.

---

## 11. A Fourth Worked Example: Friend Access Across Two Cooperating Classes

A Matrix class granting friendship to a free standing multiply function shows friend used for genuinely performance sensitive code where reaching directly into two objects' raw storage avoids the overhead of calling a getter for every single element during a large computation.

```cpp
class Matrix {
    friend Matrix multiply(const Matrix& a, const Matrix& b);

public:
    Matrix(int v) : value(v) {}

private:
    int value;
};

Matrix multiply(const Matrix& a, const Matrix& b) {
    return Matrix(a.value * b.value); // direct access, no getter overhead
}
```

---

## 12. Common Mistakes Revisited With a Concrete Fix

Declaring a friend function purely to skip writing getX for every private member is the single most common misuse of this feature. The fix is almost always adding a proper const getter instead and reserving friend for the narrower cases this topic actually demonstrated.

---

## 13. A Fifth Worked Example: A Friend Function Bridging Two Classes at Once

A single friend function can be granted access by more than one class at the same time when it genuinely needs to read private data from both. A combine function comparing a Wallet and a GiftCard shows this two sided friendship in action.

```cpp
class GiftCard;

class Wallet {
    friend double combine(const Wallet& w, const GiftCard& g);
public:
    Wallet(double b) : balance(b) {}
private:
    double balance;
};

class GiftCard {
    friend double combine(const Wallet& w, const GiftCard& g);
public:
    GiftCard(double b) : cardBalance(b) {}
private:
    double cardBalance;
};

double combine(const Wallet& w, const GiftCard& g) {
    return w.balance + g.cardBalance; // reaches both private members
}
```

---

## 14. Friend Functions and Operator Overloading Recap

Module 15's Operator Overloading topic already showed operator<< as a free function needing access to a class's private members. Every one of those free function operator overloads is a natural candidate for the friend keyword whenever the operands really do need to be private rather than exposed through a public getter.

---

## 15. Quick Reference Table for This Topic

| Situation | Typical fix |
|---|---|
| An operator overload needs the left operand to be a stream | Free function marked friend |
| A comparison needs both objects' private data at once | Free function marked friend of both classes |
| Just want to avoid writing a getter | Write the getter instead, not a friend |

---

## 16. Common Mistakes with Friend Functions

- Reaching for friend to avoid writing a getter when a proper getter would have been the more honest choice.
- Assuming a friend function is automatically also a friend of a derived class.
- Forgetting a friend function still needs a matching signature both inside the class and in its own definition.

---

## 17. One Sentence Summary Worth Memorizing

friend grants one specific outside function private access without making it a member and should only be used when a member function genuinely could not do the same job as naturally.

---

## 18. Where This Leaves Module 16

Friend Classes right after this topic scales the exact same idea from one function up to an entire class.

Together the two topics cover both the narrow and the broad version of the exact same deliberate exception to encapsulation.

---

## 19. A Closing Thought on Deliberate Exceptions

Every language design that offers encapsulation eventually needs a narrow escape hatch for the rare case where the strict rule genuinely gets in the way. friend is C++'s answer and treating it as rare rather than routine is what keeps it useful.

---

## 20. Key Takeaways

- A **friend function** declared inside a class gets access to that class's private and protected members without being a member function itself.
- friend is written inside the class body as friend followed by the function's declaration and can sit anywhere in the class body regardless of access section.
- Friendship is one directional and is never inherited by a derived class automatically.
- A specific member function of another class can also be declared a friend rather than only free standing functions.
- friend should be reserved for cases like operator<< that genuinely cannot be written as a member function.
