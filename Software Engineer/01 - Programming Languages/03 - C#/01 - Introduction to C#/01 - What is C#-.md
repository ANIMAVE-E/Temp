# What is C#?

*C# › Introduction to C#*

Source: https://algorithmxlr8.io/languages/csharp/module-1-introduction-to-csharp/csharp-what-is-csharp

C# is a modern programming language made by Microsoft and pronounced C sharp. It was designed by Anders Hejlsberg and first shipped with the .NET Framework in 2002. Today it builds web APIs and games and desktop apps and cloud services on Windows and Linux and macOS.

![Pains of C++ and Visual Basic led to C# which gives static types and garbage collection and LINQ and cross platform support](../images/csharp-what-is-csharp/overview.png)

*Why C# was created and what it gives you*

This first lesson explains what C# is and how a C# program actually runs. You will see the role of .NET and the CLR. You will also run a short program that uses records and LINQ and tasks so you get a feel for modern C#.

---

## 1. Real World Story and the Problem C# Solves

C# was built to give developers one productive language for a whole platform.

### 1.1 A story from Coimbatore

> 💡 **Step by Step**
> 
> - Meenakshi runs a textile export firm in Coimbatore that ships fabric to 60 buyers.
> - Her team kept orders in spreadsheets and a small Windows tool that kept crashing.
> - Her developer Arjun wrote a web API in C# with ASP.NET Core and reused the same order classes in a new desktop app.
> - Both apps shared one codebase and the API now runs on a cheap Linux server.

### 1.2 The problem at Microsoft

In the late 1990s Windows developers juggled C++ for speed and Visual Basic for quick apps. C++ was powerful but easy to get wrong with manual memory. Microsoft wanted a safe language with garbage collection and a rich library that felt familiar to C++ and Java developers.

### 1.3 Why it matters for you

> 💡 **Think of It Like This**
> 
> Think of a well run railway network. Trains of many kinds run on the same tracks and follow the same signals. A central control room keeps them safe and on time.
> 
> **C# is the train you build. .NET is the track and the station facilities. The CLR is the control room that runs every train and cleans up after it.**

---

## 2. Core Ideas

Four ideas explain most of what makes C# what it is.

### 2.1 C# is statically typed

Every value has a type and the compiler checks it before the program runs. Editors use these types to give accurate suggestions and safe renames. The `var` keyword lets the compiler infer a type when it is obvious.

### 2.2 C# is object oriented

Code is organised into classes with fields and methods. C# supports inheritance and interfaces and also lighter types like structs and records. Later modules cover each of these.

### 2.3 C# runs on .NET

.NET is the platform that runs C# programs. It includes the CLR runtime and a very large base class library. Modern .NET is open source and runs on Windows and Linux and macOS.

### 2.4 C# keeps growing

A new C# version ships every year with .NET. Recent versions added records and pattern matching and collection expressions. Older code keeps working as the language grows.

| Trait | What it means for you |
|---|---|
| Statically typed | Type errors show up while you build the project |
| Garbage collected | The runtime frees memory you no longer use |
| Object oriented | Classes and interfaces organise large codebases |
| Rich standard library | Files and JSON and HTTP and collections are ready to use |
| Cross platform | The same code runs on Windows and Linux and macOS |

---

## 3. How a C# Program Runs

C# uses a two step model that sits between a compiled and an interpreted language.

![Program.cs goes through the Roslyn compiler into IL inside a dll and the CLR compiles that IL to machine code at run time](../images/csharp-what-is-csharp/build.png)

*From C# source to running machine code*

1. You write code in files that end with .cs.
2. The compiler named Roslyn checks types and turns the code into Intermediate Language called IL.
3. IL is stored in a .dll file along with information about your types.
4. When the program starts the CLR uses a JIT compiler to turn IL into machine code for the current CPU.

This design lets one build run on many operating systems. The JIT can also tune the machine code for the exact CPU it is running on.

---

## 4. Where C# Fits

Few languages cover as many kinds of software as C#.

![One language and runtime used for ASP.NET Core web APIs and Unity games and Windows desktop apps and cloud functions](../images/csharp-what-is-csharp/fit.png)

*The main places C# is used*

Backend teams use ASP.NET Core for APIs. Game studios use Unity where gameplay code is written in C#. Many banks and large companies run internal systems on .NET.

---

## 5. Your First C# Program

Modern C# lets a whole program be a single line.

```csharp
Console.WriteLine("Hello, C#!");
```

Save it as hello.cs and run `dotnet run hello.cs` in a terminal. Running a single file this way needs .NET 10 or newer. The output is below.

```plaintext
Hello, C#!
```

1. `Console` is a class from the base library that talks to the terminal.
2. `WriteLine` prints text and moves to a new line.
3. There is no class or Main method because top level statements let the compiler create them for you.

---

## 6. A First Taste of Modern C#

This program totals the orders of three fabric shops at the same time. It uses a record for the data and LINQ to add numbers and tasks to run work in parallel. The code needs .NET 10 or newer and no extra packages.

```csharp
var shops = new List<Shop>
{
    new("RS Puram Textiles", [1200, 450, 830]),
    new("Gandhipuram Fabrics", [2999, 610]),
    new("Peelamedu Weaves", [350, 975, 440, 1280]),
};

int[] totals = await Task.WhenAll(shops.Select(shop => Task.Run(() => shop.Orders.Sum())));

for (int i = 0; i < shops.Count; i++)
{
    Console.WriteLine($"{shops[i].Name,-20} Rs {totals[i]}");
}
Console.WriteLine($"{"All shops",-20} Rs {totals.Sum()}");

record Shop(string Name, int[] Orders);
```

Save the file as shops.cs and run `dotnet run shops.cs` in a terminal. You will see this output.

```plaintext
RS Puram Textiles    Rs 2480
Gandhipuram Fabrics  Rs 3609
Peelamedu Weaves     Rs 3045
All shops            Rs 9134
```

1. `record Shop` declares a small data type with a name and an array of order amounts in one line.
2. `Sum` is a LINQ method that adds every number in the array.
3. `Task.Run` starts each total on a thread pool thread.
4. `await Task.WhenAll` waits for every task and returns the results in the same order as the shops.
5. The `,-20` inside the interpolated string pads each name to 20 characters so the columns line up.

Notice that the output order is always the same. Tasks can finish in any order but WhenAll keeps results in input order. Async programming gets its own module later in the course.

Try these changes yourself.

- Add a fourth shop and check that the grand total changes.
- Replace `Sum` with `Max` to print the largest order of each shop.
- Print the number of orders next to each shop using `Length`.

---

## 7. Tools and Ecosystem

A C# developer mostly works with these tools.

- The .NET SDK gives you the dotnet command to create and build and test projects.
- Visual Studio and VS Code and JetBrains Rider are the common editors.
- NuGet is the package manager with hundreds of thousands of libraries.
- ASP.NET Core and Entity Framework Core are the main web and database frameworks.

---

## 8. Strengths and Limits

C# is a strong general choice with a few tradeoffs to know.

| Strengths | Limits |
|---|---|
| Excellent editor support and refactoring | The language is large and takes time to master |
| Fast runtime with a mature garbage collector | Apps need the .NET runtime unless published as self contained |
| LINQ and async await make code short and clear | Fewer data science libraries than Python |
| One language for web and games and desktop | Startup is slower than Go unless you use native AOT |

Java is the closest alternative and fills a very similar role. Go suits small network services with tiny binaries. C# shines when one team builds many kinds of apps on one platform.

---

## 9. Who Uses C#

C# runs a lot of software you have probably used.

- Stack Overflow is built with C# and .NET.
- Unity games on phones and consoles use C# for gameplay code.
- Microsoft runs Bing and many Azure services on .NET.
- Visual Studio itself is largely written in C#.
- Many banks and insurance firms in India run internal systems on .NET.

---

## 10. Common Mistakes

Beginners usually hit these in their first few days.

- Thinking C# only runs on Windows. Modern .NET runs on Linux and macOS too.
- Mixing up C# the language with .NET the platform.
- Forgetting that comparing strings with == treats Delhi and delhi as different values.
- Following old .NET Framework tutorials instead of modern .NET guides.

> **Golden Rule**
> 
> Learn the language on the latest .NET version. Old .NET Framework code still works but new projects should target current .NET.

---

## 11. Interview Questions

These come up often in C# and .NET interviews.

| Question | Short answer |
|---|---|
| What is the difference between C# and .NET? | C# is the language and .NET is the platform with the runtime and libraries |
| What is the CLR? | The Common Language Runtime that loads IL and manages memory and threads |
| What is IL? | Intermediate Language that the compiler produces and the JIT turns into machine code |
| Is C# compiled or interpreted? | Compiled to IL and then JIT compiled to machine code at run time |
| Does C# need manual memory management? | No. The garbage collector frees objects that are no longer used |

---

## 12. Quick Revision

Remember these points before the next lesson.

- C# was designed by Anders Hejlsberg at Microsoft and shipped in 2002.
- It is statically typed and object oriented and garbage collected.
- The compiler produces IL and the CLR turns IL into machine code with a JIT.
- Modern .NET is open source and cross platform.
- The same language powers web backends and Unity games and Windows tools.

The next lesson **.NET and the CLR** looks closely at the runtime that loads and runs every C# program.

