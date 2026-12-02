# Creating Objects Dynamically

*Java › Reflection API*

Source: https://algorithmxlr8.io/languages/java/module-20-reflection-api/creating-objects-dynamically

Every earlier topic in this module assumed an object already existed somewhere: Class Object asked what its type was, Inspecting Classes asked about its structure, Accessing Methods and Accessing Fields asked to call its methods and touch its state. This topic asks a more basic question: what if the object needs to be **created** in the first place, and the exact type to create is only known at runtime.  
Ordinary Java answers that with the new keyword, but new requires the type name written directly in source, resolved at compile time. Reflection needs, and has, a different answer.

The running example reuses **Employee**, now with a two-argument constructor, alongside a small new **Widget** class with a plain no-argument constructor, to show both the simple case and the parameterized one.

---

## 1. Why Reflection Needs Its Own Way to Call new

Writing new Employee(...) only works when Employee is a name the compiler can see and resolve while compiling that exact line. That is fine for the overwhelming majority of code, but it breaks down the moment the type to construct is decided by data instead of by source code: a class name read from a configuration file, a plugin identifier chosen by a user, an entity type picked based on a database column.  
In every one of those cases, the only thing available at compile time is a variable holding a string, or a Class object obtained some other way. Reflection's answer is to find the type's constructor as an object in its own right, and call it directly.

![A compile-time-known type is constructed with new directly, while a runtime-known type has its constructor found reflectively and invoked](images/creating-objects-dynamically/1784367132047-56747402.png)

*Same outcome, a new object, reached through two very different routes.*

---

## 2. The Constructor Object

Constructors get their own reflective type, **java.lang.reflect.Constructor<T>**, obtained from a Class object with getConstructors(), getDeclaredConstructors(), or by exact parameter types with getConstructor(...) and getDeclaredConstructor(...).  
One detail sets constructors apart from the methods and fields covered earlier in this module: constructors are never inherited in Java. A subclass has its own constructors entirely, so getConstructors() versus getDeclaredConstructors() differs only by access level here, public only versus every access level, with no inherited-versus-declared question to answer at all.

![Widget.class produces a Constructor object for its no-argument constructor, and Employee.class produces one for its String and double constructor](images/creating-objects-dynamically/1784367133977-443563368.png)

*Every declared constructor gets its own Constructor object, the same shape as Method and Field.*

| Call | Returns |
|---|---|
| getConstructors() | Every public constructor declared on this exact class |
| getDeclaredConstructors() | Every constructor declared on this exact class, any access level |
| getConstructor(paramTypes) | One specific public constructor, matched by parameter types |
| getDeclaredConstructor(paramTypes) | One specific constructor, matched by parameter types, any access level |

> **A Missing Constructor Throws the Same Exception as a Missing Method**
>
> Constructors do not get their own dedicated not-found exception. Calling getDeclaredConstructor with parameter types that match no declared constructor throws the exact same NoSuchMethodException that a bad getMethod or getDeclaredMethod call would, exactly as covered in Accessing Methods, reflection treats a missing constructor as simply another missing member with the same name lookup mechanics.

---

## 3. getDeclaredConstructor and newInstance, the Modern Way

Older code sometimes calls **Class.newInstance()** directly, a convenience method that constructs an object using the class's no-argument constructor. It has been **deprecated since Java 9**, for a specific, documented reason: it lets any exception the constructor throws, checked or not, propagate straight through, bypassing the compiler's normal checked-exception enforcement entirely.  
The modern replacement splits that one call into two explicit steps, **getDeclaredConstructor().newInstance()**, and in doing so wraps whatever the constructor throws in a proper checked InvocationTargetException, the same pattern Method.invoke uses.

| Aspect | Class.newInstance, deprecated | getDeclaredConstructor().newInstance(), modern |
|---|---|---|
| Constructor exceptions | Propagate directly, even checked ones, bypassing compile time checking | Wrapped in the checked InvocationTargetException |
| Constructor requirement | Only the no argument constructor | Any constructor, matched by parameter types |
| Status | Deprecated since Java 9 | The recommended approach today |

![Class.newInstance lets constructor exceptions leak through unwrapped, while getDeclaredConstructor followed by newInstance wraps them in InvocationTargetException](images/creating-objects-dynamically/1784367135549-18055616.png)

*Two ways to reach the same object, only one of them handles the constructor's own exceptions properly.*

```java
class Widget {
    public Widget() {
        System.out.println("Widget created");
    }
}

// Deprecated since Java 9, avoid in new code:
Widget w1 = Widget.class.newInstance();

// The modern replacement:
Widget w2 = Widget.class.getDeclaredConstructor().newInstance();
// Output, from each line:
// Widget created
// Widget created
```

---

## 4. Passing Constructor Parameters

getDeclaredConstructor takes the parameter types as arguments, exactly like getDeclaredMethod does, and the Constructor object returned expects matching arguments, in order, when newInstance is finally called on it.

```java
import java.lang.reflect.Constructor;

class Employee {
    private final String name;
    private final double salary;

    public Employee(String name, double salary) {
        if (salary < 0) {
            throw new IllegalArgumentException("Salary cannot be negative");
        }
        this.name = name;
        this.salary = salary;
    }

    public String toString() {
        return name + ": " + salary;
    }
}

Constructor<Employee> ctor = Employee.class.getDeclaredConstructor(String.class, double.class);
Employee emp = ctor.newInstance("Asha", 75000.0);
System.out.println(emp);
// Output: Asha: 75000.0
```

![getDeclaredConstructor is looked up with the exact parameter types, the Constructor object it returns is then called with matching arguments](images/creating-objects-dynamically/1784367137102-899398157.png)

*The parameter types found during lookup and the arguments passed to newInstance have to line up exactly.*

---

## 5. What Can Go Wrong: Exceptions from newInstance

newInstance on a Constructor object can fail in several distinct, well-defined ways, mirroring Method.invoke's exceptions closely, since both ultimately run code reflectively and have to report back what happened.

| Exception | Thrown When |
|---|---|
| InstantiationException | The class is abstract, an interface, or otherwise cannot be instantiated at all |
| IllegalAccessException | The constructor is not accessible from calling code, such as a private constructor without setAccessible |
| InvocationTargetException | The constructor itself throws an exception while running, the real exception is available from getCause() |
| IllegalArgumentException | The number or type of arguments passed does not match the constructor's parameters |

![newInstance can throw InstantiationException, IllegalAccessException, InvocationTargetException, or IllegalArgumentException, each for a different reason](images/creating-objects-dynamically/1784367138812-259810522.png)

*The same four-way failure shape as Method.invoke, one level earlier in the object's life.*

```java
import java.lang.reflect.InvocationTargetException;

try {
    Employee bad = ctor.newInstance("Bad Hire", -500.0);
} catch (InvocationTargetException ex) {
    System.out.println("Constructor rejected: " + ex.getCause().getMessage());
}
// Output: Constructor rejected: Salary cannot be negative
```

---

## 6. A Real Example: A Plugin System That Instantiates Classes by Name

This is where Class.forName from Class Object, getDeclaredConstructor from this topic, and a shared Plugin interface come together into something genuinely useful: loading and running a plugin chosen entirely by its class name, read as if it came from a configuration file, with no if or switch statement anywhere checking which plugin it is.

```java
interface Plugin {
    void run();
}

class UppercasePlugin implements Plugin {
    public void run() {
        System.out.println("UPPERCASE PLUGIN RUNNING");
    }
}

class ReversePlugin implements Plugin {
    public void run() {
        System.out.println("running reverse plugin");
    }
}

public class PluginLoader {
    public static Plugin load(String className) throws Exception {
        Class<?> clazz = Class.forName(className);
        Object instance = clazz.getDeclaredConstructor().newInstance();
        return (Plugin) instance;
    }

    public static void main(String[] args) throws Exception {
        String configuredPlugin = "UppercasePlugin"; // imagine this line came from a config file
        Plugin plugin = load(configuredPlugin);
        plugin.run();
        // Output: UPPERCASE PLUGIN RUNNING
    }
}
```

![A config string naming UppercasePlugin is loaded with Class.forName, its no-argument constructor is found and called with newInstance, and the resulting object is cast to Plugin and run](images/creating-objects-dynamically/1784367140517-817728455.png)

*Adding a new plugin never touches PluginLoader, only the configured class name changes.*

> **This Is Exactly How Real Plugin and Dependency Injection Systems Work**
>
> java.util.ServiceLoader, dependency injection containers instantiating a bean from a class name in an XML file or annotation, and application plugin systems that load a class named in a config file all follow this identical shape: a string name, Class.forName or an equivalent class loader call, and getDeclaredConstructor().newInstance(). PluginLoader here is a small, honest version of the same mechanism.

---

## 7. Key Takeaways

- Reflection can construct an object when the type is only known at runtime, as a string or a Class object, which the new keyword alone cannot do.
- Constructors have their own reflective type, **Constructor<T>**, and unlike methods and fields they are never inherited, so getConstructors versus getDeclaredConstructors differs only by access level.
- **Class.newInstance()** is deprecated since Java 9 because it lets a constructor's exceptions, even checked ones, bypass compile time checking entirely.
- **getDeclaredConstructor(paramTypes).newInstance(args)** is the modern replacement, working with any constructor and wrapping the constructor's own exceptions in a proper InvocationTargetException.
- A missing constructor throws the same NoSuchMethodException a missing method would, reflection makes no special exception type just for constructors.
- Dynamic Invocation, the last topic in this module, pulls Class Object, method access, field access, and construction together into one coherent picture of how frameworks actually use reflection.
