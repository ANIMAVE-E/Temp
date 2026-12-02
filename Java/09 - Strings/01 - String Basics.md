# String Basics

*Java › Strings*

Source: https://algorithmxlr8.io/languages/java/module-9-strings/string-basics

Every Java program is built out of text, names, messages, file paths, user input, and text is almost always represented with **String**.  
Before touching a single String method, it matters to understand what a String actually is under the hood: a full class, not a primitive, created in one of two different ways, backed by a memory saving trick called the string pool, and permanently locked against being subclassed.

---

## 1. String Is a Class, Not a Primitive

Java has exactly eight **primitive types**: byte, short, int, long, float, double, char, and boolean. String is not one of them. String is a full class, **java.lang.String**, which means a String variable is a **reference type**: it holds a reference to a String object living on the heap, not the characters themselves sitting directly in the variable.  
Because String is a class, it comes with dozens of built in methods you can call, length(), charAt(), substring(), and many more covered in the next topic. A primitive like int has no methods at all, it is just a raw value.

Internally a String is built around a sequence of characters (historically stored as a char array, and since Java 9 packed more compactly as a byte array with an internal encoding flag), plus all the logic needed to search, slice, and transform that sequence safely.

![A primitive int stores its value directly on the stack, a String variable stores a reference to a separate object on the heap](images/string-basics/1784223198564-792544471.png)

*A String variable is a reference, the eight primitive types never are.*

```java
int x = 5;
// x.something();     // compile error, primitives have no methods

String s = "hi";
int len = s.length(); // valid, String is a class with real methods
System.out.println(len); // 2
```

| Aspect | int (primitive) | String (class) |
|---|---|---|
| Category | One of the eight primitive types | A reference type, java.lang.String |
| Stored as | The raw value itself | A reference to an object on the heap |
| Has methods | No | Yes, length(), charAt(), substring(), and more |
| Default value (as a field) | 0 | null |

> **A String variable can be null, an int variable never can**
>
> Because String is a reference type, an uninitialized String field defaults to null, and calling any method on a null String throws a NullPointerException. An uninitialized int field defaults to 0 and can never be null. This single difference explains a large share of early NullPointerException bugs.

---

## 2. Creating Strings: Literal vs new String()

There are two ways to create a String. The first, and by far the most common, is a **string literal**: writing text directly inside double quotes, like String name = "Riya";. The compiler checks the string pool first, and reuses an existing object whenever the exact same content is already there instead of building a new one.

The second way is the **new String(...)** constructor, like String name = new String("Riya");. This deliberately forces the creation of a brand new object on the heap, skipping the pool's reuse step entirely, even when an identical literal already exists in the pool. There are overloads that build a String from a char array or from raw bytes and a character set, useful when text is coming from somewhere other than source code, but constructing a String from another String literal like this is rarely needed in real code.

![A literal is checked against the pool and may reuse an existing object, new String() always creates a fresh heap object](images/string-basics/1784223201799-339340977.png)

*new String() intentionally opts out of pool reuse, even for identical text.*

```java
String a = "Java";              // checks the pool, reuses if present
String b = new String("Java");  // always a brand new object, pool is skipped

System.out.println(a);          // Java
System.out.println(b);          // Java
System.out.println(a.length()); // 4, both behave identically for content and methods
```

> **Both strings hold the same text, but they are not the same object**
>
> a and b above contain identical characters, but a reuses the pooled object while b is a separate one built specifically for that statement. Content equality and object identity are two different questions, covered in full depth in the next topic, String Comparison.

---

## 3. The String Pool

The **string pool** (also called the string constant pool) is a special reserved region of memory where the JVM keeps string literals for reuse. Before Java 7 it lived in a separate memory area called PermGen, since Java 7 it lives inside the regular heap, which lets it participate in normal garbage collection.

Whenever the compiler processes a string literal, it first checks whether an identical piece of text already exists in the pool. If it does, the new variable is simply pointed at that existing object. If it does not, the literal is added to the pool for the first time. This matters because literal text repeats constantly across a real program, log messages, map keys, configuration names, and reusing one object instead of allocating a fresh one for every occurrence saves real memory.

![Two separate variables created from the identical literal both end up pointing at the one pooled object](images/string-basics/1784223204481-407606358.png)

*Identical literals share a single object instead of each getting their own.*

```java
String x = "Java";
String y = "Java";
// x and y point at the exact same pooled object, no second allocation happened

String z = new String("Java").intern();
// intern() looks up the pool for matching content and returns that pooled
// reference instead, adding "Java" to the pool first if it was not there yet
```

> **intern() is the manual escape hatch back into the pool**
>
> Calling .intern() on any String returns the pooled reference for that exact content, creating the pool entry if it does not already exist. It is rarely needed in everyday code, but it is the standard way to deliberately opt a dynamically built String back into pool sharing.

---

## 4. String Is Final: No Subclassing Allowed

The String class is declared as **public final class String**. The final keyword on a class means no other class is ever allowed to extend it. Writing class MyString extends String is a compile time error, there is no way around it.

This is not an arbitrary restriction. If String could be subclassed, a subclass could override core methods and behave in ways the rest of the language and every library quietly assumes String never can, for example returning different results from equals() for the same content, or exposing a way to mutate what looks like ordinary text. Sealing the class off closes that door completely.

![String being final means no subclass can ever be written, any attempt fails at compile time](images/string-basics/1784223206343-463950310.png)

*final on the String class is a hard compile time guarantee, not a convention.*

```java
public final class String {
    // ... implementation ...
}

// class MyString extends String { }
// Compile time error: cannot inherit from final String
```

> **final on the class also protects every one of its methods**
>
> Because no subclass of String can ever exist, none of its methods can be overridden either. Calling any String method anywhere in a codebase is guaranteed to run the exact same implementation the JDK ships, never a customized version.

---

## 5. Why This Design: Security, Safety, and Reuse

Making String final and effectively locked down was a deliberate design choice, driven by three converging reasons. **Security**: Strings carry sensitive values throughout the JDK and typical applications, file paths, class names, network hostnames, database usernames. If String were mutable, code that validates a value and then uses it moments later could be attacked by mutating the value in between the check and the use.

**Thread safety**: an object that can never change after creation can always be safely shared across multiple threads without any locking, since there is nothing to protect it from. **Pool safety**: the string pool only works because it is safe to hand the exact same object out to many different parts of a program at once, which is only true if that object can never be changed by any one of them.

| Design Reason | What It Prevents |
|---|---|
| Security | A value being silently altered after it already passed a security check |
| Thread safety | The need for locks whenever a String is read by more than one thread |
| Pool safety | One piece of code accidentally corrupting a literal shared by unrelated code elsewhere |

> **Class loading is the classic real world example**
>
> The JVM identifies which class to load using a String class name. If String were mutable, a security check on that name could pass, then the value could be changed a moment later, causing an entirely different class to be loaded than the one that was actually verified.

---

## 6. A Real Example: String Keys and Memory

Consider a large application that stores configuration values in a HashMap, keyed by names like "status", "timeout", and "region". These key literals typically appear dozens of times across many different files and methods, every controller, every service, every log statement referencing the same key names.

Because each occurrence is a string literal, the compiler routes every one of them through the string pool, so all those scattered occurrences of "status" collapse down to a single shared object in memory rather than dozens of separate ones. This is one of the concrete, everyday payoffs of the pool, not just a theoretical detail.

![Two unrelated methods both writing the literal status end up sharing the exact same pooled object](images/string-basics/1784223210035-755493754.png)

*Every literal occurrence of the same text across an entire codebase can share one object.*

```java
// Somewhere in a settings service
config.put("status", "active");

// Somewhere else entirely, a different file, a different method
String key = "status";
config.get(key); // works, and "status" here is the exact same pooled object as above
```

> **Wrapping a literal in new String() undoes this benefit for no reason**
>
> Writing new String("status") when a plain "status" literal would do forces an extra, unnecessary object onto the heap and opts that particular usage out of pool sharing. Prefer plain literals unless there is a specific reason to force a fresh object.

---

## 7. Key Takeaways

- String is a full class, java.lang.String, a reference type, not one of Java's eight primitive types, which is why a String variable can be null and comes with real methods to call.
- A string literal like "Java" is checked against the string pool first and reuses an existing object when the content already matches, new String("Java") always builds a brand new object and skips that reuse.
- The string pool is a reserved area of memory (inside the heap since Java 7) where identical literal text is stored once and shared by every variable that uses that same text.
- The intern() method is the manual way to route a dynamically built String back into the pool, returning the shared pooled reference for its content.
- String is declared final, so it can never be subclassed, which guarantees every String method anywhere in a program is the exact, unmodified JDK implementation.
- The final, locked down design exists for security, thread safety, and to make the string pool's object sharing safe in the first place, not as an arbitrary restriction.
