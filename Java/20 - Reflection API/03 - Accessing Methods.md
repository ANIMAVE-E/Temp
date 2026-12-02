# Accessing Methods

*Java › Reflection API*

Source: https://algorithmxlr8.io/languages/java/module-20-reflection-api/accessing-methods

Inspecting Classes covered a type's name, hierarchy, and interfaces, all facts about the type as a whole. This topic goes one level more specific and asks a Class object about its individual **methods**.  
Every method a class declares, public or private, inherited or not, is represented at runtime by its own **java.lang.reflect.Method** object, and that object can do something Inspecting Classes never needed: actually run the method it represents, on a real object, chosen entirely at runtime.

The running example is an **Employee** class with a public getter, a public method that changes its state, and a private helper method, giving each distinction in this topic something concrete to point at.

---

## 1. The Method Object

Every method a class declares gets its own **Method** object at runtime, obtained from that class's Class object. A Method object is metadata about one method: its name, its parameter types, its return type, and its access modifiers, not the method's actual bytecode.  
Method objects are reached in bulk with getMethods() or getDeclaredMethods(), or individually by name with getMethod() or getDeclaredMethod(), covered next.

![Employee.class produces a separate Method object for getSalary, raiseSalary, and logChange](images/accessing-methods/1784366822085-284640374.png)

*Each declared method gets its own Method object, holding metadata about that one method.*

| Call on a Method Object | Returns |
|---|---|
| getName() | The method's name as a string, such as raiseSalary |
| getReturnType() | The method's return type as a Class object, such as void.class |
| getParameterTypes() | An array of Class objects, one per parameter |
| getModifiers() | An int encoding access and other modifiers, readable with Modifier.toString |

```java
import java.lang.reflect.Method;
import java.lang.reflect.Modifier;

class Employee {
    private double salary;
    Employee(double salary) { this.salary = salary; }

    public double getSalary() { return salary; }
    public void raiseSalary(double percent) {
        salary += salary * percent / 100;
    }
    private void logChange(String note) {
        System.out.println("Change logged: " + note);
    }
}

Method m = Employee.class.getMethod("raiseSalary", double.class);
System.out.println(m.getName());
System.out.println(m.getReturnType());
System.out.println(Modifier.toString(m.getModifiers()));
// Output:
// raiseSalary
// void
// public
```

---

## 2. getMethods, Public Methods Including Inherited Ones

**getMethods()** returns every **public** method a class exposes, whether declared directly on that class or inherited from a superclass or interface. Employee's own public methods come back, and so do public methods it inherits from Object, such as toString and equals.  
Private methods never appear here, regardless of where they are declared, since getMethods only reports what is publicly accessible.

![getMethods on Employee returns getSalary, raiseSalary, and inherited public methods like toString, but leaves out the private logChange](images/accessing-methods/1784366823828-842354487.png)

*getMethods answers what can be called publicly, inherited methods included, private methods excluded.*

```java
import java.lang.reflect.Method;

Method[] methods = Employee.class.getMethods();
System.out.println(methods.length);
// Output: a number well over 2, since it includes inherited
// public methods from Object such as toString, equals, hashCode
```

---

## 3. getDeclaredMethods, Everything Declared Here, and Only Here

**getDeclaredMethods()** flips both boundaries: it returns every method **declared directly** on this exact class, regardless of access modifier, public, protected, package-private, or private, but it leaves out anything inherited from a superclass.  
For Employee, that means getSalary, raiseSalary, and the private logChange all appear, while Object's toString and equals do not, since Employee did not declare them.

| Aspect | getMethods() | getDeclaredMethods() |
|---|---|---|
| Access modifiers included | Public only | Public, protected, package-private, and private |
| Inherited methods | Included | Not included |
| Scope | Everything callable publicly on this type | Everything declared directly in this one class body |

![getDeclaredMethods on Employee returns getSalary, raiseSalary, and the private logChange, with nothing inherited from Object](images/accessing-methods/1784366825383-264393909.png)

*getDeclaredMethods sees every access level, but only within this exact class.*

```java
import java.lang.reflect.Method;

Method[] declared = Employee.class.getDeclaredMethods();
for (Method m : declared) {
    System.out.println(m.getName());
}
// Output:
// getSalary
// raiseSalary
// logChange
```

> **Seeing a Private Method Is Not the Same as Calling It**
>
> getDeclaredMethods() will happily hand back the Method object for a private method like logChange, but invoking it directly still throws IllegalAccessException, private really does mean private by default. Accessing Fields, right after this topic, covers setAccessible(true), the actual way past that restriction, along with the real caveats that come with using it.

---

## 4. Finding One Specific Method by Name and Parameters

Most real code does not want every method at once, it wants one specific method by name. **getMethod(name, parameterTypes)** and **getDeclaredMethod(name, parameterTypes)** both do that, mirroring the same public-only versus declared-here distinction as their plural counterparts.  
Both require the exact parameter types as extra arguments, since Java allows overloading, and both throw a checked **NoSuchMethodException** when no method matches that exact name and parameter list.

![Looking up a method by name and parameter types through getMethod finds only public methods, while getDeclaredMethod finds any access level declared on this class](images/accessing-methods/1784366826910-298914772.png)

*Same idea as getMethods versus getDeclaredMethods, narrowed down to one named method.*

```java
import java.lang.reflect.Method;

try {
    Method hidden = Employee.class.getMethod("logChange", String.class);
} catch (NoSuchMethodException ex) {
    System.out.println("Not found publicly: " + ex.getMessage());
}
// Output: Not found publicly, logChange is private

Method found = Employee.class.getDeclaredMethod("logChange", String.class);
System.out.println(found.getName());
// Output: logChange
```

> **Parameter Types Must Match Primitives Exactly**
>
> raiseSalary takes a primitive double, so the lookup must be written as getMethod("raiseSalary", double.class), not Double.class. Passing the wrapper type instead of the primitive type is a common source of a NoSuchMethodException that looks, at first glance, like the method should obviously exist.

---

## 5. Method.invoke, Calling a Method Reflectively

Once a Method object is in hand, **invoke(target, args...)** actually runs it: target is the object the method should run on, and args are the arguments to pass, in order. For a static method, target is simply passed as null.  
invoke returns the method's result as a plain Object, boxed if the real return type was primitive, and it can fail in three distinct, well-defined ways.

| Exception | Thrown When |
|---|---|
| IllegalAccessException | The method is not accessible from calling code, such as a private method without setAccessible |
| InvocationTargetException | The method itself throws an exception while running, the real exception is available from getCause() |
| IllegalArgumentException | The number or type of arguments passed does not match what the method expects |

![Calling invoke on the raiseSalary Method either runs it successfully or, if raiseSalary itself throws, wraps that as an InvocationTargetException](images/accessing-methods/1784366828497-363452234.png)

*invoke either returns a real result or wraps whatever the method itself threw.*

```java
import java.lang.reflect.Method;
import java.lang.reflect.InvocationTargetException;

Employee emp = new Employee(75000);
Method raise = Employee.class.getMethod("raiseSalary", double.class);

try {
    raise.invoke(emp, 10.0);
} catch (InvocationTargetException ex) {
    System.out.println("The method itself threw: " + ex.getCause());
} catch (IllegalAccessException ex) {
    System.out.println("Not accessible: " + ex.getMessage());
}
```

> **Unwrap InvocationTargetException, Do Not Just Log It**
>
> If the reflectively invoked method throws, say a raiseSalary given a negative percent throws IllegalArgumentException internally, invoke does not let that exception through directly. It arrives wrapped in InvocationTargetException, and the real, original exception is only reachable through getCause(). Logging the wrapper alone tends to hide the actual bug.

---

## 6. A Real Example: A Reflective Method Runner

Putting getMethod and invoke together produces something genuinely useful: code that calls a method chosen by name, at runtime, on an object whose exact type it does not need to know about at compile time.

![A method name given as a string is looked up with getMethod, then invoked on a real Employee instance, producing a printed result](images/accessing-methods/1784366830011-118075617.png)

*The method to call is decided by a string, not by source code written in advance.*

```java
import java.lang.reflect.Method;

public class MethodRunner {
    public static void main(String[] args) throws Exception {
        Employee emp = new Employee(75000);
        Class<?> clazz = emp.getClass();

        Method getSalary = clazz.getMethod("getSalary");
        System.out.println("Before: " + getSalary.invoke(emp));

        Method raiseSalary = clazz.getMethod("raiseSalary", double.class);
        raiseSalary.invoke(emp, 10.0);

        System.out.println("After: " + getSalary.invoke(emp));
        // Output:
        // Before: 75000.0
        // After: 82500.0
    }
}
```

> **getMethods and getDeclaredMethods Build a Fresh Array Every Call**
>
> Both calls return a new defensive copy of the array each time they run, they are not free to call repeatedly in a hot loop. Code that reflects heavily typically looks a Method up once, by name, and reuses that same Method object afterward rather than re-scanning the class on every call.

---

## 7. Key Takeaways

- Every method a class declares has a runtime **Method** object, describing its name, parameter types, return type, and modifiers.
- **getMethods()** returns every public method, inherited ones included, while **getDeclaredMethods()** returns every method declared directly on that class, any access level, but nothing inherited.
- **getMethod** and **getDeclaredMethod** narrow that same distinction down to one named method, matched by its exact parameter types, and throw NoSuchMethodException when nothing matches.
- **Method.invoke(target, args)** actually runs the method, passing null as the target for a static method, and can throw IllegalAccessException, InvocationTargetException, or IllegalArgumentException.
- InvocationTargetException wraps whatever the invoked method itself threw, the real cause is reachable through getCause(), not the wrapper itself.
- Accessing Fields, right after this, covers setAccessible(true), the real way to invoke a private method or read a private field reflectively, along with its genuine caveats.
