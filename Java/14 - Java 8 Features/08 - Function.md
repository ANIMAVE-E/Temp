# Function

*Java › Java 8 Features*

Source: https://algorithmxlr8.io/languages/java/module-14-java-8-features/function

Predicate answered a yes or no question about a value without changing it. **Function<T, R>** does the opposite job: it takes a value of one type and produces a value of another, the exact shape behind **Stream.map**, already used with String::toUpperCase and Order::getPrice back in Stream API and Method References.

This topic gives Function the same full treatment Predicate just got: its one abstract method, and the two default methods, andThen and compose, that chain functions together, both built on the mechanism Default Methods covered.

---

## 1. The Shape of Function: apply(T) -> R

**Function<T, R>** has exactly one abstract method, **R apply(T t)**. Given a value of type T, it produces a value of type R, which may be a completely different type entirely, a String turning into an Integer, an Order turning into a formatted summary line, or the same type transformed, an Integer turning into a bigger Integer.

```java
public interface Function<T, R> {
    R apply(T t); // the single abstract method

    default <V> Function<T, V> andThen(Function<? super R, ? extends V> after) { /* ... */ }
    default <V> Function<V, R> compose(Function<? super V, ? extends T> before) { /* ... */ }
}

Function<String, Integer> stringLength = s -> s.length();

System.out.println(stringLength.apply("hello")); // 5
System.out.println(stringLength.apply(""));       // 0
```

![A value of type T flowing into a Function's apply method, producing a value of type R as output, possibly of a completely different type](images/function/1784291462672-351073744.png)

*Function transforms one value into another, and the input and output types do not have to match.*

---

## 2. Function and Stream.map: The Everyday Use Case

map's full signature is **map(Function<? super T, ? extends R> mapper)**. Every lambda or method reference passed to map throughout Stream API, including String::toUpperCase and Order::getItem, has been building a Function the whole time, exactly the same way filter's arguments were always building a Predicate.

```java
List<String> names = List.of("Alice", "Bob", "Charlotte");

Function<String, Integer> nameLength = String::length;

List<Integer> lengths = names.stream()
    .map(nameLength)  // map's parameter type is Function<T, R>
    .collect(Collectors.toList());

System.out.println(lengths); // [5, 3, 9]
```

![A Stream of String names flowing through map with nameLength, producing a new Stream of Integer values, one length per name](images/function/1784291464786-519633689.png)

*map applies its Function to every element in turn, producing a new stream of whatever type the Function returns.*

---

## 3. Chaining Functions: andThen

**andThen** is a default method that chains two functions into one: calling combined.apply(x) runs this function first, then feeds its result into the after function, and returns the after function's result. Both original functions are left untouched, andThen simply returns a brand new Function wrapping both.

```java
Function<Integer, Integer> doubleIt = n -> n * 2;
Function<Integer, Integer> addTen = n -> n + 10;

Function<Integer, Integer> doubleThenAddTen = doubleIt.andThen(addTen);

System.out.println(doubleThenAddTen.apply(5)); // (5 * 2) + 10 = 20
```

![The input 5 flowing through doubleIt, producing 10, then flowing through addTen, producing the final result 20](images/function/1784291466318-619811447.png)

*andThen runs this function first, then hands its result straight into the after function.*

> **andThen and compose Return a New Function**
>
> doubleIt and addTen are never modified by chaining them. doubleThenAddTen is a completely independent Function, meaning doubleIt.apply and addTen.apply can still be called on their own afterward, with their original single step behavior intact.

---

## 4. Chaining Functions: compose

**compose** chains two functions in the opposite order from andThen: calling combined.apply(x) runs the **before** function first, then feeds its result into this function. Both methods build a two step chain, the only difference is which function goes first.

```java
Function<Integer, Integer> doubleIt = n -> n * 2;
Function<Integer, Integer> addTen = n -> n + 10;

Function<Integer, Integer> addTenThenDouble = doubleIt.compose(addTen);

System.out.println(addTenThenDouble.apply(5)); // (5 + 10) * 2 = 30
```

| Method | Order of Execution | Example |
|---|---|---|
| andThen | This function runs first, then the argument | f.andThen(g) means apply f, then apply g to that result |
| compose | The argument runs first, then this function | f.compose(g) means apply g, then apply f to that result |

![Two parallel chains: doubleIt.andThen(addTen) running doubleIt first then addTen, next to doubleIt.compose(addTen) running addTen first then doubleIt](images/function/1784291467731-858218879.png)

*Same two functions, same call, opposite order: andThen and compose disagree about which function runs first.*

> **Order Is the Whole Point**
>
> doubleIt.andThen(addTen).apply(5) returns 20, while doubleIt.compose(addTen).apply(5) returns 30. Mixing the two up produces no compile error at all, only a silently wrong number, making the order worth double checking every time functions are chained.

---

## 5. A Real Transformation Pipeline

A raw price string like a stray dollar sign and surrounding whitespace, turned into an integer count of cents for storage, is a natural fit for a chain of small single purpose functions, each one andThen'd onto the last.

```java
Function<String, String> stripSymbols = raw -> raw.trim().replace("$", "");
Function<String, Double> parsePrice = Double::parseDouble;
Function<Double, Integer> toCents = price -> (int) Math.round(price * 100);

Function<String, Integer> parseToCents = stripSymbols
    .andThen(parsePrice)
    .andThen(toCents);

System.out.println(parseToCents.apply("  $19.99 ")); // 1999
System.out.println(parseToCents.apply("$4.50"));      // 450
```

![A raw price string flowing through stripSymbols, then parsePrice, then toCents, ending as an Integer count of cents](images/function/1784291469223-506693336.png)

*Three small functions, each with one job, chain into one readable transformation with andThen.*

---

## 6. BiFunction: Two Inputs, One Output

**java.util.function.BiFunction<T, U, R>** extends the same idea to two inputs instead of one: its abstract method is **R apply(T t, U u)**. It shows up mainly for combining two values into one, adding two numbers, joining two strings, or as the accumulator passed to Stream's reduce with two arguments.

```java
BiFunction<Integer, Integer, Integer> add = (a, b) -> a + b;
BiFunction<String, String, String> combine = (first, last) -> first + " " + last;

System.out.println(add.apply(3, 4));                   // 7
System.out.println(combine.apply("Ada", "Lovelace"));   // Ada Lovelace
```

> **BiFunction Is Rare Compared to Function**
>
> Most transformations only need one input, so plain Function covers the overwhelming majority of real code. BiFunction shows up mainly for pairing two values together, and its andThen overload only accepts a plain Function afterward, not another BiFunction, since the chain narrows back down to one value after the first step.

---

## 7. Key Takeaways

- **Function<T, R>** has one abstract method, apply(T) -> R, representing a transformation from one value to another, possibly of an entirely different type.
- Stream.map's parameter type is Function<T, R>, the same connection filter had to Predicate: map is just a method whose parameter happens to be this interface.
- **andThen** and **compose** are default methods that chain two functions into one, and they run in opposite order: andThen runs this function first, compose runs the argument first.
- Getting andThen and compose backwards produces no compile error, only a wrong result, making the order worth double checking whenever functions are chained.
- A real pipeline, like section 5's raw price string to cents conversion, chains several small single purpose functions into one readable transformation with andThen.
- **BiFunction<T, U, R>** extends the same idea to two inputs; Consumer and Supplier, covered next, round out java.util.function by covering values with no output and no input at all.
