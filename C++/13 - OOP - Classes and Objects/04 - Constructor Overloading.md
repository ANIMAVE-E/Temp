# Constructor Overloading

*C++ › OOP - Classes and Objects*

Source: https://algorithmxlr8.io/languages/cpp/module-13-oop-classes-and-objects/cpp-constructor-overloading

Module 7 already introduced **function overloading**: writing several functions that share a name but differ in their parameter list. A constructor is just a special kind of function so the exact same idea applies to it. A class can define several constructors with different parameter lists and C++ picks the right one to run based on the arguments supplied when an object is created.

---

## 1. Several Constructors One Class

Each constructor overload gives callers a different way to build the same type of object. A default no argument version a version that takes just a brand and a version that takes both a brand and a starting speed can all exist side by side in the same Car class.

![Three different Car object declarations each routing to the constructor overload whose parameter list matches](images/cpp-constructor-overloading/1788854786857-294643587.png)

*The compiler chooses which constructor overload runs by matching the number and type of arguments at the call site.*

```cpp
#include <string>
class Car {
public:
    Car() : brand("Unknown"), speed(0) {}                     // no arguments

    Car(std::string carBrand) : brand(carBrand), speed(0) {}  // brand only

    Car(std::string carBrand, int startSpeed)
        : brand(carBrand), speed(startSpeed) {}               // brand and speed

    std::string brand;
    int speed;
};

int main() {
    Car car1;                 // calls Car()
    Car car2("Honda");        // calls Car(string)
    Car car3("Ford", 60);     // calls Car(string int)
    return 0;
}
```

---

## 2. The Same Overload Resolution Rules Apply

Constructor overloads are matched using the exact same overload resolution rules Module 7 covered for ordinary functions. The number of arguments their types and any applicable implicit conversions all factor into which overload the compiler considers the best match. An exact type match is always preferred over one that needs an implicit conversion to fit.

```cpp
class Car {
public:
    Car(int startSpeed) { speed = startSpeed; }
    Car(double preciseSpeed) { speed = static_cast<int>(preciseSpeed); }
    int speed;
};

int main() {
    Car car1(60);   // exact match, calls Car(int)
    Car car2(60.5); // exact match, calls Car(double)
    return 0;
}
```

---

## 3. Ambiguous Constructor Calls

Sometimes an argument does not exactly match any single overload and could be implicitly converted toward more than one of them equally well. When that happens the call becomes genuinely ambiguous and fails to compile with an error rather than the compiler guessing which one was meant. This is the same ambiguity Module 7 already covered for ordinary overloaded functions.

```cpp
class Value {
public:
    Value(int v) { }
    Value(long v) { }
};

int main() {
    // Value v(5.0); // this specific case can be ambiguous depending on available conversions
    Value v1(5);    // fine, exact match with Value(int)
    Value v2(5L);   // fine, exact match with Value(long)
    return 0;
}
```

> **Fixing ambiguity is usually about being more explicit at the call site**
>
> An ambiguous call can almost always be resolved by casting the argument to the exact type one specific overload expects such as calling Value(static_cast(5.0)) which removes any doubt about which overload was actually intended.

---

## 4. Default Arguments as a Lighter Alternative

Module 7 also covered default arguments which sometimes replace the need for a second constructor overload entirely. A single constructor with a default value for its last parameter can cover both a car built with just a brand and a car built with a brand and a speed without writing two separate constructors at all.

```cpp
#include <string>
class Car {
public:
    Car(std::string carBrand, int startSpeed = 0) // default argument
        : brand(carBrand), speed(startSpeed) {}

    std::string brand;
    int speed;
};

int main() {
    Car car1("Toyota");      // speed defaults to 0
    Car car2("Ford", 60);    // speed explicitly given
    return 0;
}
```

| Approach | When it fits better |
|---|---|
| Separate overloaded constructors | Each version genuinely needs different initialization logic |
| One constructor with default arguments | The logic is identical and only a trailing value is optional |

---

## 5. Delegating Constructors

Repeating the same initialization logic across several constructor overloads invites bugs when only one of them gets updated later. Since C++11 a constructor is allowed to call another constructor of the same class directly from its own initializer list instead of repeating the logic. This is called a **delegating constructor**.

```cpp
class Car {
public:
    Car() : Car("Unknown", 0) {}              // delegates to the constructor below

    Car(std::string carBrand) : Car(carBrand, 0) {} // also delegates

    Car(std::string carBrand, int startSpeed)
        : brand(carBrand), speed(startSpeed) {}     // the one real constructor

    std::string brand;
    int speed;
};
```

> **Delegating keeps the real logic in exactly one place**
>
> Only the three argument constructor above actually sets brand and speed directly. The other two just forward to it with sensible defaults filled in so any future change to the real initialization logic only needs to happen once.

---

## 6. A Constructor Cannot Delegate and Initialize Its Own Members at the Same Time

A delegating constructor's initializer list is only allowed to contain the single delegation call to another constructor of the same class. It cannot also list its own member initializers alongside that call in the same list. Anything extra that constructor needs to do has to happen in its own body after the delegated constructor has already finished running.

```cpp
class Car {
public:
    Car() : Car("Unknown", 0) { // only the delegation call is allowed here
        std::cout << "Default Car created" << std::endl; // extra work goes in the body instead
    }

    Car(std::string carBrand, int startSpeed)
        : brand(carBrand), speed(startSpeed) {}

    std::string brand;
    int speed;
};
```

---

## 7. A Second Worked Example: A Rectangle That Can Also Be a Square

A Rectangle class can offer one constructor taking both width and height and a second overload taking just a single side length that builds a square by using that same value for both dimensions.

```cpp
class Rectangle {
public:
    Rectangle(int w, int h) : width(w), height(h) {}       // general rectangle
    Rectangle(int side) : width(side), height(side) {}     // square shortcut

    int width;
    int height;
};

int main() {
    Rectangle rect(10, 5);  // a real rectangle
    Rectangle square(8);    // a square, both sides become 8
    return 0;
}
```

---

## 8. A Third Worked Example: A Point Built From Two Coordinates or From an Array

A Point class can be built the ordinary way from two separate coordinates or from a two element array holding both values packed together which shows overload resolution correctly telling apart two very differently shaped argument lists.

```cpp
class Point {
public:
    Point(int px, int py) : x(px), y(py) {}          // two separate values
    Point(int coords[2]) : x(coords[0]), y(coords[1]) {} // packed into an array

    int x, y;
};

int main() {
    Point p1(3, 4);          // calls the two int version
    int arr[2] = {5, 6};
    Point p2(arr);           // calls the array version
    return 0;
}
```

---

## 9. Common Mistakes with Constructor Overloading

- Writing near duplicate constructors that repeat the same setup logic instead of using a delegating constructor to keep that logic in one place.
- Reaching for a second overload when a single constructor with a default argument would have done the exact same job more simply.
- Trying to combine a delegation call with the constructor's own member initializers in the same initializer list which is not allowed.
- Creating two overloads whose parameter types are close enough to produce a genuinely ambiguous call at some call sites.

---

## 10. A Fourth Worked Example: Disambiguating With a Tag

Two constructors that would otherwise take the exact same parameter type cannot coexist since the compiler would have no way to tell them apart. A common fix is adding a small tag type as an extra parameter purely to make the two overloads distinct from each other. A Temperature class built from Celsius versus Fahrenheit both being a single double is a classic case where this genuinely helps.

```cpp
#include <iostream>
enum class Scale { Celsius, Fahrenheit };

class Temperature {
public:
    Temperature(double value, Scale scale) {
        if (scale == Scale::Celsius) celsius = value;
        else celsius = (value - 32) * 5.0 / 9.0;
    }
    double celsius;
};

int main() {
    Temperature t1(100, Scale::Celsius);
    Temperature t2(212, Scale::Fahrenheit);
    std::cout << t1.celsius << " " << t2.celsius << std::endl; // 100 100
    return 0;
}
```

---

## 11. Overloads Combined With Default Arguments Can Collide

A default argument can accidentally make a call ambiguous against a separate overload if both end up matching the same call with the same effective argument count. This is a genuinely easy mistake to make once a class already has more than one constructor and a default argument gets added to one of them later without checking the others.

```cpp
#include <string>
class Car {
public:
    Car() {}                              // zero arguments
    Car(std::string brand = "Unknown") {} // also callable with zero arguments now
};

int main() {
    // Car car1; // ambiguous, both constructors can match a zero argument call
    return 0;
}
```

> **Adding a default argument later is not always safe**
>
> Adding a default argument to an existing constructor overload should always be checked against every other overload in the same class since it silently widens which calls that constructor can now match sometimes creating a brand new ambiguity that did not exist before.

---

## 12. How Many Overloads Is Too Many

There is no hard rule but a class accumulating four or five constructor overloads is usually a sign worth pausing on. Sometimes a single constructor combined with default arguments genuinely covers the same ground more simply as shown earlier in this topic. Other times a dedicated static function with a descriptive name reads more clearly than yet another constructor overload whose purpose is only obvious from its parameter types.

---

## 13. Exact Matches Beat Conversions During Overload Resolution

When more than one constructor overload could technically accept an argument through some implicit conversion C++ always prefers whichever overload needs the least conversion work. An exact type match beats a numeric promotion such as float widening to double which itself beats a standard conversion such as int converting to double. Understanding this ranking makes it much easier to predict which overload a given call will actually pick.

```cpp
#include <iostream>
class Value {
public:
    Value(int v) { std::cout << "int constructor" << std::endl; }
    Value(double v) { std::cout << "double constructor" << std::endl; }
};

int main() {
    Value v1(5);     // exact match with int, picks the int constructor
    Value v2(5.0);   // exact match with double, picks the double constructor
    Value v3('a');   // char promotes to int more naturally than to double
    return 0;
}
```

---

## 14. A Fifth Worked Example: A Vector2D Built From One Value or Two

A Vector2D class can offer a constructor taking two separate float values for x and y alongside a second overload taking a single float that gets applied to both x and y at once which is a common convenience for creating a vector where both components start out equal.

```cpp
class Vector2D {
public:
    Vector2D(float xVal, float yVal) : x(xVal), y(yVal) {} // two separate values
    Vector2D(float both) : x(both), y(both) {}              // one value for both

    float x, y;
};

int main() {
    Vector2D v1(3.0f, 4.0f); // x is 3 y is 4
    Vector2D v2(5.0f);       // x is 5 and y is 5
    return 0;
}
```

---

## 15. Predicting Which Overload a Call Will Use

A genuinely useful habit before running code is mentally walking through a constructor call and asking which overload's parameter list it matches most closely. Counting the arguments first then checking whether each argument's type matches exactly or would need a conversion answers the question correctly almost every time without needing to actually compile anything to find out.

---

## 16. A Quick Reference of Constructor Styles Covered So Far

| Style | Introduced in | Purpose |
|---|---|---|
| Default constructor | Constructors topic | No arguments needed at all |
| Parameterized constructor | Constructors topic | Takes real starting values |
| Overloaded constructors | This topic | Several ways to build the same class |
| Delegating constructor | This topic | One overload reuses another's logic |

Keeping this short list in mind while designing a class's constructors makes it much easier to decide whether a new overload is genuinely needed or whether an existing tool already covers the case.

---

## 17. Overload Resolution Failing Entirely

If no constructor overload matches a given call at all not even through an implicit conversion the call simply fails to compile with an error stating that no matching constructor exists. This is different from the ambiguous case covered earlier where too many overloads matched equally well. Here the problem is the opposite: none of them matched at all.

```cpp
#include <string>
class Car {
public:
    Car(std::string brand) {}
};

int main() {
    // Car car1(5); // error, no constructor accepts a plain int here
    return 0;
}
```

---

## 18. Key Takeaways

- A class can define several **overloaded constructors** that share a name but differ in their parameter list just like ordinary overloaded functions.
- C++ picks which constructor overload runs by matching the arguments supplied at the point an object is created using the same overload resolution rules from Module 7.
- An argument that could implicitly convert toward more than one overload equally well produces an ambiguous call that fails to compile.
- A default argument can sometimes replace the need for a second overload entirely when the underlying logic is identical.
- A **delegating constructor** introduced in C++11 lets one constructor call another constructor of the same class from its initializer list to avoid repeating initialization logic.
- A delegating constructor's initializer list can only contain the delegation call itself. Any other member initialization has to happen inside the constructor body instead.
