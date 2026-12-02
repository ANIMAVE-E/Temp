# Serialization

*Java › File Handling*

Source: https://algorithmxlr8.io/languages/java/module-16-file-handling/serialization

Every topic so far in this module has written data that already existed as text or bytes, a String, a line, a chunk of a file. **Serialization** is a different kind of writing, it converts a live, in memory Java object, with all its field values, into a byte stream that can be saved to a file or sent across a network.  
This topic covers the Serializable marker interface, writing objects with ObjectOutputStream, why serialVersionUID exists, and what happens to fields marked transient. Deserialization, the reverse process that reconstructs the object again, is covered in the next topic.

---

## 1. What Serialization Actually Does

An object in memory is really just a set of field values sitting at some address, tied together by the class that defines their layout. **Serialization** walks that object, reads every field's current value, and writes it all out as a flat, ordered sequence of bytes, a format the JVM can later read back and rebuild the exact same object from.

This matters anywhere an object needs to outlive the current program run, saving game state to disk, caching a computed result, or sending a Java object across a network to another JVM. Without serialization, only primitives and manually formatted text could cross that boundary.

![An object in memory is converted by ObjectOutputStream into a flat byte stream that can be saved or transmitted](images/serialization/1784304941411-958591553.png)

*The byte stream captures the object field by field, enough information to rebuild an equivalent object later.*

---

## 2. The Serializable Marker Interface

For a class to be serialized, it must implement **java.io.Serializable**. Unlike an interface such as Comparable, which requires implementing a real method, compareTo, Serializable declares **no methods at all**. It is what Java calls a **marker interface**, an interface whose entire purpose is to tag a class, not to require any behavior from it.

Implementing Serializable is purely a signal to the JVM: this class agrees to be turned into bytes and back. Java's serialization machinery checks that signal with an instanceof test before it will attempt to write an object at all.

![Comparable requires implementing a real method, Serializable requires nothing, it exists only to be checked with instanceof](images/serialization/1784304943534-291232515.png)

*A marker interface carries meaning through its presence alone, not through any method it forces a class to write.*

```java
import java.io.Serializable;

public class Employee implements Serializable {
    private static final long serialVersionUID = 1L;

    private String name;
    private int id;
    private transient String sessionToken;

    public Employee(String name, int id, String sessionToken) {
        this.name = name;
        this.id = id;
        this.sessionToken = sessionToken;
    }

    @Override
    public String toString() {
        return "Employee{name=" + name + ", id=" + id + ", sessionToken=" + sessionToken + "}";
    }
}
```

> **Serializable is a promise, not a mechanism**
>
> Adding "implements Serializable" does not write any code of its own, the actual byte conversion logic lives inside ObjectOutputStream and uses reflection to inspect the class. The interface only grants permission for that machinery to run.

---

## 3. Writing an Object with ObjectOutputStream

**ObjectOutputStream** is the class that performs the actual serialization, its key method is **writeObject(Object)**, which takes any Serializable object and writes its full byte representation. It wraps another OutputStream, typically a FileOutputStream, the same wrapping pattern seen throughout this module with BufferedWriter and BufferedReader.

```java
import java.io.FileOutputStream;
import java.io.ObjectOutputStream;
import java.io.IOException;

public class SerializeEmployee {
    public static void main(String[] args) throws IOException {
        Employee emp = new Employee("Asha Rao", 1042, "temp-session-abc");

        try (ObjectOutputStream out = new ObjectOutputStream(new FileOutputStream("employee.ser"))) {
            out.writeObject(emp);
        }

        System.out.println("Employee object saved to employee.ser");
    }
}
```

> **try-with-resources still applies**
>
> ObjectOutputStream is just another AutoCloseable stream, so the same try-with-resources pattern from Writing Files and BufferedWriter keeps it safe here too, guaranteeing the stream is flushed and closed even if writeObject throws.

---

## 4. Objects Referencing Other Objects

Real objects rarely stand alone, an Employee might hold a reference to a Department, which might hold a reference to a Company. When ObjectOutputStream serializes an object, it follows every reference reachable from it and serializes that whole connected graph, not just the top level fields.

Every class reached this way must also implement Serializable. If any referenced object's class does not, ObjectOutputStream throws a **NotSerializableException** at the moment writeObject is called, naming the exact class that failed the check.

![Serializing an Employee also serializes any Department it references, unless that field is transient or the referenced class is not Serializable](images/serialization/1784304945156-31722870.png)

*A single non Serializable field anywhere in the reachable object graph is enough to make the whole write fail.*

---

## 5. serialVersionUID and Version Compatibility

Every Serializable class carries a **serialVersionUID**, a long value used to confirm that a class loaded during deserialization is compatible with the class that originally wrote the bytes. If the loaded class's UID does not match the UID stored in the byte stream, deserialization fails with an **InvalidClassException**.

When a class does not declare serialVersionUID explicitly, the JVM computes one automatically from details like the class name, its fields, and its methods. That computed value can come out differently across compiler versions or JVM vendors, which means bytes written by one environment can become unreadable in another, even though nothing about the class's actual meaning changed.

![An explicit serialVersionUID stays stable across recompiles, an implicit one can drift and break compatibility with previously saved bytes](images/serialization/1784304946898-740980267.png)

*Declaring the field explicitly turns an unpredictable, environment dependent value into one fully under the developer's control.*

```java
private static final long serialVersionUID = 1L;
```

> **Always declare serialVersionUID explicitly**
>
> Most IDEs and linters warn about a missing serialVersionUID for exactly this reason. Declaring it explicitly, even as a simple 1L, removes an entire class of version mismatch bugs and lets a class evolve safely as long as the developer bumps the value deliberately when the format truly changes.

---

## 6. transient Fields

Not every field belongs in a serialized byte stream. Marking a field **transient** tells ObjectOutputStream to skip it entirely, it is never written, and when the object is later reconstructed, that field comes back as its type's default value, null for objects, zero for numeric types, false for boolean.

transient is used for two main reasons: **sensitive data** that should never be persisted or transmitted, like a password or session token, and fields whose type simply **cannot** be serialized, like an open Thread or Socket, which represent live system resources rather than plain data.

![Regular fields are written as part of the byte stream, a transient field is skipped and comes back as its default value](images/serialization/1784304948474-804441389.png)

*The sessionToken field never leaves the machine that created the object, exactly the point of marking it transient.*

| Field Kind | Included When Serialized |
|---|---|
| Regular instance field of a Serializable or primitive type | Yes, its value is written and later restored |
| transient instance field | No, skipped, restored to its default value on read back |
| static field | No, it belongs to the class itself, not to any one instance |
| Instance field whose type is not Serializable and not transient | Causes NotSerializableException when writeObject runs |

---

## 7. A Complete Example

A slightly larger example, serializing a list of Employee objects at once. ObjectOutputStream can write any Serializable object, and a standard ArrayList is itself Serializable, so a whole collection serializes with a single writeObject call.

```java
import java.io.FileOutputStream;
import java.io.ObjectOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

public class SerializeTeam {
    public static void main(String[] args) throws IOException {
        List<Employee> team = new ArrayList<>();
        team.add(new Employee("Asha Rao", 1042, "temp-session-abc"));
        team.add(new Employee("Ben Cole", 1043, "temp-session-xyz"));

        try (ObjectOutputStream out = new ObjectOutputStream(new FileOutputStream("team.ser"))) {
            out.writeObject(team);
        }

        System.out.println("Saved " + team.size() + " employees to team.ser");
    }
}
```

---

## 8. Key Takeaways

- **Serialization** converts a live Java object's field values into a byte stream that can be saved or transmitted, using **ObjectOutputStream.writeObject()**.
- **Serializable** is a marker interface, it declares no methods, its only purpose is to signal permission for the JVM's serialization machinery to run.
- Serializing an object also serializes every object it references, every class in that reachable graph must itself be Serializable or the write fails with NotSerializableException.
- **serialVersionUID** should always be declared explicitly, an implicit, JVM computed value can change across environments and break compatibility with previously saved bytes.
- Fields marked **transient** are skipped entirely during serialization and come back as default values, used for sensitive data or fields that cannot be serialized at all.
- static fields are never serialized, they belong to the class as a whole, not to any individual object instance.
