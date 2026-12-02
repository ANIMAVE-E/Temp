# Consumer

*Java › Java 8 Features*

Source: https://algorithmxlr8.io/languages/java/module-14-java-8-features/consumer

Predicate answers a yes or no question; Function transforms a value into another value. **Consumer<T>** does neither. It takes a value and performs an action with it, returning nothing at all, purely for the **side effect**: printing, logging, saving, updating something outside itself.

Consumer has actually been in use since the very first Stream API example, every System.out::println passed to forEach has been building a Consumer without ever being named as one. This topic names it properly: its one abstract method, its single default method andThen, and the real side effect work it is built for.

---

## 1. The Shape of Consumer: accept(T) -> void

**Consumer<T>** has exactly one abstract method, **void accept(T t)**. It takes a value of type T and returns nothing, the void return type is the entire point: a Consumer exists to do something with a value, not to hand back a new one. That is what separates it from Function, which always returns a result.

```java
public interface Consumer<T> {
    void accept(T t); // the single abstract method, returns nothing

    default Consumer<T> andThen(Consumer<? super T> after) { /* ... */ }
}

Consumer<String> printer = s -> System.out.println(s);

printer.accept("Hello, Consumer!"); // Hello, Consumer!
```

![A value of type T flowing into a Consumer's accept method, producing no return value at all, only a side effect](images/consumer/1784291533111-315115218.png)

*Consumer performs an action with a value and hands nothing back, in contrast to Function which always returns a result.*

---

## 2. Consumer and Stream.forEach: The Everyday Use Case

forEach's full signature is **forEach(Consumer<? super T> action)**. Every System.out::println passed to forEach throughout this module, going all the way back to Stream API's very first example, has been building a Consumer<T> the entire time, supplied as a bound method reference, tied to the System.out object, exactly as Method References described.

```java
List<String> names = List.of("Alice", "Bob", "Charlotte");

Consumer<String> printer = System.out::println; // a method reference targeting Consumer<String>

names.forEach(printer); // forEach's parameter type is Consumer<T>
// Alice
// Bob
// Charlotte
```

![A Stream of String names flowing through forEach with printer, calling accept once per name in turn with no value returned](images/consumer/1784291535053-454037141.png)

*forEach calls accept once per element and collects nothing back, since Consumer never produces a result to gather.*

> **Consumer Has Been Hiding in Plain Sight**
>
> Every System.out::println passed to forEach across every topic so far in this module has quietly been a Consumer. Naming the interface now just makes explicit a type that has already been doing real work since Stream API's first example.

---

## 3. Consumer for Side Effects Beyond Printing

Printing is the easiest Consumer to demonstrate, but it is far from the only side effect worth performing. Appending to a log, saving a record, or updating a running total are all equally valid jobs for a Consumer, anywhere the goal is to act on a value rather than transform it into something new.

```java
List<String> auditLog = new ArrayList<>();

Consumer<String> logAction = action -> auditLog.add("LOGGED: " + action);

logAction.accept("user logged in");
logAction.accept("order placed");

System.out.println(auditLog);
// [LOGGED: user logged in, LOGGED: order placed]
```

![A Consumer's accept method being called, growing an external audit log list by one entry each time](images/consumer/1784291536751-762396920.png)

*A Consumer's real job is often to change something outside itself, here an external list, rather than to print.*

---

## 4. Chaining Consumers: andThen

**andThen** is Consumer's one default method: printer.andThen(logger) returns a new Consumer that runs printer's accept first, then logger's accept, both on the **exact same input value**. That is a real difference from Function.andThen, which passes the first function's output into the second, Consumer.andThen passes the identical original value to both, since neither accept call returns anything to hand off.

```java
List<String> auditLog = new ArrayList<>();

Consumer<String> printer = s -> System.out.println("PRINT: " + s);
Consumer<String> logger = s -> auditLog.add("LOG: " + s);

Consumer<String> printThenLog = printer.andThen(logger);

printThenLog.accept("checkout completed");
// prints: PRINT: checkout completed
// and appends "LOG: checkout completed" to auditLog
```

![The same input value flowing into both printer.accept and logger.accept in sequence, printer running first, both completing without passing any result forward](images/consumer/1784291538313-800261198.png)

*Consumer.andThen runs both actions on the identical input, unlike Function.andThen which passes a result from one step to the next.*

> **andThen Runs Both Actions on the Same Input**
>
> printer.andThen(logger) never passes printer's output anywhere, because accept has no output to pass. Both printer and logger independently receive the original value that was handed to printThenLog.accept, just one after the other.

---

## 5. A Real Multi-Step Side Effect Pipeline

Processing an order for real often means several independent side effects on the same object: print a receipt, write an audit entry, update a running revenue total. Chaining three small consumers with andThen keeps each concern in its own lambda while still running them together with a single forEach call.

```java
class Order {
    private String id;
    private double total;

    Order(String id, double total) {
        this.id = id;
        this.total = total;
    }

    String getId() { return id; }
    double getTotal() { return total; }
}

List<String> auditLog = new ArrayList<>();
double[] revenueTotal = { 0.0 }; // effectively final holder, mutated inside a lambda

Consumer<Order> printReceipt = order ->
    System.out.println("Receipt " + order.getId() + ": $" + order.getTotal());

Consumer<Order> logToAudit = order ->
    auditLog.add("Processed order " + order.getId());

Consumer<Order> addToRevenue = order ->
    revenueTotal[0] += order.getTotal();

Consumer<Order> processOrder = printReceipt
    .andThen(logToAudit)
    .andThen(addToRevenue);

List<Order> orders = List.of(new Order("A1", 45.00), new Order("A2", 89.50));

orders.forEach(processOrder);

System.out.println(revenueTotal[0]); // 134.5
```

![An Order object flowing through printReceipt, then logToAudit, then addToRevenue in sequence, each performing its own independent side effect](images/consumer/1784291539995-244203233.png)

*Three small consumers, each with one job, chain into one processing step with andThen, run over every order with forEach.*

> **Lambdas Can Only Capture Effectively Final Variables**
>
> A lambda cannot reassign a local variable from its enclosing scope, only read a variable that is effectively final. revenueTotal is a one element array rather than a plain double specifically to sidestep that restriction: the array reference itself never changes, only the value stored inside it does.

---

## 6. Consumer Contrasted With Function

Function and Consumer share the same one argument shape but diverge on the single detail that matters most: whether anything comes back out. Keeping that distinction sharp avoids a common mistake, reaching for a Function when the code has no actual result to return, or a Consumer when a result was needed after all.

| Aspect | Function | Consumer |
|---|---|---|
| Abstract method | R apply(T t) | void accept(T t) |
| Returns a value | Yes, of type R | No, always void |
| Typical Stream method | map | forEach |
| Purpose | Transform a value into another value | Perform an action, a side effect, with a value |

---

## 7. Key Takeaways

- **Consumer<T>** has one abstract method, accept(T) -> void, representing an action performed with a value rather than a value produced from one.
- Stream.forEach's parameter type is Consumer<T>; every System.out::println passed to forEach throughout this module has quietly been a Consumer the whole time.
- Unlike Function.andThen, Consumer.andThen runs both actions on the exact same input value in sequence, since neither accept call returns anything to hand off.
- Side effects like appending to a list, logging, or updating a running total are Consumer's actual purpose; reaching for a Predicate or Function to do the same thing means returning a value nobody asked for.
- Lambdas can only read effectively final variables from their enclosing scope, so mutating something like a running total from inside a Consumer usually means wrapping it in a one element array or a small holder object.
- Supplier, covered next and the last interface in this module, flips Consumer's shape completely: no input at all, just a value produced on demand.
