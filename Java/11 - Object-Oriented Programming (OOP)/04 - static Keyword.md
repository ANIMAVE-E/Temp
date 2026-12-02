# static Keyword

*Java › Object-Oriented Programming (OOP)*

Source: https://algorithmxlr8.io/languages/java/module-11-object-oriented-programming-oop/static-keyword

Every field and method covered so far has belonged to individual objects: each Car has its own speed, each Employee has its own id. Sometimes, though, a value or a piece of behavior genuinely belongs to the class as a whole, not to any single object. The **static** keyword marks exactly that: a member shared by the class itself rather than duplicated across every instance.

This topic covers the difference between instance fields and static fields, a real example of a counter shared across every object of a class, static methods and why they cannot reach instance members, static blocks for one-time setup, and the right way to access a static member.

---

## 1. Instance Fields vs Static Fields

An **instance field**, the kind covered throughout the earlier topics in this module, gets a separate copy for every single object created from the class. A **static field** works differently: it belongs to the class itself, and there is exactly one copy of it in memory no matter how many objects of that class exist, or even if none exist at all yet.

Every object of the class sees and shares that same single static value. Changing a static field through one object's class is visible immediately to every other object of that class, because there was only ever one value to begin with.

| Aspect | Instance Field | Static Field |
|---|---|---|
| Belongs to | Each individual object | The class itself |
| Copies in memory | One separate copy per object | A single shared copy, no matter how many objects exist |
| Accessed through | An object reference, such as emp.id | The class name, such as Employee.company |

```java
class Employee {
    int id;                              // instance field: each Employee has its own id
    static String company = "Acme Corp"; // static field: shared by every Employee
}
```

![The static company field is one shared copy on the Employee class itself, while emp1 and emp2 each carry their own separate id field](images/static-keyword/1784273869440-543085905.png)

*One shared static field, many separate instance fields.*

---

## 2. A Real Example: A Counter Shared Across All Instances

A classic use of a static field is counting how many objects of a class have been created. A static count field starts at zero, and every constructor call increments that single shared value, so it always reflects the true total across every Employee ever created, not just one of them.

Below, each new Employee also copies the current shared count into its own instance field id at the moment it is created, giving every employee a distinct, sequential id generated entirely from a value that all of them share.

```java
class Employee {
    static int count = 0; // shared by every Employee object
    int id;

    Employee() {
        count = count + 1;
        id = count;
    }
}

public class CounterDemo {
    public static void main(String[] args) {
        Employee e1 = new Employee();
        Employee e2 = new Employee();
        Employee e3 = new Employee();

        System.out.println(e1.id); // 1
        System.out.println(e2.id); // 2
        System.out.println(e3.id); // 3
        System.out.println(Employee.count); // 3
    }
}
```

![Each call to new Employee increments the one shared static count field, from 0 up to 3](images/static-keyword/1784273871155-604720753.png)

*A single shared counter that every object contributes to and reads from.*

> **Static counters are a common way to generate unique ids**
>
> This pattern shows up constantly for auto-incrementing ids, order numbers, and similar sequences. It is worth knowing that this simple version is not safe if multiple threads create objects at the same time, since two threads could both read the same count value before either increments it. Safe concurrent counters are a topic of their own.

---

## 3. Static Methods

A **static method** belongs to the class the same way a static field does, and it can be called directly through the class name without ever creating an object first. This is exactly how familiar library methods like Math.max or Integer.parseInt work, they are static methods on the Math and Integer classes, called without any object of either class ever existing.

A static method is a natural fit for a piece of logic that does not depend on any particular object's state, a pure calculation or conversion that only needs the values passed into it as arguments.

```java
class TemperatureConverter {
    static double celsiusToFahrenheit(double celsius) {
        return celsius * 9.0 / 5.0 + 32.0;
    }
}

public class StaticMethodDemo {
    public static void main(String[] args) {
        double result = TemperatureConverter.celsiusToFahrenheit(100.0);
        System.out.println(result); // 212.0
    }
}
```

![celsiusToFahrenheit is called directly on the TemperatureConverter class, with no object created first](images/static-keyword/1784273872615-764577725.png)

*A static method runs without needing any object to call it through.*

---

## 4. Why Static Methods Cannot Access Instance Members

A static method runs with no current object bound to it at all, which means there is no this available inside it, exactly the restriction introduced in the this Keyword topic. Since every instance field only exists as part of some specific object, and a static method has no specific object to work with, it cannot refer to an instance field or call an instance method directly.

A static method can still freely use other static members, since those belong to the class rather than to any object. To reach an instance field from a static method, the method needs an actual object reference handed to it, through a parameter, and can then read that object's fields through the reference it was given.

```java
class Employee {
    int id;
    static int count = 0;

    static void printId() {
        System.out.println(count); // fine, count is static
        // System.out.println(id); // will not compile, id is an instance field
    }

    static void printId(Employee emp) {
        System.out.println(emp.id); // fine, reached through an object reference
    }
}
```

![A static method has no current object, so it can access other static members freely but cannot reach instance members directly](images/static-keyword/1784273873956-429138089.png)

*No current object means no direct path to any instance field.*

---

## 5. Static Blocks for One-Time Initialization

A **static block**, written as static followed by a code block with no method name at all, runs exactly once, the first time the class is loaded, before any object of that class is created and before any of its static methods are called. It exists for setup logic that a simple field initializer expression cannot express cleanly, populating a collection with several entries, or running validation at startup.

Multiple static blocks are allowed in a single class, and they run in the order they appear, but one clean block is usually enough for most setup needs.

```java
import java.util.HashMap;
import java.util.Map;

class ConfigLoader {
    static Map<String, String> settings = new HashMap<>();

    static {
        settings.put("environment", "production");
        settings.put("version", "1.0");
        System.out.println("Configuration loaded once, at class load time");
    }
}
```

![The first time ConfigLoader is used, the class is loaded and its static block runs once to populate the settings map](images/static-keyword/1784273875343-221664737.png)

*Static blocks handle setup that a single field initializer cannot express.*

---

## 6. Accessing Static Members the Right Way

The clearest way to access a static member is through the class name, Employee.count, which makes it immediately obvious to anyone reading the code that the value is shared rather than belonging to any one object. Java also technically permits accessing a static member through an object reference, e1.count, but this is misleading, since it visually suggests a per-object value that does not actually exist.

Most IDEs flag access to a static member through an object reference with a warning for exactly this reason, and the class name form should be preferred in essentially every case.

| Access Style | Example | Recommended |
|---|---|---|
| Through the class name | Employee.count | Yes, makes clear the value is shared |
| Through an object reference | e1.count | Legal, but misleading, looks like a per-object value it is not |

```java
Employee e1 = new Employee();

System.out.println(Employee.count); // preferred: access through the class name
System.out.println(e1.count);       // legal, but misleading: looks like a per-object value
```

![Employee.count, e1.count, and e2.count all read from the exact same single static storage location](images/static-keyword/1784273876743-938114839.png)

*Both access styles reach the same shared value, only one of them says so clearly.*

> **A static field accessed through an instance is still a single shared value**
>
> Reading or writing count through e1.count changes the exact same value that Employee.count refers to. There is no separate copy tied to e1, the object reference is simply, and confusingly, being used as a detour to reach a value that already belongs to the class.

---

## 7. Key Takeaways

- An **instance field** gets a separate copy per object, a **static field** belongs to the class itself and has exactly one shared copy no matter how many objects exist.
- A static counter incremented inside every constructor call is a classic real example of a static field, tracking a running total shared across all objects of a class.
- A **static method** is called directly through the class name, with no object required, and is a natural fit for logic that depends only on its arguments.
- Static methods have no current object and therefore no this, so they cannot access instance members directly, only other static members or objects explicitly passed in.
- A **static block** runs exactly once, when the class is first loaded, and is used for setup logic too involved for a simple field initializer.
- Static members should be accessed through the class name, such as Employee.count, rather than through an object reference, which is legal but misleadingly suggests a per-object value.
