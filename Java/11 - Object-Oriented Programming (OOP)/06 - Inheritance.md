# Inheritance

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/inheritance

Every class covered so far in this module has been written entirely from scratch. **Inheritance** offers another option: building a new class on top of an existing one, automatically picking up its fields and methods instead of rewriting them, then adding whatever is genuinely new or different.

This topic covers the extends keyword, the superclass and subclass relationship it creates, the is-a relationship inheritance is meant to model, exactly which members actually get inherited, constructor chaining with super(...), a complete real example, and the limitation that a Java class can only ever extend one direct superclass.

---

## 1. What Is Inheritance

Inheritance lets one class acquire the fields and methods of another using the **extends** keyword. The existing class being built upon is called the **superclass**, and the new class built on top of it is called the **subclass**. Every public and protected member the superclass defines becomes available on the subclass automatically, with no need to copy a single line of that code.

Writing class Car extends Vehicle means every Car object now carries everything a Vehicle carries, plus anything Car itself adds. Car can also freely add brand new fields and methods that Vehicle never had.

| Class | Common Names |
|---|---|
| Vehicle, the existing class | Superclass, parent class, base class |
| Car, the new class | Subclass, child class, derived class |

```java
class Vehicle {
    String brand;

    void honk() {
        System.out.println("Beep beep");
    }
}

class Car extends Vehicle {
    int numberOfDoors;
    // Car automatically has brand and honk() from Vehicle,
    // and adds numberOfDoors on top.
}
```

![Car extends Vehicle, making Car the subclass built on top of Vehicle, the superclass](images/inheritance/1784274115781-481962789.png)

*extends is what forges the link between a subclass and its superclass.*

---

## 2. The is-a Relationship

Inheritance is meant to model a genuine **is-a** relationship. A Car is a Vehicle, a Circle is a Shape, a Manager is an Employee, each of these reads naturally as a true statement about what the subclass fundamentally is. This is different from a **has-a** relationship, where one class simply holds a reference to another as a field, a Car has an Engine, rather than a Car being an Engine.

Reaching for inheritance purely to reuse some convenient code, without the relationship genuinely being an is-a one, tends to produce classes that technically compile but behave strangely, inheriting behavior that never made sense for the subclass in the first place.

![Car is a Vehicle describes the relationship inheritance is meant to capture](images/inheritance/1784274117507-783624946.png)

*A subclass should be a true, specific kind of its superclass.*

> **A famous example of inheritance used where it should not have been**
>
> java.util.Stack in the JDK extends java.util.Vector, purely to reuse Vector's storage code. The result is a Stack that is supposed to only ever push and pop from one end, yet still exposes every one of Vector's methods for inserting or removing at any arbitrary index, breaking the very discipline a stack is meant to enforce.

---

## 3. What Gets Inherited, and What Does Not

A subclass inherits every **public** and **protected** member of its superclass, meaning that code inside the subclass can refer to those fields and call those methods exactly as if they had been declared there directly. **Private** members are a different story: they still exist as part of every subclass object in memory, but the subclass's own code has no direct access to them at all.

The only way a subclass can influence a private field of its superclass is indirectly, through whatever public or protected methods the superclass itself chooses to expose, the same encapsulation discipline covered in the previous topic still applies fully across an inheritance relationship.

| Modifier | Inherited by Subclass? | Accessible Directly in Subclass Code? |
|---|---|---|
| public | Yes | Yes |
| protected | Yes | Yes |
| private | Present in the object, but not inherited access | No, only reachable through the superclass own public or protected methods |

```java
class Vehicle {
    public String brand;
    protected int topSpeed;
    private String vin;

    protected int getTopSpeed() {
        return topSpeed;
    }
}

class Car extends Vehicle {
    void printInfo() {
        System.out.println(brand);         // fine, public member is inherited
        System.out.println(topSpeed);      // fine, protected member is inherited
        // System.out.println(vin);        // will not compile, vin is private
        System.out.println(getTopSpeed()); // fine, inherited protected method
    }
}
```

![public and protected members of Vehicle cross into Car and stay accessible, while the private vin field does not](images/inheritance/1784274118888-844343593.png)

*Only public and protected members are directly reachable from the subclass.*

---

## 4. Constructor Chaining with super(...)

Every subclass constructor must ensure the superclass part of the object gets initialized before the subclass's own setup logic runs. Java enforces this with **super(...)**, a call to a superclass constructor that, when written explicitly, must be the very first statement in the subclass constructor. If no explicit super(...) call is written, Java inserts a call to the superclass's no-argument constructor automatically.

Below, Car's constructor calls super(brand) first, letting Vehicle's own constructor set up the brand field, before Car's constructor continues on to set numberOfDoors, its own field.

```java
class Vehicle {
    String brand;

    Vehicle(String brand) {
        this.brand = brand;
        System.out.println("Vehicle constructor: " + brand);
    }
}

class Car extends Vehicle {
    int numberOfDoors;

    Car(String brand, int numberOfDoors) {
        super(brand); // must be the first statement
        this.numberOfDoors = numberOfDoors;
        System.out.println("Car constructor: " + numberOfDoors + " doors");
    }
}

public class SuperDemo {
    public static void main(String[] args) {
        Car car = new Car("Toyota", 4);
    }
}
```

![new Car(...) runs super(brand) first, letting Vehicle's constructor run before the rest of Car's own constructor body continues](images/inheritance/1784274120396-998402945.png)

*The superclass always finishes setting itself up before the subclass continues.*

> **No no-argument superclass constructor means super(...) becomes mandatory**
>
> If Vehicle only defines a parameterized constructor and no no-argument one, Car's constructor must explicitly call super(...) with matching arguments as its first statement, since Java has no implicit no-argument constructor left on Vehicle to fall back on. Leaving it out is a compile error.

---

## 5. A Real Example: Vehicle and Car

Bringing the pieces together, Vehicle defines shared state and behavior every vehicle has, brand, topSpeed, and honk, while Car extends it and adds numberOfDoors and openTrunk, members that only make sense for a car specifically.

A single Car object ends up carrying both the members it inherited from Vehicle and the members it defines itself, all accessible through the same object reference.

```java
class Vehicle {
    String brand;
    int topSpeed;

    Vehicle(String brand, int topSpeed) {
        this.brand = brand;
        this.topSpeed = topSpeed;
    }

    void honk() {
        System.out.println("Beep beep");
    }
}

class Car extends Vehicle {
    int numberOfDoors;

    Car(String brand, int topSpeed, int numberOfDoors) {
        super(brand, topSpeed);
        this.numberOfDoors = numberOfDoors;
    }

    void openTrunk() {
        System.out.println(brand + " trunk is now open");
    }
}

public class CarDemo {
    public static void main(String[] args) {
        Car car = new Car("Toyota", 180, 4);
        car.honk();       // inherited from Vehicle
        car.openTrunk();  // defined directly on Car
        System.out.println(car.brand + " tops out at " + car.topSpeed);
    }
}
```

![A Car object carries brand, topSpeed, and honk() inherited from Vehicle, plus numberOfDoors and openTrunk() defined on Car itself](images/inheritance/1784274121942-51831981.png)

*A subclass object combines what it inherits with what it adds.*

---

## 6. Single Inheritance in Java

A Java class can extend exactly one direct superclass, never more than one. Unlike some other languages that allow a class to inherit from several parent classes at once, Java deliberately restricts a class to a single extends clause, which avoids a whole category of ambiguity that arises when two different superclasses define a member with the same name.

This restriction only applies to extending classes. It does not limit how many separate abilities a class can take on, Java offers a different mechanism, interfaces, for that, covered in a later topic in this module.

```java
class Engine { }
class Battery { }

// class HybridCar extends Engine, Battery { } // will not compile:
// a Java class can extend only one class

class HybridCar extends Engine { } // legal: exactly one superclass
```

![Car can extend Vehicle as its one superclass, but Java does not allow a class to extend a second superclass at the same time](images/inheritance/1784274123416-963725092.png)

*Java permits exactly one direct superclass per class.*

> **Interfaces pick up where single inheritance leaves off**
>
> A class limited to one superclass can still implement any number of interfaces, giving it multiple, unrelated sets of capabilities without the ambiguity that multiple class inheritance would introduce. Interfaces are covered fully in their own topic.

---

## 7. Key Takeaways

- **Inheritance**, created with the extends keyword, lets a subclass automatically acquire the public and protected members of its superclass.
- Inheritance should model a genuine **is-a** relationship, a Car is a Vehicle, rather than being used purely to reuse convenient code.
- **public** and **protected** members are inherited and directly accessible in the subclass, **private** members exist in the object but stay reachable only through the superclass's own methods.
- A subclass constructor must run a superclass constructor first, either implicitly or through an explicit **super(...)** call as its first statement, before its own setup logic continues.
- A Car built from a Vehicle superclass combines inherited members like brand and honk() with its own members like numberOfDoors and openTrunk(), all on a single object.
- A Java class can extend only **one** direct superclass, single inheritance, and interfaces exist to provide broader, multi-source capability without that ambiguity.
