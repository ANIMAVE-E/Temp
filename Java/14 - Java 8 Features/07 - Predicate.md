# Predicate

*Java › Java 8 Features*

Source: https://algorithmxlr8.io/languages/java/module-14-java-8-features/predicate

Default Methods explained the mechanism, a method body living right on an interface, and why it exists. This topic is the first of four that put that mechanism to work in the exact interfaces Stream API has been quietly using all along. **Predicate<T>** is the simplest of the four: a single yes or no question asked of a value.

Predicate already appeared by name in Functional Interfaces' summary table, and it has been Stream.filter's parameter type since the very first example in Stream API. This topic gives it a full treatment: its one abstract method, the default methods built on top of it, and a real filtering example that leans on all of them together.

---

## 1. The Shape of Predicate: test(T) -> boolean

**Predicate<T>** has exactly one abstract method, **boolean test(T t)**. Given a value of type T, it answers a single yes or no question about that value and returns the answer as a boolean, nothing else. Anywhere code needs to represent a condition as a value, something that can be passed around, stored, and combined rather than written inline as an if statement, Predicate is the shape for it.

```java
public interface Predicate<T> {
    boolean test(T t); // the single abstract method

    default Predicate<T> and(Predicate<? super T> other) { /* ... */ }
    default Predicate<T> or(Predicate<? super T> other) { /* ... */ }
    default Predicate<T> negate() { /* ... */ }
}

Predicate<Integer> isEven = n -> n % 2 == 0;

System.out.println(isEven.test(4)); // true
System.out.println(isEven.test(7)); // false
```

![A value of type T flowing into a Predicate's test method, producing a boolean as the only output](images/predicate/1784291376662-841777171.png)

*Predicate takes one value and answers exactly one yes or no question about it.*

---

## 2. Testing Values Directly

Calling test directly, without any Stream involved, is often the clearest way to use a Predicate for a single check, and it reads the same way whether the condition came from a lambda, a method reference, or a variable holding either one.

```java
Predicate<String> isBlank = s -> s.trim().isEmpty();

System.out.println(isBlank.test(""));      // true
System.out.println(isBlank.test("   "));   // true
System.out.println(isBlank.test("hello")); // false
```

> **Predicate Only Reads, It Never Modifies**
>
> A well written Predicate has no side effects at all: it looks at the value it is given and returns an answer, nothing more. Consumer, covered two topics from now, is the interface built specifically for side effects; using a Predicate to also print or log something works but blurs what the code is actually for.

---

## 3. Predicate and Stream.filter: The Everyday Use Case

Stream API introduced filter as a method that keeps only the elements matching a condition, without naming the condition's type. That type is Predicate<T>: filter's full signature is **filter(Predicate<? super T> predicate)**, and every lambda or method reference passed to filter throughout this module has been building a Predicate the whole time.

```java
class Employee {
    private String name;
    private String department;
    private double salary;

    Employee(String name, String department, double salary) {
        this.name = name;
        this.department = department;
        this.salary = salary;
    }

    String getName() { return name; }
    String getDepartment() { return department; }
    double getSalary() { return salary; }
}

List<Employee> employees = List.of(
    new Employee("Nina", "Engineering", 95000),
    new Employee("Omar", "Sales", 62000),
    new Employee("Priya", "Engineering", 110000)
);

Predicate<Employee> isEngineering = e -> e.getDepartment().equals("Engineering");

List<Employee> engineers = employees.stream()
    .filter(isEngineering)  // filter's parameter type is Predicate<Employee>
    .collect(Collectors.toList());

System.out.println(engineers.size()); // 2
```

![A Stream of Employee objects flowing through filter with isEngineering, splitting into kept elements where test returned true and discarded elements where test returned false](images/predicate/1784291382314-323814626.png)

*filter passes every element to test in turn, keeping only the ones where the Predicate answers true.*

---

## 4. Combining Predicates: and, or, negate

Real conditions are rarely just one check. **and** combines two predicates so the result is true only when both are; **or** combines them so the result is true when either one is; **negate** flips a single predicate's own result. All three are default methods, built entirely on top of test exactly the way Default Methods described, and every one returns a brand new Predicate rather than modifying the originals.

```java
Predicate<Employee> isEngineering = e -> e.getDepartment().equals("Engineering");
Predicate<Employee> earnsOver100k = e -> e.getSalary() > 100000;

Predicate<Employee> seniorEngineer = isEngineering.and(earnsOver100k);
Predicate<Employee> notEngineering = isEngineering.negate();
Predicate<Employee> engineerOrHighEarner = isEngineering.or(earnsOver100k);

Employee priya = new Employee("Priya", "Engineering", 110000);
Employee omar = new Employee("Omar", "Sales", 62000);

System.out.println(seniorEngineer.test(priya)); // true
System.out.println(notEngineering.test(omar));  // true
```

| Method | Signature | Result Is True When |
|---|---|---|
| and | and(Predicate other) | Both this predicate and other return true |
| or | or(Predicate other) | Either this predicate or other returns true |
| negate | negate() | This predicate itself returns false |

![isEngineering.test and earnsOver100k.test both feeding into and, which returns true only when both of them are true](images/predicate/1784291387925-251938554.png)

*and, or, and negate each build a new Predicate on top of one or two existing ones, without changing the originals.*

> **and and or Short Circuit**
>
> isEngineering.and(earnsOver100k) never calls earnsOver100k.test at all once isEngineering.test has already returned false for a given employee, exactly like the && operator. or behaves the same way with ||, skipping the second predicate once the first has already returned true.

---

## 5. A Real Filtering Example With Combinators

A homepage that should show anything in stock and under a price cap, plus anything featured regardless of price or stock, is a natural fit for combined predicates: one small Predicate per condition, combined with and and or into one readable rule, then handed straight to filter.

```java
class Product {
    private String name;
    private double price;
    private boolean inStock;
    private boolean featured;

    Product(String name, double price, boolean inStock, boolean featured) {
        this.name = name;
        this.price = price;
        this.inStock = inStock;
        this.featured = featured;
    }

    String getName() { return name; }
    double getPrice() { return price; }
    boolean isInStock() { return inStock; }
    boolean isFeatured() { return featured; }
}

List<Product> products = List.of(
    new Product("Headphones", 79.99, true, false),
    new Product("Laptop Stand", 45.00, false, false),
    new Product("Desk Lamp", 129.00, true, false),
    new Product("Sticker Pack", 5.00, true, true)
);

Predicate<Product> inStock = Product::isInStock;
Predicate<Product> under100 = pr -> pr.getPrice() < 100;
Predicate<Product> featured = Product::isFeatured;

Predicate<Product> showOnHomepage = inStock.and(under100).or(featured);

List<Product> homepage = products.stream()
    .filter(showOnHomepage)
    .collect(Collectors.toList());

homepage.forEach(pr -> System.out.println(pr.getName()));
// Headphones
// Sticker Pack
```

![A list of Product objects flowing through the combined predicate inStock.and(under100).or(featured), splitting into products shown on the homepage and products filtered out](images/predicate/1784291397140-234329601.png)

*Small single purpose predicates combine into one readable business rule, then plug directly into filter unchanged.*

---

## 6. Predicate Powers removeIf Too

filter is not the only place a Predicate shows up. **Collection.removeIf(Predicate<? super E> filter)** deletes every element matching the given condition in place, and it is itself a default method, added to Collection for exactly the reason Default Methods explained: every List and Set implementation gained a working removal by condition method without a single line of new code.

```java
List<Integer> scores = new ArrayList<>(List.of(85, -1, 92, -5, 78));

Predicate<Integer> isInvalid = n -> n < 0;

scores.removeIf(isInvalid); // removeIf is itself a default method on Collection

System.out.println(scores); // [85, 92, 78]
```

![The Collection interface's default removeIf method reaching every List and Set implementer, and internally calling a Predicate's test method to decide what to delete](images/predicate/1784291399203-692010059.png)

*removeIf is another default method built the same way forEach was, and it takes a Predicate to decide what stays.*

> **removeIf Is Where Predicate Meets Default Methods**
>
> Collection.removeIf is a default method added in Java 8, giving every existing List and Set implementation, ArrayList, LinkedList, HashSet, and every third party collection class, a working removal method without forcing any of them to add one by hand.

---

## 7. Key Takeaways

- **Predicate<T>** has one abstract method, test(T) -> boolean, representing a yes or no condition on a value of type T.
- Stream.filter's parameter type is Predicate<T>, the same connection covered back in Stream API, just given its own full name here.
- **and**, **or**, and **negate** are default methods, built on top of test exactly the way Default Methods explained: each one returns a brand new Predicate combining the originals, without changing them.
- and and or short circuit, skipping the second predicate once the first has already decided the result, exactly like && and ||.
- Collection.removeIf(Predicate) is another default method built on the same idea, giving every List and Set implementation a working removal by condition method for free.
- Function, Consumer, and Supplier, covered next, round out java.util.function's core interfaces, each shaped around a different piece of behavior: transforming a value, consuming a value, or producing one.
