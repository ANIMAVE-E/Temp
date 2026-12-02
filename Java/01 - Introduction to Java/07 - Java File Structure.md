# Java File Structure

*Java › Introduction to Java*

Source: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/java-file-structure

Writing First Program already showed you a single, tiny file with one class. Real Java files almost always carry more: a package declaration, a handful of imports, and sometimes more than one class living side by side.  
This topic covers the fixed rules Java enforces about what goes where in a source file, and the conventions experienced developers follow even when the compiler would happily accept something looser.

---

## 1. The Fixed Order of a Java File

A .java file is not a free-for-all, the compiler expects its contents in a strict order. If a package statement is present, it must be the very first non-comment line in the file. Import statements, if any, come next. Only after that can any class, interface, enum, or record declaration appear.

![A Java file is always ordered: an optional package statement first, then zero or more imports, then the type declarations](images/java-file-structure/1784203155974-975255037.png)

*Reversing this order is a compile error, not a style warning, javac will reject an import statement written after a class declaration.*

```java
package com.algoxlr8.billing;

import java.util.Scanner;

public class Billing {
    public static void main(String[] args) {
        System.out.println("Billing started");
    }
}
```

---

## 2. Package Declarations

A **package** is a namespace, a way of grouping related classes together and avoiding name collisions between classes written by different teams or libraries. Two different classes can both be named **Billing** as long as they live in different packages.  
By convention, package names are all lowercase and follow a reversed domain name pattern, which is what keeps large, multi-team codebases from ever colliding on a class name.

![The package statement com.algoxlr8.billing corresponds to the directory path com/algoxlr8/billing on disk](images/java-file-structure/1784203157937-325057145.png)

*Each dot in the package name becomes a folder separator, this is not a coincidence, it is how the JVM locates compiled classes at run time.*

> **The default package**
>
> A file with no package statement at all belongs to the unnamed, or default, package. This is fine for tiny practice scripts, but real projects avoid it: classes in the default package cannot be imported by classes that do live in a named package.

> **Directory structure and javac -d**
>
> javac does not strictly require your source file to physically sit inside a matching folder just to compile it, but the resulting .class file must end up in a directory structure that matches its declared package for other code to find it later. Running javac -d out Billing.java creates that matching structure inside out automatically.

---

## 3. Import Statements

An **import** statement lets you refer to a class from another package by its short name instead of its full, package qualified name. Without it, using Scanner would require writing java.util.Scanner every single time.

![Three forms of import: a single type import, a wildcard import for an entire package, and a static import for one static member](images/java-file-structure/1784203159814-39804891.png)

*A wildcard import only reaches types directly inside that package, it never reaches classes in a sub-package, even one that sounds related.*

```java
import java.util.Scanner;
import java.util.*;
import static java.lang.Math.PI;

public class Circle {
    public static void main(String[] args) {
        double area = PI * 4 * 4;
        System.out.println(area);
    }
}
```

- **Single type import**: brings in exactly one named class or interface, the clearest and most common choice.
- **Wildcard import**: brings in every public top level type in that one package, convenient but can make it less obvious where a name came from.
- **Static import**: brings in a static member (a field or method) so you can use it directly, without prefixing it with the class name.

> **java.lang needs no import**
>
> Classes in the java.lang package, including String, System, Math, Integer, and Object, are automatically available in every Java file with no import statement required. Every other package, including java.util, always needs an explicit import.

---

## 4. One Public Class Per File, Revisited

Writing First Program introduced the rule that a public class must be saved in a file with an identical name. The fuller version of that rule: a file may contain **at most one** public top level class, but it is allowed to have **zero**, and if it has one, the filename must match it exactly.

![A file can contain one public class plus any number of package private helper classes; only the public one constrains the filename](images/java-file-structure/1784203162047-506166440.png)

*The helper classes here have no access modifier at all, which makes them package private, visible only to other classes in the same package.*

| Number of public classes in a file | Filename requirement |
|---|---|
| Zero | The filename can be anything ending in .java. |
| One | The filename must exactly match that public class name, including capitalization. |
| More than one | Not allowed, javac reports a compile error. |

---

## 5. Multiple Classes in One File

A single .java file is allowed to declare several top level classes, as long as no more than one of them is public. This is genuinely useful when a small helper class exists purely to support the main one and has no reason to be used anywhere else.

```java
public class Billing {
    public static void main(String[] args) {
        LineItem item = new LineItem("Notebook", 3, 120.0);
        System.out.println(item.total());
    }
}

class LineItem {
    String name;
    int quantity;
    double unitPrice;

    LineItem(String name, int quantity, double unitPrice) {
        this.name = name;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
    }

    double total() {
        return quantity * unitPrice;
    }
}
```

![Compiling Billing.java, which contains three classes, produces three separate .class files: one per class](images/java-file-structure/1784203163847-740074660.png)

*Each top level class always gets its own .class file when compiled, regardless of how many classes shared the same source file.*

> **When this pattern is worth using**
>
> Bundling a tiny, tightly coupled helper class in the same file as the class that uses it can keep related code together. Most real codebases still prefer one class per file once a class grows beyond a handful of lines, since it makes files easier to find by name.

---

## 6. Naming Conventions Across a File

None of the naming conventions below are enforced by the compiler, javac will happily compile a class named lowercaseclass or a package named MyPackage. They are conventions the entire Java ecosystem follows, and code that breaks them looks immediately unfamiliar to any other Java developer.

![Packages are all lowercase, classes use PascalCase, variables and methods use camelCase, and constants use UPPER_SNAKE_CASE](images/java-file-structure/1784203165836-435028592.png)

*These four conventions apply consistently across the entire Java standard library itself, which is exactly why they became the community standard.*

| Construct | Convention | Example |
|---|---|---|
| Package | All lowercase, reverse domain style | com.algoxlr8.dsa |
| Class or interface | PascalCase (UpperCamelCase) | BankAccount, Runnable |
| Method or variable | camelCase | calculateInterest, totalAmount |
| Constant (static final) | UPPER_SNAKE_CASE | MAX_RETRIES, DEFAULT_TIMEOUT |
| Source file | Matches its public class exactly, plus .java | BankAccount.java |

---

## 7. Putting It All Together

Here is a complete, realistic file that uses every rule from this topic at once: a package declaration, two imports, one public class matching the filename, and a small package private helper class beneath it.

```java
package com.algoxlr8.billing;

import java.util.Scanner;
import java.time.LocalDate;

public class InvoicePrinter {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        System.out.print("Enter amount: ");
        double amount = scanner.nextDouble();

        Invoice invoice = new Invoice(amount, LocalDate.now());
        System.out.println(invoice.summary());

        scanner.close();
    }
}

class Invoice {
    double amount;
    LocalDate date;

    Invoice(double amount, LocalDate date) {
        this.amount = amount;
        this.date = date;
    }

    String summary() {
        return "Invoice for " + amount + " on " + date;
    }
}
```

That file compiles into two class files, **InvoicePrinter.class** and **Invoice.class**, both placed inside a com/algoxlr8/billing directory once compiled with the matching output structure, and only **InvoicePrinter** can ever be referenced from outside this package.

---

## 8. Key Takeaways

- A Java file follows a fixed order: an optional **package** statement first, then any **import** statements, then type declarations, in that order and no other.
- A package groups related classes and maps directly onto a directory structure, all lowercase and typically reverse domain style.
- Imports come in three forms: single type, wildcard, and static, and everything in **java.lang** is available with no import at all.
- A file may contain zero or one public top level class, plus any number of package private helper classes, but the filename only ever has to match the public one.
- Every top level class, public or not, compiles into its own separate .class file.
- Package, class, method, variable, and constant names each follow their own well established convention: lowercase, PascalCase, camelCase, and UPPER_SNAKE_CASE respectively.
