# Supplier

*Java › Java 8 Features*

Source: https://algorithmxlr8.io/languages/java/module-14-java-8-features/supplier

Predicate, Function, and Consumer all took a value in. **Supplier<T>** takes nothing at all, and produces a value on demand instead: **get() -> T**. It is the last of the four core java.util.function interfaces, and the last topic in Module 14, Java 8 Features.

Supplier already appeared briefly in Optional, as the argument type behind orElseGet and orElseThrow. This topic gives it the same full treatment the previous three interfaces got: its one abstract method, the lazy evaluation it exists for, and a real use case built on the exact mechanism this module has been assembling from Lambda Expressions onward.

---

## 1. The Shape of Supplier: get() -> T

**Supplier<T>** has exactly one abstract method, **T get()**, and it is the only one of the four core interfaces that takes **no arguments at all**. Predicate, Function, and Consumer all start from a value already in hand; Supplier starts from nothing, and its entire job is to produce a value when asked.

```java
public interface Supplier<T> {
    T get(); // the single abstract method, takes no arguments at all
}

Supplier<Double> randomValue = () -> Math.random();

System.out.println(randomValue.get()); // a different value each call, e.g. 0.7381...
System.out.println(randomValue.get()); // e.g. 0.1046...
```

![No input at all flowing into a Supplier's get method, producing a value of type T as the only output](images/supplier/1784291615333-585006474.png)

*Supplier is the one core interface with no input, only an output produced on demand.*

---

## 2. Lazy Value Production: Why No Input Matters

A Supplier does not hold a value, it holds a **recipe** for producing one, and that recipe only runs the instant get() is actually called. That is the same lazy idea Stream API's intermediate operations relied on, filter and map only described work until a terminal operation arrived, a Supplier applies the identical idea to a single value instead of a whole pipeline.

The contrast with passing a value directly, **eagerly**, is concrete: an eager value is computed the moment the enclosing expression runs, whether it ends up being used or not. A Supplier defers that computation until something actually calls get(), which might be never.

```java
static double expensiveComputation() {
    System.out.println("computing...");
    return 42.0;
}

// Eager: expensiveComputation runs immediately, whether the result
// ends up being used or not.
double eagerValue = expensiveComputation();

// Lazy: nothing runs yet, this just builds a recipe for producing a value.
Supplier<Double> lazyValue = () -> expensiveComputation();

System.out.println("supplier created, nothing computed yet");
System.out.println(lazyValue.get()); // "computing..." prints only now
```

![expensiveComputation called directly running immediately on the eager path, next to the same call wrapped in a Supplier that only runs once get is actually called on the lazy path](images/supplier/1784291617077-815518098.png)

*Wrapping a computation in a Supplier defers it until get is called, instead of paying the cost immediately.*

> **Lazy Evaluation Is Not New, Just Applied Differently**
>
> Stream API's intermediate operations were already lazy in exactly this sense, describing work without running it until a terminal operation arrived. A Supplier applies that same idea to a single value instead of a whole pipeline, deferring the actual computation until get() is explicitly called.

---

## 3. Optional.orElseGet: A Real Use Case for Laziness

Optional briefly covered orElse and orElseGet: **orElse(T other)** takes a plain value and always evaluates its argument, even when the Optional already has a value and the fallback will simply be discarded. **orElseGet(Supplier<? extends T> supplier)** takes a Supplier instead, and only calls get() when the Optional is genuinely empty.

Revisiting that example from Supplier's own point of view makes the reason clear: the argument to orElse is an ordinary method call, and Java evaluates a method's arguments before the method runs, regardless of what orElse does with the result afterward. Wrapping the same call in a Supplier defers it entirely, so it never runs unless it is actually needed.

```java
static String fetchFallbackConfig() {
    System.out.println("hitting the config service for a fallback value");
    return "fallback-config";
}

Optional<String> present = Optional.of("cached-value");

String usingOrElse = present.orElse(fetchFallbackConfig());
// prints "hitting the config service for a fallback value" even though
// present already has a value and the fallback is thrown away

String usingOrElseGet = present.orElseGet(() -> fetchFallbackConfig());
// prints nothing at all: get() is never called, since present has a value

System.out.println(usingOrElse);    // cached-value
System.out.println(usingOrElseGet); // cached-value
```

![An Optional that is present skipping the Supplier's get call entirely through orElseGet, next to an empty Optional actually invoking get to produce the fallback](images/supplier/1784291618641-851163341.png)

*orElseGet only pays the cost of producing a fallback value when the Optional is genuinely empty.*

> **orElse Pays the Cost Whether or Not It Is Needed**
>
> present.orElse(fetchFallbackConfig()) computes fetchFallbackConfig before orElse even gets a chance to check whether present has a value, since Java evaluates arguments before calling a method. When the fallback is cheap, a plain literal, this costs nothing; when it involves a database call or any real work, orElseGet is the version that actually avoids it.

---

## 4. Supplying Fresh Objects on Demand

A Supplier makes a natural object factory: the same recipe can be called repeatedly, producing a new, independent object each time. A **constructor reference** like ArrayList::new, kind four from Method References, is already exactly the right shape for a Supplier, since a no argument constructor call takes nothing and produces a value.

```java
Supplier<ArrayList<String>> newList = ArrayList::new; // kind four: constructor reference

List<String> teamA = newList.get();
List<String> teamB = newList.get();

teamA.add("Priya");
teamB.add("Omar");

System.out.println(teamA); // [Priya]
System.out.println(teamB); // [Omar]
System.out.println(teamA == teamB); // false, two independent lists from the same recipe
```

![A Supplier built from a constructor reference producing a fresh, independent list on each separate get call](images/supplier/1784291620133-47089698.png)

*The same Supplier recipe produces a brand new, independent object every time get is called.*

---

## 5. Supplier Has No Combinator Default Methods

Predicate, Function, and Consumer each ship default methods that combine two instances of themselves into a third: and, or, negate, andThen, compose, every one of them takes another instance of the same interface as an argument. Supplier has none of that. It declares only get(), no default methods at all.

The reason follows directly from what Supplier is. and, andThen, and every other combinator needs a second value producer to combine with the first, and a Supplier takes no input to hand one producer's output to another. There is nothing natural to chain, so the interface simply does not offer anything to chain.

> **No Default Methods Because There Is Nothing to Combine**
>
> Predicate, Function, and Consumer all combine two instances of themselves into a third, using another instance of the same interface as an argument. Supplier takes no input at all, so there is no natural second Supplier to combine with, and the interface has none of those default methods as a result.

---

## 6. Wrap Up: The Four Core java.util.function Interfaces Compared

Predicate, Function, Consumer, and Supplier are the four interfaces this entire module has been building toward: every filter, map, and forEach call in Stream API, and every orElseGet call in Optional, was already using one of them, unnamed, from the very first example.

| Interface | Abstract Method | Input | Output | Stream Method | Default Methods |
|---|---|---|---|---|---|
| Predicate | boolean test(T t) | One value | boolean | filter | and, or, negate |
| Function | R apply(T t) | One value | A value, possibly a new type | map | andThen, compose |
| Consumer | void accept(T t) | One value | Nothing, void | forEach | andThen |
| Supplier | T get() | None | A value | Used for lazy values, like Optional.orElseGet | None |

![Predicate's test feeding filter, Function's apply feeding map, Consumer's accept feeding forEach, and Supplier's get feeding lazy value production, all converging on Stream API and Optional](images/supplier/1784291621880-307820512.png)

*Four interfaces, four shapes, one shared purpose: every one of them is what Stream API and Optional were built on top of.*

---

## 7. Key Takeaways

- **Supplier<T>** has one abstract method, get() -> T, that takes no input at all and produces a value on demand.
- A Supplier is a recipe for a value, not the value itself: nothing runs until get() is actually called, the same lazy idea Stream API's intermediate operations already relied on.
- Optional.orElseGet(Supplier<T>) only calls get() when the Optional is actually empty, avoiding the wasted work Optional.orElse(T) always pays since its argument is evaluated eagerly no matter what.
- A constructor reference like ArrayList::new, from Method References, is a natural Supplier: calling get() twice produces two independent fresh objects from the same recipe.
- Unlike Predicate, Function, and Consumer, Supplier has no default combinator methods at all, since there is no second value producer to naturally combine it with.
- Predicate, Function, Consumer, and Supplier together are the four interfaces Stream API and Optional were built on throughout this module: test powers filter, apply powers map, accept powers forEach, and get powers lazy fallbacks, closing out Java 8 Features.
