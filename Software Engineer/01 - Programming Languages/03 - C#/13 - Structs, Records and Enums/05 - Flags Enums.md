# Flags Enums

*C# › Structs, Records and Enums*

Source: https://algorithmxlr8.io/languages/csharp/module-13-structs-records-and-enums/csharp-flags-enums

A flags enum lets one value hold several options at the same time. Each member gets its own bit and you combine members with the `|` operator. The `[Flags]` attribute tells .NET to print the combined value as a list of names.

![View with bits 0001 and Edit with bits 0010 are combined with bitwise OR into 0011 which prints as View and Edit](../images/csharp-flags-enums/overview.png)

*Two flags combined into one value*

This lesson shows how to design a flags enum with powers of two. You will add and remove and test flags with bitwise operators and see how the attribute changes the printed text.

---

## 1. The Problem Flags Enums Solve

A normal enum holds exactly one choice but many settings need several choices at once.

### 1.1 A story from Nadiad

> 💡 **Step by Step**
> 
> - Hetal manages the software for a milk cooperative in Nadiad with clerks and supervisors and a manager.
> - Each staff member needed some mix of view and edit and approve and export rights.
> - Her colleague Bhavesh first used four separate bool columns and every new right meant a new column and new checks everywhere.
> - Hetal replaced them with one Access flags enum stored as a single integer.

### 1.2 Switches on a board

> 💡 **Think of It Like This**
> 
> Think of the switchboard in a room with four switches for the fan and the light and the plug and the AC. Any mix can be on at once and you can flip one without touching the others.
> 
> **Each switch is one bit and one enum member. The whole board is the combined flags value. Flipping a switch on is an OR while flipping it off is an AND NOT.**

---

## 2. Designing a Flags Enum

Give each member a value like 1 or 2 or 4 or 8 so every member owns a single bit.

```csharp
[Flags]
enum Access
{
    None = 0,
    View = 1,
    Edit = 2,
    Approve = 4,
    Export = 8,
    All = View | Edit | Approve | Export,
}
```

`None` with value 0 means that no flag is turned on. Named combinations like `All` are allowed and make common sets easy to use. You can also write the values as `1 << 0` and `1 << 1` and so on to make the bits obvious.

### 2.1 The four operations

All work with flags comes down to these operators.

| Goal | Code | Meaning |
|---|---|---|
| Combine | Access.View \| Access.Edit | Turn on both bits |
| Add one | rights \|= Access.Approve | Turn on one more bit |
| Remove one | rights &= ~Access.Edit | Turn off that bit only |
| Test one | rights.HasFlag(Access.Edit) | True if the bit is on |
| Test fast | (rights & Access.Edit) != 0 | Same test without a method call |

---

## 3. How the Bits Change

Every operation works on the bits of one integer.

![Starting from 0011 a test against Approve gives 0000 while adding Approve gives 0111 and then removing Edit gives 0101](../images/csharp-flags-enums/ops.png)

*Testing and adding and removing flags*

1. AND keeps only bits that are on in both values so testing Approve on 0011 gives zero.
2. OR turns a bit on and leaves the other bits as they were.
3. The `~` operator flips every bit of Edit so an AND with that result clears only the Edit bit.
4. The stored value stays one small integer however many flags are on.

---

## 4. Full Demo Program

This program gives a clerk some rights and then changes them. It runs as a single file on .NET 10 or newer.

```csharp
var clerk = Access.View | Access.Edit;
Console.WriteLine(clerk);
Console.WriteLine((int)clerk);

Console.WriteLine(clerk.HasFlag(Access.Edit));
Console.WriteLine((clerk & Access.Approve) != 0);

clerk |= Access.Approve;
Console.WriteLine(clerk);

clerk &= ~Access.Edit;
Console.WriteLine(clerk);

var manager = Access.All;
Console.WriteLine(manager);
Console.WriteLine(Access.None);

[Flags]
enum Access
{
    None = 0,
    View = 1,
    Edit = 2,
    Approve = 4,
    Export = 8,
    All = View | Edit | Approve | Export,
}
```

Save it as access.cs and run `dotnet run access.cs` to see this output.

```plaintext
View, Edit
3
True
False
View, Edit, Approve
View, Approve
All
None
```

1. The combined value prints as a list of names because of the `[Flags]` attribute.
2. Its number is 3 since View is 1 and Edit is 2.
3. `HasFlag` confirms Edit is on while the AND test shows Approve is off.
4. Adding Approve makes the value 7 which prints three names in value order.
5. Removing Edit leaves View and Approve.
6. A value that exactly matches a named member like All prints that single name.

Try these changes yourself.

- Remove the `[Flags]` attribute and see that the first line prints 3 instead of names.
- Change Approve to 3 and check which flags `HasFlag(Access.Approve)` now reports wrongly.
- Print `Access.All & ~Access.Export` and predict the names first.

---

## 5. Common Mistakes

Most flags bugs come from the values chosen for members.

- Numbering members 1 and 2 and 3 so that 3 overlaps with 1 plus 2.
- Forgetting a `None = 0` member and having no clear empty value.
- Calling `HasFlag(Access.None)` which is always true for any value.
- Using a flags enum for choices that can never be combined such as a single order status.

> **Golden Rule**
> 
> Use powers of two for every single flag and keep 0 for None. Only use flags when combinations make sense.

---

## 6. Interview Questions

Flags enums come up when interviewers test bitwise skills.

| Question | Short answer |
|---|---|
| What does the Flags attribute do? | It makes ToString and parsing treat the value as a set of names |
| Why use powers of two? | So each member owns one bit and combinations never collide |
| How do you remove a flag? | AND the value with the bitwise complement of that flag |
| How do you check a flag quickly? | AND the value with the flag and compare the result with zero |
| What is HasFlag of None? | Always true because every value contains zero bits |

---

## 7. Quick Revision

These points cover the topic.

- A flags enum stores several options in one integer.
- Single flags take values 1 and 2 and 4 and 8 with None as 0.
- OR adds a flag while AND NOT removes it. A plain AND tests it.
- `[Flags]` makes the printed text a list of names.
- Named combinations like All are handy shortcuts.

The next lesson **Tuples and Deconstruction** shows how to return and unpack several values without a new type.

