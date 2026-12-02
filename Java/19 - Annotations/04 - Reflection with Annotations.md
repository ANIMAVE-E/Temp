# Reflection with Annotations

*Java › Annotations*

Source: https://algorithmxlr8.io/languages/java/module-19-annotations/reflection-with-annotations

Custom Annotations built @Author and found it did nothing at runtime by itself. Meta Annotations then fixed exactly that gap, adding RUNTIME retention, restricting it to classes, making it show up in generated docs, and letting subclasses inherit it, all without writing a single line of code that actually reads the annotation.  
This topic writes that missing line of code, using java.lang.reflect to ask PayrollService, at runtime, whether it carries an Author annotation, and if so, what values it holds.

This is the last topic in **Annotations**. Module 20, Reflection API, right after this one, covers java.lang.reflect in far more depth: inspecting a class's full structure, invoking its methods dynamically, reading and writing its fields, creating instances without ever calling new directly.  
This topic only needs a small, specific slice of that: the two methods that read annotations.

---

## 1. java.lang.reflect and the Class Object, Just Enough for This

Every loaded class has a single runtime **Class** object representing it, reachable either with a class literal, PayrollService.class, or by calling getClass() on an existing instance.  
That Class object is the starting point for essentially everything java.lang.reflect can do, including reading annotations off it.

```java
Class<?> clazz = PayrollService.class;
System.out.println(clazz.getSimpleName());
// Output: PayrollService
```

![PayrollService.class or getClass() produces a runtime Class object, which exposes isAnnotationPresent and getAnnotation](images/reflection-with-annotations/1784366199437-383824985.png)

*Everything this topic does starts from this one object.*

---

## 2. isAnnotationPresent, Checking Before You Read

Class defines **isAnnotationPresent(Class)**, returning a plain boolean for whether the given annotation type is present on this class, either directly or, since @Author is @Inherited, by way of a superclass.  
Checking first avoids handling a missing annotation as if it were an error.

```java
Class<?> clazz = PayrollService.class;
System.out.println(clazz.isAnnotationPresent(Author.class));
// Output: true
```

![isAnnotationPresent returns true when Author is present on the class and false when it is not, without throwing anything either way](images/reflection-with-annotations/1784366201396-194222577.png)

*A safe check to run before ever calling getAnnotation.*

---

## 3. getAnnotation, Actually Reading the Values

**Class.getAnnotation(Class)** returns the actual annotation instance, typed as Author, letting ordinary method calls, author.name() and author.date(), read back exactly the values PayrollService's annotation was written with.  
If the annotation is not present, getAnnotation returns null rather than throwing, which is exactly why checking isAnnotationPresent first matters.

| Method | Returns | Typical Use |
|---|---|---|
| isAnnotationPresent(Class) | boolean | Check whether an annotation is present before reading it |
| getAnnotation(Class) | The annotation instance, or null if absent | Read the actual element values off a present annotation |

```java
import java.lang.reflect.*;

public class AuthorInspector {
    public static void main(String[] args) {
        Class<?> clazz = PayrollService.class;

        if (clazz.isAnnotationPresent(Author.class)) {
            Author author = clazz.getAnnotation(Author.class);
            System.out.println("Class: " + clazz.getSimpleName());
            System.out.println("Author: " + author.name());
            System.out.println("Written on: " + author.date());
        } else {
            System.out.println("No Author annotation present.");
        }
        // Output:
        // Class: PayrollService
        // Author: Grace Hopper
        // Written on: 2024-01-15
    }
}
```

![getAnnotation returns the real Author instance, and calling name and date on it returns Grace Hopper and 2024-01-15](images/reflection-with-annotations/1784366202929-894038166.png)

*These are the exact values written into the source with atAuthor, read back out while the program is running.*

> **This Is the Whole Point of the Last Three Topics**
>
> Custom Annotations declared name and date as elements. Meta Annotations made the annotation carrying them retrievable at runtime. This exact program is the payoff: real values, written once in source as @Author(name = ..., date = ...), read back out and printed while the program runs, with no processor and no framework involved, just two calls from java.lang.reflect.

---

## 4. What Happens Without RUNTIME Retention

Meta Annotations' fix was not cosmetic.  
Had @Retention(RetentionPolicy.RUNTIME) been left off, or set to CLASS, PayrollService.class.isAnnotationPresent(Author.class) would return false and getAnnotation would return null, silently, with no compile error and no exception, even though @Author is sitting right there in the source, plainly visible to anyone reading the file.

```java
// If Author had stayed at its default CLASS retention:
System.out.println(clazz.isAnnotationPresent(Author.class));
// Output: false
Author author = clazz.getAnnotation(Author.class);
System.out.println(author);
// Output: null
```

![Author with CLASS retention makes isAnnotationPresent return false and getAnnotation return null, Author with RUNTIME retention makes both calls return real results](images/reflection-with-annotations/1784366204512-141068094.png)

*Same source code, same class, one retention policy word is the entire difference.*

> **A Missing RUNTIME Retention Fails Silently, Not Loudly**
>
> Forgetting @Retention(RetentionPolicy.RUNTIME) on a custom annotation is one of the most common annotation bugs, and one of the quietest: the code compiles, the annotation is applied correctly, and reflection simply, silently, never finds it. There is no stack trace pointing at the missing retention, only a null value where a real annotation instance was expected.

---

## 5. Reading Annotations Off Methods and Fields Too

Class is not the only reflective type that can answer isAnnotationPresent and getAnnotation, java.lang.reflect.Method, java.lang.reflect.Field, and java.lang.reflect.Constructor all answer the exact same two calls, the exact same way.

All four, Class, Method, Field, and Constructor, implement a shared interface, **java.lang.reflect.AnnotatedElement**, and that interface is exactly where isAnnotationPresent and getAnnotation are actually declared.  
Author itself is restricted to ElementType.TYPE, so it can only ever appear on a class, but an annotation targeted at METHOD or FIELD would be read off a Method or Field object using this identical pattern, obtained through calls like getDeclaredMethods() or getDeclaredFields() on a Class object.

| Reflective Type | Obtained From | Represents |
|---|---|---|
| Class | A class literal or getClass() | The class itself, and any class level annotations |
| Method | clazz.getDeclaredMethods() or getMethod(...) | One declared method, and any method level annotations |
| Field | clazz.getDeclaredFields() or getField(...) | One declared field, and any field level annotations |

![Class, Method, Field, and Constructor all implement AnnotatedElement, which declares isAnnotationPresent and getAnnotation](images/reflection-with-annotations/1784366206097-672974518.png)

*One shared interface is why the exact same two calls work identically across every one of these.*

> **Reflection Has a Real Runtime Cost**
>
> Every call through AnnotatedElement, along with the rest of java.lang.reflect, is measurably slower than equivalent direct code, since it bypasses normal compile time binding. Frameworks that scan annotations heavily, dependency injection containers being a common example, typically cache the results of these lookups once per class rather than repeating them on every single use.

---

## 6. What Comes Next, the Reflection API in Module 20

This topic used exactly two methods, isAnnotationPresent and getAnnotation, both declared on AnnotatedElement, to close the loop this entire module opened: a custom annotation, declared inert, made retrievable, and finally actually read.

![Custom Annotations declared Author, Meta Annotations fixed its retention and target, Reflection with Annotations read it and printed real output](images/reflection-with-annotations/1784366207613-627256055.png)

*Three topics, one annotation, one working program at the end.*

Module 20, **Reflection API**, picks up java.lang.reflect from exactly here and goes much further.

- Class Object, inspecting a class's full structure beyond just its annotations
- Accessing Methods and Fields dynamically, by name, at runtime
- Creating Objects Dynamically, without ever writing new SomeClass() directly in source
- Dynamic Invocation, calling a method chosen at runtime rather than at compile time

---

## 7. Key Takeaways

- Every loaded class has a runtime **Class** object, reachable through a class literal or getClass(), and it is the starting point for reading annotations reflectively.
- **isAnnotationPresent** returns a boolean check for whether an annotation is present, worth calling before **getAnnotation**, which returns the real annotation instance, or null if it is absent.
- Without RUNTIME retention, isAnnotationPresent returns false and getAnnotation returns null, silently, exactly the failure mode Meta Annotations' fix exists to prevent.
- Class, Method, Field, and Constructor all implement **AnnotatedElement**, the shared interface that actually declares isAnnotationPresent and getAnnotation, so the same two calls work identically on all of them.
- This closes out Module 19, Annotations: a custom @Author annotation declared inert, made retrievable with meta-annotations, and finally read for real with reflection.
- Module 20, Reflection API, picks up java.lang.reflect from exactly here and goes much further, inspecting classes, methods, and fields, and creating and invoking things dynamically at runtime.
