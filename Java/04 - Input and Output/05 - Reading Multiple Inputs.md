# Reading Multiple Inputs

*Java › Input and Output*

Source: https://algorithmxlr8.io/languages/java/module-4-input-and-output/reading-multiple-inputs

Real programs rarely ask for exactly one value at a time, they ask for several numbers on one line, or a whole batch of records across many lines. This topic pulls together the most common patterns for reading that kind of input: space separated values on one line, and token by token parsing of a full line.  
It also introduces, conceptually, the first line is a count pattern that shows up constantly in file formats and programming contest input. You will write the runnable version of that pattern yourself once Module 6 covers loops.

---

## 1. Space Separated Values on One Line

When a user types several values separated by spaces on a single line, like **3 7 5**, Scanner does not care that they share a line at all. Its reading methods, nextInt, nextDouble, next, treat whitespace, spaces, tabs, and newlines alike, as nothing more than a separator between tokens.

![Scanner sees one line of space separated numbers as a sequence of independent tokens](images/reading-multiple-inputs/1784216789021-284434653.png)

*Whether the values are on one line or spread across three does not change how Scanner reads them token by token.*

```java
import java.util.Scanner;

public class SumTwo {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        System.out.print("Enter two numbers: ");
        int a = scanner.nextInt();
        int b = scanner.nextInt();
        System.out.println("Sum: " + (a + b));
    }
}
```

---

## 2. Reading With Scanner Token by Token

This token by token style extends naturally to any fixed number of values on one line, simply call the matching next method once per value, in the order they appear. It works cleanly as long as you know exactly how many values are coming and what type each one is.

```java
Scanner scanner = new Scanner(System.in);
System.out.print("Enter name, age, and gpa: ");
String name = scanner.next();
int age = scanner.nextInt();
double gpa = scanner.nextDouble();
System.out.printf("%s is %d years old with a %.1f gpa%n", name, age, gpa);
```

> **This does not have the nextInt then nextLine problem**
>
> The classic buffer trap, covered in Input using Scanner, only bites when a token reading method like nextInt is followed by nextLine. Reading several tokens in a row with next, nextInt, or nextDouble, and nothing else, does not trigger it.

---

## 3. Reading a Whole Line and Splitting It

An alternative, and often clearer, approach is to read the entire line as one String with nextLine or readLine, and then pull it apart yourself token by token with **StringTokenizer**. This is especially useful once the number of values on a line can vary, or when using BufferedReader, which has no typed reading methods at all.

```java
import java.util.StringTokenizer;

String line = "Alice 25 3.6";
StringTokenizer tokenizer = new StringTokenizer(line);
String name = tokenizer.nextToken();
int age = Integer.parseInt(tokenizer.nextToken());
double gpa = Double.parseDouble(tokenizer.nextToken());
System.out.println(name + ", " + age + ", " + gpa);
```

> **StringTokenizer already handles repeated whitespace**
>
> Unlike splitting on a single literal space, StringTokenizer's default delimiters, space, tab, and newline, treat any run of whitespace as one separator automatically. Typing two spaces in a row by accident will not produce an empty token in the middle of the results.

---

## 4. The First Line Is a Count Pattern

This count then loop shape shows up constantly, in file formats, in network protocols, and above all in programming contest input. The first line gives you a number N, and every line after that is one more record to read, N times in a row. Getting used to it as one recognizable pattern, rather than solving it fresh every time, saves real thinking effort later, once Module 6 introduces loops, this is one of the very first patterns worth practicing.

| Line | Content | What the code does with it |
|---|---|---|
| 1 | 4 | Parsed as an integer, stored as the loop count. |
| 2 | apple 1.50 | Split into a name and a price, first of four records. |
| 3 | banana 0.75 | Second record, same parsing logic reused. |
| 4 and 5 | two more records | The loop keeps going until all 4 have been read. |

---

## 5. Parsing Mixed Types from One Line

A single line often mixes a String with one or more numbers, for example a student's name alongside their age and gpa. Every token that comes out of StringTokenizer is still just a String, so each one needs its own explicit conversion, or none at all if it should stay text.

![Splitting a line into tokens gives every value the same String type, so each one is converted individually afterward](images/reading-multiple-inputs/1784216795333-579525642.png)

*Only the tokens that represent numbers need Integer.parseInt or Double.parseDouble, text tokens are used as is.*

```java
StringTokenizer tokenizer = new StringTokenizer("Alice 25 3.6");
String studentName = tokenizer.nextToken();                    // stays a String
int studentAge = Integer.parseInt(tokenizer.nextToken());       // converted to int
double studentGpa = Double.parseDouble(tokenizer.nextToken());  // converted to double
```

---

## 6. A Competitive Programming Style Example

Programming contest problems overwhelmingly follow one shape: the first line gives the number of test cases, and each following line is one case to solve independently. It is the same first line is a count pattern from above, just applied to whole test cases instead of single records. Once Module 6 covers loops and Module 8 covers arrays, you will be able to write the full working version of this, reading with BufferedReader for speed and collecting output in a StringBuilder before printing it all at once.

## 7. Key Takeaways

- Scanner's token reading methods, like nextInt and next, treat spaces and newlines the same way, so several values on one line read naturally with repeated calls.
- Reading a whole line and pulling it apart with **StringTokenizer** is the more flexible approach, especially useful with BufferedReader or when the number of values can vary.
- StringTokenizer's default delimiters, space, tab, and newline, already tolerate extra or repeated whitespace in real input.
- The **read a count, then loop that many times** pattern is extremely common, in file formats, contest judges, and interview style input alike.
- Every token produced by StringTokenizer is a String, values that represent numbers still need an explicit Integer.parseInt or Double.parseDouble.
