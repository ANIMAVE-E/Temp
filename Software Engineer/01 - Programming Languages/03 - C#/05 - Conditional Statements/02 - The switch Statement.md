# The switch Statement

*C# › Conditional Statements*

Source: https://algorithmxlr8.io/languages/csharp/module-5-conditional-statements/csharp-the-switch-statement

When a decision depends on one value with many possible matches a long else if chain gets noisy. The switch statement checks one value against a list of case labels and jumps straight to the matching section. It is common for menu choices and status codes and product grades.

![The grade value goes into switch which jumps to the matching case such as AA for export or A or B for local roasters or PB for premium and anything else goes to default](../images/csharp-the-switch-statement/overview.png)

*switch jumps to one matching section*

This lesson covers the syntax of switch and the rule that sections cannot fall through. You will see how to share one body between several labels and when to use `default`.

---

## 1. One Value Many Choices

Grading and categorising are natural fits for `switch`.

### 1.1 A story from Chikmagalur

> 💡 **Step by Step**
> 
> - Ganesh runs a coffee estate in Chikmagalur that sorts beans into grades such as AA and A and B and PB.
> - His sorting tool used a long else if chain that compared the grade text again and again.
> - A new grade added at the bottom of the chain was easy to miss during reviews.
> - His daughter Shruthi rewrote it as a switch where each grade has its own clearly labelled `case`.

### 1.2 Why switch reads better

The value is written once at the top. Each case shows exactly which value it handles. Grouped labels make shared behaviour obvious.

> 💡 **Think of It Like This**
> 
> Think of the sorting counter at a post office. Each letter has a PIN code and the clerk drops it straight into the bag for that code. Letters with unknown codes go into a separate tray for checking.
> 
> **The PIN code is the switch value. Each labelled bag is a `case`. The tray for unknown codes is `default`. The clerk dropping the letter straight into one bag is the jump to the matching `case`.**

---

## 2. Syntax

A switch has one value and several sections.

```csharp
switch (grade)
{
    case "AA":
        Console.WriteLine("Export");
        break;
    case "A":
    case "B":
        Console.WriteLine("Local");
        break;
    default:
        Console.WriteLine("Unknown");
        break;
}
```

| Part | Meaning |
|---|---|
| switch (value) | The value to compare |
| case label: | A constant to match such as a number or a string or an enum member |
| break | Leaves the switch after a section finishes |
| default: | Runs when no case matches. It is optional |
| Stacked labels | Several labels on one section share its code |

### 2.1 Which types work

The classic switch works on integers and chars and strings and bools and enums. Since C# 7 it can also match types and patterns which a later lesson covers. For an enum your editor can fill in every member as a case so none is forgotten.

Labels must be constants and no two labels can repeat. String matching is exact so "aa" does not match "AA".

---

## 3. No Fall Through

In C and Java a section without break runs on into the next one. C# forbids that.

![A case label with no code may share the next body which ends with break but a case with code and no break would fall into the next one so C# reports error CS0163](../images/csharp-the-switch-statement/fall.png)

*C# allows stacked labels but not fall through*

- Every section with code must end with break or return or throw or a goto.
- Empty labels stacked together are allowed and share the next body.
- This rule removes a whole class of bugs where a missing break runs the wrong code.
- If you truly need to continue into another section use `goto case "A";` which is rare.

---

## 4. A Demo at the Coffee Estate

This program describes bean grades and picks a work shift by day number. It needs .NET 10 or newer to run as a single file.

```csharp
Describe("A");
Describe("AA");
Describe("B");
Describe("PB");
Describe("x");
Console.WriteLine(PickingShift(1));
Console.WriteLine(PickingShift(7));

static void Describe(string grade)
{
    switch (grade)
    {
        case "AA":
            Console.WriteLine("AA: largest beans for export");
            break;
        case "A":
        case "B":
            Console.WriteLine($"{grade}: good beans for local roasters");
            break;
        case "PB":
            Console.WriteLine("PB: peaberry sold at a premium");
            break;
        default:
            Console.WriteLine($"{grade}: unknown grade");
            break;
    }
}

static string PickingShift(int day)
{
    switch (day)
    {
        case 1: case 2: case 3: case 4: case 5:
            return "Weekday shift";
        case 6:
            return "Half day";
        default:
            return "Rest day";
    }
}
```

Save it as grades.cs and run `dotnet run grades.cs`. The output is below.

```plaintext
A: good beans for local roasters
AA: largest beans for export
B: good beans for local roasters
PB: peaberry sold at a premium
x: unknown grade
Weekday shift
Rest day
```

1. A and B share one section so both print the local roaster line with their own grade.
2. AA and PB each have their own section.
3. x matches no case so default prints unknown grade.
4. In PickingShift days 1 to 5 are stacked labels that share one `return`.
5. Day 7 matches nothing so default returns Rest day.
6. A return also ends a section so no break is needed after it.

Try these changes yourself.

- Remove one break and read the CS0163 error.
- Call Describe with "aa" and explain the result.
- Add a case for grade C that shares the section with A and B.

---

## 5. Common Mistakes

Watch for these in switch code.

- Forgetting break and expecting the compiler to add it.
- Leaving out default so bad values are ignored silently.
- Switching on text typed by users without normalising its letter casing first.
- Using a switch where a dictionary lookup would be simpler.

> **Golden Rule**
> 
> Give every switch a default section that does something visible so unknown values never pass unnoticed.

---

## 6. Interview Questions

Switch rules are a favourite C# question.

| Question | Answer |
|---|---|
| Does C# allow fall through between cases? | No. A section with code must end with break or return or throw |
| How do two labels share code? | Stack the labels with no code between them |
| Is default required? | No but it is good practice |
| Can case labels be strings? | Yes. Matching is exact and case sensitive |
| What error do you get for a missing break? | CS0163 control cannot fall through |

---

## 7. Quick Revision

Remember these points.

- switch compares one value against constant labels.
- Each section ends with break or return or `throw`.
- Stacked labels share one body.
- default handles every unmatched value.
- String labels match exactly.

The next lesson **Switch Expressions** shows a shorter form that returns a value directly.

