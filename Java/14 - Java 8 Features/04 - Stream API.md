# Stream API

*Java › Java 8 Features*

Source: https://algorithmxlr8.io/languages/java/module-14-java-8-features/stream-api

The three previous topics built a small toolkit in order: a compact syntax for writing behavior inline, Lambda Expressions; the interface shape that behavior can target, Functional Interfaces; and a shorthand for lambdas that just call something that already exists, Method References. The **Stream API** is where that toolkit gets used constantly, as the parameters to a small set of operations for processing a sequence of data.

Nothing about a stream introduces a new way of writing behavior, every operation covered in this topic simply accepts a Predicate, Function, Comparator, or Consumer, exactly the functional interfaces from two topics ago, filled in with a lambda or a method reference exactly as the previous two topics wrote them. What is genuinely new here is the **pipeline model** streams process data through, and that is this topic's real focus.

---

## 1. What a Stream Is, and Is Not: A Pipeline, Not a Data Structure

A java.util.stream.Stream<T> represents a sequence of elements to be processed, but it does not **store** any of them. A List holds its elements in memory for as long as the list exists; a stream holds nothing, it describes a sequence of operations to run over elements that live somewhere else, most often a List or an array that already exists.

That distinction has a concrete consequence: a stream can only be traversed **once**. The moment a terminal operation runs, covered fully in section 4, the stream is considered consumed, and calling a second terminal operation on the same stream reference throws an exception rather than running again from the start.

```java
List<String> names = List.of("Alice", "Bob", "Charlie");
Stream<String> stream = names.stream();

stream.forEach(System.out::println); // consumes the stream

// stream.forEach(System.out::println);
// throws IllegalStateException: stream has already been operated upon or closed
```

![A List holding its elements in stored memory, with a stream created from it shown as a transient pipeline over that data rather than a copy of it](images/stream-api/1784290558407-336208282.png)

*A stream is a description of work to do over a source's elements, not a container that holds those elements itself.*

> **Streams Cannot Be Reused**
>
> Unlike a List, a Stream reference is good for exactly one terminal operation. Needing to process the same source twice means calling names.stream() again to build a fresh stream, not reusing a stream variable that has already run a terminal operation.

---

## 2. The Three-Stage Pipeline: Source, Intermediate Operations, Terminal Operation

Every stream pipeline has the same three-stage shape. A **source** produces the stream, most often a collection's own stream method, or Arrays.stream for an array, or Stream.of for a handful of literal values. Zero or more **intermediate operations** are chained onto it, each returning a new Stream, building up a description of work without running any of it yet. Exactly one **terminal operation** ends the chain, and only that call actually triggers the source to be traversed.

```java
List<String> names = List.of("Alice", "Bob", "Charlie", "Dave");

long countOfLongNames = names.stream()   // source
    .filter(name -> name.length() > 3)   // intermediate
    .map(String::toUpperCase)            // intermediate
    .count();                            // terminal

System.out.println(countOfLongNames); // 3
```

| Stage | Examples | Returns |
|---|---|---|
| Source | list.stream(), Arrays.stream(array), Stream.of(values) | A Stream |
| Intermediate operation | filter, map, sorted, distinct | A new Stream, built lazily |
| Terminal operation | collect, forEach, reduce, count | A result value or a side effect, and consumes the stream |

![A source becoming a Stream, flowing through chained intermediate operations like filter, map, and sorted that run lazily, ending at a terminal operation like collect, forEach, or reduce that finally triggers execution](images/stream-api/1784290560245-616643452.png)

*A stream pipeline always has exactly this shape: one source, any number of lazy intermediate steps, and one terminal operation that runs everything.*

---

## 3. Common Intermediate Operations: filter, map, sorted, distinct

**filter** takes a Predicate<T> and keeps only the elements that satisfy it, discarding the rest. **map** takes a Function<T, R> and transforms every element into something else, possibly of an entirely different type, one output for every input. Both return a new Stream, ready for the next operation in the chain.

**sorted** orders the stream's elements, either by their natural ordering, if the element type implements Comparable, or by an explicit Comparator<T> supplied to it. **distinct** removes duplicates, deciding what counts as a duplicate using each element's own equals method.

```java
List<Integer> numbers = List.of(6, 2, 4, 2, 1, 5, 6, 3);

List<Integer> result = numbers.stream()
    .filter(n -> n % 2 == 0)   // keep even numbers: 6, 2, 4, 2, 6
    .distinct()                // remove duplicates: 6, 2, 4
    .map(n -> n * n)           // square each: 36, 4, 16
    .sorted()                  // natural order: 4, 16, 36
    .collect(Collectors.toList());

System.out.println(result); // [4, 16, 36]
```

![A source of numbers 1 through 6 flowing through a filter that keeps only even numbers, followed by a map that squares each remaining number](images/stream-api/1784290561874-917179242.png)

*filter narrows the stream down to matching elements; map transforms each surviving element into a new value.*

| Operation | Signature | What It Does |
|---|---|---|
| filter | filter(Predicate<T> predicate) | Keeps only elements matching the given condition |
| map | map(Function<T, R> mapper) | Transforms each element into a new value, possibly a new type |
| sorted | sorted() or sorted(Comparator<T> comparator) | Orders elements naturally, or by the given comparator |
| distinct | distinct() | Removes duplicates, using each element's own equals method |

> **distinct Depends on equals and hashCode**
>
> Calling distinct on a stream of custom objects, an Order or a Person, only removes duplicates correctly if that class has overridden equals and hashCode. Without an override, distinct falls back to Object's default identity comparison, and two objects with identical field values but different identities are treated as different elements entirely.

---

## 4. Common Terminal Operations: collect, forEach, reduce, count

**collect** is the most frequently used terminal operation: it gathers the stream's elements into a result container, most often Collectors.toList or Collectors.toSet. **forEach** performs a given action, a Consumer<T>, once per element, for a side effect like printing, and returns nothing at all.

**reduce** combines every element into a single value using an accumulator function, optionally starting from a supplied identity value. **count** simply returns how many elements reached the terminal operation, as a long.

```java
List<Integer> numbers = List.of(1, 2, 3, 4, 5);

List<Integer> doubled = numbers.stream()
    .map(n -> n * 2)
    .collect(Collectors.toList());          // [2, 4, 6, 8, 10]

numbers.stream().forEach(System.out::println); // prints each number, no result value

int sum = numbers.stream()
    .reduce(0, (a, b) -> a + b);            // identity 0, combines pairwise
System.out.println(sum);                    // 15

long total = numbers.stream().count();
System.out.println(total);                  // 5
```

| Operation | Returns | What It Does |
|---|---|---|
| collect | A List, Set, or other container | Gathers stream elements into a result container |
| forEach | Nothing, void | Performs an action per element, purely for side effects |
| reduce | A single combined value | Combines every element into one value with an accumulator |
| count | A long | Counts how many elements reached the terminal operation |

![A Stream ready for a terminal operation branching four ways: collect gathering into a List or Set, forEach performing an action per element, reduce combining every element into one value, and count returning how many elements there are](images/stream-api/1784290563441-340364352.png)

*Every terminal operation both consumes the stream and produces something different: a container, a side effect, a single value, or a count.*

> **reduce Without an Identity Returns an Optional**
>
> Calling reduce with only an accumulator and no starting identity value, numbers.stream().reduce((a, b) -> a > b ? a : b), returns Optional<T> instead of T directly, since an empty stream would have no value to produce at all. The next topic, Optional, covers exactly this wrapper and how to use it safely.

---

## 5. Lazy Evaluation: Nothing Runs Until a Terminal Operation Arrives

Intermediate operations do not run when they are called. Calling filter or map only records what should eventually happen, building up a description of the pipeline, without touching a single element of the source yet. That description only turns into real work the instant a terminal operation is called.

Streams also process one element through the **entire** pipeline at a time, rather than running filter across every element before starting map. Printing from inside each lambda below makes both facts visible directly: nothing prints until forEach runs, and after that, filtering and mapping messages interleave per element instead of appearing as two separate batches.

```java
List<String> names = List.of("Alice", "Bob", "Charlie");

Stream<String> pipeline = names.stream()
    .filter(name -> {
        System.out.println("filtering " + name);
        return name.length() > 3;
    })
    .map(name -> {
        System.out.println("mapping " + name);
        return name.toUpperCase();
    });

System.out.println("pipeline built, nothing has run yet");

pipeline.forEach(System.out::println);

// output:
// pipeline built, nothing has run yet
// filtering Alice
// mapping Alice
// ALICE
// filtering Bob
// filtering Charlie
// mapping Charlie
// CHARLIE
```

![filter and map being called and only building a recipe with nothing iterated yet, followed by forEach as the terminal operation that finally makes the pipeline run one element at a time](images/stream-api/1784290564940-349789130.png)

*Intermediate operations only describe work; a terminal operation is what actually walks the source, one element through the whole pipeline at a time.*

> **A Pipeline With No Terminal Operation Does Nothing**
>
> names.stream().filter(name -> name.length() > 3); by itself compiles cleanly, produces no error, and does absolutely nothing at runtime, since a Stream with no terminal operation never actually traverses its source. This is a common early mistake: the fix is always to end the chain with a terminal operation like collect, forEach, or count.

---

## 6. A Real Multi-Step Pipeline

Order below models a real, if small, business scenario: given a list of orders, find the completed ones worth more than fifty dollars, list them most expensive first, and format each as a short summary line. Every stage from sections 2 through 4 shows up in one pipeline here, chained together.

```java
class Order {
    private String item;
    private double price;
    private String status;

    Order(String item, double price, String status) {
        this.item = item;
        this.price = price;
        this.status = status;
    }

    String getItem() { return item; }
    double getPrice() { return price; }
    String getStatus() { return status; }
}

List<Order> orders = List.of(
    new Order("Keyboard", 45.00, "COMPLETED"),
    new Order("Monitor", 199.99, "COMPLETED"),
    new Order("Mouse", 25.00, "CANCELLED"),
    new Order("Desk", 149.50, "COMPLETED"),
    new Order("Chair", 89.00, "PENDING")
);

List<String> summary = orders.stream()
    .filter(order -> order.getStatus().equals("COMPLETED"))
    .filter(order -> order.getPrice() > 50)
    .sorted(Comparator.comparingDouble(Order::getPrice).reversed())
    .map(order -> order.getItem() + ": $" + order.getPrice())
    .collect(Collectors.toList());

summary.forEach(System.out::println);
// Monitor: $199.99
// Desk: $149.5
```

![A list of Order objects filtered down to completed orders, filtered again by price above fifty, sorted by price descending, mapped into formatted item and price text, and collected into a List of String](images/stream-api/1784290566537-182246104.png)

*Five chained operations, two filters, a sort, a map, and a collect, express the entire business rule as one readable pipeline.*

> **Comparator.comparingDouble Plus Method References**
>
> Comparator.comparingDouble(Order::getPrice) builds a Comparator<Order> from a method reference in one line, and reversed, a default method covered back in Functional Interfaces, flips it to descending order without writing a compare method by hand at all.

---

## 7. Streams Are Built on Lambdas, Functional Interfaces, and Method References

Nothing in this topic introduced a new way to write behavior. filter's parameter type is Predicate<T>, map's is Function<T, R>, sorted's is Comparator<T>, forEach's is Consumer<T>, every one of them a functional interface from two topics ago, and every lambda or method reference passed into one of them follows exactly the rules Lambda Expressions and Method References already covered.

Order::getPrice in section 6 is a kind three method reference, an unbound instance method, exactly as defined in Method References; name -> name.length() > 3 in section 5 is an ordinary lambda targeting Predicate<String>. The Stream API adds a pipeline model for processing a sequence of data; it borrows every single piece of behavior-writing machinery straight from the previous two topics.

| Stream Operation | Functional Interface Parameter | Introduced In |
|---|---|---|
| filter | Predicate<T> | Functional Interfaces |
| map | Function<T, R> | Functional Interfaces |
| sorted | Comparator<T> | Functional Interfaces, used with a lambda in Lambda Expressions |
| forEach | Consumer<T> | Functional Interfaces |
| reduce | BinaryOperator<T> | Functional Interfaces |

![Stream operations like filter, map, sorted, and forEach each expecting a functional interface parameter, filled in by a lambda or method reference, the same Predicate, Function, Comparator, and Consumer types covered in Functional Interfaces](images/stream-api/1784290568075-884194801.png)

*Every stream operation is just a method whose parameter happens to be a functional interface; the Stream API supplies the pipeline, the previous two topics supply everything that fills each step in.*

---

## 8. Key Takeaways

- A **Stream** is a pipeline over a data source, not a data structure: it stores nothing, and can only be traversed once before it is considered consumed.
- Every pipeline has the same three-stage shape: a **source** produces the stream, any number of **intermediate operations** chain onto it lazily, and exactly one **terminal operation** triggers the source to actually be traversed.
- filter, map, sorted, and distinct are the everyday intermediate operations; collect, forEach, reduce, and count are the everyday terminal operations, each returning a genuinely different shape of result.
- Intermediate operations are **lazy**: nothing runs until a terminal operation arrives, and even then, each element flows through the whole pipeline individually rather than being processed one stage at a time across the whole source.
- A real pipeline chains several of these operations together, exactly as section 6's Order example filtered, sorted, and reformatted a list in five readable steps.
- Every stream operation's parameter is one of the functional interfaces from Functional Interfaces, filled in with a lambda from Lambda Expressions or a method reference from Method References; the Stream API is a pipeline built entirely on top of that earlier machinery, not a separate mechanism of its own.
