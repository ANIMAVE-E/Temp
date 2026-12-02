# Class Loading Process

*Java › JVM Internals*

Source: https://algorithmxlr8.io/languages/java/module-22-jvm-internals/class-loading-process

The JDK, JRE, JVM topic introduced a three tier class loader hierarchy: Bootstrap, Platform, and Application. How Java Works then walked through the class lifecycle a loaded class moves through: Loading, Linking, and Initialization.  
This topic zooms all the way into that first stage, Loading, and answers a question those two topics deliberately left open: when two different class loaders could both plausibly load a class, which one actually gets to, and why that answer matters far more than it sounds like it should.

The mechanism behind that answer is called the **parent delegation model**, and it is not just an implementation detail. It is the single reason a Java program can safely run untrusted code without that code ever being able to silently replace a trusted core class like **java.lang.String**.

---

## 1. A Quick Anchor: The Hierarchy So Far

JDK, JRE, JVM already named the three loaders in this chain: **Bootstrap ClassLoader** at the root, written in native code and responsible for core classes like java.lang.* itself, **Platform ClassLoader** one level below it for JDK supplied extension classes, and **Application ClassLoader** at the bottom for the classes you actually wrote.  
What that earlier topic did not cover is the actual rule those three loaders follow when asked to load a class, which is the entire subject of this topic.

![Bootstrap ClassLoader at the root, Platform ClassLoader as its child, Application ClassLoader as the child of that](images/class-loading-process/1784368440693-679476373.png)

*The exact chain the delegation algorithm below travels along, every single time any class is loaded.*

---

## 2. The Parent Delegation Algorithm, Step by Step

Every class loader in the JVM, including any custom one, is asked to load a class through the same method, loadClass. That method does not simply try to find the class itself first. It follows a strict, four step algorithm every single time it is called.

1. Check whether this loader has already loaded a class with this exact name before, and if so, return that already loaded Class object immediately.
2. If not already loaded, delegate the request to the parent loader first, before attempting anything itself.
3. Let the parent repeat this exact same process against its own parent, all the way up to the Bootstrap ClassLoader at the very top of the chain.
4. Only if every ancestor up the chain reports it cannot find the class does this loader actually attempt to locate and define the class itself.

```java
protected Class<?> loadClass(String name, boolean resolve) throws ClassNotFoundException {
    synchronized (getClassLoadingLock(name)) {
        Class<?> c = findLoadedClass(name);
        if (c == null) {
            try {
                if (parent != null) {
                    c = parent.loadClass(name, false);
                } else {
                    c = findBootstrapClassOrNull(name);
                }
            } catch (ClassNotFoundException e) {
                // parent could not find it, this loader will try instead
            }
            if (c == null) {
                c = findClass(name);
            }
        }
        return c;
    }
}
```

![Decision flow: check if already loaded, else delegate to parent, else find it yourself](images/class-loading-process/1784368442858-588725734.png)

*This is, in simplified form, exactly what java.lang.ClassLoader#loadClass does on every single call.*

> **Where findClass Fits In**
>
> findClass is the one method this recipe expects each loader to override, not loadClass itself. The next topic in this module writes a real custom ClassLoader and shows exactly why that distinction matters.

---

## 3. Why Delegation Exists: Preventing Core Class Spoofing

Imagine a Java program that loads a plugin, or runs code submitted by another party, and that plugin bundles its own class named exactly java.lang.String, containing whatever logic its author wants, hoping the JVM will use it instead of the real one.  
Without delegation, the Application ClassLoader might find and load that fake String first, since it sits closer to the code asking for it. Parent delegation makes that impossible.

![An untrusted plugin defines its own java.lang.String, but delegation routes the request up to Bootstrap first, which already owns the real one](images/class-loading-process/1784368444393-298843201.png)

*Any attempt to smuggle in a fake core class loses to the loader that already holds the real one, every time.*

Because every loader always asks its parent first, and Bootstrap sits at the very top with java.lang.* already loaded before your code even starts, any attempt to smuggle in a fake core class is resolved before it ever reaches the loader that found it.

> **A Real Security Boundary, Not Just a Naming Convention**
>
> This exact guarantee, that Bootstrap owned classes can never be silently overridden, is why Java could safely run applets containing code from untrusted websites for years. It still matters today anywhere a single JVM runs plugins, extensions, or scripts it did not fully author itself.

---

## 4. ClassNotFoundException vs NoClassDefFoundError

These two get confused constantly, because both mean, in some loose sense, a class could not be found, but they happen for different reasons, at different times, and one is even a subclass of Exception while the other is a subclass of Error.

| Aspect | ClassNotFoundException | NoClassDefFoundError |
|---|---|---|
| When it is thrown | At the moment code explicitly asks to load a class by name, through Class.forName or a ClassLoader call, and that class genuinely cannot be located anywhere on the classpath | When the JVM needs a class it already resolved a reference to at compile time, but that class is missing, or previously failed, at the point the JVM actually tries to load or initialize it |
| Typical cause | A typo in a class name passed as a string, or a required jar missing from the runtime classpath | The compiled class file was removed or changed after compilation, or the class's static initializer threw an exception the first time it ran |
| Category | Checked exception, must be caught or declared | Error, an unchecked and more serious condition |

```java
try {
    Class.forName("com.example.PaymentProcesor"); // deliberate typo in the class name
} catch (ClassNotFoundException e) {
    System.out.println("No class found for that exact name on the classpath.");
}
```

![An explicit lookup that finds nothing throws ClassNotFoundException, while a missing or previously failed class the JVM already expected throws NoClassDefFoundError](images/class-loading-process/1784368445954-65504407.png)

*Same rough idea, a class could not be supplied, but two genuinely different triggers.*

> **The Classic Confusing Case**
>
> A NoClassDefFoundError appearing after your code has run successfully many times before usually means the classpath used to run the program no longer matches the classpath used to compile it, not that the class was ever truly missing during development.

---

## 5. The Trap: A Class That Fails Once Fails Forever

One of the most confusing real NoClassDefFoundError scenarios has nothing to do with missing files at all. If a class's static initializer throws an exception the very first time the JVM tries to initialize it, the JVM marks that class as erroneous for the rest of that program's run.

![A static initializer throws once, the class is marked erroneous, and every later reference to it throws NoClassDefFoundError instead of the original exception](images/class-loading-process/1784368447457-255126967.png)

*The class file itself never changes or goes missing, the JVM simply refuses to retry an initialization it already watched fail.*

Every later attempt to use that class in the same JVM run throws NoClassDefFoundError, even though the class file was present the entire time, and even though the original problem was really an ExceptionInInitializerError on the very first attempt.

```java
class Config {
    static final int MAX_RETRIES = 10 / 0; // throws ArithmeticException during static init
}

public class App {
    public static void main(String[] args) {
        try {
            System.out.println(Config.MAX_RETRIES);
        } catch (Throwable first) {
            System.out.println("First attempt failed: " + first);
        }

        try {
            System.out.println(Config.MAX_RETRIES); // second attempt, same class
        } catch (Throwable second) {
            System.out.println("Second attempt failed: " + second); // NoClassDefFoundError this time
        }
    }
}
```

> **Reading a Wall of NoClassDefFoundError in a Log**
>
> A wall of NoClassDefFoundError entries in a log often hides one real root cause. Scroll up to the very first occurrence, that one usually carries the actual original exception, everything after it is just the JVM refusing to retry.

---

## 6. Custom Class Loaders: Loading the Same Class Name Twice

Nothing about class loading requires there to be only one Application ClassLoader. The JVM lets any program create additional class loader instances at runtime, and real application servers rely on this constantly.  
A servlet container hosting multiple independent web applications on one JVM cannot let one app's version of a shared library class collide with another app's different version of the same class name. It solves this by giving each deployed application its own custom class loader.

![A shared parent ClassLoader with two separate child loaders, one per web application, each holding its own version of a same named class](images/class-loading-process/1784368449071-730753531.png)

*Each application's own classes stay isolated from every sibling application's classes, even when the class names collide.*

Delegation still runs inside each of these custom loaders exactly as described above, each web app's loader still asks its parent first for genuinely shared classes. The isolation only kicks in for classes each application bundles itself, which its sibling application's loader never even sees.

| Model | Same Class Name Twice | Real World Example |
|---|---|---|
| Single Application ClassLoader | Not possible, the second definition either loses or triggers a LinkageError | A simple standalone Java application |
| One Custom Loader per Application | Fully supported, each loader's classes stay isolated from every sibling loader's classes | Tomcat hosting multiple unrelated web applications on one JVM |

> **Coming Up Next**
>
> The next topic in this module writes an actual custom ClassLoader by extending java.lang.ClassLoader and shows exactly which method it needs to override to make isolation like this work.

---

## 7. Loading in Its Place: The Bigger Class Lifecycle

How Java Works described the class lifecycle as Loading, Linking, and Initialization. The delegation algorithm covered in this topic is entirely the Loading stage, deciding which loader locates and defines the raw class before Linking or Initialization ever begin.

![Loading, expanded here into the delegation algorithm, followed by Linking and then Initialization](images/class-loading-process/1784368450600-895853653.png)

*Everything covered in this topic sits inside the very first box of the lifecycle How Java Works already introduced.*

Nothing covered here touches a single byte of the class's bytecode yet. Loading only answers one question: which loader supplies this class's raw bytes. Delegation is the rule that answers it.

---

## 8. Key Takeaways

- Every class loader follows the same loadClass algorithm: check if already loaded, delegate to the parent first, and only try to find the class itself once every ancestor reports it cannot.
- Parent delegation exists specifically to prevent core class spoofing, since Bootstrap always resolves java.lang.* and similar classes before any lower loader gets a chance.
- ClassNotFoundException is a checked exception thrown by an explicit lookup that genuinely finds nothing; NoClassDefFoundError is an unchecked Error thrown when a class the JVM already expects to exist is missing or previously failed to initialize.
- A class whose static initializer throws once is marked erroneous for the rest of that JVM run, every later reference throws NoClassDefFoundError, not the original exception.
- Custom class loaders let application servers and plugin systems load the same class name more than once in isolation, one loader per deployed application or plugin.
- This entire topic is the Loading stage of the class lifecycle introduced in How Java Works, the next topic goes one level deeper into the ClassLoader class itself.
