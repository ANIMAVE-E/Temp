# Classes and Objects

*C++ › OOP - Classes and Objects*

Source: https://algorithmxlr8.io/languages/cpp/module-13-oop-classes-and-objects/cpp-classes-and-objects

A class in C++ is a blueprint. It bundles data together with the functions that act on that data. An object is a real instance built from that blueprint and every object gets its own copy of the data.  
  
Module 12 already compared structures and classes side by side in the Struct vs Class topic. This topic goes much further and treats class as a full construct in its own right. By the end of it you will know not just how to declare a class but how objects actually behave when they are copied passed around and stored in different ways.

---

## 1. What Is a Class

A **class** is a template. It defines what data an object of that type will hold and what operations it can perform on that data. Those operations are called **member functions**.  
  
Declaring a class does not create any object by itself. It only describes the shape objects of that type will have. Think of a blueprint for a house. It describes rooms and dimensions without being a house anyone can live in.  
  
A class is declared with the **class** keyword followed by a name and a body enclosed in braces. The declaration ends with a semicolon. Inside that body a class typically declares **member variables** (also called **data members**) alongside **member functions** (also called **methods**) that act on those variables.

```cpp
class Car {
    // member variables (data members)
    std::string brand;
    int speed;

    // member functions (methods)
    void accelerate() {
        speed += 10;
    }
};
```

Notice that this declaration alone does not print anything run anything or use any memory for a car's data yet. It only teaches the compiler what a Car is shaped like. Nothing actually exists until an object gets created from it which is exactly what the next section covers.

---

## 2. What Is an Object

An **object** is a concrete instance of a class. It gets created in memory once a class has been defined. Declaring an object of a class type looks exactly like declaring a variable of any built-in type. The class name is simply used as the type.  
  
Each object gets its own independent copy of every member variable declared in the class. Changing one object's data has no effect on any other object built from the same class.  
  
Multiple objects can be created from the same class. Each one represents a distinct thing that happens to share the same shape. Three Car objects might represent three different physical cars. Each one has its own brand and its own current speed even though all three were built from the exact same class definition.

![One Car class acting as a blueprint for three separate Car objects each holding its own brand and speed values](images/cpp-classes-and-objects/1788854422755-533026804.png)

*A class is a single blueprint. Every object created from it gets its own independent copy of the member variables.*

```cpp
int main() {
    Car car1;
    Car car2;
    Car car3;

    // each object has its own independent brand and speed
    car1.brand = "Toyota";
    car2.brand = "Honda";
    car3.brand = "Ford";

    car1.accelerate(); // only car1's speed changes
    return 0;
}
```

---

## 3. Anatomy of a Class Declaration

A class declaration has a few parts worth naming individually so later topics can refer back to them clearly. The class keyword and the class's own name come first. The body sits inside a pair of braces. Inside that body every member variable and every member function has its own type and its own name exactly like any other declaration in C++. The whole thing ends with a semicolon after the closing brace which is easy to forget and causes a confusing error if it is missing.

| Part | Example from the Car class | Purpose |
|---|---|---|
| Keyword | class | Tells the compiler a new class is being declared |
| Class name | Car | The type name every object of this class will use |
| Member variable | std::string brand | One piece of data every object will hold its own copy of |
| Member function | void accelerate() | One operation every object of this class can perform |
| Terminating semicolon | the ; after the closing brace | Required to end the class declaration |

> **The missing semicolon trap**
>
> Forgetting the semicolon after a class's closing brace is one of the most common beginner mistakes in C++ and it often produces a confusing error message pointing at whatever code comes right after the class instead of pointing at the missing semicolon itself. If a class suddenly refuses to compile for no obvious reason checking for this missing semicolon is always worth doing first.

---

## 4. The Dot Operator in Depth

Once an object exists its member variables and member functions are reached through the **dot operator** (.) written as objectName.memberName. This is the same dot operator already used with structure variables in Module 12. Classes do not introduce a new syntax for member access. They reuse the one already familiar from structures.  
  
The dot operator works for both reading and writing a member variable and for calling a member function on a specific object. A member function called this way automatically operates on the data belonging to the object it was called on. car1.accelerate() only ever changes car1's speed. It never touches car2's or car3's.

```cpp
Car car1;
car1.brand = "Toyota"; // writing a member variable
std::cout << car1.brand; // reading a member variable
car1.accelerate();       // calling a member function on car1
```

The dot operator can also be chained if a member function returns a reference to the object itself which is a technique this course revisits properly once operator overloading and the this pointer are covered in Module 13's later topics. For now the important habit is simply reading objectName.memberName from left to right as this specific object's this specific member.

---

## 5. The Default Access Level: private by default

This is the one genuine syntactic difference between a struct and a class in C++. It is the detail the Struct vs Class topic in Module 12 pointed forward to. Members declared in a **class** are **private** by default. They cannot be accessed directly from outside the class. Members declared in a **struct** are **public** by default instead. Everything else about the two works identically. Member variables work the same way and so do member functions and the dot operator.  
  
The Car class above never explicitly stated an access level. So brand and speed and accelerate() are all private by default. The main() function above would not actually compile as written. car1.brand = "Toyota" is illegal from outside the class when brand is private. The full access specifier keywords (public private and protected) get covered in depth in the next topic Access Specifiers. But a class needs at least a public section before its members can be used the way the examples above show.

| Feature | struct | class |
|---|---|---|
| Default access level | public | private |
| Can have member functions | Yes | Yes |
| Can have constructors and destructors | Yes | Yes |
| Conventional use | Plain data grouping | Encapsulated data plus behavior |

> **Making the example compile**
>
> Adding a public: label before the member declarations (covered fully in the next topic) is what allows code outside the class to reach brand and speed and accelerate() using the dot operator. Without it every member in the Car class above stays private and inaccessible from main().

```cpp
class Car {
public: // now brand speed and accelerate() are all reachable from outside
    std::string brand;
    int speed;

    void accelerate() {
        speed += 10;
    }
};
```

---

## 6. Multiple Objects Are Always Independent

It is worth pausing on this point since it trips up plenty of beginners moving from other languages. Two Car objects are two entirely separate regions of memory. There is nothing linking car1's brand to car2's brand at all. Assigning a new value to one never touches the other. This independence holds no matter how many objects of a class exist at once whether it is two or two thousand.

```cpp
Car car1;
Car car2;

car1.brand = "Toyota";
car2.brand = "Honda";

std::cout << car1.brand << std::endl; // Toyota, unaffected by car2
std::cout << car2.brand << std::endl; // Honda, unaffected by car1

car2 = car1; // this copies every member from car1 into car2, covered next
std::cout << car2.brand << std::endl; // Toyota now, car2 was overwritten by the copy
```

That last line deserves a second look. Writing car2 = car1 does not make car2 secretly become car1 or link the two together permanently. It copies every member variable's current value from car1 into car2 at that one moment in time. After that assignment car1 and car2 are still two fully independent objects that simply happen to hold equal values right now. Changing car1.brand again afterward would not affect car2 at all.

---

## 7. Member Functions Are Shared but Member Data Is Not

Here is a subtle but important distinction. A class's member **data** gets duplicated per object. A class's member **functions** do not.  
  
The compiler generates exactly one copy of accelerate()'s code no matter how many Car objects exist. Every object simply reuses that same one copy. The object itself determines which specific brand and speed the function reads and writes each time it runs.  
  
This is why creating a thousand Car objects costs memory proportional to a thousand copies of brand and speed. It does not cost a thousand copies of accelerate(). This separation matters later too. Once static members show up in Module 16 you will see static data behave like the function code here. It stays shared across every object rather than duplicated.

![A Car class showing member variables duplicated per object versus member functions existing as a single shared copy of code](images/cpp-classes-and-objects/1788854423799-584411442.png)

*Member variables are duplicated for every object. Member functions exist as a single shared copy of code regardless of how many objects call them.*

---

## 8. Declaring a Member Function Outside the Class Body

A member function does not have to be fully written inside the class body. It can instead be declared inside the class with just its signature and defined separately outside the class using the **scope resolution operator** (::) to say which class the definition belongs to. This is extremely common in real C++ codebases where a class declaration lives in a header file and its function bodies live in a separate source file.

```cpp
class Car {
public:
    std::string brand;
    int speed;

    void accelerate(); // just the declaration, no body here
};

// defined separately, ClassName::functionName says this belongs to Car
void Car::accelerate() {
    speed += 10;
}
```

Both styles compile to the same thing and behave identically at runtime. Writing the body directly inside the class as earlier examples in this topic did is sometimes called an **inline** style and tends to get used for very short functions. Splitting declaration and definition apart with :: is more common for longer functions and is the standard way real projects separate a class's public shape from its actual implementation details.

---

## 9. Where an Object Actually Lives

Every Car object created so far in this topic was declared as a plain local variable such as Car car1;. An object created this way lives on the **stack** and its memory is automatically reclaimed the moment it goes out of scope such as at the closing brace of the function it was declared in.  
  
C++ also allows creating an object on the **heap** using the new keyword which returns a pointer to the object instead of the object itself. A heap object's memory stays reserved until delete is explicitly called on it. Module 17 covers stack versus heap memory and the new and delete operators in full detail. For now it is enough to recognize that every object example in this topic used the simpler stack style.

```cpp
Car car1;              // stack object, cleaned up automatically
Car* car2 = new Car();  // heap object, dot operator becomes arrow operator through the pointer
car2->brand = "Toyota"; // -> is used instead of . when going through a pointer
delete car2;            // heap memory must be released manually, covered fully in Module 17
```

> **This topic only needs the stack style**
>
> Everything in this topic and the rest of Module 13 works fine using plain stack objects the way every example above already does. The heap style shown here is only a preview so the arrow operator does not look unfamiliar when Module 17 introduces it properly.

---

## 10. Arrays of Objects

A class is a type like any other so it can be used to declare an array exactly the way Module 8 covered arrays of built-in types. Each element of a Car array is itself a full independent Car object with its own brand and its own speed reached through the usual array indexing combined with the dot operator.

```cpp
Car fleet[3]; // three independent Car objects, each default initialized

fleet[0].brand = "Toyota";
fleet[1].brand = "Honda";
fleet[2].brand = "Ford";

for (int i = 0; i < 3; i++) {
    std::cout << fleet[i].brand << std::endl;
}
// prints Toyota then Honda then Ford, three fully independent objects
```

---

## 11. Passing an Object to a Function by Value

An object can be passed as a function parameter exactly like any built-in type. Passing it the plain way covered back in Module 7 as pass by value means the function receives a full independent copy of the object. Any change the function makes to its own copy never touches the original object the caller passed in.

![car1 passed by value creating a full separate copy inside the function versus car1 passed by reference where the function works on car1 itself](images/cpp-classes-and-objects/1788854424533-429006748.png)

*Passing an object by value copies it fully. Passing it by reference lets a function work on the original object directly.*

```cpp
#include <iostream>
#include <string>
class Car {
public:
    std::string brand;
    int speed;

    void accelerate() { speed += 10; }
};

void printCar(Car c) { // c is a full copy of whatever object was passed in
    c.speed = 999;      // only changes this local copy, not the caller's object
    std::cout << c.brand << " at " << c.speed << std::endl;
}

int main() {
    Car car1;
    car1.brand = "Toyota";
    car1.speed = 60;

    printCar(car1); // prints Toyota at 999
    std::cout << car1.speed << std::endl; // still 60, the copy inside printCar did not affect car1
    return 0;
}
```

---

## 12. Passing an Object to a Function by Reference

Passing an object by reference the way Module 7 also covered avoids making a copy entirely and lets the function work on the caller's actual object directly. This is both faster for a class with many members since nothing gets duplicated and it is the only way a function can genuinely modify the caller's original object rather than a throwaway copy.

```cpp
#include <iostream>
#include <string>
class Car {
public:
    std::string brand;
    int speed;

    void accelerate() { speed += 10; }
};

void resetSpeed(Car& c) { // & means c refers to the caller's actual object, no copy made
    c.speed = 0;
}

int main() {
    Car car1;
    car1.speed = 60;

    resetSpeed(car1); // works directly on car1, no copy involved
    std::cout << car1.speed << std::endl; // 0, car1 itself was changed
    return 0;
}
```

> **A const reference is the common choice for read only access**
>
> A function that only needs to read an object's data without changing it is usually written to take a const Car& instead of a plain Car&. That combines the speed benefit of avoiding a copy with a compiler enforced guarantee that the function cannot accidentally modify the caller's object. This exact pattern shows up constantly once operator overloading is covered later in this module.

---

## 13. Returning an Object from a Function

A function can also return an object by value. Doing so constructs and returns a full object back to the caller which can then be stored in a variable used directly in an expression or ignored entirely. This is exactly how a factory style function that builds and hands back a ready made object typically works.

```cpp
#include <iostream>
#include <string>
class Car {
public:
    std::string brand;
    int speed;

    void accelerate() { speed += 10; }
};

Car createSportsCar() {
    Car c;
    c.brand = "Ferrari";
    c.speed = 0;
    return c; // returns a full Car object back to the caller
}

int main() {
    Car myCar = createSportsCar(); // myCar now holds the returned object
    std::cout << myCar.brand << std::endl; // Ferrari
    return 0;
}
```

---

## 14. The Size of an Object

Module 2's sizeof operator works on a class type exactly the way it works on any built-in type. sizeof(Car) reports how many bytes one Car object occupies which is generally close to the sum of its member variables' individual sizes though the compiler is allowed to add small gaps called padding between members for performance reasons. Member functions themselves never add to an object's size since as covered earlier in this topic they exist as one shared copy of code rather than being stored inside each object.

```cpp
#include <iostream>
#include <string>
class Car {
public:
    std::string brand; // typically 32 bytes on common platforms
    int speed;          // 4 bytes

    void accelerate() { speed += 10; } // adds nothing to sizeof(Car)
};

int main() {
    std::cout << sizeof(Car) << std::endl; // roughly the size of brand plus speed plus any padding
    return 0;
}
```

---

## 15. A Second Worked Example: A Book Class

A second example from a different domain helps confirm these ideas generalize beyond the Car theme used throughout this topic. A Book class can bundle a title an author and a page count together with a function that reports whether the book counts as a long read.

```cpp
#include <iostream>
#include <string>
class Book {
public:
    std::string title;
    std::string author;
    int pageCount;

    bool isLongRead() {
        return pageCount > 400;
    }
};

int main() {
    Book book1;
    book1.title = "The Pragmatic Programmer";
    book1.author = "Hunt and Thomas";
    book1.pageCount = 352;

    Book book2;
    book2.title = "War and Peace";
    book2.author = "Tolstoy";
    book2.pageCount = 1225;

    std::cout << book1.title << " long read: " << book1.isLongRead() << std::endl; // 0, false
    std::cout << book2.title << " long read: " << book2.isLongRead() << std::endl; // 1, true
    return 0;
}
```

---

## 16. A Third Worked Example: A Student Class With More Members

A slightly larger example shows a class with several member variables of different types working together. A Student class can hold a name an id number and a grade point average and expose a function that reports whether that student made the honor roll.

```cpp
#include <iostream>
#include <string>
class Student {
public:
    std::string name;
    int studentId;
    double gpa;

    bool madeHonorRoll() {
        return gpa >= 3.5;
    }
};

int main() {
    Student students[2];

    students[0].name = "Amit";
    students[0].studentId = 1001;
    students[0].gpa = 3.8;

    students[1].name = "Priya";
    students[1].studentId = 1002;
    students[1].gpa = 3.2;

    for (int i = 0; i < 2; i++) {
        std::cout << students[i].name << " honor roll: "
                  << students[i].madeHonorRoll() << std::endl;
    }
    // Amit honor roll: 1 (true)
    // Priya honor roll: 0 (false)
    return 0;
}
```

---

## 17. Common Mistakes Beginners Make With Classes and Objects

- Forgetting the semicolon after the class body's closing brace which produces a confusing error on the code that follows it.
- Forgetting to add a public: section and then being surprised when every member turns out to be unreachable from outside the class.
- Assuming two objects are somehow linked after one is assigned to the other when in reality the assignment only copied values at that one moment.
- Passing a large object by value into a function that does not need to modify it which wastes time and memory copying data that a const reference could have avoided entirely.
- Expecting a member function to add to an object's size in memory when in reality only member variables contribute to sizeof an object.

---

## 18. Key Takeaways

- A **class** is a blueprint that bundles member variables (data) together with member functions (behavior) that operate on that data.
- An **object** is a concrete instance created from a class. Each object gets its own independent copy of every member variable.
- Members are reached through the **dot operator** (objectName.memberName). It is the same syntax already used with structure variables.
- The only real syntactic difference between a struct and a class is the default access level: **private by default for class** and public by default for struct.
- Two objects are always fully independent even after one is assigned to the other. Assignment only copies values at that moment.
- Member **functions are shared** across all objects as one copy of code. Member **data is duplicated** per object instead.
- A member function can be declared inside the class and defined outside it using ClassName::functionName which is the common style in real projects.
- An object can be passed to a function by value making a full copy or by reference letting the function work on the original object directly.
- A function can return an object by value which is the usual way a factory style function hands back a fully built object.
- sizeof(ClassName) reports the size of one object's member data. Member functions never add to that size.
- A public: section is required before a class's members can be accessed from outside it.
