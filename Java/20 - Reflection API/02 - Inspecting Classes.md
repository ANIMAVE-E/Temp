# Inspecting Classes

*Java › Reflection API*

Source: https://algorithmxlr8.io/languages/java/module-20-reflection-api/inspecting-classes

Class Object established that every loaded type has exactly one runtime Class object, and showed three ways to reach it. This topic starts actually asking that object questions.  
A Class object exposes a whole family of methods for reading a type's structure: what it is called, what it extends, what it implements, and what general kind of type it even is. None of these calls need a real instance to run against, they answer questions purely about the type.

The running example continues with an **Employee** class that implements Serializable and Comparable, and a **Manager** subclass, giving each inspection method here something real to report on.

---

## 1. getName and getSimpleName, Two Different Strings

**getName()** returns the type's fully qualified binary name, the exact form the JVM itself uses internally, package included. **getSimpleName()** strips all of that down to just the short name a developer would say out loud.  
The two diverge further for nested classes and arrays, where getName uses JVM-internal notation that getSimpleName never exposes.

| Method | Employee Example | Nested Class Example | int Array Example |
|---|---|---|---|
| getName() | Employee | Employee$Address | [I |
| getSimpleName() | Employee | Address | int[] |
| getCanonicalName() | Employee | Employee.Address | int[] |

![Employee.class exposes both getName and getSimpleName, returning the fully qualified name and the short name respectively](images/inspecting-classes/1784366642586-199601638.png)

*Same type, two different strings depending on which question you ask.*

```java
class Employee {
    static class Address { }
}

Class<?> outer = Employee.class;
Class<?> nested = Employee.Address.class;

System.out.println(outer.getName());
System.out.println(outer.getSimpleName());
System.out.println(nested.getName());
System.out.println(nested.getSimpleName());
// Output:
// Employee
// Employee
// Employee$Address
// Address
```

> **getSimpleName Can Return an Empty String**
>
> Anonymous classes have no name a developer ever wrote, so getSimpleName() returns an empty string for them. getName() still returns something, a JVM generated name like Outer$1, since the class genuinely was loaded under that internal identifier.

---

## 2. getSuperclass, Walking Up the Hierarchy

**getSuperclass()** returns the Class object for the type's direct superclass, one level up, not the whole chain at once.  
Every class has exactly one direct superclass, since Java does not support multiple class inheritance. The one exception is Object itself, which sits at the top of every class hierarchy and returns null from getSuperclass(), since it has no superclass at all. Interfaces also return null, since an interface does not extend a class.

```java
class Employee { }
class Manager extends Employee { }

System.out.println(Manager.class.getSuperclass());
// Output: class Employee
System.out.println(Employee.class.getSuperclass());
// Output: class java.lang.Object
System.out.println(Object.class.getSuperclass());
// Output: null
```

![Manager's superclass is Employee, Employee's superclass is Object, and Object's superclass is null](images/inspecting-classes/1784366644470-114840258.png)

*getSuperclass only ever returns one level up, chaining the calls walks the whole hierarchy.*

---

## 3. getInterfaces, What a Type Directly Implements

**getInterfaces()** returns the interfaces a class or interface directly declares with implements or extends, as an array of Class objects.  
It only reports interfaces declared directly on that exact type. Interfaces implemented higher up a superclass chain are not included, calling getInterfaces() on a subclass that adds no interfaces of its own returns an empty array, even though the subclass still satisfies those interfaces through inheritance.

```java
class Employee implements Comparable<Employee>, java.io.Serializable {
    public int compareTo(Employee other) { return 0; }
}

Class<?>[] interfaces = Employee.class.getInterfaces();
for (Class<?> i : interfaces) {
    System.out.println(i.getSimpleName());
}
// Output:
// Comparable
// Serializable
```

![Employee directly implements Serializable and Comparable of Employee](images/inspecting-classes/1784366646006-529239018.png)

*getInterfaces reports only what is declared directly on this type.*

> **getInterfaces Does Not Walk the Hierarchy**
>
> If Manager extends Employee and declares no interfaces of its own, Manager.class.getInterfaces() returns an empty array, even though a Manager object genuinely is Serializable and Comparable through inheritance. Discovering every interface a type transitively satisfies means walking getSuperclass() up the chain and collecting getInterfaces() at each level.

---

## 4. isInterface, isArray, isPrimitive: What Kind of Type Is This

A Class object can represent several genuinely different kinds of type: an ordinary class, an interface, an array type, or a primitive type. A family of boolean methods answers exactly which one a given Class object stands for, without needing to parse its name.

| Method | True For |
|---|---|
| isInterface() | Interface types, such as Serializable.class |
| isArray() | Array types, such as the class literal for an int array |
| isPrimitive() | The eight primitive types, such as int.class and boolean.class |
| isEnum() | Enum types declared with the enum keyword |

![String.class is an ordinary class, Serializable.class is an interface, an int array class literal is an array type, and int.class is a primitive type](images/inspecting-classes/1784366647516-502219093.png)

*Four different kinds of Class object, each identified by a different predicate.*

```java
System.out.println(String.class.isInterface());
// Output: false
System.out.println(java.io.Serializable.class.isInterface());
// Output: true
System.out.println(int[].class.isArray());
// Output: true
System.out.println(int.class.isPrimitive());
// Output: true
```

> **A Primitive Still Has a Real Class Object**
>
> int is not an object type, yet int.class is a genuine, fully functional Class object, isPrimitive() on it returns true, and it can be compared, passed around, and inspected exactly like any other Class object. It simply has no fields, no methods, and no superclass to report.

---

## 5. Walking the Full Superclass Chain

getSuperclass() only steps one level up, but calling it repeatedly in a loop, stopping only when it returns null, walks the entire chain up to and including Object.

![Starting at Manager, print the current class, move to its superclass, and repeat until current is null](images/inspecting-classes/1784366649099-480743109.png)

*A simple loop turns one-level-at-a-time into the full hierarchy.*

```java
Class<?> current = Manager.class;
while (current != null) {
    System.out.println(current.getSimpleName());
    current = current.getSuperclass();
}
// Output:
// Manager
// Employee
// Object
```

---

## 6. A Real Example: A Class Structure Summary Utility

Putting name inspection, superclass inspection, interface inspection, and the kind predicates together produces something genuinely useful: a small utility that prints a full structural summary of any type, given only its Class object.

```java
import java.util.Arrays;

public class ClassInspector {
    public static void describe(Class<?> clazz) {
        System.out.println("Name: " + clazz.getName());
        System.out.println("Simple name: " + clazz.getSimpleName());
        System.out.println("Superclass: " + clazz.getSuperclass());
        System.out.println("Interfaces: " + Arrays.toString(clazz.getInterfaces()));
        System.out.println("Is interface: " + clazz.isInterface());
        System.out.println("Is array: " + clazz.isArray());
        System.out.println("Is primitive: " + clazz.isPrimitive());
    }

    public static void main(String[] args) {
        describe(Employee.class);
    }
}
```

| Field | Value for Employee.class |
|---|---|
| Name | Employee |
| Simple name | Employee |
| Superclass | class java.lang.Object |
| Interfaces | Comparable, Serializable |
| Is interface | false |
| Is array | false |
| Is primitive | false |

![A describe function called with Employee.class gathers its name, superclass, interfaces, and kind, all from one Class object](images/inspecting-classes/1784366650716-438954180.png)

*Every fact this utility prints comes from the same single Class object.*

> **This Is How IDEs and Debuggers Show You a Type**
>
> The structure panel an IDE shows when you inspect a class, or the summary a debugger prints for an unfamiliar object's type, is built from exactly these calls. There is no special compiler magic involved, it is the same Class object and the same handful of methods available in any ordinary Java program.

---

## 7. Key Takeaways

- **getName()** returns the JVM's fully qualified internal name, while **getSimpleName()** returns just the short name a developer would use in conversation.
- **getSuperclass()** steps exactly one level up the hierarchy, and returns null for Object and for interfaces; looping it walks the full chain.
- **getInterfaces()** reports only the interfaces declared directly on that exact type, not ones inherited from a superclass further up the chain.
- **isInterface()**, **isArray()**, and **isPrimitive()** identify what general kind of type a Class object represents, and even primitive types have real, fully functional Class objects.
- Combining these calls into one utility function produces a genuinely useful class structure summary, the same kind of information an IDE or debugger displays about a type.
- The next topics build directly on this: Accessing Methods and Accessing Fields ask a Class object for its members, rather than just its name, hierarchy, and kind.
