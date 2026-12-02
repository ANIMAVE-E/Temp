# Accessing Fields

*Java › Reflection API*

Source: https://algorithmxlr8.io/languages/java/module-20-reflection-api/accessing-fields

Accessing Methods showed how to discover a class's methods and call one reflectively without knowing its name at compile time. A class's **fields** work through the exact same shape of API, just one level more direct: instead of asking an object to run a method, reflection can reach straight into an object's state and read or overwrite a field's value.  
That directness is powerful, and it is also the point where reflection most obviously cuts against normal Java rules. This topic covers the real mechanics honestly, including where the language and the runtime push back.

The running Employee class now gets a private name field, a private salary field, and a public constant, giving getFields() and getDeclaredFields() something concrete to disagree about, exactly as getMethods() and getDeclaredMethods() did with Employee's methods.

---

## 1. The Field Object

Every field a class declares has a runtime **java.lang.reflect.Field** object, obtained from that field's declaring Class. A Field object is metadata about one field: its name, its declared type, and its modifiers, reached in bulk with getFields() or getDeclaredFields(), or individually by name with getField() or getDeclaredField().

![Employee.class produces a separate Field object for name, salary, and COMPANY](images/accessing-fields/1784366960929-798483333.png)

*Each declared field gets its own Field object, just as each method gets its own Method object.*

```java
import java.lang.reflect.Field;

class Employee {
    public static final String COMPANY = "Acme Corp";
    private String name;
    private double salary;

    Employee(String name, double salary) {
        this.name = name;
        this.salary = salary;
    }

    public double getSalary() { return salary; }
}

Field f = Employee.class.getDeclaredField("salary");
System.out.println(f.getName());
System.out.println(f.getType());
// Output:
// salary
// double
```

---

## 2. getFields, Public Fields Including Inherited Ones

**getFields()** returns every **public** field a class exposes, whether declared directly on it or inherited from a superclass or interface. For Employee, that means only COMPANY, the public constant, comes back. The private name and salary fields never appear here, no matter how the class is inspected through this call.

![getFields on Employee returns only the public COMPANY constant, leaving out the private name and salary fields](images/accessing-fields/1784366963055-173317259.png)

*getFields answers what is publicly visible, private fields never included.*

```java
Field[] publicFields = Employee.class.getFields();
for (Field f : publicFields) {
    System.out.println(f.getName());
}
// Output:
// COMPANY
```

---

## 3. getDeclaredFields, Every Field Declared Here, Regardless of Access

**getDeclaredFields()** mirrors getDeclaredMethods(): it returns every field **declared directly** on this exact class, public, private, or otherwise, but nothing inherited from a superclass.  
For Employee, all three fields, name, salary, and COMPANY, come back, since all three are declared right there in the class body.

| Aspect | getFields() | getDeclaredFields() |
|---|---|---|
| Access modifiers included | Public only | Public, protected, package-private, and private |
| Inherited fields | Included | Not included |
| Employee example returns | COMPANY | name, salary, and COMPANY |

![getDeclaredFields on Employee returns name, salary, and COMPANY, every field declared in the class regardless of access](images/accessing-fields/1784366964935-894601944.png)

*getDeclaredFields sees every access level, but stays limited to this exact class.*

```java
Field[] declared = Employee.class.getDeclaredFields();
for (Field f : declared) {
    System.out.println(f.getName());
}
// Output:
// COMPANY
// name
// salary
```

---

## 4. Reading and Writing Field Values with get and set

Once a Field object is in hand, **get(target)** reads its current value off a specific object, and **set(target, value)** writes a new one, both working against the target instance you pass in. For a static field, target is simply passed as null.  
get() always returns Object, boxing a primitive field's value automatically, and set() accepts Object too, unboxing it back down to match the field's real primitive type.

![A Field object for salary can either get the current value off an Employee instance, or set it to a new value](images/accessing-fields/1784366967060-86941227.png)

*The same Field object supports both reading and writing a field's value on a specific object.*

| Call | Purpose |
|---|---|
| get(Object target) | Reads the field's current value off target, as an Object |
| set(Object target, Object value) | Writes value into the field on target |
| getDouble(Object target), setDouble(...) | Primitive-specific variants for a double field, avoiding a boxing round trip |
| getType() | Returns the field's declared type as a Class object |

```java
Employee emp = new Employee("Asha", 75000);
Field salaryField = Employee.class.getDeclaredField("salary");

double current = (double) salaryField.get(emp);
System.out.println(current);
// Output: 75000.0
```

---

## 5. setAccessible, Bypassing Private Access, Honestly

Calling get() or set() directly on a private field throws IllegalAccessException, Java's normal access rules still apply to reflective calls by default. **setAccessible(true)** tells the runtime to skip that language-level access check for this one Field object going forward.  
This is a real, working capability, and it is also a real way to break **encapsulation** deliberately: any code holding a Field object with setAccessible(true) called on it can read or overwrite a private field from entirely outside the class, ignoring every guarantee that class's author tried to make with the private keyword.

![A private field access without setAccessible throws IllegalAccessException, setAccessible bypasses that, but a named module that has not opened the package throws InaccessibleObjectException instead](images/accessing-fields/1784366968979-846467277.png)

*setAccessible removes one barrier, the module system can still enforce a second, stronger one.*

```java
Field salaryField = Employee.class.getDeclaredField("salary");
salaryField.setAccessible(true);

double current = (double) salaryField.get(emp);
salaryField.set(emp, 90000.0);
System.out.println(emp.getSalary());
// Output: 90000.0
```

| Situation | What Happens |
|---|---|
| Ordinary classpath application, no module-info.java | setAccessible works exactly as it always has |
| Named module that has not opened the package | setAccessible itself throws InaccessibleObjectException |
| Named module that opens the package, or is launched with --add-opens | setAccessible succeeds |
| A static final field holding a compile time constant | set() may run without error, yet other code that already inlined the constant sees no change |

> **The Module System Is a Real Second Barrier, Not Just Folklore**
>
> Since Java 9, a class living inside a named module can refuse reflective access entirely, even to its own private members, unless its module-info.java explicitly opens that package, or the JVM is launched with a matching --add-opens flag. Most existing applications still run on the classpath as the unnamed module, where this restriction does not bite, but it is exactly why tools like Mockito and older Spring versions occasionally needed --add-opens flags added when a project migrated onto the module system.

> **private Exists for a Reason, setAccessible Does Not Repeal It**
>
> Reaching past a private field with setAccessible should stay rare and deliberate. Reflection-based frameworks are the legitimate, common case, an object mapper populating fields during deserialization, a dependency injection framework wiring a mock into a private field for a test, an ORM setting entity fields directly without requiring public setters. Reaching for it in ordinary application logic instead of just changing the field's access modifier is usually a sign something else is being worked around.

---

## 6. A Real Example: Reading and Writing a Private Field Reflectively

Putting getDeclaredField, setAccessible, and get and set together produces a small, complete demonstration: reading and then overwriting Employee's private salary field, entirely from outside the class, without ever calling a setter that does not exist.

![A field name given as a string is looked up with getDeclaredField, made accessible, then read and written directly](images/accessing-fields/1784366971017-143292655.png)

*Three calls in sequence turn a private field into something readable and writable from outside the class.*

```java
import java.lang.reflect.Field;

public class FieldRunner {
    public static void main(String[] args) throws Exception {
        Employee emp = new Employee("Asha", 75000);

        Field salaryField = Employee.class.getDeclaredField("salary");
        salaryField.setAccessible(true);

        System.out.println("Before: " + salaryField.get(emp));
        salaryField.set(emp, 90000.0);
        System.out.println("After: " + emp.getSalary());
        // Output:
        // Before: 75000.0
        // After: 90000.0
    }
}
```

> **Field.get and set Also Throw IllegalArgumentException**
>
> Passing an object of the wrong type as the target, an object that is not actually an Employee, throws IllegalArgumentException from both get() and set(), separately from the access related exceptions setAccessible is meant to address.

---

## 7. Key Takeaways

- Every field a class declares has a runtime **Field** object, reached in bulk with getFields() or getDeclaredFields(), or individually with getField() or getDeclaredField().
- **getFields()** returns public fields only, inherited ones included, while **getDeclaredFields()** returns every field declared directly on that class, any access level, but nothing inherited.
- **Field.get(target)** and **Field.set(target, value)** read and write a field's value on a specific object, passing null as the target for a static field.
- **setAccessible(true)** bypasses the private access check for reflective calls, a genuine capability that also genuinely breaks encapsulation, so it deserves deliberate, limited use.
- Since Java 9, the module system can block setAccessible entirely with InaccessibleObjectException unless the target package is opened, a real restriction beyond the language's own access rules, and static final compile time constants can resist reflective changes even when setAccessible succeeds.
- Creating Objects Dynamically, right after this, covers the last missing piece: constructing a new instance reflectively, without ever writing new SomeClass() directly in source.
