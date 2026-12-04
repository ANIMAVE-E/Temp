# Top Level Statements

*C# › Introduction to C#*

Source: https://algorithmxlr8.io/languages/csharp/module-1-introduction-to-csharp/csharp-top-level-statements

Older C# programs needed a namespace and a class and a `static void Main` method just to print one line. Since C# 9 you can write the statements directly at the top of a file. These are called top level statements and every new console project uses them.

![Statements written at the top of Program.cs are wrapped by the compiler into a class named Program with a hidden Main entry method so they run as a normal .NET program](../images/csharp-top-level-statements/overview.png)

*How top level statements become a normal program*

This lesson shows what the compiler builds behind the scenes and the rules you must follow. You will also see how to read command line arguments and return an exit code and use await without writing Main yourself.

---

## 1. The Problem with Boilerplate

Ceremony in tiny programs scares beginners and slows down quick experiments.

### 1.1 A story from Ahmednagar

> 💡 **Step by Step**
> 
> - Snehal runs a dairy collection centre in Ahmednagar that records milk from 80 farmers each morning.
> - Her cousin Omkar writes small C# tools to total the litres and print slips.
> - His older tools started with eleven lines of namespace and class and Main before the real work.
> - With top level statements each new tool starts on line one with the actual logic.

### 1.2 The classic shape

This is how a console program looked before C# 9. It still works today.

```csharp
namespace Billing;

class Program
{
    static void Main(string[] args)
    {
        Console.WriteLine("Hello from Main");
    }
}
```

Only one line here does real work. The rest is structure that the runtime needs to find an entry point.

> 💡 **Think of It Like This**
> 
> Think of sending a parcel through the post office. In the past you had to buy the envelope and write the full form and stick the stamp yourself. Now the counter clerk does the packing while you just hand over the item.
> 
> **Your statements are the item. The compiler is the clerk who packs them into the envelope. The class named Program and the hidden Main method are the envelope and the form that the runtime expects.**

---

## 2. What the Compiler Generates

Top level statements are only a shortcut. The compiler still builds a class and an entry method.

1. It creates a type called `Program`.
2. It creates a static entry method with a special name that you cannot call yourself.
3. It moves your statements into that method in the same order.
4. It gives you a parameter named `args` for any values typed after the program name.

The return type of that hidden method depends on what your statements contain.

![If the statements use no await and return no number the method is void Main and a returned number makes it int Main while await makes it async Task Main or async Task of int](../images/csharp-top-level-statements/signature.png)

*How the compiler picks the hidden Main signature*

---

## 3. Rules to Follow

A few rules keep the generated program valid.

| Rule | Why |
|---|---|
| Only one file in a project may hold top level statements | A program can have only one entry point |
| Statements must come before any type declaration in that file | Classes and records go at the bottom |
| Local functions are allowed | They become helpers inside the hidden method |
| The variable args is always available | It holds the command line arguments as strings |
| You may use await and return | The compiler picks a matching Main signature |

If two files have top level statements the build fails with error CS8802. Move the extra statements into a method on a class instead.

---

## 4. A Demo That Uses Every Feature

This program reads args and calls a local function and awaits a delay. It also prints the name of the generated type. It needs .NET 10 or newer to run as a single file.

```csharp
Console.WriteLine("Arguments: " + args.Length);
Console.WriteLine("Total: " + Add(40, 25));
await Task.Delay(100);
Console.WriteLine("Waited without writing async Main");
Console.WriteLine("Class name: " + typeof(Program).Name);

static int Add(int a, int b) => a + b;
```

Save it as app.cs and run `dotnet run app.cs` without any arguments. The output is below.

```plaintext
Arguments: 0
Total: 65
Waited without writing async Main
Class name: Program
```

1. `args.Length` is 0 because no arguments were passed.
2. `Add` is a local function declared at the bottom. It returns 65 for 40 and 25.
3. `await Task.Delay(100)` pauses for 100 milliseconds. The compiler makes the hidden Main async for you.
4. `typeof(Program).Name` prints Program and proves the class exists even though you never wrote it.

### 4.1 Returning an exit code

Scripts and CI pipelines read the exit code to know if a tool worked. Add `return 1;` as the last statement and the process exits with code 1. Zero means success by convention.

Try these changes yourself.

- Run the file with two words after `--` and check the argument count.
- Move the `Add` function above the first statement and see that it still works.
- Add a record declaration in the middle of the statements and read the compiler error.

---

## 5. Common Mistakes

These cause confusing errors in new projects.

- Adding a second Program.cs style file with statements to the same project.
- Putting a class declaration above the statements in the same file.
- Writing your own Main method next to top level statements and expecting both to run.
- Thinking top level statements are a scripting mode. They compile to normal IL like any other code.

> **Golden Rule**
> 
> Keep exactly one file with top level statements per project and put your types below the statements or in their own files.

---

## 6. Interview Questions

Expect these in a modern C# interview.

| Question | Answer |
|---|---|
| Which C# version added top level statements? | C# 9 which shipped with .NET 5 |
| What does the compiler generate? | A Program class with a hidden static entry method |
| How do you read arguments passed to the program? | Use the built in args variable |
| Can top level code use await? | Yes and the entry method becomes async |
| How many files may use them? | Only one file per project |

---

## 7. Quick Revision

Remember these points.

- Top level statements remove the need to write a class and Main.
- The compiler still creates a class named Program and an entry method.
- args holds the command line arguments.
- await and return change the generated signature.
- Only one file per project may contain them.

The next lesson **Namespaces and using** explains how C# groups types and how a file gets access to them.

