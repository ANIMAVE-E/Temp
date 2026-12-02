# Compilation Process

*Java › Introduction to Java*

Source: https://algorithmxlr8.io/languages/java/module-1-introduction-to-java/compilation-process

The previous topic on how Java works treated **javac** as a single black box that turns a .java file into bytecode. In reality, that one command runs your source code through four distinct internal stages, each catching a different category of mistake.  
Understanding those stages is what turns a cryptic compiler error into something you can diagnose in seconds instead of minutes.

---

## 1. Recap: Where javac Fits

Compiling happens once, whenever your source changes, and it is entirely separate from running the program. **javac** reads one or more .java files and, if every stage below succeeds, writes out a .class file for every class it finds, ready for the JVM to load and execute later.

![javac internally runs source code through a lexer, a parser, a semantic analyzer, and a bytecode generator](images/compilation-process/1784203132648-997106465.png)

*All four stages happen inside the single javac command you type, nothing here requires separate tools or extra steps from you.*

> **This topic is about compile time only**
>
> Nothing described here happens again at run time. Once a .class file exists and passes these checks, the JVM trusts it was already validated and focuses on loading, verifying, and executing it, the subject of the previous topic.

---

## 2. Stage One: Lexical Analysis

The first thing javac does is read your source file as raw text and break it into a stream of **tokens**, the smallest meaningful chunks of the language: keywords, identifiers, literals, operators, and punctuation. This stage is called **lexical analysis**, or tokenizing.  
Whitespace and comments are discarded entirely at this stage, they carry no meaning to the compiler from this point onward.

![The line int total = price + tax; is scanned character by character and split into individual tokens](images/compilation-process/1784203134698-444579379.png)

*Notice the tokenizer does not yet know if this line makes sense, it only knows how to split valid characters into recognizable pieces.*

- **Keywords**: reserved words like int, if, class, that have a fixed meaning to the language.
- **Identifiers**: names you chose, like total, price, or tax.
- **Literals**: fixed values written directly in code, like 5, 3.14, or "hello".
- **Operators and separators**: symbols like =, +, semicolons, and braces.

> **A lexical error looks different from other errors**
>
> If javac finds a character sequence that cannot form any valid token at all, for example an unterminated string missing its closing quote, it fails right here, before parsing or type checking ever runs.

---

## 3. Stage Two: Parsing into a Syntax Tree

Once the source is a flat stream of tokens, the **parser** checks whether those tokens are arranged according to Java's grammar rules, and if so, organizes them into a tree structure called an **abstract syntax tree**, or AST.  
Every statement, expression, and declaration becomes a node in this tree, nested exactly the way the language rules require.

![The statement total = price + tax becomes a small tree: an assignment node containing the variable total and a plus expression combining price and tax](images/compilation-process/1784203136200-647601148.png)

*This tree form is what makes the next stage possible, semantic analysis walks this exact structure rather than re-reading raw text.*

This is the stage that catches **syntax errors**: a missing semicolon, an unmatched brace, or an expression that simply does not follow the grammar of the language, regardless of whether the identifiers involved even exist.

```java
public class Billing {
    public static void main(String[] args) {
        int total = 200 +   // parser fails here, expression is incomplete
    }
}
```

---

## 4. Stage Three: Semantic Analysis

A syntax tree can be grammatically perfect and still be nonsense. **Semantic analysis** is where javac actually reasons about meaning: it resolves every identifier to a real declaration, checks that types are compatible wherever they interact, and verifies a handful of language rules that go beyond pure grammar.

![Semantic analysis walks the syntax tree performing symbol resolution, type checking, flow analysis, and exception checking](images/compilation-process/1784203137793-811629547.png)

*These four checks run independently of each other, so a single line of code can fail more than one of them at once.*

| Check | What it catches |
|---|---|
| Symbol resolution | Using a variable, method, or class that was never declared, reported as cannot find symbol. |
| Type checking | Assigning or combining incompatible types, reported as incompatible types. |
| Definite assignment (flow analysis) | Reading a local variable before it has definitely been given a value on every possible path. |
| Checked exception analysis | Calling a method that declares a checked exception without catching it or declaring it yourself. |

```java
public class Billing {
    public static void main(String[] args) {
        int total = price + 5;  // fails here: cannot find symbol 'price'
        System.out.println(total);
    }
}
```

---

## 5. Stage Four: Bytecode Generation

Only once semantic analysis fully succeeds does javac move to the final stage: walking the verified syntax tree one more time and emitting **bytecode**, the instruction set the JVM understands, into one .class file per class.  
Bytecode is not native machine code, it is a compact, stack based instruction set designed to be identical no matter which operating system compiled it.

A single Java statement typically expands into several bytecode instructions. The assignment **total = price + tax;** becomes roughly: load price onto an internal stack, load tax, add them, and store the result back into total's memory slot. You never write these instructions yourself, javac generates them from your source automatically.

> **One class, one file, always**
>
> Even a single .java file with several classes in it, or classes nested inside one another, produces a separate .class file per class. A nested class named Inner inside Outer compiles to a file literally named Outer$Inner.class.

---

## 6. Inside a .class File

A .class file is not just raw bytecode, it is a structured binary format defined precisely by the Java Virtual Machine specification, and every JDK vendor's compiler must produce files that match it exactly.

![A .class file starts with a magic number and version, followed by a constant pool, fields table, methods table, and attributes](images/compilation-process/1784203139502-769565425.png)

*The constant pool exists so that repeated names and literal values only need to be stored once and referenced by a small numeric index everywhere else in the file.*

- **Magic number**: the first four bytes of every .class file are always the fixed value 0xCAFEBABE, which is how the JVM instantly recognizes a valid class file.
- **Version numbers**: which Java release compiled the file, used to reject bytecode compiled for a newer Java version than the JVM running it.
- **Constant pool**: a table holding every string literal, class name, field name, and method reference the class uses, referenced elsewhere by index.
- **Fields and methods tables**: describe every field and method the class declares, with the actual bytecode instructions attached to each method.
- **Attributes**: extra metadata such as the original source file name and line number information used to build stack traces.

> **Why this matters day to day**
>
> The version number stored in every .class file is exactly why you sometimes see UnsupportedClassVersionError: it means a .class file compiled with a newer JDK is being run on an older JVM that has never heard of that version number.

---

## 7. Common Compile-Time Errors

Nearly every error javac reports traces back to one of the four stages above. Recognizing which stage produced an error tells you immediately what kind of mistake to look for.

![Compile time errors fall into four buckets: syntax errors, symbol errors, type errors, and unhandled checked exceptions](images/compilation-process/1784203141290-591420366.png)

*A syntax error means the parser could not even build a tree, the other three mean the tree built fine but semantic analysis rejected it.*

| Error message | Stage it comes from | Typical cause |
|---|---|---|
| ';' expected | Parsing | A missing semicolon at the end of a statement. |
| reached end of file while parsing | Parsing | An unmatched opening brace somewhere earlier in the file. |
| cannot find symbol | Semantic analysis | A misspelled variable, method, or class name, or a genuinely missing declaration. |
| incompatible types | Semantic analysis | Assigning a value of one type to a variable of an incompatible type. |
| variable might not have been initialized | Semantic analysis | Reading a local variable on a path where it was never assigned a value. |
| unreported exception must be caught or declared | Semantic analysis | Calling a method that throws a checked exception without handling it. |

> **Java never runs a partially broken file**
>
> If any class in a file fails at any stage, javac produces no .class file for it at all, even for code paths your program would never actually reach. This is different from many interpreted languages, where a broken function only fails the moment it is actually called.

---

## 8. Compiling Multiple Files and Useful javac Options

Real programs are rarely a single file. javac happily accepts several source files, or a wildcard, in one invocation, and compiles all of them together, resolving references between them in the same semantic analysis pass.

![javac Billing.java LineItem.java compiles both files together, producing a separate .class file for each](images/compilation-process/1784203142903-99298631.png)

*When classes reference each other across files, compiling them together in one command lets javac resolve those references without needing them pre-compiled.*

```bash
javac Billing.java LineItem.java
javac *.java
javac -d out src/Billing.java
```

| Option | What it does |
|---|---|
| -d  | Writes compiled .class files into the given output directory instead of next to the source. |
| -cp  | Sets the classpath javac searches for classes your code depends on that are not being compiled right now. |
| -Xlint | Enables extra warnings for risky but technically legal code, such as unchecked generic operations. |
| -verbose | Prints every class file loaded and generated during compilation, useful for debugging classpath issues. |

---

## 9. Key Takeaways

- **javac** runs your source through four stages every time: lexical analysis, parsing, semantic analysis, and bytecode generation.
- Lexical analysis turns text into **tokens**, and parsing turns tokens into an **abstract syntax tree**, catching syntax errors along the way.
- **Semantic analysis** resolves symbols, checks types, verifies definite assignment, and checks handling of checked exceptions, this is where cannot find symbol and incompatible types come from.
- A .class file is a structured binary format: a magic number, version, constant pool, fields, methods, and attributes, not just raw instructions.
- If any class in a file fails at any stage, javac produces no output for it at all, compilation is all or nothing per file.
- javac can compile many source files in one invocation, and options like **-d** and **-cp** control where output goes and what dependencies it can see.
