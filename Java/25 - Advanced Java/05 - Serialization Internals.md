# Serialization Internals

*Java › Advanced Java*

Source: https://algorithmxlr8.io/languages/java/module-25-advanced-java/serialization-internals

Serialization and Deserialization, in Module 16, covered the Serializable marker interface, ObjectOutputStream and ObjectInputStream, transient fields, and a real security warning about deserializing untrusted data. This topic goes a level deeper into the mechanics behind that surface, without repeating what those two topics already covered in full.  
Here: how an omitted serialVersionUID is actually computed, custom serialization with writeObject and readObject, the Externalizable interface as a full control alternative, and an honest, practical note on why many modern systems avoid Java's built in serialization altogether.

---

## 1. Recap: Where Serialization and Deserialization Left Off

Module 16 established the essentials: implementing Serializable marks a class eligible for serialization, ObjectOutputStream.writeObject writes an object's fields as bytes, ObjectInputStream.readObject reconstructs it, serialVersionUID guards against loading incompatible byte streams, and transient fields are skipped entirely. It also warned, correctly, that deserializing data from an untrusted source is a genuine security risk.

Every one of those mechanisms has more going on underneath than a surface level view shows. This topic picks up exactly there, with the details that matter once serialization is used in anything beyond a simple, controlled example.

---

## 2. How an Omitted serialVersionUID Is Actually Computed

Module 16 already recommended always declaring serialVersionUID explicitly. The reason is worth understanding precisely: when a Serializable class does not declare one, the JVM computes an implicit value deterministically from the class's structure, its name, its modifiers, the names and descriptors of its implemented interfaces, and the names, modifiers, and signatures of its fields and methods, all fed through a **SHA-1 hash**, with the first eight bytes of that hash reinterpreted as the long serialVersionUID.

![The class name, its fields, its methods, and its interfaces are all fed into a SHA-1 hash, and the first eight bytes of that hash become the implicit serialVersionUID](images/serialization-internals/1784373565309-147740415.png)

*This computation is fully deterministic given the exact same class structure, but that is precisely what makes it fragile in practice.*

```java
// No serialVersionUID declared:
public class Employee implements Serializable {
    private String name;
    private double salary;
    // implicit serialVersionUID computed from this exact structure
}
```

That determinism only holds as long as the exact structure feeding the hash never changes. Add a method, remove one, reorder a field, or even just change a method's visibility, and the computed hash comes out completely differently, producing a different implicit serialVersionUID for what is, from a data perspective, still basically the same class.

![Adding or reordering a method changes the structure the hash is computed from, which changes the implicit serialVersionUID, which makes bytes written by the previous version of the class fail to deserialize with InvalidClassException](images/serialization-internals/1784373567344-728079003.png)

*None of these changes touched a single field, yet the previously serialized bytes stop being readable purely because of how the implicit UID is derived.*

| Approach | Behavior across an innocuous code change |
|---|---|
| No serialVersionUID declared | Recomputed from class structure, can change from harmless edits like adding a method |
| Explicit private static final long serialVersionUID | Stays exactly as declared, only changes when a developer deliberately changes it |

> **This is precisely why Module 16 said always declare it explicitly**
>
> An explicit serialVersionUID removes the structural hash from the equation entirely, compatibility across versions becomes a deliberate decision a developer makes, not an accidental side effect of a completely unrelated code change like adding a helper method.

---

## 3. Custom Serialization with writeObject and readObject

Deserialization, in Module 16, already mentioned in passing that a class can define its own readObject method that runs custom logic during reconstruction. The full picture: a Serializable class can define **private** writeObject(ObjectOutputStream) and readObject(ObjectInputStream) methods, and if present, ObjectOutputStream and ObjectInputStream call them instead of performing the default field by field behavior.

![When writeObject is called on an object, it checks whether that class defines its own private writeObject method, running that custom logic if present, or falling back to the default field by field write otherwise](images/serialization-internals/1784373569010-65092153.png)

*These hooks are found and invoked automatically through a naming and signature convention, there is no interface method being overridden here in the usual sense.*

```java
public class Account implements Serializable {
    private static final long serialVersionUID = 1L;

    private String id;
    private transient String cachedDisplayName;

    private void writeObject(ObjectOutputStream out) throws IOException {
        out.defaultWriteObject();       // writes id normally
        out.writeUTF(id.toUpperCase()); // extra derived data written manually
    }

    private void readObject(ObjectInputStream in) throws IOException, ClassNotFoundException {
        in.defaultReadObject();               // restores id normally
        String upper = in.readUTF();          // read the extra data back
        this.cachedDisplayName = upper;        // rebuild transient state manually
    }
}
```

> **defaultWriteObject and defaultReadObject are still available inside the hooks**
>
> A custom writeObject is not required to replace the default behavior entirely, calling out.defaultWriteObject() first performs the normal field by field write, and any additional out.write calls afterward simply append extra data to the same stream, which readObject then reads back in the same order.

---

## 4. Externalizable: Full, Explicit Control

Serializable, even with custom writeObject and readObject hooks, still relies on the default mechanism as a foundation to opt into or override. The **Externalizable** interface takes a different approach entirely: implementing it means providing writeExternal and readExternal methods that have **total responsibility** for every byte written and read, with no default field by field behavior involved at all.

![Externalizable requires writeExternal and readExternal to handle every byte with full control, while Serializable relies on either the default mechanism or writeObject and readObject hooks layered on top of it](images/serialization-internals/1784373570831-13850410.png)

*Externalizable is a genuinely different contract, not an extension of Serializable, even though a class typically implements both since Externalizable extends Serializable.*

```java
public class Account implements Externalizable {
    private String id;
    private double balance;

    // Externalizable requires a public no-arg constructor
    public Account() { }

    public Account(String id, double balance) {
        this.id = id;
        this.balance = balance;
    }

    @Override
    public void writeExternal(ObjectOutput out) throws IOException {
        out.writeUTF(id);
        out.writeDouble(balance);
    }

    @Override
    public void readExternal(ObjectInput in) throws IOException {
        this.id = in.readUTF();
        this.balance = in.readDouble();
    }
}
```

> **Externalizable requires a public no-arg constructor**
>
> Because readExternal reconstructs an already existing object rather than the JVM assembling one field by field, deserialization first has to create an empty instance to call readExternal on, which is exactly why Externalizable classes must expose a public, no argument constructor, something Serializable never requires.

---

## 5. transient Fields, Briefly Recapped

Module 16 covered transient in full, a field marked transient is skipped entirely during the default serialization write, and comes back at its type's default value during deserialization. That default behavior is exactly what a custom writeObject, readObject, or a full Externalizable implementation can override, as shown in the Account examples above, where a transient or otherwise unwritten field was reconstructed manually instead of just left at its default.

![A transient field is skipped during the default writeObject behavior and returns as its type default value afterward, unless custom serialization logic explicitly restores it another way](images/serialization-internals/1784373572546-908777473.png)

*This is the exact mechanism the custom writeObject and readObject example above relied on to rebuild cachedDisplayName manually.*

---

## 6. Why Many Modern Systems Avoid Java Serialization Entirely

Deserialization already warned, correctly, that deserializing untrusted bytes is a real, well documented security risk, since a custom readObject method runs arbitrary logic the moment deserialization happens, and attacker controlled bytes can sometimes chain together classes already on the classpath into a **gadget chain** that triggers unintended behavior before any application level validation runs.

![Java native serialization carries a real gadget chain risk whenever readObject processes untrusted bytes, while a plain JSON payload parsed by a library like Jackson or Gson has no equivalent path to arbitrary code execution](images/serialization-internals/1784373574167-594464236.png)

*This is a large part of why many modern services exchange JSON instead of Java native serialized objects, even between two systems that are both written in Java.*

For this reason, a great deal of modern Java software, especially anything communicating over a network or with an external client, has moved to **JSON**, using libraries like Jackson or Gson, instead of Java's built in serialization. JSON is plain, structured text with no equivalent to a custom readObject method running arbitrary code during parsing, which removes the entire class of vulnerability Module 16 warned about.

| Aspect | Java native serialization | JSON, Jackson or Gson |
|---|---|---|
| Format | Java specific binary byte stream | Plain text, language and platform neutral |
| Risk from untrusted input | Gadget chain, arbitrary code execution possible | Data only, no equivalent code execution path |
| Interoperability | Java to Java only, in practice | Consumable by virtually any language or platform |

> **This is not a blanket rule against Java serialization**
>
> Java native serialization still shows up for narrower, controlled uses, like passing objects between JVMs in the same trusted cluster, or in some remote method invocation setups. The concern is specifically about deserializing data whose origin cannot be fully trusted, which is exactly the scenario most external facing services actually face.

---

## 7. Key Takeaways

- An omitted serialVersionUID is computed as a **SHA-1 hash** of the class's name, fields, methods, and interfaces, which can change from an unrelated edit like adding a method, exactly why declaring it explicitly matters.
- A class can define private **writeObject** and **readObject** methods that either extend or fully replace the default field by field serialization behavior.
- **Externalizable** hands total control to writeExternal and readExternal, with no default behavior involved, and requires a public no-argument constructor to support reconstruction.
- **transient** fields are skipped by the default mechanism and return at their default value, unless custom serialization logic explicitly restores them another way.
- Deserializing untrusted bytes carries a genuine, documented security risk through gadget chains, which is why many modern systems favor **JSON** over Java's built in serialization for anything crossing a trust boundary.
- These internals build directly on Module 16's Serialization and Deserialization topics, the mechanisms are the same ones introduced there, examined here in the depth that real production usage eventually requires.
