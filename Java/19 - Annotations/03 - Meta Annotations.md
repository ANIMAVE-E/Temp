# Meta Annotations

*Java › Annotations*

Source: https://algorithmxlr8.io/languages/java/module-19-annotations/meta-annotations

Custom Annotations built a two element @Author annotation, walked it onto PayrollService, and then delivered a deliberately underwhelming verdict: compiling and applying a brand new annotation, by itself, changes nothing about how a program runs.  
This topic is about the specific, small set of annotations that fix exactly that, not by adding new behavior to @Author directly, but by describing @Author to the compiler and the JVM more precisely.

These are called **meta-annotations**, annotations that apply to an annotation type declaration itself rather than to ordinary code, and all four this topic covers live in java.lang.annotation, right alongside the Annotation interface every custom annotation implicitly extends.

---

## 1. What Makes an Annotation a Meta-Annotation

A meta-annotation is placed directly above an @interface declaration, describing the annotation type being declared, rather than above a class, method, or field describing that piece of ordinary code.  
@Author itself sits at the base level, attached to PayrollService, an ordinary class. Meta-annotations sit one level up, attached to @interface Author itself.

![Meta level annotations sit on Author's own declaration and govern how the base level Author annotation can be used on ordinary code like PayrollService](images/meta-annotations/1784366055618-115019549.png)

*Two different levels, one annotation type, and one specific class using it.*

Four meta-annotations matter for everyday use: @Retention, @Target, @Documented, and @Inherited.  
Each answers a different question about how an annotation type behaves, and none of them change what elements the annotation carries or what values it holds.

---

## 2. @Retention, Deciding How Long an Annotation Survives

**@Retention** takes a single RetentionPolicy value and decides how far past compilation @Author's presence actually survives. There are exactly three values, and the difference between them is the single most important fact in this entire topic.

| RetentionPolicy | Survives Past Compilation? | Visible to Reflection at Runtime? |
|---|---|---|
| SOURCE | No, discarded entirely once compilation finishes | No |
| CLASS | Yes, written into the .class file | No, the JVM does not expose it through reflection |
| RUNTIME | Yes, written into the .class file | Yes, fully readable through java.lang.reflect |

![SOURCE retention is discarded before the class file exists, CLASS retention reaches the class file but stays invisible to reflection, RUNTIME retention reaches all the way to reflection](images/meta-annotations/1784366057480-362121830.png)

*Only one of these three destinations is actually reachable from reflection code.*

```java
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;

@Retention(RetentionPolicy.RUNTIME)
public @interface Author {
    String name();
    String date() default "unspecified";
}
```

> **Without @Retention, the Default Is CLASS, Not SOURCE**
>
> It is easy to assume an annotation with no @Retention at all simply disappears the moment compilation finishes, the same way @Override does. It does not, the default retention policy for any annotation type that omits @Retention entirely is CLASS: written into the class file but never exposed to reflection. Either way, without RUNTIME retention, reflection code calling getAnnotation on the class always gets back null, an annotation is genuinely useless at runtime without it.

---

## 3. @Target, Restricting Where an Annotation Can Be Applied

**@Target** takes one or more ElementType values and restricts which kinds of declarations the annotation is even legal to attach to.  
Leaving @Target off entirely means the annotation can be attached to almost any declaration, methods, fields, parameters, local variables, all of it, which for @Author makes little sense since an author only ever really describes a class.

| ElementType | Allows the Annotation On |
|---|---|
| TYPE | Classes, interfaces, enums, and other annotation types |
| METHOD | Methods |
| FIELD | Fields |
| CONSTRUCTOR | Constructors |
| PARAMETER | Method or constructor parameters |
| LOCAL_VARIABLE | Local variables inside a method body |

```java
import java.lang.annotation.ElementType;
import java.lang.annotation.Target;

@Target(ElementType.TYPE)
public @interface Author {
    String name();
    String date() default "unspecified";
}
```

With @Target(ElementType.TYPE) in place, @Author on PayrollService still compiles exactly as before, PayrollService is a class, one of the declarations TYPE allows.  
Attaching @Author to a single method instead now fails to compile, ElementType.TYPE simply does not include METHOD.

```java
public class ReportGenerator {
    @Author(name = "Grace Hopper")
    void generateReport() {
        // compile error: annotation type not applicable to this kind of declaration
    }
}
```

![Target restricted to TYPE allows Author on the PayrollService class but blocks it on the generateReport method](images/meta-annotations/1784366059112-708370323.png)

*The same annotation, legal in one place and a compile error in another, purely because of where it is attached.*

---

## 4. @Documented, Making an Annotation Show Up in Generated Docs

**@Documented** is the simplest of the four: it tells Javadoc to include the annotation itself in the generated documentation for any element it is attached to.  
Without it, Javadoc quietly leaves the annotation out of the generated page entirely, even though the annotation is right there in the source.

```java
import java.lang.annotation.Documented;

@Documented
public @interface Author {
    String name();
    String date() default "unspecified";
}
```

> **Purely About Generated Documentation, Nothing Else**
>
> @Documented has zero effect on compilation and zero effect on reflection, adding or removing it changes nothing about how @Author behaves at runtime. Its entire job is making sure anyone reading generated API docs for PayrollService can actually see that the class carries an Author annotation, instead of that fact being invisible outside the source file.

---

## 5. @Inherited, Letting Subclasses Pick Up a Class Level Annotation

By default, a subclass does not automatically carry its superclass's annotations, even one declared with @Target(ElementType.TYPE).  
Reflecting on the subclass and asking for @Author back returns null unless the subclass repeats the annotation itself.

**@Inherited** changes that, for class level annotations specifically. Once @Author is marked @Inherited, a subclass that carries no @Author of its own is treated, purely for annotation lookups, as if it inherited its superclass's exact @Author instance.

```java
import java.lang.annotation.Inherited;

@Inherited
@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.TYPE)
public @interface Author {
    String name();
    String date() default "unspecified";
}

@Author(name = "Grace Hopper", date = "2024-01-15")
public class PayrollService {
}

public class ContractorPayrollService extends PayrollService {
    // declares no Author of its own, but reflection now reports Grace Hopper's Author anyway
}
```

![ContractorPayrollService extends PayrollService, without Inherited a lookup on it returns null, with Inherited it returns the superclass Author](images/meta-annotations/1784366060721-900818951.png)

*The subclass never wrote a single line about Author, and reflection still finds one, because of exactly one meta-annotation.*

> **@Inherited Only Reaches Superclasses, Never Interfaces**
>
> This meta-annotation has no effect at all if the annotation is used on anything other than a class, and it only causes lookups to walk up a chain of superclasses. An interface implemented by a class, even one carrying the exact same annotation, is never consulted this way.

---

## 6. Fixing @Author to Actually Work at Runtime

Every meta-annotation this topic covered stacks onto one single declaration, giving @Author everything Custom Annotations left it missing.

```java
import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Inherited;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

@Documented
@Inherited
@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.TYPE)
public @interface Author {
    String name();
    String date() default "unspecified";
}

@Author(name = "Grace Hopper", date = "2024-01-15")
public class PayrollService {
    // payroll calculation logic lives here
}
```

![Author stacked with Retention RUNTIME, Target TYPE, Documented, and Inherited, each meta-annotation controlling a different aspect of its behavior](images/meta-annotations/1784366063865-706764904.png)

*Four small annotations, four completely different jobs, all pointed at the exact same declaration.*

Running a program that simply creates a PayrollService still prints nothing new, that has not changed, meta-annotations only describe how @Author is allowed to behave, they do not go looking for it themselves.  
What has changed is that @Author is now genuinely retrievable: reflection code asking the class object for its Author annotation, RUNTIME retention, gets a real answer back instead of null, restricted correctly to classes, ElementType.TYPE, showing up in generated docs, @Documented, and inherited automatically by any subclass, @Inherited. Reflection with Annotations, next and last in this module, is exactly that reflection code.

---

## 7. Key Takeaways

- A **meta-annotation** applies to an annotation type declaration itself, not to ordinary code, and all four covered here live in java.lang.annotation.
- **@Retention** decides how long an annotation survives: SOURCE discards it after compiling, CLASS keeps it in the class file but hidden from reflection, RUNTIME keeps it fully readable at runtime. Without RUNTIME, an annotation is useless to reflection.
- **@Target** restricts which kinds of declarations an annotation may legally attach to, using ElementType values like TYPE, METHOD, and FIELD.
- **@Documented** makes an annotation show up in generated Javadoc, with zero effect on compilation or runtime behavior.
- **@Inherited** lets a subclass be treated as carrying its superclass's class level annotation automatically, without repeating it, though it never reaches interfaces.
- @Author now carries RUNTIME retention, a TYPE target, Documented, and Inherited, everything it needs to actually be read. Reflection with Annotations, next, is the topic that finally reads it.
