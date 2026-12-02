# Deserialization

*Java › File Handling*

Source: https://algorithmxlr8.io/languages/java/module-16-file-handling/deserialization

Serialization turned a live Employee object into a byte stream. **Deserialization** is the reverse step, reading that byte stream back and rebuilding an equivalent object, with its fields restored to the values that were saved.  
This topic covers reading objects with ObjectInputStream, why the result has to be cast, how serialVersionUID and transient fields behave on the way back, and a real, important security warning about deserializing data from a source you do not control.

---

## 1. Deserialization as the Reverse of Serialization

Where ObjectOutputStream walks an object and writes its fields out as bytes, **ObjectInputStream** reads those bytes back and constructs a brand new object with those same field values. The class being deserialized must be on the classpath and match what the byte stream recorded, the JVM cannot rebuild an object from a class definition it cannot find.

![ObjectInputStream reads a byte stream and rebuilds a new Employee object with the saved field values](images/deserialization/1784305038360-880012109.png)

*This is the exact reverse of the diagram from the Serialization topic, bytes flowing back into a live object.*

---

## 2. Reading an Object with ObjectInputStream

**ObjectInputStream** wraps another InputStream, typically a FileInputStream, and its key method is **readObject()**. Calling it reads one object's worth of bytes and reconstructs the object they represent.

```java
import java.io.FileInputStream;
import java.io.ObjectInputStream;
import java.io.IOException;

public class DeserializeEmployee {
    public static void main(String[] args) throws IOException, ClassNotFoundException {
        try (ObjectInputStream in = new ObjectInputStream(new FileInputStream("employee.ser"))) {
            Employee emp = (Employee) in.readObject();
            System.out.println(emp);
        }
    }
}
```

> **readObject declares two checked exceptions**
>
> Alongside the familiar IOException, readObject() also declares ClassNotFoundException, thrown when the byte stream names a class that cannot be found on the current classpath. Both must be caught or declared, exactly like the checked exceptions seen throughout this module.

---

## 3. Casting the Result

readObject() is declared to return a plain **Object**, since ObjectInputStream has no way to know in advance what type of object is stored in any given stream. Getting back an Employee, or any other specific type, requires an explicit cast.

If the byte stream actually holds a different type than the one cast to, the mismatch is only caught at runtime, as a **ClassCastException**, not at compile time. The compiler trusts the cast, it has no way to verify it against the file's actual contents.

![readObject always returns Object, an explicit cast is required, and a wrong cast fails only at runtime](images/deserialization/1784305040135-308474832.png)

*This is the same casting risk that applies anywhere a generic Object is narrowed to a specific type.*

---

## 4. serialVersionUID Is Checked Again on the Way Back

The serialVersionUID discussed in the Serialization topic is not just written for reference, it is actively **checked** during deserialization. ObjectInputStream compares the UID stored in the byte stream against the UID of the class currently loaded in the JVM.

If those two values do not match, readObject() throws **InvalidClassException** instead of returning an object, this is precisely the failure mode an explicit, stable serialVersionUID protects against.

![A matching serialVersionUID lets deserialization proceed, a mismatch throws InvalidClassException](images/deserialization/1784305041615-201562954.png)

*This check is why the previous topic stressed always declaring serialVersionUID explicitly rather than leaving it implicit.*

---

## 5. transient Fields on the Way Back

Fields marked transient were never written to the byte stream in the first place, so there is nothing for ObjectInputStream to restore them from. They come back set to their type's default value, null for object references like sessionToken, zero for numeric primitives, false for boolean.

![A transient field has no data in the byte stream, so it comes back as null, or another default value, after deserialization](images/deserialization/1784305043097-34499819.png)

*The restored object is not a perfect clone, transient fields are the one deliberate exception.*

> **Design around missing transient data**
>
> Any code that relies on a transient field after deserialization needs a plan for its default value, whether that means recomputing it, requiring the caller to set it again, or simply accepting that it starts out empty.

---

## 6. The Security Risk of Deserializing Untrusted Data

Deserializing untrusted data is a genuine, well documented vulnerability class in Java, not a theoretical concern. readObject() does not just copy field values, classes are free to define their own custom readObject method that runs automatically during reconstruction, and that method can contain arbitrary logic.

If an attacker controls the bytes handed to readObject(), they can sometimes chain together classes already present on the classpath, commonly called a **gadget chain**, to trigger unintended method calls the moment deserialization happens, before any application level validation ever runs. This class of bug has led to real, serious remote code execution vulnerabilities in production Java systems.

![readObject on data your own application wrote is safe, readObject on data from an untrusted external source carries real risk](images/deserialization/1784305044349-41064166.png)

*The danger comes specifically from calling readObject on bytes that originated outside your own trust boundary, a network request or an uploaded file.*

> **Never deserialize data you do not trust**
>
> As a firm rule, never call readObject() on bytes received from an external, untrusted source, a network client, an uploaded file, or user supplied input, without protection. For cross system communication, a text format like JSON that carries no executable behavior is generally the safer choice, and Java's ObjectInputFilter, added in Java 9, lets an application explicitly allowlist which classes readObject is permitted to construct.

---

## 7. A Complete Round Trip Example

Bringing serialization and deserialization together, this program saves an Employee, then immediately reads it back, printing both the original and the restored object so the effect of transient can be seen directly.

```java
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.io.IOException;

public class RoundTripDemo {
    public static void main(String[] args) throws IOException, ClassNotFoundException {
        Employee original = new Employee("Asha Rao", 1042, "temp-session-abc");

        try (ObjectOutputStream out = new ObjectOutputStream(new FileOutputStream("employee.ser"))) {
            out.writeObject(original);
        }

        Employee restored;
        try (ObjectInputStream in = new ObjectInputStream(new FileInputStream("employee.ser"))) {
            restored = (Employee) in.readObject();
        }

        System.out.println("Original: " + original);
        System.out.println("Restored: " + restored);
        System.out.println("Same object reference: " + (original == restored));
    }
}
```

![writeObject converts the object to bytes, readObject converts those same bytes back into a new, equivalent object](images/deserialization/1784305045827-812307454.png)

*The restored Employee has the same name and id, but a different sessionToken and a different object identity from the original.*

| Aspect | Original Object | Restored Object |
|---|---|---|
| name field | Asha Rao | Asha Rao, restored from the byte stream |
| id field | 1042 | 1042, restored from the byte stream |
| sessionToken field, transient | temp-session-abc | null, transient fields are never written |
| Object identity, == | the original instance | a completely new instance, == is false |

---

## 8. Key Takeaways

- **ObjectInputStream.readObject()** reads a byte stream back into a new object, reversing what ObjectOutputStream.writeObject() did.
- readObject() returns a plain **Object**, an explicit cast is required, and a mismatched cast fails only at runtime with a ClassCastException.
- readObject() declares both IOException and **ClassNotFoundException**, thrown when the stream's recorded class cannot be found on the classpath.
- **serialVersionUID** is actively checked during deserialization, a mismatch throws InvalidClassException rather than returning an object.
- transient fields come back as their default value, null, zero, or false, since no data for them was ever written to the stream.
- Deserializing data from an **untrusted source** is a real, well known security risk, never call readObject on bytes your own application did not produce without a safeguard like ObjectInputFilter or a safer text based format.
