# Creating Methods

*Java › Methods and Functions*

Source: https://algorithmxlr8.io/languages/java/module-7-methods-and-functions/creating-methods

Every useful Java program is built out of small, named, reusable pieces of behavior. Those pieces are called **methods**, and learning to declare and call them well is one of the biggest jumps in ability a beginner makes.  
This topic covers exactly how to write a method from scratch, how to call it, and how the pieces of its declaration fit together.

By the end you should be able to look at any method declaration in real Java code, whether in a tutorial, a library, or a coworker's project, and immediately read off what it is called, what it needs, and what it gives back.

---

## 1. What Is a Method?

A **method** is a named block of code that performs a specific task. You give it a name once, and from then on you can run that entire block of code just by writing that name followed by parentheses, as many times as you like, from anywhere that name is visible.

Methods exist for two reasons that matter every single day you write code. First, **reuse**: instead of copying and pasting the same ten lines in five places, you write them once inside a method and call that method five times. Second, **organization**: a program built from many small, clearly named methods is far easier to read than one giant block of code, because each method's name tells you what it does without forcing you to read its internals.

![A method takes input values, runs its code, and produces an output](images/creating-methods/1784221124995-861150063.png)

*At the simplest level, a method is a black box: values go in, code runs, a result (or an effect) comes out.*

> **A method always belongs to a class**
>
> Unlike some languages, a Java method cannot float around on its own at the top level of a file. Every method you write lives inside a **class** (or an interface, for certain cases). This is a core part of Java being an object-oriented language, and it shapes everything about how methods are declared and called.

---

## 2. Anatomy of a Method Declaration

A method declaration has five parts, always written in the same order. Once you can pick these five parts out of any method header at a glance, reading unfamiliar Java code gets dramatically easier.

- **Modifiers**: keywords like public, private, or static that control visibility and behavior. Zero or more of these can appear.
- **Return type**: the data type of the value the method sends back, or the keyword void if it sends nothing back.
- **Method name**: the identifier you use to call the method, written in camelCase by convention.
- **Parameter list**: a comma-separated list of typed variables in parentheses, describing what data the method needs to do its job. This list can be empty.
- **Method body**: the actual code, enclosed in curly braces, that runs each time the method is called.

![A method header broken into modifier, return type, name, parameter list, and body](images/creating-methods/1784221127114-260240150.png)

*Every method declaration is built from these same five pieces, in this same order, no exceptions.*

```java
public static int add(int a, int b) {
    int sum = a + b;
    return sum;
}
```

Reading that declaration piece by piece: **public** is the modifier, meaning any other code can call this method. **static** is a second modifier, meaning it belongs to the class itself rather than to any particular object. **int** is the return type, so this method promises to hand back a whole number. **add** is the name. **int a, int b** is the parameter list, two whole numbers the method needs. And everything between the braces is the body.

---

## 3. Calling a Method

Declaring a method does not run it. A method only executes when something **calls** it, by writing its name followed by parentheses containing any required values, at the point in the code where you want it to run.

```java
public class Calculator {

    public static int add(int a, int b) {
        return a + b;
    }

    public static void main(String[] args) {
        int result = add(2, 3);
        System.out.println(result);
    }
}
```

When execution reaches **add(2, 3)** inside main, the program does not simply continue to the next line. It pauses main, jumps into the body of add, runs that body with a set to 2 and b set to 3, and once add finishes with a return statement, execution jumps back to exactly where it left off in main, carrying the returned value with it.

![Control transfers from the caller into the method, runs the method body, then returns with a value](images/creating-methods/1784221128760-820642984.png)

*Calling a method is a real jump in control flow, not just a shorthand. Execution leaves the caller, runs the method, then comes back.*

![The values 2 and 3 at the call site flow into the parameters a and b inside the method](images/creating-methods/1784221132245-59895717.png)

*Each argument at the call site is matched, in order, to a parameter in the method declaration.*

---

## 4. Methods vs Functions: A Terminology Note

You will hear the word **function** constantly in general programming discussion, tutorials for other languages, and even casual conversation among Java developers. It is worth being precise about the difference, because it reflects something real about how Java is designed.

In languages like Python, C, or JavaScript, you can write a free-standing block of reusable code, a **function**, that exists entirely on its own, outside of any class or object. Java does not allow this. Every single block of reusable, callable code in Java must be declared inside a class, and once it is, the correct term for it is a **method**.

| Term | Meaning |
|---|---|
| Function | A named, callable block of code that can exist independently, outside any class. Common in Python, C, JavaScript. |
| Method | A named, callable block of code that is always declared inside a class or interface. This is the only form Java has. |

> **It is fine to say "function" casually**
>
> Even experienced Java developers slip and say function in conversation, and everyone understands what is meant. Just know that in formal Java terminology, and in this course, the precise word for what you are declaring is **method**.

---

## 5. Where Methods Live

A single class is free to declare as many methods as it needs. A typical class groups together methods that all relate to one responsibility, for example a Calculator class holding every arithmetic operation it supports, plus the main method that drives the program.

![A Calculator class containing an add method, a subtract method, a printResult method, and a main method](images/creating-methods/1784221130525-426459669.png)

*Methods are grouped inside a class based on shared responsibility. All four of these methods belong to Calculator.*

```java
public class Calculator {

    public static int add(int a, int b) {
        return a + b;
    }

    public static int subtract(int a, int b) {
        return a - b;
    }

    public static void printResult(String label, int value) {
        System.out.println(label + value);
    }

    public static void main(String[] args) {
        int sum = add(5, 2);
        printResult("Sum: ", sum);

        int difference = subtract(5, 2);
        printResult("Difference: ", difference);
    }
}
```

---

## 6. Common Mistakes When Declaring Methods

A handful of mistakes account for most of the compiler errors beginners see while learning to write methods. Recognizing them by shape, rather than puzzling over the exact error text, will save you a lot of time.

- **Forgetting the return type**: every method needs one, even if it is just void. There is no way to omit it.
- **Writing a return type that does not match what is actually returned**: declaring int but returning a String will not compile.
- **Mismatched braces**: a method body opened with a curly brace must be closed with one, and a missing closing brace produces confusing errors on unrelated lines below it.
- **Calling a method before it exists in the visible scope**: this is rarely an issue within one class, since Java does not require methods to be declared before they are used in the same class, but it matters across classes and packages.
- **Confusing method name casing**: Java is case sensitive, so calculateTotal and CalculateTotal are two different, unrelated names to the compiler.

> **Read compiler errors near the bottom first**
>
> A missing closing brace often makes the compiler report errors far below the actual mistake, sometimes at the very end of the file. If you get a wall of unrelated-looking errors, check your braces are balanced before assuming anything else is wrong.

---

## 7. Key Takeaways

- A method is a named, reusable block of code that always lives inside a class in Java.
- A method declaration has five parts in a fixed order: modifiers, return type, name, parameter list, and body.
- Calling a method transfers control from the caller into the method, runs the body, then returns control (and possibly a value) back to the caller.
- What other languages call a free-standing function, Java always expresses as a method attached to a class.
- A class typically groups together methods that share a common responsibility, such as all the operations of a Calculator.
- Missing return types, mismatched return types, and unbalanced braces are the most common beginner mistakes when declaring methods.
