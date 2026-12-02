# Class Object

*Java › Reflection API*

Source: https://algorithmxlr8.io/languages/java/module-20-reflection-api/class-object

Every topic so far treated a Java class as something you write once and then create instances of with **new**. This topic turns that around and asks a different question: what does the JVM itself know about a type, and how can a running program ask for that knowledge directly.  
The answer starts with a single object every loaded type has, whether it is a class you wrote, a built in type like String, an interface, or even an array type: an instance of **java.lang.Class<T>**.

Reflection with Annotations already used this object in passing, calling PayrollService.class and getClass() to reach isAnnotationPresent and getAnnotation. This topic slows down and looks at the Class object itself: what it actually represents, and the three separate ways Java gives you to obtain one.

---

## 1. What the Class Object Actually Is

Every type loaded by the JVM, a custom class, an interface, an array type, even a primitive type, gets exactly one runtime object representing that type itself: an instance of **java.lang.Class<T>**.  
That object is metadata about the type, not data belonging to any one instance of it. It holds the type's name, its superclass, the interfaces it implements, and the fields and methods it declares, none of which changes from one instance to the next.

Only one Class object exists per loaded type per class loader, no matter how many instances your program creates. Every Employee object you construct, however many there are, shares that same one Class object.

![Three Employee instances all point to a single shared Class object for Employee](images/class-object/1784366518321-359035083.png)

*The Class object is one per type, not one per instance.*

```java
class Employee {
    private final String name;
    private final double salary;

    Employee(String name, double salary) {
        this.name = name;
        this.salary = salary;
    }
}

public class ClassIdentityDemo {
    public static void main(String[] args) {
        Employee e1 = new Employee("Asha", 75000);
        Employee e2 = new Employee("Ravi", 82000);

        System.out.println(e1.getClass() == e2.getClass());
        // Output: true
    }
}
```

---

## 2. Three Ways to Get a Class Object

Java gives you three distinct ways to reach a type's Class object, and they all return the exact same object for a given type: **obj.getClass()** from a live instance, the **ClassName.class** literal, and **Class.forName** with the fully qualified name as a string.

| Way | Needs | Checked Exception | Typical Use |
|---|---|---|---|
| obj.getClass() | A live instance in hand | None | Finding the runtime type of an object you already have |
| ClassName.class | The type name known at compile time | None | Referring to a type directly in source code |
| Class.forName(name) | Only the type name as a string, at runtime | ClassNotFoundException | Loading a type whose name is only known as data, such as from a config file |

![getClass, the class literal, and Class.forName all converge on the same Class object for Employee](images/class-object/1784366520101-738815776.png)

*Three different starting points, one identical result.*

```java
Employee e = new Employee("Asha", 75000);

Class<?> c1 = e.getClass();
Class<?> c2 = Employee.class;
Class<?> c3 = Class.forName("Employee");

System.out.println(c1 == c2 && c2 == c3);
// Output: true
```

> **Class.forName Throws a Checked Exception**
>
> Unlike getClass() and the .class literal, Class.forName declares ClassNotFoundException, a checked exception, because the string you pass it might not correspond to any class actually on the classpath. Calling code must catch it or declare it, there is no way around handling the possibility that the name was wrong.

---

## 3. getClass, Reading the Type Off a Live Instance

getClass() is defined on Object itself, so every object in Java has it. It returns the object's **actual runtime type**, which matters most when the variable holding the object is declared as a more general type than what was actually constructed.

![A variable declared as Object actually holds an Employee, and getClass reports Employee, not Object](images/class-object/1784366521697-725177571.png)

*getClass reports what the object really is, not what the variable is declared as.*

```java
Object obj = new Employee("Asha", 75000);

System.out.println(obj.getClass().getSimpleName());
// Output: Employee
System.out.println(obj.getClass() == Employee.class);
// Output: true
```

---

## 4. The Class Literal, TypeName.class

Writing **TypeName.class** is resolved entirely at compile time and needs no instance at all. It works for ordinary reference types, for interfaces, for primitive types like int.class, and for array types.

```java
Class<String> stringClass = String.class;
Class<Integer> intClass = int.class;
Class<int[]> arrayClass = int[].class;

System.out.println(stringClass.getName());
System.out.println(intClass.getName());
System.out.println(arrayClass.getName());
// Output:
// java.lang.String
// int
// [I
```

![String.class, int.class, and the int array class literal each produce a distinct Class object](images/class-object/1784366523251-409372499.png)

*Class objects exist even for primitive types and array types, not only ordinary classes.*

> **int.class Is Not Integer.class**
>
> A primitive value cannot itself be an object, so calling getClass() on one is only possible after autoboxing. Integer.valueOf(5).getClass() returns Integer.class, never int.class. The two Class objects, int.class and Integer.class, are distinct and represent genuinely different types, the primitive and its wrapper.

---

## 5. Class.forName, Loading a Type by Name

Class.forName takes a fully qualified class name as a plain String, asks a class loader to find and load it if it is not already loaded, runs its static initializers, and returns the resulting Class object.  
This is the one way to reach a Class object when the type is not known until the program is actually running, such as a class name read from a configuration file.

```java
try {
    Class<?> loaded = Class.forName("Employee");
    System.out.println(loaded.getSimpleName());
} catch (ClassNotFoundException ex) {
    System.out.println("Class not found: " + ex.getMessage());
}
// Output: Employee
```

![A string class name goes through a class loader, gets loaded and initialized, and comes back as a Class object](images/class-object/1784366524847-901160862.png)

*Class.forName turns a plain string into a real, loaded type.*

| Overload | Initializes the Class? | Class Loader Used |
|---|---|---|
| Class.forName(String className) | Yes, static initializers run immediately | The calling code's own class loader |
| Class.forName(String name, boolean initialize, ClassLoader loader) | Only if initialize is passed as true | Whichever class loader you pass in |

> **A Classic Real-World Use: Loading JDBC Drivers**
>
> Before JDBC 4 added automatic driver discovery, application code routinely called Class.forName on a driver's fully qualified name purely for its side effect: loading the class ran its static initializer, and that initializer registered the driver with DriverManager. No object was ever assigned from the call, the loading itself was the entire point.

---

## 6. What the Class Object Represents, Not an Instance

An Employee instance and the Employee Class object answer two completely different questions. The instance answers, what is this particular employee's name and salary. The Class object answers, what does it mean to be an Employee at all: what fields exist, what methods exist, what its superclass is.

| Aspect | An Object Instance | The Class Object |
|---|---|---|
| Holds | Actual field values for one object | Structural metadata about the type |
| Created by | The new keyword, once per object | The JVM, once per type per class loader |
| How many exist | As many as your program constructs | Exactly one per loaded type |
| Reached with | A normal object reference | getClass(), a class literal, or Class.forName |

---

## 7. A Real Example: Runtime Type Checks with getClass

getClass() and instanceof both answer questions about type, but they answer different ones. **instanceof** asks whether an object is the given type or any subtype of it. **getClass()** asks for the object's exact, precise runtime type, and comparing it to a literal with == matches only that exact type, no subclasses included.

```java
class Employee { }
class Manager extends Employee { }

public class TypeCheckDemo {
    public static void main(String[] args) {
        Employee e = new Manager();

        System.out.println(e instanceof Employee);
        // Output: true
        System.out.println(e.getClass() == Employee.class);
        // Output: false
        System.out.println(e.getClass() == Manager.class);
        // Output: true
        System.out.println(e.getClass().getSimpleName());
        // Output: Manager
    }
}
```

![A Manager instance is an instanceof Employee, but its getClass only equals Manager.class, not Employee.class](images/class-object/1784366526462-449560879.png)

*instanceof matches the whole hierarchy, getClass matches the one exact type.*

> **Why equals() Implementations Often Use getClass()**
>
> A well known reflection related pitfall involves equals(). Using instanceof inside equals() lets an Employee compare equal to a Manager that happens to share the same fields, which can quietly break symmetry. Many equals() implementations deliberately use getClass() comparisons instead, so an Employee and a Manager are never considered equal even with identical field values.

---

## 8. Key Takeaways

- Every loaded type has exactly one runtime **Class<T>** object, shared by every instance of that type, holding metadata about the type rather than any instance's data.
- There are three ways to reach it: **obj.getClass()** from a live instance, the **TypeName.class** literal at compile time, and **Class.forName** from a string name at runtime, the only checked-exception path of the three.
- getClass() returns the object's actual runtime type, which can differ from the declared type of the variable holding it.
- Class objects exist for primitive types and array types too, and int.class is a genuinely different object from Integer.class.
- Class.forName loads and initializes the named type as a side effect, historically used to register JDBC drivers before automatic driver discovery existed.
- getClass() equality checks match only the exact type, while instanceof also matches subtypes, a distinction worth being deliberate about, including inside equals() implementations.
