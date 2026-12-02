# Command Line Arguments

*Java › Input and Output*

Source: https://algorithmxlr8.io/languages/java/module-4-input-and-output/command-line-arguments

Since your very first Hello World program, main has always been declared with a mysterious parameter, an array of Strings named **args**. This topic finally puts that parameter to real use.  
You will pass real values into a running program straight from the terminal, read and validate them, and build a small, genuinely useful command line tool around them.

---

## 1. Revisiting String Args

The main method signature, **public static void main(String[] args)**, has been sitting unused in every program so far. That final parameter, an array of Strings named args by convention, is how the outside world hands values into your program before it even starts running.

Unlike Scanner or BufferedReader, which read input while the program is already running, args is filled in before main's first line executes. It is populated from whatever was typed after the class name on the command that launched the program.

---

## 2. Passing Arguments When Running java

Arguments are supplied directly on the command line, after the class name, separated by spaces. Each space separated word becomes one element of the args array, in the exact order it was typed.

![Everything typed after the class name on the java command becomes one String array passed into main](images/command-line-arguments/1784216804771-74670853.png)

*The class name itself, AreaCalculator here, is not included in args, it is consumed by the java launcher before args is even built.*

```bash
java AreaCalculator rectangle 4 5
```

> **args does not include the program name**
>
> In some other languages the very first command line argument is the program's own name. Java does not do this, args[0] is always the first real argument the user typed, never the class name.

---

## 3. Reading Arguments in Code

Inside main, args behaves like any other array of Strings, access individual values by index, starting at zero, and check its length with **args.length**.

![The command rectangle 4 5 fills args at index 0, 1, and 2 in the order the words were typed](images/command-line-arguments/1784216807683-36998274.png)

*Zero based indexing applies here exactly the same way it does for any other array in Java.*

```java
public class ArgsDemo {
    public static void main(String[] args) {
        System.out.println("Number of arguments: " + args.length);
        for (int i = 0; i < args.length; i++) {
            System.out.println("args[" + i + "] = " + args[i]);
        }
    }
}
```

---

## 4. Counting and Validating Arguments

If the program is run with fewer arguments than expected, accessing a missing index throws an **ArrayIndexOutOfBoundsException**. Real programs always check args.length before reading a specific index, rather than assuming the user supplied exactly what was expected.

![Checking args.length first prevents a crash from reading an index that simply was not provided](images/command-line-arguments/1784216809305-113078478.png)

*A missing or malformed argument should be handled with a clear message, not left to crash with a raw stack trace.*

```java
public class SafeArgsCheck {
    public static void main(String[] args) {
        if (args.length < 2) {
            System.out.println("Usage: java SafeArgsCheck <name> <age>");
            return;
        }
        String name = args[0];
        String age = args[1];
        System.out.println(name + " is " + age + " years old");
    }
}
```

> **args is never null, even with zero arguments**
>
> Running a program with no arguments at all still gives main a valid, zero length array, not null. Checking args.length is always safe, you never need a null check on args itself.

---

## 5. Parsing Numeric Arguments

Every element of args is a String, always, even if the user typed something that looks exactly like a number. To use an argument as an actual int or double in arithmetic, it must be explicitly converted first, the same way any typed console input is converted.

![A command line argument that looks like a number is still just text until it is explicitly parsed](images/command-line-arguments/1784216810837-945422519.png)

*Skipping this conversion and trying to use args values directly in arithmetic simply will not compile.*

```java
public class AreaCalculator {
    public static void main(String[] args) {
        if (args.length < 3) {
            System.out.println("Usage: java AreaCalculator rectangle <width> <height>");
            return;
        }
        double width = Double.parseDouble(args[1]);
        double height = Double.parseDouble(args[2]);
        double area = width * height;
        System.out.printf("Area: %.2f%n", area);
    }
}
```

> **NumberFormatException on bad input**
>
> If a user types a non numeric value where a number is expected, Double.parseDouble or Integer.parseInt throws a NumberFormatException. A robust command line tool wraps these conversions in a try and catch block and prints a clear error instead of letting the program crash.

---

## 6. Simple Flag Style Arguments

Beyond plain positional values, many real command line tools accept named flags, like a dash v for verbose mode, or a dash n followed by a value. For simple cases, this can be parsed manually by looping through args and checking each element against the flags you support.

![A loop over args recognizes known flags and reacts to each one as it is encountered](images/command-line-arguments/1784216812441-888830191.png)

*This manual style works well for a handful of flags, larger tools typically use a dedicated argument parsing library instead.*

```java
public class FlagDemo {
    public static void main(String[] args) {
        boolean verbose = false;
        String name = "world";

        for (int i = 0; i < args.length; i++) {
            if (args[i].equals("--verbose")) {
                verbose = true;
            } else if (args[i].equals("--name") && i + 1 < args.length) {
                name = args[i + 1];
                i++;
            }
        }

        if (verbose) {
            System.out.println("Verbose mode is on");
        }
        System.out.println("Hello, " + name + "!");
    }
}
```

> **Real tools use a library for this**
>
> Manual flag parsing gets messy fast once a tool supports many options, short and long forms, and default values together. Production command line tools in Java commonly use a library such as picocli or Apache Commons CLI to handle that complexity instead of writing it by hand.

---

## 7. A Real Small CLI Example

Putting all of this together, here is a complete, runnable command line tool: a unit converter that takes an amount and a direction as arguments, validates them, and prints a converted result.

![A well behaved command line tool validates its arguments before processing them, and always prints a usage message on invalid input](images/command-line-arguments/1784216813959-234050651.png)

*This validate, then process, then output shape applies to almost any real CLI tool, regardless of what it actually computes.*

```java
public class TempConverter {
    public static void main(String[] args) {
        if (args.length < 2) {
            System.out.println("Usage: java TempConverter <amount> <toCelsius|toFahrenheit>");
            return;
        }

        double amount;
        try {
            amount = Double.parseDouble(args[0]);
        } catch (NumberFormatException e) {
            System.out.println("Error: " + args[0] + " is not a valid number");
            return;
        }

        String direction = args[1];
        double result;
        if (direction.equals("toCelsius")) {
            result = (amount - 32) * 5 / 9;
        } else if (direction.equals("toFahrenheit")) {
            result = amount * 9 / 5 + 32;
        } else {
            System.out.println("Error: unknown direction " + direction);
            return;
        }

        System.out.printf("Result: %.2f%n", result);
    }
}
```

```bash
java TempConverter 100 toCelsius
Result: 37.78
```

---

## 8. Key Takeaways

- The **args** parameter of main is a String array filled with everything typed after the class name on the java command.
- The class name itself is never included in args, args[0] is always the first real argument the user supplied.
- args is never null, even with zero arguments it is a valid, zero length array, so checking args.length is always safe.
- Every value in args is a String, converting one to a number requires an explicit call to Integer.parseInt or Double.parseDouble.
- A well behaved command line program checks args.length and validates each value before using it, printing a clear usage message rather than crashing with a raw exception.
