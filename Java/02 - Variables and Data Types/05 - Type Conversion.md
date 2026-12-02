# Type Conversion

*Java › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/java/module-2-variables-and-data-types/type-conversion

The previous topic covered **casting**: converting one numeric or object type into another compatible type. **Type conversion** is the broader idea that also includes converting between text and numbers, which is not casting at all, since a String and an int are not related types the compiler can just reinterpret.  
Converting text to a number and a number to text is one of the most common tasks in everyday programming, from reading user input to displaying a computed result, and it comes with its own dedicated set of rules and a very common runtime pitfall.

---

## 1. The Three Flavors of Type Conversion

It helps to see the full picture before going deeper. Java's type conversion story has three parts: **automatic (implicit) conversion** between compatible primitive types, which you already saw as widening casting, **explicit casting** for narrowing conversions, and **String conversion**, converting numbers and other values to and from text, which uses methods rather than cast syntax.

![Type conversion splits into automatic widening, explicit narrowing casts, and String conversion using methods](images/type-conversion/1784203159848-968227810.png)

*This topic focuses mainly on the third branch, converting between numbers and String text, since the first two were covered under casting.*

---

## 2. Number to String Conversion

Converting a number into its text representation is common whenever you want to display a value, build a message, or write it to a file. Java gives you two equally common ways to do this: string concatenation with the **+** operator, or the explicit **String.valueOf()** method.

![An int score converted to a String using String.valueOf, producing the text 90](images/type-conversion/1784203162854-992244140.png)

*String.valueOf() is the explicit, intention-revealing way to convert any primitive into its String form.*

```java
int score = 90;

String viaConcat = "" + score;        // concatenation trick
String viaValueOf = String.valueOf(score); // explicit and clearer
String viaToString = Integer.toString(score); // wrapper class method

System.out.println(viaConcat);   // 90
System.out.println(viaValueOf);  // 90
System.out.println(viaToString); // 90
```

> **Prefer String.valueOf over the empty-string concatenation trick**
>
> Writing **"" + score** works, but it hides the intent behind an operator that looks like arithmetic. **String.valueOf(score)** says exactly what is happening, and it is the convention most Java style guides and codebases prefer.

---

## 3. String to Number Conversion

Going the other direction, turning text into a usable number, requires one of the parsing methods that live on each primitive's corresponding **wrapper class**: **Integer.parseInt()**, **Double.parseDouble()**, **Long.parseLong()**, and so on. Unlike number-to-String conversion, this cannot be done with a simple operator, it always requires calling one of these methods.

![A String input holding 42 parsed with Integer.parseInt into the actual int value 42](images/type-conversion/1784203164375-496571477.png)

*Integer.parseInt() reads the text digit by digit and produces a real numeric value you can do arithmetic with.*

```java
String input = "42";
int value = Integer.parseInt(input);
System.out.println(value + 8); // 50, now real arithmetic works

String priceText = "19.99";
double price = Double.parseDouble(priceText);
System.out.println(price * 2); // 39.98
```

![Different parse methods per type: Integer.parseInt, Double.parseDouble, Boolean.parseBoolean, Long.parseLong](images/type-conversion/1784203169621-7718501.png)

*Each primitive type has its own matching parse method on its wrapper class, named consistently as parseXxx.*

| Wrapper method | Converts String to | Example |
|---|---|---|
| Integer.parseInt(s) | int | Integer.parseInt("42") returns 42 |
| Double.parseDouble(s) | double | Double.parseDouble("3.14") returns 3.14 |
| Long.parseLong(s) | long | Long.parseLong("1000000000000") returns the long value |
| Boolean.parseBoolean(s) | boolean | Boolean.parseBoolean("true") returns true |

---

## 4. The NumberFormatException Pitfall

The single most common bug beginners hit with type conversion: calling **Integer.parseInt()** (or any parse method) on text that is not actually a valid number throws a **NumberFormatException** at runtime. This is not a compile-time error, the code compiles fine, it only fails when that specific line actually runs with bad input.

![Parsing valid digit text succeeds and returns a number, parsing non-numeric text throws NumberFormatException](images/type-conversion/1784203167762-780727985.png)

*The exact same method call either succeeds or crashes depending purely on whether the input text is valid numeric text.*

```java
String text = "abc";
int value = Integer.parseInt(text); // throws NumberFormatException at runtime
```

> **Always validate or catch around user-supplied text**
>
> Any time the String being parsed comes from user input, a file, or a network request, wrap the parse call in a **try/catch** block for **NumberFormatException**, or validate the text first. Never assume input text is guaranteed to be a valid number just because your test data happened to be.

```java
String text = "abc";
try {
    int value = Integer.parseInt(text);
    System.out.println(value);
} catch (NumberFormatException e) {
    System.out.println("Not a valid number: " + text);
}
```

---

## 5. The Concatenation Order Trap

When mixing numbers and Strings with the **+** operator in one expression, Java evaluates **left to right**, and once any **+** touches a String, everything after it becomes string concatenation instead of arithmetic. This produces a genuinely surprising result if you do not know the rule.

![The expression 1 + 2 + threeString evaluates as integer addition first, then string concatenation once a String is involved](images/type-conversion/1784203165898-738560466.png)

*The two integers add first because neither has touched a String yet. Only once a String enters the expression does everything after become text concatenation.*

```java
System.out.println(1 + 2 + "three");  // "3three", 1+2 is int addition first, then + "three" concatenates
System.out.println("three" + 1 + 2);  // "three12", the String is first, so everything after concatenates
```

> **This bug is extremely common in println debugging**
>
> A line like **System.out.println("Total: " + a + b)**, when you meant to print the sum **a + b**, actually concatenates a and b as separate text. Wrap the arithmetic in parentheses: **System.out.println("Total: " + (a + b))**.

---

## 6. Autoboxing and Unboxing

Java also automatically converts between a primitive and its corresponding **wrapper class** object, like **int** and **Integer**, whenever the context requires an object. Converting a primitive to its wrapper object automatically is called **autoboxing**, and converting back is **unboxing**. This happens most often when using collections like **ArrayList**, which can only hold objects, never raw primitives.

![A primitive int autoboxed into an Integer wrapper object, then unboxed back into a primitive int](images/type-conversion/1784203171159-613731069.png)

*Autoboxing and unboxing happen automatically wherever Java needs an object but you supplied a primitive, or vice versa.*

```java
import java.util.ArrayList;

ArrayList<Integer> numbers = new ArrayList<>();
numbers.add(5);          // autoboxing: int 5 becomes an Integer object
int first = numbers.get(0); // unboxing: Integer object becomes an int
```

> **Autoboxing has a real performance cost in tight loops**
>
> Every autoboxing operation creates a wrapper object on the heap. Inside a performance-sensitive loop running millions of times, this can create significant unnecessary object allocation. Prefer primitive arrays or primitive-specialized collections when performance genuinely matters.

---

## 7. A Real Example: Reading and Summing User Input

This example ties conversion together end to end: text comes in as Strings, gets converted to numbers for arithmetic, and the result gets converted back to a String for display.

```java
public class SumInput {
    public static void main(String[] args) {
        String[] rawValues = {"10", "25", "7"};
        int total = 0;

        for (String raw : rawValues) {
            total += Integer.parseInt(raw); // String to int, each iteration
        }

        String message = "The total is " + String.valueOf(total); // int to String
        System.out.println(message);
    }
}
```

---

## 8. Key Takeaways

- **Type conversion** covers automatic widening between primitives, explicit narrowing casts, and converting between numbers and String text.
- Convert a number to a String with **String.valueOf()** or **Integer.toString()**. Convert a String to a number with **Integer.parseInt()**, **Double.parseDouble()**, and similar wrapper class methods.
- Parsing invalid numeric text throws a **NumberFormatException** at runtime, always guard user-supplied input with a try/catch or prior validation.
- Mixing numbers and Strings with **+** evaluates left to right, once a String is involved, everything after it becomes text concatenation, not arithmetic.
- **Autoboxing** and **unboxing** automatically convert between a primitive and its wrapper class object, most visibly when using collections that require objects.
