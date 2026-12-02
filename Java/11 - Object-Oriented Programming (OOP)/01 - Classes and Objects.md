# Classes and Objects

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/classes-and-objects

Almost everything written in Java is organized around two closely related ideas: **classes** and **objects**. A class describes what something looks like and what it can do, while an object is an actual, concrete thing built from that description, sitting in memory with its own real data.

This topic covers what a class actually is, what an object is, the role of fields and methods inside a class, how the **new** keyword brings an object into existence, a complete working example built around a Car class, and a first, brief look at what it means for two objects to be identical versus merely equal.

---

## 1. A Class Is a Blueprint

A **class** is a blueprint. It describes what fields and methods every object built from it will have, but the class itself holds no actual data. Writing a Car class does not create any car, it only defines what information a car object will carry and what actions it will support.  
Think of an architectural blueprint for a house. The blueprint specifies how many rooms exist and where the doors go, but nobody can live inside a blueprint. Many separate, real houses can be built from that one blueprint, and each house is independent of the others even though they all share the same design.

In Java, a class is declared once in source code with the **class** keyword, and from that single declaration, any number of objects can later be created, each with its own independent set of values.

![The Car class acts as a single blueprint, and car1, car2, and car3 are three separate objects created from it](images/classes-and-objects/1784273444141-707458394.png)

*One class, many objects, each built from the same blueprint.*

```java
class Car {
    String make;
    String model;
    int speed;
}

// This declaration alone creates no car. It only defines what
// fields every future Car object will have.
```

---

## 2. An Object Is an Instance

An **object** is a concrete instance of a class, brought into existence at runtime. Unlike the class itself, an object occupies real memory and holds real values in its fields. Every object is said to be an **instance** of the class it was built from, and the process of creating one is called **instantiation**.

A single class can produce countless objects while the program runs, and each one is a separate, independent thing, even though they all share the exact same set of fields and methods defined by the class.

| Aspect | Class | Object |
|---|---|---|
| What it is | A blueprint describing fields and methods | A concrete instance built from that blueprint |
| Memory | No memory is allocated just by declaring it | Occupies memory on the heap once created |
| How many | One declaration exists in the source code | Many objects can be created from the same class |

```java
Car myCar = new Car();

// myCar is now a real object: an instance of the Car class,
// occupying memory, ready to hold actual values.
```

---

## 3. Fields and Methods

A class is made of two kinds of members. **Fields** represent an object's state, the data it holds, such as a car's make, model, and current speed. **Methods** represent an object's behavior, the actions it can perform, such as accelerating or braking. Together, fields and methods define everything an object knows and everything it can do.

Fields are also commonly called **instance variables**, because each instance of the class gets its own copy of them. Methods, meanwhile, operate on that instance's own field values whenever they are called.

| Aspect | Field | Method |
|---|---|---|
| Represents | State, the data an object holds | Behavior, the actions an object performs |
| Also known as | Instance variable, or attribute | A function that belongs to a class |
| Example in Car | make, model, speed | accelerate, brake, displayInfo |

```java
class Car {
    String make;
    String model;
    int speed;

    void accelerate(int amount) {
        speed = speed + amount;
    }

    void brake(int amount) {
        speed = speed - amount;
        if (speed < 0) {
            speed = 0;
        }
    }

    void displayInfo() {
        System.out.println(make + " " + model + " at " + speed + " km/h");
    }
}
```

![The Car class contains fields that represent state and methods that represent behavior](images/classes-and-objects/1784273445837-993557475.png)

*State and behavior together are what make a class useful.*

---

## 4. Creating Objects with the new Keyword

An object comes into existence through the **new** keyword. Writing **new Car()** triggers a precise sequence: memory is allocated on the heap for a fresh Car object, the class's constructor runs to set up that memory, and a **reference** to the newly created object is handed back. That reference is what actually gets stored in a variable.

This matters because the variable itself, **myCar**, never holds the object directly. It holds a reference that points to where the object lives in memory. Every field access and method call made through that variable is routed to the actual object it points to.

![new Car triggers heap allocation, then the constructor runs, then a reference is returned and stored in a variable](images/classes-and-objects/1784273447530-290762663.png)

*Four steps happen behind a single line of code.*

```java
Car myCar = new Car();
// Step 1: new Car() allocates memory for a fresh Car object.
// Step 2: the Car constructor runs and sets up that object.
// Step 3: a reference to the object is returned.
// Step 4: that reference is stored in the variable myCar.
```

> **A variable holds a reference, not the object itself**
>
> This is easy to forget. Copying a reference with an assignment like otherCar = myCar does not create a second car, it simply gives two variables that point at the exact same object. Constructors are covered in full depth in the next topic.

---

## 5. A Real Example: The Car Class

Putting the pieces together, a complete Car class with fields and methods can be used to create an object, set its fields, and call its methods, all inside a small working program.

Since no explicit constructor is defined here, Java supplies a default, no-argument constructor automatically, and the fields are set individually after the object is created. Explicit, parameterized constructors are covered fully in the next topic.

```java
class Car {
    String make;
    String model;
    int speed;

    void accelerate(int amount) {
        speed = speed + amount;
    }

    void brake(int amount) {
        speed = speed - amount;
        if (speed < 0) {
            speed = 0;
        }
    }

    void displayInfo() {
        System.out.println(make + " " + model + " at " + speed + " km/h");
    }
}

public class CarDemo {
    public static void main(String[] args) {
        Car myCar = new Car();
        myCar.make = "Toyota";
        myCar.model = "Camry";
        myCar.speed = 0;

        myCar.accelerate(40);
        myCar.displayInfo();
    }
}
```

![myCar holds a reference to a Car object with make Toyota, model Camry, and speed 0](images/classes-and-objects/1784273449178-134217213.png)

*A single object, holding its own concrete field values.*

---

## 6. Multiple Objects, Independent State

Every object created from a class gets its own independent copy of the instance fields. Changing the fields of one object through its methods never touches another object of the same class, even though both objects were built from identical code.

This independence is what makes objects useful for modeling many separate real things at once. A ride hailing app can create a distinct Car object for every vehicle on the road, and accelerating one car has no effect whatsoever on any other car's speed.

```java
Car car1 = new Car();
car1.make = "Toyota";
car1.speed = 0;

Car car2 = new Car();
car2.make = "Honda";
car2.speed = 60;

car1.accelerate(20);

System.out.println(car1.speed); // 20
System.out.println(car2.speed); // 60, unaffected by car1's change
```

![car1 and car2 point to two separate Car objects with different speed values](images/classes-and-objects/1784273450762-551839339.png)

*Two objects from the same class, each carrying its own independent state.*

> **Uninitialized fields get default values, not compile errors**
>
> A field that is never explicitly set still gets a default: 0 for numeric types, false for boolean, and null for any object reference type such as String. This can quietly hide a bug where a real value was expected but never assigned.

---

## 7. Object Identity vs Equality, a First Look

Two objects can hold exactly the same field values and still be two entirely different objects in memory. The **==** operator, when applied to objects, checks **identity**, whether both references point to the very same object, not whether their field values happen to match.

car1 and car2 below both have make set to Toyota, yet they are two separate objects created by two separate calls to new, so comparing them with == returns false.

```java
Car car1 = new Car();
car1.make = "Toyota";

Car car2 = new Car();
car2.make = "Toyota";

System.out.println(car1 == car2); // false, two different objects
System.out.println(car1 == car1); // true, the same object
```

![car1 and car2 reference two distinct Car objects with matching fields, so car1 == car2 evaluates to false](images/classes-and-objects/1784273452739-551899330.png)

*Matching field values do not make two objects the same object.*

> **Identity and equality get a full treatment later**
>
> Comparing objects for meaningful, field-by-field equality (rather than raw identity) relies on the equals method, which is covered in its own dedicated topic once inheritance and object methods have been introduced.

---

## 8. Key Takeaways

- A **class** is a blueprint that describes the fields and methods every object built from it will have, and by itself holds no data.
- An **object** is a concrete instance of a class, created at runtime, occupying its own memory and holding its own actual field values.
- **Fields** represent an object's state and **methods** represent its behavior, together defining what an object knows and what it can do.
- The **new** keyword allocates memory for a fresh object, runs its constructor, and returns a reference that gets stored in a variable.
- Every object created from the same class has independent state, changing one object's fields never affects another object of that class.
- Two objects with identical field values are still two distinct objects in memory, comparing them with == checks identity, not equality, a distinction covered fully in a later topic.
