# Type Casting

*Java › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/java/module-2-variables-and-data-types/type-casting

Java is strict about types: you cannot assign a value of one type into a variable of a different, incompatible type without telling the compiler explicitly what you intend.  
**Type casting** is the act of converting a value from one type to another. Java splits this into two very different flavors, one the compiler does for you automatically, and one you must trigger yourself, on purpose, because it can lose information.

---

## 1. Two Kinds of Casting

Java recognizes two categories of casting between primitive numeric types: **widening** casting, where a smaller type is converted to a larger, more capable type, and **narrowing** casting, where a larger type is squeezed into a smaller one.  
Widening is always safe, since the destination type can represent every value the source type could, so Java performs it **implicitly**, with no special syntax required. Narrowing can lose information, so Java requires you to write an **explicit** cast, forcing you to acknowledge the risk.

![Type casting splits into widening (implicit, small to big) and narrowing (explicit, big to small)](images/type-casting/1784203090666-737690008.png)

*Widening is automatic because it is always safe. Narrowing requires an explicit cast because it can discard data.*

---

## 2. Widening (Implicit) Casting

**Widening casting** happens automatically whenever you assign a value of a smaller numeric type into a variable of a larger, compatible type. The compiler does not require any special syntax, since no data can possibly be lost moving to a type with more room.

![The widening chain: byte to short to int to long to float to double, each step safe going left to right](images/type-casting/1784203092572-83775661.png)

*Any type on the left can always widen automatically into any type further to the right in this chain.*

![An int score assigned into a double result, Java converts automatically to 90.0](images/type-casting/1784203094052-567667511.png)

*Assigning an int into a double variable requires no cast, Java performs the conversion for you and even adds the decimal point.*

```java
int score = 90;
double result = score;   // widening, no cast needed
System.out.println(result); // 90.0

long big = 100;           // int widens to long automatically
float approx = big;       // long widens to float automatically
```

> **One subtlety: long to float or double can lose precision**
>
> Even though widening from **long** to **float** or **double** is legal and automatic, a very large long value can lose some precision in the conversion, since float and double cannot exactly represent every large whole number. This is a rare edge case, but worth knowing exists.

---

## 3. Narrowing (Explicit) Casting

**Narrowing casting** converts a larger type into a smaller one, and because the destination type might not be able to hold every value the source type can, Java forces you to write the cast explicitly using parentheses around the target type: **(targetType) value**.

![A double price cast explicitly into an int, the fractional part 0.99 is dropped](images/type-casting/1784203095662-431573262.png)

*Casting a double to an int requires an explicit (int) cast, and it silently truncates, it does not round.*

```java
double price = 19.99;
int whole = (int) price;  // explicit cast required
System.out.println(whole); // 19, the .99 is simply dropped, not rounded
```

> **Narrowing truncates, it does not round**
>
> Casting a decimal type to a whole-number type always **truncates** toward zero, it never rounds to the nearest whole number. **(int) 19.99** gives 19, and **(int) -19.99** gives -19, not -20. Use **Math.round()** first if you actually want rounding behavior.

---

## 4. Data Loss During Narrowing

Narrowing does not just risk losing the fractional part of a decimal number, it can also lose entire whole-number magnitude when the value being cast does not fit within the destination type's range at all.

![A double 3.99 cast to int becomes 3, the fractional 0.99 is permanently discarded](images/type-casting/1784203097166-175033191.png)

*Once a narrowing cast discards data, that data is gone. There is no way to recover the original value from the narrowed one.*

![An int 130 cast to byte overflows its range and wraps around to -126, not just a truncated 130](images/type-casting/1784203098822-205117042.png)

*When a narrowed value does not fit the destination range at all, the result is not truncation, it is a silent wraparound to an unrelated-looking number.*

```java
int big = 130;
byte b = (byte) big;
System.out.println(b); // -126, byte only holds -128 to 127, the value wraps
```

---

## 5. Casting Reference Types: Upcasting and Downcasting

Casting is not limited to primitives, it also applies to object references in an inheritance hierarchy. Assigning a subclass object to a variable of its superclass type is called **upcasting**, and like widening, it happens implicitly since a subclass object is always a valid superclass object.  
Going the other direction, treating a superclass reference as its more specific subclass type, is called **downcasting**, and it always requires an explicit cast, because it is only safe if the object really is an instance of that subclass at runtime.

![Upcasting from Dog to Animal is implicit, downcasting back to Dog is explicit and checked at runtime, either succeeding or throwing ClassCastException](images/type-casting/1784203100623-315724049.png)

*Downcasting is checked at runtime. If the object is not actually the target type, Java throws a ClassCastException rather than silently producing a wrong result.*

```java
class Animal {}
class Dog extends Animal { void bark() { System.out.println("Woof"); } }

Animal a = new Dog();     // upcast, implicit and always safe
Dog d = (Dog) a;          // downcast, explicit, succeeds because a really is a Dog
d.bark();

Animal a2 = new Animal();
Dog d2 = (Dog) a2;        // compiles, but throws ClassCastException at runtime
```

> **instanceof guards against ClassCastException**
>
> Before downcasting a reference, check it first with the **instanceof** operator: **if (a instanceof Dog) { Dog d = (Dog) a; }**. This confirms the object is really the target type before you attempt the cast, avoiding a runtime crash.

---

## 6. A Real Example: Averaging Test Scores

Casting shows up constantly in ordinary arithmetic. Dividing two int values with **/** performs **integer division**, discarding any remainder, which is rarely what you want when computing something like an average.

```java
public class Average {
    public static void main(String[] args) {
        int totalScore = 275;
        int numberOfTests = 3;

        int wrongAverage = totalScore / numberOfTests;
        System.out.println(wrongAverage); // 91, integer division truncates

        double correctAverage = (double) totalScore / numberOfTests;
        System.out.println(correctAverage); // 91.66666666666667
    }
}
```

Casting **totalScore** to **double** before the division forces Java to perform the division as floating-point arithmetic, since one operand is already a double. This is a widening cast used deliberately to change how an entire expression evaluates, not just to convert a single stored value.

---

## 7. Widening vs Narrowing at a Glance

| Aspect | Widening casting | Narrowing casting |
|---|---|---|
| Direction | Small type to larger type | Large type to smaller type |
| Syntax | Automatic, no cast written | Explicit: (targetType) value |
| Risk of data loss | None | Possible, truncation or overflow |
| Example | int to double | double to int, or long to int |
| Checked by compiler or runtime | Compiler allows silently | Compiler requires the cast syntax |

---

## 8. Key Takeaways

- **Type casting** converts a value from one type to another, and Java splits it into **widening** (implicit) and **narrowing** (explicit) casting.
- Widening moves to a larger, compatible type and is always safe, so Java performs it automatically with no special syntax.
- Narrowing moves to a smaller type and can lose data, so it always requires an explicit **(targetType) value** cast.
- Narrowing a decimal to a whole number **truncates** toward zero, it does not round. Narrowing a value outside the destination range causes it to **silently wrap around**.
- Object references can be cast too: **upcasting** to a superclass is implicit, **downcasting** to a subclass is explicit and can throw **ClassCastException** if the object is not really that type.
- Guard downcasts with **instanceof** first to avoid runtime crashes.
