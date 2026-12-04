# Regular Expressions

*C# › Strings Deep Dive*

Source: https://algorithmxlr8.io/languages/csharp/module-9-strings-deep-dive/csharp-regular-expressions

A regular expression is a small pattern language for finding text that has a certain shape. Instead of writing loops over characters you describe the shape once and let the engine search. In C# the `Regex` class in `System.Text.RegularExpressions` does this work.

![A pattern and a text go into the Regex engine which can answer IsMatch or return a Match with groups or produce a new string with Replace](../images/csharp-regular-expressions/overview.png)

*A pattern and a text go in and answers come out*

This lesson covers the common pattern tokens and the main Regex methods. You will validate vehicle numbers and pull order data out of an SMS with named groups. You will also mask a phone number and split messy text.

---

## 1. Why Regular Expressions Exist

Many text checks are about shape and not exact words.

### 1.1 A story from Kadapa

> 💡 **Step by Step**
> 
> - Harika runs a farm supply shop in Kadapa and Naveen reads payment SMS messages into her ledger.
> - Each SMS had an order number and an amount but the words around them changed.
> - His code used IndexOf and Substring with magic numbers and broke whenever the bank changed a word.
> - One pattern with named groups now pulls the order and amount from every message.

### 1.2 The idea in everyday terms

> 💡 **Think of It Like This**
> 
> Think of a sorting clerk at a post office who is told to pick out every envelope with a six digit PIN code at the bottom. The clerk does not care about the names or streets. Only the shape of the PIN matters.
> 
> **The instruction about six digits is the pattern. The pile of envelopes is the input text. The clerk is the regex engine and each picked envelope is a match.**

---

## 2. Pattern Building Blocks

These tokens cover most everyday patterns.

| Token | Meaning | Example match |
|---|---|---|
| `\d` | Any digit | 7 |
| `\s` | Any whitespace | a space or a tab |
| `[A-Z]` | One capital letter | K |
| `{2}` or `{1,2}` | Exactly two or one to two of the previous | AP |
| `+` and `*` | One or more and zero or more | 4512 |
| `^` and `$` | Start and end of the text | Whole string checks |
| `( )` | A capture group | Day in a date |
| `(?<name> )` | A named capture group | id or amt |
| `(?= )` | Lookahead that checks without consuming | Digits before the last four |

Write patterns as verbatim strings with `@` so each backslash reaches the engine as it is.

---

## 3. The Main Methods

Each method answers a different question.

- `IsMatch` returns true when the pattern is found anywhere or the whole text when you use ^ and $.
- `Match` returns the first match with its groups and a `Success` flag.
- `Matches` returns every match so you can loop over them.
- `Replace` returns a new string with each match replaced.
- `Split` breaks text wherever the pattern matches.

Pass `RegexOptions.IgnoreCase` to ignore capital and small letters. Both static calls such as `Regex.Match` and instance calls on a stored `Regex` work.

---

## 4. How It Works Inside

The engine first parses the pattern and then tries it at positions in the text.

![Creating a Regex parses the pattern once and each call tries it at each position to return a match or a failed match while a badly written pattern can burn CPU until it times out](../images/csharp-regular-expressions/engine.png)

*The regex engine parses once and scans many times*

1. Creating a `Regex` object parses the pattern once.
2. Each call scans the text from left to right and tries the pattern at each position.
3. On success the match records where each group started and ended.
4. Patterns with nested repeats can backtrack a huge number of times on bad input.

For patterns used often keep one `Regex` in a static field or use the `[GeneratedRegex]` attribute which builds the matcher at compile time. When the input comes from users pass a timeout so a bad pattern cannot freeze your server.

---

## 5. Full Demo Program

This program checks vehicle numbers and reads payment SMS text. It needs .NET 10 or newer to run with `dotnet run orders.cs`.

```csharp
using System.Text.RegularExpressions;

string[] plates = ["AP 04 AB 1234", "ap 04 ab 1234", "AP04AB1234", "TS 09 C 77"];
var plate = new Regex(@"^[A-Z]{2} \d{2} [A-Z]{1,2} \d{4}$");
foreach (string p in plates)
{
    Console.WriteLine($"{p,-14} {plate.IsMatch(p)}");
}

string sms = "Order 4512 paid Rs 1250 on 12-11-2026 and order 4513 paid Rs 980 on 13-11-2026";
foreach (Match m in Regex.Matches(sms, @"order (?<id>\d+) paid Rs (?<amt>\d+)", RegexOptions.IgnoreCase))
{
    Console.WriteLine($"Order {m.Groups["id"].Value} amount {m.Groups["amt"].Value}");
}

Match date = Regex.Match(sms, @"(\d{2})-(\d{2})-(\d{4})");
Console.WriteLine($"First date: day {date.Groups[1].Value} month {date.Groups[2].Value}");

string masked = Regex.Replace("Call 9876543210 now", @"\d(?=\d{4})", "*");
Console.WriteLine(masked);

string[] parts = Regex.Split("seeds, fertiliser;tools  ,pipes", @"\s*[,;]\s*");
Console.WriteLine(string.Join("|", parts));
```

The output is below.

```plaintext
AP 04 AB 1234  True
ap 04 ab 1234  False
AP04AB1234     False
TS 09 C 77     False
Order 4512 amount 1250
Order 4513 amount 980
First date: day 12 month 11
Call ******3210 now
seeds|fertiliser|tools|pipes
```

1. Only the first plate fits two capitals and two digits and one or two capitals and four digits with single spaces.
2. The lower case plate fails because the pattern is case sensitive.
3. `Matches` with IgnoreCase finds both orders and the named groups give each id and amount.
4. The date pattern has three groups and group 1 is the day and group 2 is the month.
5. The lookahead replaces each digit that still has four digits after it so only 3210 stays visible.
6. `Split` breaks on commas or semicolons with any spaces around them.

Try these changes yourself.

- Add `RegexOptions.IgnoreCase` to the plate check and predict which lines change.
- Change the mask so the last two digits stay visible instead of four.
- Pull the year out of every date with `Matches`.

---

## 6. Common Mistakes

Regex bugs are often silent so watch for these.

- Forgetting ^ and $ so a plate check passes when extra text surrounds the plate.
- Writing patterns in regular strings and losing backslashes.
- Creating a new Regex inside a hot loop instead of reusing one.
- Reading `Groups[1]` without checking `Success` first.
- Using a regex where a simple `Contains` or `Split` is enough.

> **Golden Rule**
> 
> Anchor validation patterns with ^ and $. Keep patterns short and test them with good and bad samples.

---

## 7. Interview Questions

Regex questions test both syntax and judgement.

| Question | Short answer |
|---|---|
| Which namespace holds Regex? | System.Text.RegularExpressions |
| How do you get a named group? | Read match.Groups["name"].Value |
| What is a lookahead? | A check for what follows that does not consume characters |
| How can a regex freeze a server? | Catastrophic backtracking on bad input |
| What does GeneratedRegex do? | Builds the matcher at compile time for speed |

---

## 8. Quick Revision

Remember these points.

- A regex describes the shape of text.
- Use IsMatch to check and Match or Matches to extract.
- Named groups make extraction code readable.
- Write patterns as verbatim strings and anchor validations.
- Reuse Regex objects and set timeouts for user input.

This completes Module 9. The next lesson **Classes and Objects** starts Module 10 and shows how to model real things with your own types.

