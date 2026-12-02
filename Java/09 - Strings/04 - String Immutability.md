# String Immutability

*Java › Strings*

Source: https://algorithmxlr8.io/languages/java/module-9-strings/string-immutability

Once a String object exists, nothing in the entire JVM can ever change the characters inside it, not the method you call, not another thread, not even reflection under normal circumstances. Every method that looks like it edits a String, replace, trim, concat, toUpperCase, all of them, actually leaves the original completely untouched and hands back a brand new object instead.  
This topic covers exactly what immutability means in concrete terms, the deliberate design reasons behind it, security, string pool safety, thread safety, and a clever hashcode caching trick it enables, plus the real cost that immutability carries and the classic beginner bug it causes.

---

## 1. What Immutable Actually Means

**Immutable** means that once a String object is constructed, its internal character data is fixed for the rest of that object's lifetime. There is no method anywhere on String that reaches into an existing object and edits its characters in place. length() will always return the same number for that object, charAt(3) will always return the same character, forever.

This is a guarantee about the **object**, not about the **variable**. A variable of type String can absolutely be reassigned to point at a different String object later, that is ordinary variable reassignment and has nothing to do with immutability. What can never happen is the one specific object that a variable currently points at having its own characters changed underneath it.

![Once a String object is created, its character data, length, and eventual hashcode are locked for its entire lifetime](images/string-immutability/1784225631357-244811785.png)

*Immutability is a promise about the object itself, never about the variable pointing at it.*

```java
String s = "hello";
System.out.println(s.length());  // 5
System.out.println(s.charAt(0)); // h
// There is no method on String that can change this specific object's characters,
// not append, not replace, not anything, ever, for as long as this object exists
```

---

## 2. A "Modifying" Method Actually Returns a New Object

Methods like concat(), replace(), trim(), and toUpperCase() are frequently misread as editing the String they are called on. They do not. Each one builds and returns a completely separate String object holding the transformed text, and leaves the original object exactly as it was.

![Calling concat on s produces a brand new hello world object, the original hello object referenced by s is left completely unchanged](images/string-immutability/1784225633475-572137335.png)

*The method call produces a new object, it never reaches back into the original.*

```java
String s = "hello";
String result = s.concat(" world");

System.out.println(s);      // hello, completely unchanged
System.out.println(result); // hello world, a brand new, separate object
System.out.println(s == result); // false, two different objects entirely
```

> **If the return value is not captured, the "change" simply vanishes**
>
> s.concat(" world"); on its own line, with the result thrown away, does real work, builds a whole new object, and then discards it immediately. s itself never changes. This exact mistake is covered with a full example later in this topic.

---

## 3. Design Reason One: Security

Strings carry sensitive values constantly throughout the JDK and ordinary applications: file paths, class names to load, network hostnames, database credentials. A common security pattern is to validate a value first, then use it a moment later, for example confirming a file path is inside an allowed directory before actually opening it.

If String were mutable, that gap between the check and the use would be an opening: something could alter the value after it passed validation but before it was actually used, and the code would go on to use an entirely different, unchecked value while believing it had already been verified. Immutability removes this window completely, the value validated is guaranteed to be the exact same value used, because nothing can ever change it in between.

![A path is checked, then a gap exists before it is actually used, if the String could be mutated inside that gap a different, unchecked path could be opened instead](images/string-immutability/1784225635723-812781869.png)

*Immutability guarantees the value used is identical to the value that was validated.*

> **This exact pattern is called a time-of-check to time-of-use gap**
>
> It is a well known category of security vulnerability whenever a validated value can be changed before it is actually consumed. Immutable Strings close this gap by construction, not by careful coding discipline.

---

## 4. Design Reason Two: String Pool Safety

As covered in earlier topics in this module, the string pool lets many unrelated variables across an entire program share one single object for identical literal text, purely to save memory. That sharing is only safe because the shared object can never be changed.

![One pooled object is shared by billing code and auth code that have nothing to do with each other, if either could mutate it in place the corruption would silently spread to the other](images/string-immutability/1784225637435-784612243.png)

*Pool sharing depends entirely on the shared object being unable to change.*

If Strings were mutable, mutating a pooled object through any one reference would silently change the value seen by every other completely unrelated piece of code sharing that same object, potentially anywhere else in the running program. Immutability is not a nice bonus for the pool, it is the only reason pooling is safe to do at all.

---

## 5. Design Reason Three: Thread Safety

An object whose state can never change after construction can be freely read by any number of threads at the same time with zero synchronization. There is nothing to protect, because there is nothing that can ever be modified. This makes String one of the easiest types in the entire language to share safely across threads.

![Three separate threads all read the exact same immutable String object at the same time with no locks required, since nothing about it can ever change](images/string-immutability/1784225639324-348443658.png)

*Immutable objects need no locking because there is nothing left for a lock to protect.*

```java
// Perfectly safe to share across as many threads as needed, no synchronization required
static final String SHARED_MESSAGE = "System starting up";

// Every thread can read SHARED_MESSAGE concurrently with zero risk of a data race
```

> **Contrast this with a mutable text buffer shared across threads**
>
> A mutable, shared buffer of characters read and written by multiple threads at once needs explicit synchronization to stay correct, exactly the problem StringBuffer exists to solve, covered later in this module.

---

## 6. Design Reason Four: Hashcode Caching

String overrides hashCode() to compute a hash value from its characters, and this hash is used constantly, every time a String is used as a HashMap or HashSet key. Because the character content of a String object can never change, the JVM computes that hash exactly once, the first time hashCode() is called, and caches the result in a private field inside the object itself.

![The first call to hashCode computes the value from every character and stores it, every later call simply returns the already cached value instead of recomputing anything](images/string-immutability/1784225640890-349136684.png)

*Caching a hash is only safe when the underlying content can never change, exactly what immutability guarantees.*

Every later call to hashCode() on that same object just returns the cached value directly, no recomputation needed. This is a direct, deliberate consequence of immutability: caching a hash would be unsafe and outright incorrect for a mutable object, since the cached value could go stale the moment the content changed, silently breaking the fundamental rule that equal objects must always report equal hash codes.

> **This is a real, measurable performance win for String keys**
>
> Programs that repeatedly look up the same String keys in a HashMap, config names, header names, benefit directly from this caching, since the expensive part of hashing, walking every character, only ever happens once per distinct String object.

---

## 7. The Real Cost: Every "Change" Allocates a New Object

Immutability is not free. Every single "modification", concat, replace, even trim, has to allocate an entirely new String object rather than editing memory that already exists. For one or two operations this cost is completely negligible, but inside a loop, building up a longer piece of text through repeated concatenation creates a large number of throwaway intermediate objects, one for every single step.

```java
String result = "";
for (int i = 0; i < 5; i++) {
    result = result + i; // a brand new String object is created on every single iteration
}
System.out.println(result); // 01234, but four intermediate objects were built and discarded along the way
```

> **This is exactly the problem StringBuilder exists to solve**
>
> The next topic in this module, StringBuilder, covers a genuinely mutable text building tool designed specifically for the loop and repeated concatenation case, without paying the cost of a fresh object on every single step.

---

## 8. A Real Example: The Forgotten Return Value Bug

The single most common beginner bug caused by immutability is calling a method that returns a transformed String and simply not capturing that return value, expecting the original variable to have been changed in place the way a mutable object would be.

![Calling trim on name without capturing the result leaves name completely unchanged, only assigning the return value to a variable actually keeps the trimmed text](images/string-immutability/1784225642501-623467281.png)

*The fix is always the same: capture the return value, the method itself never mutates anything.*

```java
String name = "   bob   ";

name.trim(); // BUGGY: return value discarded, name is still "   bob   " afterward
System.out.println("[" + name + "]"); // [   bob   ], unchanged, whitespace still there

String trimmed = name.trim(); // CORRECT: capture the new object
System.out.println("[" + trimmed + "]"); // [bob]
```

The fix is always the same shape, no matter which String method is involved: assign the return value to a variable, whether that is the same variable being reassigned or a brand new one. There is no version of any String method that edits the object it was called on.

---

## 9. Key Takeaways

- Immutable means the character data inside a specific String object can never change for its entire lifetime, no method on String edits an object in place.
- Every method that looks like a modification, concat, replace, trim, toUpperCase, and the rest, actually builds and returns a brand new String object and leaves the original completely untouched.
- Immutability closes a security gap between validating a value and later using it, since nothing can change the value in that window.
- Sharing one pooled object safely across unrelated code across an entire program only works because that shared object can never be mutated by any one of its many holders.
- Immutable objects can be read by any number of threads with zero synchronization, since there is nothing about them that could ever change underneath a reader.
- String caches its hashCode() result after the first call, which is only safe because immutability guarantees that cached value can never go stale.
