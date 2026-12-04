# Source Generators

*C# › Advanced C#*

Source: https://algorithmxlr8.io/languages/csharp/module-25-advanced-csharp/csharp-source-generators

A source generator is a plug in for the C# compiler that writes extra code while your project builds. It reads your code and adds new source files that compile together with it. Work that would otherwise happen with reflection at run time happens once at build time instead.

![Your code with partial declarations is read by the Roslyn compiler and a source generator adds new .g.cs files which are compiled together into one dll with no run time reflection](../images/csharp-source-generators/overview.png)

*A generator adds code during the build*

This lesson explains what generators are allowed to change and what they leave alone. You will use two generators that ship with .NET for regular expressions and JSON. You will also see the skeleton of a generator you could write yourself.

---

## 1. The Problem Source Generators Solve

Reflection is flexible but it costs start up time and blocks some deployment options.

### 1.1 A story from Gangtok

> 💡 **Step by Step**
> 
> - Nima runs a travel desk in Gangtok that checks permits for groups going to Tsomgo Lake and Nathula.
> - The permit checker ran as a small cloud function and every cold start spent time reflecting over types for JSON.
> - Karma switched the JSON and regex code to the built in source generators.
> - Start up became faster and the function could be published with native AOT.

### 1.2 What a generator can do

A generator can add new files and fill in partial classes and methods. It cannot change or delete code you wrote. That rule keeps your source as the truth while the generator only adds to it.

> 💡 **Think of It Like This**
> 
> Think of a permit office that prints blank forms with your name already filled in at the start of the day. When a group arrives the clerk only adds the dates. Nobody has to look up names from a register at the counter.
> 
> **Printing forms in the morning is the build. The pre filled form is generated code. Looking up names at the counter is reflection at run time.**

---

## 2. Generators That Ship With .NET

You can use generators today without writing one.

| Attribute or type | Generates |
|---|---|
| `[GeneratedRegex]` | A compiled regular expression method |
| `[JsonSerializable]` on a JsonSerializerContext | Serialization code for listed types |
| `[LoggerMessage]` | Fast logging methods |
| `[LibraryImport]` | Native interop code |

### 2.1 Partial members

Generators fill in declarations that you mark as partial.

![You write the partial PermitPattern declaration and the generator writes the regex body and the two halves are compiled as one method](../images/csharp-source-generators/partial.png)

*Your declaration plus the generated body*

---

## 3. Reflection Compared With Generation

The serializer can learn about your types in two ways.

![Reflection based JSON inspects Trip at run time when the app starts while generated JSON writes Trip code ahead of time during the build and both use the same Serialize call](../images/csharp-source-generators/compare.png)

*Run time inspection compared with build time generation*

- Generated code starts faster because nothing is inspected at run time.
- Trimming and native AOT keep exactly the code that is used.
- Mistakes such as an unsupported type show up as build errors.
- The generated files can be viewed in the IDE under Analyzers.

---

## 4. A Full Demo Program

This program checks permit numbers with a generated regex and saves a trip with generated JSON code. Run it with `dotnet run permits.cs` on .NET 10 or newer.

```csharp
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Text.RegularExpressions;

string[] permits = ["SKM-2041", "skm-77", "SKM-3310", "WB-1200"];
foreach (string permit in permits)
{
    string result = PermitRules.PermitPattern().IsMatch(permit) ? "valid" : "invalid";
    Console.WriteLine($"{permit}: {result}");
}

var trip = new Trip("Tsomgo Lake", 4, ["SKM-2041", "SKM-3310"]);
string json = JsonSerializer.Serialize(trip, TripJson.Default.Trip);
Console.WriteLine(json);

Trip back = JsonSerializer.Deserialize(json, TripJson.Default.Trip)!;
Console.WriteLine($"{back.Place} for {back.People} people");

static partial class PermitRules
{
    [GeneratedRegex(@"^SKM-\d{4}$")]
    public static partial Regex PermitPattern();
}

record Trip(string Place, int People, string[] Permits);

[JsonSourceGenerationOptions(PropertyNamingPolicy = JsonKnownNamingPolicy.CamelCase)]
[JsonSerializable(typeof(Trip))]
partial class TripJson : JsonSerializerContext
{
}
```

The output is fixed.

```plaintext
SKM-2041: valid
skm-77: invalid
SKM-3310: valid
WB-1200: invalid
{"place":"Tsomgo Lake","people":4,"permits":["SKM-2041","SKM-3310"]}
Tsomgo Lake for 4 people
```

1. The pattern accepts SKM followed by a dash and exactly four digits.
2. skm in lower case and only two digits both fail and WB is the wrong prefix.
3. TripJson is a partial context and the generator writes the code behind `TripJson.Default.Trip`.
4. The camel case option comes from JsonSourceGenerationOptions.
5. Deserialize uses the same generated metadata to rebuild the record.

Try these changes yourself.

- Add `RegexOptions.IgnoreCase` to the attribute and predict the new results.
- Remove the JsonSerializable line and read the build error.
- Open the generated files in your IDE and find the regex code.

---

## 5. Writing Your Own Generator

A generator is a class in a separate project that targets netstandard2.0 and references Microsoft.CodeAnalysis.CSharp.

```csharp
[Generator]
public class HelloGenerator : IIncrementalGenerator
{
    public void Initialize(IncrementalGeneratorInitializationContext context)
    {
        context.RegisterPostInitializationOutput(ctx =>
            ctx.AddSource("Hello.g.cs", "static class Hello { public static string Text => \"Namaste\"; }"));
    }
}
```

The app project references it as an analyzer. Real generators use the incremental pipeline to react only to the syntax they care about so builds stay fast.

---

## 6. Common Mistakes

These make generators confusing.

- Forgetting the partial keyword on the declaration a generator must fill.
- Expecting a generator to rewrite existing methods.
- Writing a non incremental generator that slows every keystroke in the IDE.
- Mixing reflection based and generated JSON options by accident.
- Referencing the generator as a normal library instead of an analyzer.

> **Golden Rule**
> 
> Reach for the built in generators first. They remove run time reflection and make your app ready for AOT publishing.

---

## 7. Interview Questions

Generators come up in performance focused interviews.

| Question | Short answer |
|---|---|
| What is a source generator? | A compiler plug in that adds source files during the build |
| Can it change your code? | No. It can only add new code |
| Why prefer generated JSON? | Faster start up and safe trimming |
| Which interface do modern generators use? | IIncrementalGenerator |
| Name a built in generator | GeneratedRegex or JsonSerializable or LoggerMessage |

---

## 8. Quick Revision

Remember these points.

- Generators run inside the compiler and add new files.
- They fill partial classes and methods but never edit your code.
- GeneratedRegex and JsonSerializable ship with .NET.
- Generated code replaces run time reflection.
- Custom generators implement IIncrementalGenerator.

The next lesson **Advanced Pattern Matching** shows the powerful patterns modern C# offers for checking the shape of data.

