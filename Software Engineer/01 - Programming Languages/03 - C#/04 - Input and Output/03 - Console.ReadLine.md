# Console.ReadLine

*C# › Input and Output*

Source: https://algorithmxlr8.io/languages/csharp/module-4-input-and-output/csharp-console-readline

Most programs need to ask the user something. In a console program the simplest way is `Console.ReadLine`. It pauses the program until the user types a line and presses Enter. Then it hands back what was typed as a string.

![The program calls Console.ReadLine which waits for Enter and the typed text Kusum flows through standard input and comes back without the Enter key so name holds Kusum](../images/csharp-console-readline/overview.png)

*How Console.ReadLine gets a line from the user*

This lesson covers how ReadLine behaves for normal text and empty lines and the end of input. You will see how to show a prompt and clean up spaces and how input can come from a pipe instead of the keyboard.

---

## 1. Programs That Ask Questions

A tool that only prints is useful. A tool that listens is far more useful.

### 1.1 A story from Bhind

> 💡 **Step by Step**
> 
> - Jitendra runs a mustard oil mill in Bhind and registers farmers who bring seed for crushing.
> - Typing details straight into a spreadsheet gave rows with stray spaces and empty cells.
> - His daughter Kusum wrote a console tool that asks for the name and town and phone one by one.
> - The tool trims spaces and marks a missing phone clearly so the register stays tidy.

### 1.2 Reading always gives text

ReadLine returns a string even when the user types digits. Turning that text into a number is the job of the next lesson. Here you focus on getting the line safely.

> 💡 **Think of It Like This**
> 
> Think of an enquiry window at a government office. The clerk asks a question and waits. You speak your answer and say done. The clerk writes exactly what you said on a slip.
> 
> **The clerk asking and waiting is ReadLine. Saying done is pressing Enter. The slip is the returned string. If you walk away without answering the clerk writes nothing at all which is `null`.**

---

## 2. The Three Possible Results

The return type is `string?` because the result can be missing.

![If ReadLine sees text then Enter it returns that text and Enter alone returns an empty string while the end of input returns null](../images/csharp-console-readline/results.png)

*What Console.ReadLine can return*

| Situation | Return value |
|---|---|
| User types Bhind and presses Enter | The string Bhind |
| User presses Enter alone | An empty string |
| Input ends with Ctrl+D or Ctrl+Z or a file runs out | null |
| User types spaces around a word | The spaces are kept |

An empty string and null are different. Empty means the user answered with nothing. Null means there was no answer at all. Your code should handle both.

---

## 3. Prompts and Cleaning

Good input code follows a small pattern.

1. Print a prompt with `Console.Write` so the cursor waits on the same line.
2. Call ReadLine and store the result in a `string?` variable.
3. Trim spaces with `?.Trim()` so a null does not crash the program.
4. Use ?? or a check to supply a fallback when the value is missing.

### 3.1 Read and ReadKey

`Console.Read` returns the code of one character as an `int`. `Console.ReadKey` returns a key press at once without waiting for Enter. ReadKey only works with a real keyboard and fails when input is redirected.

---

## 4. Input from a Pipe

Standard input does not have to be a keyboard. Another command can feed it.

![printf sends two lines through a pipe into standard input where line 1 becomes name and line 2 becomes town with spaces and phone gets null because nothing is left](../images/csharp-console-readline/pipe.png)

*Feeding ReadLine from a pipe*

Piping input makes a program easy to test because the same lines go in every time. Scripts and online judges feed programs this way too.

---

## 5. A Demo Fed by a Pipe

This program asks three questions. It needs .NET 10 or newer to run as a single file.

```csharp
Console.Write("Your name: ");
string? name = Console.ReadLine();
Console.Write("Your town: ");
string? town = Console.ReadLine();
Console.Write("Your phone: ");
string? phone = Console.ReadLine();

Console.WriteLine();
Console.WriteLine($"Hello {name}");
Console.WriteLine($"Town as typed: [{town}]");
Console.WriteLine($"Town trimmed: [{town?.Trim()}]");
Console.WriteLine($"Phone given: {phone != null}");
Console.WriteLine($"Phone shown as: {phone ?? "not given"}");
```

Save it as greet.cs and feed it two lines so the run is repeatable.

```bash
printf 'Kusum\n  Bhind  \n' | dotnet run greet.cs
```

The output is below.

```plaintext
Your name: Your town: Your phone: 
Hello Kusum
Town as typed: [  Bhind  ]
Town trimmed: [Bhind]
Phone given: False
Phone shown as: not given
```

1. The three prompts share one line because piped answers are not echoed to the screen.
2. The first line Kusum becomes name.
3. The second line keeps its spaces and Trim removes them.
4. Input ran out before the third question so phone is `null`.
5. The ?? operator turns that null into the text not given.

Run it without the pipe and press Enter on the phone question. Phone given now prints True because an empty string is not `null`.

Try these changes yourself.

- Pipe three lines and include a phone number.
- Use `string.IsNullOrWhiteSpace(phone)` to treat empty and null the same way.
- Print the length of the raw town text before and after Trim.

---

## 6. Common Mistakes

Input code is where many crashes start.

- Calling a method on the result without checking for `null`.
- Forgetting to trim so Bhind and Bhind with a space become different towns.
- Using ReadKey in a program that will receive piped input.
- Expecting ReadLine to return a number.

> **Golden Rule**
> 
> Treat every line from ReadLine as untrusted text. Check for null and trim it before you use it.

---

## 7. Interview Questions

Input handling comes up in practical rounds.

| Question | Answer |
|---|---|
| What type does Console.ReadLine return? | string? because it can return null |
| When does ReadLine return null? | When the input stream has ended |
| What does pressing Enter alone return? | An empty string |
| Difference between ReadLine and ReadKey? | ReadLine waits for Enter while ReadKey returns one key press at once |
| Does ReadLine include the Enter character? | No. The line break is removed |

---

## 8. Quick Revision

Remember these points.

- ReadLine waits for Enter and returns the typed line.
- Enter alone gives an empty string and end of input gives `null`.
- Show a prompt with Write before reading.
- Trim and check every value you read.
- Pipes let you feed the same input every run.

The next lesson **Parsing User Input** turns these strings into numbers safely.

