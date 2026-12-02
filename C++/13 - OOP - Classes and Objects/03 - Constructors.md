# Constructors

*C++ › OOP - Classes and Objects*

Source: https://algorithmxlr8.io/languages/cpp/module-13-oop-classes-and-objects/cpp-constructors

Every Car object created so far in this module started out with brand and speed holding whatever leftover garbage happened to sit in that memory until code manually assigned real values. A **constructor** fixes that gap. It is a special member function that runs automatically the moment an object is created and it is the proper place to set a new object's starting state.

---

## 1. What Makes a Function a Constructor

A constructor is written with the exact same name as its class and it has no return type at all not even void. C++ calls it automatically every time an object of that class is created. Code never calls a constructor directly the way a normal member function gets called with the dot operator.

![Declaring a Car object triggers the Car constructor automatically before the object is ready to use](images/cpp-constructors/1788854568214-48870221.png)

*A constructor runs automatically the instant an object is created. Nothing needs to call it directly.*

```cpp
#include <iostream>
#include <string>
class Car {
public:
    Car() { // constructor: same name as the class no return type
        brand = "Unknown";
        speed = 0;
        std::cout << "A new Car was created" << std::endl;
    }

    std::string brand;
    int speed;
};

int main() {
    Car car1; // Car() runs automatically right here
    return 0;
}
```

---

## 2. The Default Constructor

A constructor that takes no parameters is called the **default constructor**. If a class defines no constructor at all C++ silently generates an empty default constructor on its own which is exactly what let every earlier Car example in this module compile even without writing Car() explicitly. As soon as any constructor is written by hand though that automatic generation stops and only the constructors actually written remain available.

> **The compiler's free default constructor disappears once you write your own**
>
> A class with zero hand written constructors gets a free do nothing default constructor from the compiler. The instant even one constructor is written by hand that free one goes away and Car car1; would stop compiling unless a no argument constructor exists among the ones written.

```cpp
#include <string>
class Car {
public:
    Car(std::string carBrand) { brand = carBrand; } // one hand written constructor
    std::string brand;
};

int main() {
    // Car car1; // error, the free default constructor is gone now
    Car car2("Toyota"); // fine, matches the constructor that was written
    return 0;
}
```

---

## 3. Parameterized Constructors

A constructor can accept parameters just like any other function which lets an object start with real values supplied at the moment it is created instead of a fixed default. This is called a **parameterized constructor** and it is by far the more common style in real code.

```cpp
#include <string>
class Car {
public:
    Car(std::string carBrand, int startSpeed) {
        brand = carBrand;
        speed = startSpeed;
    }

    std::string brand;
    int speed;
};

int main() {
    Car car1("Toyota", 0); // arguments feed directly into the constructor
    return 0;
}
```

---

## 4. Member Initializer Lists

Writing brand = carBrand inside the constructor body technically assigns a value after the member has already been default constructed. A **member initializer list** instead initializes each member directly as the object is being built which is both more efficient and the preferred style in real C++ code. It is written after the constructor's parameter list starting with a colon.

```cpp
class Car {
public:
    Car(std::string carBrand, int startSpeed)
        : brand(carBrand), speed(startSpeed) { // member initializer list
        // constructor body can stay empty here
    }

    std::string brand;
    int speed;
};
```

> **Why the initializer list matters more for some types**
>
> For simple types like int the difference is mostly stylistic but for member types that are expensive to default construct or that have no default constructor at all a member initializer list is often the only correct option. This becomes very relevant once class type members and inheritance are involved later in this module and the next.

---

## 5. Members Initialize in Declaration Order Not List Order

A detail that surprises plenty of programmers coming from other languages: member variables always initialize in the order they were declared inside the class body regardless of what order they are written in the initializer list. Some compilers will even warn about this if the initializer list order does not match the declaration order since it can silently produce a wrong result when one member's initial value depends on another.

![An object being built in three stages: memory reserved first then member variables initializing in their declared order then the constructor body running last](images/cpp-constructors/1788854568836-786095402.png)

*Member variables always initialize in the order they were declared in the class not the order written in the initializer list.*

```cpp
class Rectangle {
public:
    Rectangle(int w) : height(w * 2), width(w) {
        // even though height is listed first here it still initializes second
        // because width is declared before height in the class body below
    }

    int width;  // declared first, initializes first
    int height; // declared second, initializes second
};
```

---

## 6. Default Member Initializers

Since C++11 a member variable can be given a default value directly in the class body such as int speed = 0;. That default value gets used automatically whenever a constructor's initializer list does not explicitly set that member which combines nicely with several constructor overloads sharing sensible fallback values without repeating them in each one.

```cpp
class Car {
public:
    Car() {} // brand and speed both fall back to their default member initializers
    Car(std::string carBrand) : brand(carBrand) {} // only brand is overridden

    std::string brand = "Unknown"; // default member initializer
    int speed = 0;                 // default member initializer
};
```

---

## 7. A Second Worked Example: A Point Constructor

A small geometry example shows a constructor keeping an object valid from the moment it is created. A Point class can require both coordinates up front through its constructor rather than leaving them unset and hoping code remembers to assign them later.

```cpp
#include <iostream>
class Point {
public:
    Point(int px, int py) : x(px), y(py) {}

    int x;
    int y;
};

int main() {
    Point origin(0, 0);
    Point corner(100, 50);
    std::cout << corner.x << " " << corner.y << std::endl; // 100 50
    return 0;
}
```

---

## 8. Common Mistakes with Constructors

- Assigning members inside the constructor body instead of using the member initializer list which is less efficient and sometimes not even possible for certain member types.
- Assuming the initializer list order controls initialization order when the real order always follows the member declaration order in the class.
- Writing a parameterized constructor and then being surprised that Car car1; no longer compiles since the free default constructor disappeared.
- Forgetting a default member initializer and ending up with an object whose members hold unpredictable leftover values if a constructor forgets to set them.

---

## 9. A Constructor Can Validate Its Arguments

A constructor is not limited to blindly storing whatever arguments it receives. It can check them first exactly the way a setter does and adjust or reject a bad value before the object even finishes being built. This keeps an object valid from the very first moment it exists rather than needing a separate call afterward to fix it up.

```cpp
#include <iostream>
class Car {
public:
    Car(int startSpeed) {
        speed = startSpeed < 0 ? 0 : startSpeed; // never allow a negative starting speed
    }
    int speed;
};

int main() {
    Car car1(-50); // invalid input
    std::cout << car1.speed << std::endl; // 0, the constructor caught it
    return 0;
}
```

---

## 10. Delegating Setup Work to a Private Helper Function

When a constructor's setup logic grows beyond a couple of lines it can call a private member function to do the actual work instead of cramming everything into the constructor body directly. This keeps the constructor itself short and lets that same setup logic be reused by a reset style function later if the class ever needs one.

```cpp
class Car {
public:
    Car(std::string carBrand) { setup(carBrand); }

    void resetToDefaults() { setup("Unknown"); } // reuses the exact same logic

private:
    void setup(std::string carBrand) {
        brand = carBrand;
        speed = 0;
        odometer = 0;
    }

    std::string brand;
    int speed;
    int odometer;
};
```

---

## 11. What Happens With a Class That Has No Data Members at All

An empty class with no members still compiles perfectly fine and still gets a free default constructor from the compiler. Interestingly sizeof an empty class in C++ still reports 1 not 0 since C++ guarantees every distinct object gets its own unique memory address and an object of size zero could never satisfy that guarantee.

```cpp
#include <iostream>
class Marker {}; // completely empty class

int main() {
    Marker m; // fine, uses the free default constructor
    std::cout << sizeof(Marker) << std::endl; // 1, not 0
    return 0;
}
```

---

## 12. A Third Worked Example: A Rectangle With Validated Dimensions

A Rectangle constructor can refuse to accept a negative width or height by clamping each one to zero which keeps every Rectangle object physically sensible from the moment it is constructed without needing separate validation code scattered anywhere else that creates one.

```cpp
#include <iostream>
class Rectangle {
public:
    Rectangle(int w, int h)
        : width(w < 0 ? 0 : w), height(h < 0 ? 0 : h) {}

    int width;
    int height;
};

int main() {
    Rectangle rect(-5, 10);
    std::cout << rect.width << " " << rect.height << std::endl; // 0 10
    return 0;
}
```

---

## 13. Constructors Are Not Automatically Inherited

A quick forward note worth having in mind once Module 14 introduces inheritance: a derived class does not automatically gain its base class's constructors just by inheriting from it. What a derived class's own constructors are required to do with a base class's constructor is covered fully once Module 14 reaches its Constructor and Destructor Order in Inheritance topic.

---

## 14. Several Constructors Can Coexist

Nothing about the constructor keyword limits a class to writing just one. A class can define several constructors with different parameter lists at once and C++ picks the matching one automatically based on the arguments used at the point an object is created. The next topic Constructor Overloading covers exactly this in full detail.

```cpp
#include <string>
class Car {
public:
    Car() : brand("Unknown"), speed(0) {}
    Car(std::string carBrand) : brand(carBrand), speed(0) {}

    std::string brand;
    int speed;
};

int main() {
    Car car1;           // matches the first constructor
    Car car2("Toyota");  // matches the second constructor
    return 0;
}
```

---

## 15. The explicit Keyword and Implicit Conversion

A constructor that takes exactly one argument can accidentally let C++ convert a plain value into an object without being asked to. Writing a function that expects a Car and calling it with just a string can silently trigger a Car being built from that string behind the scenes which is rarely what anyone intended. Marking that single argument constructor explicit turns off this silent conversion and forces the Car to be created on purpose.

```cpp
#include <iostream>
#include <string>
class Car {
public:
    explicit Car(std::string carBrand) : brand(carBrand) {} // explicit blocks silent conversion
    std::string brand;
};

void printCarBrand(Car c) { std::cout << c.brand << std::endl; }

int main() {
    // printCarBrand("Toyota"); // error now, explicit blocks this silent conversion
    printCarBrand(Car("Toyota")); // fine, the conversion is now spelled out on purpose
    return 0;
}
```

> **A generally good default for single argument constructors**
>
> Marking a single argument constructor explicit unless an implicit conversion is genuinely wanted is considered good practice in real C++ code since it prevents a whole category of confusing accidental conversions from ever compiling in the first place.

---

## 16. Constructors and RAII Previewed

Pairing a constructor that acquires some resource with a destructor that reliably releases it is the foundation of a pattern called RAII covered fully once Module 21 reaches Exception Handling. Nothing about that pattern needs to be memorized yet. It is enough right now to notice that a constructor's job of setting up an object's starting state is really the same idea as acquiring whatever that object needs to work correctly.

---

## 17. Key Takeaways

- A **constructor** shares its class's exact name has no return type and runs automatically when an object is created.
- A class with no hand written constructor gets a free empty **default constructor** from the compiler but that goes away once any constructor is written by hand.
- A **parameterized constructor** lets an object start with real values supplied at creation time.
- A **member initializer list** written after a colon initializes members directly and is the preferred style over assigning inside the constructor body.
- Member variables always initialize in their class declaration order regardless of the order written in the initializer list.
- A default member initializer written directly in the class body supplies a fallback value whenever a constructor does not explicitly set that member.
