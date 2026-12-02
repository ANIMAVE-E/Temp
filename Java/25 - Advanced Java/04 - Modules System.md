# Modules System

*Java › Advanced Java*

Source: https://algorithmxlr8.io/languages/java/module-25-advanced-java/modules-system

Every class in this course so far has lived on the **classpath**, a flat list of JARs and directories the JVM searches, in order, for any class it needs to load. Access modifiers like private and public shape what one class can call on another, but they were never actually enforced across a JAR boundary, reflection could always reach in regardless.  
Java 9 introduced **Project Jigsaw**, the Java Platform Module System, addressing exactly that gap. This topic covers the problem the classpath never solved, module-info.java syntax, the strong encapsulation modules actually provide, and an honest look at how much of the ecosystem has actually adopted it.

---

## 1. The Problem: The Classpath Has No Real Boundaries

The classpath is, at its core, just a search path. Every class on it is visible to every other class on it, there is no concept of one JAR deliberately hiding a class, or even a single package, from another JAR sitting right next to it on the same classpath. Two different libraries can each ship a class with the same fully qualified name, and whichever one the classloader happens to find first silently wins, a problem long informally called **JAR hell**.

![The classpath places app.jar and two different versions of the same library JAR side by side, with no mechanism to say which version should actually be used if their classes collide](images/modules-system/1784373476925-818857669.png)

*This is exactly the kind of silent, hard to diagnose conflict Project Jigsaw was designed to prevent at the module level.*

Access modifiers make this worse in a specific way. A class marked public is, by definition, exposed to every other class that can load it, and on a flat classpath that means every class in the entire application, whether or not the library author ever intended external code to depend on that particular class directly.

> **JAR hell is a real, historical pain point**
>
> Large, long lived Java applications genuinely have shipped with duplicate or conflicting versions of the same library on the classpath, sometimes for years, because nothing in the classpath model forces that conflict to be resolved or even surfaced clearly.

---

## 2. Reflection Ignores Access Modifiers Entirely

Reflection, covered in Module 20, can call setAccessible(true) on essentially any field or method, private included, and read or invoke it directly, bypassing the access modifier the class author wrote. On the classpath, nothing stops this, private was never actually a hard boundary, it was closer to a strongly worded suggestion the compiler enforced only for ordinary, non-reflective code.

```java
import java.lang.reflect.Field;

public class ReflectionBreaksPrivacy {
    public static void main(String[] args) throws Exception {
        BankAccount account = new BankAccount(1000.0);

        Field balance = BankAccount.class.getDeclaredField("balance");
        balance.setAccessible(true);
        double value = (double) balance.get(account);

        System.out.println(value); // 1000.0, private field read anyway
    }
}
```

![An ordinary attempt to read a private field is blocked by the compiler at compile time, but reflection with setAccessible true reaches the same field anyway at runtime](images/modules-system/1784373478658-983132520.png)

*This is the specific gap Project Jigsaw closes, private stops being merely a compile time convention and can become an actual runtime boundary.*

> **This is not a bug, it was always the documented behavior**
>
> Reflection has always been permitted to bypass access checks this way, it is documented, standard behavior, not an exploit. It simply means that on the plain classpath, an access modifier was never a true security or encapsulation boundary, only a compile time one.

---

## 3. module-info.java: module, requires, exports

A **module** is declared in a special file named module-info.java, placed at the root of a module's source. It names the module, lists which other modules it **requires** to compile and run, and states which of its own packages it **exports** for other modules to use.

```java
module com.shop.orders {
    requires com.shop.catalog;
    requires java.sql;

    exports com.shop.orders.api;
}
```

![A module declaration names the module, states com.shop.catalog and java.sql as dependencies it requires, and exports only its own api package, leaving any other internal package unexported](images/modules-system/1784373480339-15047331.png)

*Every one of these three elements is optional except the module name itself, a module can require nothing and export nothing at all if that is genuinely appropriate.*

| Keyword | What it declares |
|---|---|
| module | Names this compilation unit as a module, with its own module-info.java |
| requires | A module this one depends on, needed to compile and run against it |
| exports | A package this module makes available to any module that requires it |

> **requires is not transitive by default**
>
> If com.shop.app requires com.shop.orders, and com.shop.orders requires com.shop.catalog, com.shop.app cannot see catalog's exported packages unless it also requires catalog directly, or unless orders declares requires transitive com.shop.catalog to explicitly pass that dependency along.

---

## 4. Strong Encapsulation: What a Module Actually Hides

A package inside a module that is **not** listed in an exports clause is completely invisible to code outside that module, not merely discouraged from use by convention. Even a public class in that unexported package cannot be referenced, compiled against, or loaded by name from outside the module.

![com.shop.orders exports one package that any module requiring it can see and use, while its other internal package stays completely invisible outside the module boundary](images/modules-system/1784373482098-325691422.png)

*This is the actual boundary the classpath never had, an internal package genuinely cannot be reached from outside, exported or not is a real, enforced distinction.*

```java
module com.shop.orders {
    exports com.shop.orders.api;
    // com.shop.orders.internal is not exported, and is invisible
    // outside this module even though its classes may be public
}
```

![com.shop.app requires com.shop.orders and can use its exported api package, but has no path at all to com.shop.catalog unless it also requires catalog directly itself](images/modules-system/1784373484199-580368133.png)

*The module graph makes every dependency explicit and visible, rather than an implicit side effect of whatever happens to be sitting on a shared classpath.*

---

## 5. Reflection Is Also Restricted Now

Strong encapsulation extends to reflection itself. setAccessible(true) on a field or method in a package that is not exported, or more specifically not **opened**, now throws an InaccessibleObjectException instead of silently succeeding, closing the exact gap shown earlier in this topic.

![setAccessible true against a field in an unexported internal package is now blocked at runtime with an InaccessibleObjectException, instead of quietly succeeding the way it did on the plain classpath](images/modules-system/1784373485814-652351782.png)

*A module can still deliberately choose to allow this with an opens clause in module-info.java, for frameworks like dependency injection libraries that genuinely need reflective access.*

```java
module com.shop.orders {
    exports com.shop.orders.api;
    opens com.shop.orders.internal to some.framework.module;
}
```

> **opens is a deliberate, narrower exception**
>
> opens grants reflective access to a package without making it a normal exports dependency, it exists specifically so frameworks that rely on reflection, like many dependency injection containers, can still function against a module's internal classes when the module author explicitly allows it.

---

## 6. Honest Note: Adoption Has Been Slower Than Hoped

Project Jigsaw shipped in Java 9 with real ambitions to reshape how Java applications are packaged and distributed. In practice, adoption across the wider Java ecosystem has been considerably slower than its designers hoped, a large share of existing libraries, build tooling, and application code was written for the plain classpath and has never been fully migrated to proper module declarations.

Most day to day Java work, including much of the code seen throughout this entire course, still runs on the plain classpath rather than as a fully modularized application. Even code compiled with a modern JDK frequently runs as what is called the **unnamed module**, a compatibility mode that behaves close to the pre-Java 9 classpath, precisely so that older code keeps working without every dependency needing its own module-info.java.

| Aspect | Plain classpath, unnamed module | Named module |
|---|---|---|
| Encapsulation of internal packages | None, everything public is reachable | Real, unexported packages are invisible outside the module |
| Reflection bypassing access modifiers | Always allowed | Blocked unless the package is explicitly opened |
| How common in real projects today | Very common, still the default in most codebases | Used deliberately, mostly in newer or security conscious projects |

> **The JDK itself is fully modularized**
>
> Ironically, the JDK's own standard library is the clearest, most successful example of this system in action, java.base, java.sql, and every other JDK module are genuine Jigsaw modules. It is application and third party library code where classpath usage has remained the practical default far more than originally expected.

---

## 7. Key Takeaways

- The plain classpath has no real boundaries between JARs, leading to **JAR hell** and access modifiers that reflection could always bypass with setAccessible.
- A **module-info.java** file declares a module's name, the other modules it **requires**, and which of its own packages it **exports**.
- A package not listed in exports is genuinely invisible outside its module, not merely discouraged by convention, this is what **strong encapsulation** means.
- Reflection against an unexported package is blocked with an InaccessibleObjectException unless the module explicitly grants access with an **opens** clause.
- In practice, adoption of the module system has been considerably slower than expected, most day to day Java development still happens on the plain classpath.
- The JDK's own standard library is fully modularized and is the system's clearest success story, even as much application and library code has stayed on the classpath.
