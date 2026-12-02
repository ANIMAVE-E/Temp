# Operator Overloading

*C++ › OOP - Polymorphism*

Source: https://algorithmxlr8.io/languages/cpp/module-15-oop-polymorphism/cpp-operator-overloading

Built in types already support operators like + and == out of the box. A custom class does not get that for free: adding two Point objects with point1 + point2 will not compile unless the class explicitly teaches the + operator what that should mean. **Operator overloading** is exactly that: writing a function that defines how an operator behaves for a custom type.

---

## 1. What Actually Happens Behind an Overloaded Operator

Writing point1 + point2 for a class that has overloaded + is really just convenient syntax for calling a function. The compiler silently rewrites it into point1.operator+(point2) which is a completely ordinary member function call underneath the friendlier looking symbol.

![point1 plus point2 being rewritten by the compiler into a call to point1's operator+ function which returns a new Point](images/cpp-operator-overloading/1788861875352-876101577.png)

*An overloaded operator is really just a specially named function the compiler calls through familiar symbol syntax.*

---

## 2. Overloading + as a Member Function

An operator overload is written using the operator keyword followed by the operator symbol itself acting as the function name. Written as a member function it takes one explicit parameter for the right hand operand while the left hand operand is the object the function was called on reached through this exactly like any other member function.

```cpp
#include <iostream>
class Point {
public:
    int x, y;

    Point(int px, int py) : x(px), y(py) {}

    Point operator+(const Point& other) const {
        return Point(x + other.x, y + other.y); // combines this object with other
    }
};

int main() {
    Point point1(1, 2);
    Point point2(3, 4);
    Point sum = point1 + point2; // calls point1.operator+(point2) behind the scenes
    std::cout << sum.x << " " << sum.y << std::endl; // 4 6
    return 0;
}
```

---

## 3. Overloading == for Comparison

Comparison operators get overloaded the same way and are extremely common to add since without one a class cannot be compared with == at all by default. The overload should return bool and it is good practice to mark it const since comparing two objects should never modify either one.

```cpp
#include <iostream>
class Point {
public:
    int x, y;

    Point(int px, int py) : x(px), y(py) {}

    bool operator==(const Point& other) const {
        return x == other.x && y == other.y;
    }
};

int main() {
    Point point1(1, 2);
    Point point2(1, 2);
    if (point1 == point2) { // calls point1.operator==(point2)
        std::cout << "Equal points" << std::endl;
    }
    return 0;
}
```

---

## 4. Overloading != Alongside ==

A class that overloads == usually overloads != right alongside it for symmetry so both directions of comparison feel equally natural to a caller. The != version is often written as simply the negation of == avoiding any duplicated comparison logic between the two.

```cpp
class Point {
public:
    bool operator==(const Point& other) const { return x == other.x && y == other.y; }
    bool operator!=(const Point& other) const { return !(*this == other); } // reuses operator==
    int x, y;
};
```

---

## 5. Overloading << for Printing

Printing a custom object directly with cout needs << overloaded too but this one cannot be a plain member function. cout << point1 needs cout on the left and Point on the right which does not match how a member function's this would work. The fix is a free standing function taking an ostream reference and a const reference to the class often declared a friend of the class so it can reach private members a technique covered fully in Module 16.

```cpp
#include <iostream>
class Point {
public:
    int x, y;
    Point(int px, int py) : x(px), y(py) {}
};

std::ostream& operator<<(std::ostream& out, const Point& p) { // free function not a member
    out << "(" << p.x << " " << p.y << ")";
    return out;
}

int main() {
    Point point1(1, 2);
    std::cout << point1 << std::endl; // (1 2)
    return 0;
}
```

---

## 6. Why << Cannot Be a Member Function Here

If a member function overload were attempted for << the left hand operand would have to be the Point object itself meaning point1 << std::cout would compile instead of the natural std::cout << point1 order everyone actually expects. Making << a free function keeps the stream on the left exactly where readers expect it.

---

## 7. A Second Worked Example: Overloading + for a Money Class

A Money class shows operator overloading solving a genuinely practical problem: adding two Money values together the natural way instead of forcing every caller to write a differently named addMoney function that reads far less naturally at the call site.

```cpp
#include <iostream>
class Money {
public:
    Money(int cents) : totalCents(cents) {}

    Money operator+(const Money& other) const {
        return Money(totalCents + other.totalCents);
    }

    int totalCents;
};

int main() {
    Money price(1050);   // $10.50
    Money tax(87);        // $0.87
    Money total = price + tax; // natural addition syntax
    std::cout << total.totalCents << std::endl; // 1137
    return 0;
}
```

---

## 8. A Third Worked Example: Overloading < for Sorting

Overloading < is what lets a custom class be sorted directly by standard library tools like sort covered fully in Module 20 without writing a separate comparison function by hand for every single use. A Product class overloading < by price becomes sortable the moment that one function exists.

```cpp
class Product {
public:
    std::string name;
    double price;

    bool operator<(const Product& other) const {
        return price < other.price; // defines what less than means for a Product
    }
};
```

---

## 9. Operators That Cannot Be Overloaded

> **A short but firm list**
>
> A handful of operators cannot be overloaded in C++ at all including the scope resolution operator :: the member access operator . and the ternary conditional operator ?:. This is a fixed language rule rather than a stylistic guideline and trying to overload one of these simply fails to compile.

---

## 10. Not Every Operator Should Be Overloaded

An overloaded operator should behave the way a reader would naturally expect from that symbol. Overloading + to do something unrelated to combining two values just because the syntax looks convenient makes code harder to read rather than easier and is generally considered poor style.

---

## 11. Common Mistakes with Operator Overloading

- Overloading an operator to do something that does not match what the symbol naturally suggests to a reader.
- Trying to overload > as a member function instead of a free function which puts the operands on the wrong sides.
- Overloading == without also overloading != leaving a class only half comparable.
- Forgetting const on a comparison operator when comparing two objects should never modify either one.

---

## 12. Overloading Compound Assignment Operators

Operators like += are commonly overloaded alongside a plain + since a class that supports addition usually wants an efficient in place version too rather than forcing every accumulation to build a brand new temporary object each time. += conventionally returns a reference to the modified object itself rather than a fresh copy.

```cpp
#include <iostream>
class Point {
public:
    int x, y;

    Point& operator+=(const Point& other) {
        x += other.x;
        y += other.y;
        return *this; // returns the modified object itself, no copy made
    }
};

int main() {
    Point p1{1, 2};
    Point p2{3, 4};
    p1 += p2; // modifies p1 directly
    std::cout << p1.x << " " << p1.y << std::endl; // 4 6
    return 0;
}
```

---

## 13. Implementing + in Terms of +=

A common real pattern writes operator+= first with the real logic then implements operator+ on top of it by making a copy and delegating to += avoiding any duplicated addition logic between the two operators entirely.

```cpp
class Point {
public:
    Point operator+(const Point& other) const {
        Point result = *this;  // make a copy
        result += other;        // reuse the += logic
        return result;
    }
    Point& operator+=(const Point& other) {
        x += other.x;
        y += other.y;
        return *this;
    }
    int x, y;
};
```

---

## 14. Overloading the Increment Operator

The increment operator has two distinct forms in C++ namely prefix ++obj and postfix obj++ and both can be overloaded separately. The postfix version takes an unused int parameter purely as a marker to tell the compiler which of the two overloads is meant. That quirk of C++ syntax is worth recognizing on sight.

```cpp
class Counter {
public:
    Counter& operator++() { // prefix ++counter
        count++;
        return *this;
    }
    Counter operator++(int) { // postfix counter++, the int marks it as postfix
        Counter temp = *this;
        count++;
        return temp; // returns the value before incrementing
    }
    int count = 0;
};
```

---

## 15. A Fourth Worked Example: Overloading [] for Array Style Access

Overloading the subscript operator lets a custom class support array style indexing syntax directly which is exactly how types like std::vector and std::string support obj[index] under the hood even though they are full classes rather than plain arrays.

```cpp
#include <iostream>
class SimpleArray {
public:
    SimpleArray(int size) : data(new int[size]) {}
    int& operator[](int index) { return data[index]; } // returns a reference so it can be assigned to
    int* data;
};

int main() {
    SimpleArray arr(5);
    arr[0] = 10; // works because operator[] returns a reference
    std::cout << arr[0] << std::endl; // 10
    return 0;
}
```

---

## 16. Member Versus Free Function: A Quick Decision Guide

| Situation | Write it as |
|---|---|
| The left operand is always this class | A member function, such as operator+ or operator== |
| The left operand needs to be something else like a stream | A free function, such as operator<< |

---

## 17. Operator Overloading and Readability

> **A style guideline worth internalizing early**
>
> The single strongest signal that an operator overload is a good idea is whether a reader unfamiliar with the specific class would still correctly guess what the operator does just from seeing it used. Money's operator+ combining two amounts passes this test easily. A hypothetical operator+ that instead merged two unrelated database records would fail it badly.

---

## 18. A Fifth Worked Example: A Complete Fraction Class

A Fraction class combining several overloads at once shows how naturally a well designed custom numeric type can read once its operators are in place, adding two fractions and printing the result the same way built in numbers already work.

```cpp
#include <iostream>
class Fraction {
public:
    Fraction(int n, int d) : numerator(n), denominator(d) {}

    Fraction operator+(const Fraction& other) const {
        return Fraction(numerator * other.denominator + other.numerator * denominator, denominator * other.denominator);
    }

    int numerator, denominator;
};

std::ostream& operator<<(std::ostream& out, const Fraction& f) {
    out << f.numerator << "/" << f.denominator;
    return out;
}

int main() {
    Fraction half(1, 2);
    Fraction quarter(1, 4);
    std::cout << (half + quarter) << std::endl; // 6/8
    return 0;
}
```

---

## 19. Key Takeaways

- **Operator overloading** defines how an existing operator symbol behaves for a custom class.
- It is written using the operator keyword followed by the operator symbol such as operator+ or operator==.
- A binary operator overloaded as a member function takes one explicit parameter for the right hand operand with this supplying the left hand one.
- operator<< for printing is written as a free function rather than a member since the left hand side needs to be the stream not the class.
- A handful of operators such as :: and . can never be overloaded no matter what.
- An overloaded operator should behave the way its symbol naturally suggests to keep code readable.
