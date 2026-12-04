# Assertions

*C# › Testing*

Source: https://algorithmxlr8.io/languages/csharp/module-23-testing/csharp-assertions

An assertion is the line in a test that decides pass or fail. xUnit puts them all on the static `Assert` type. Each method checks one condition and throws an exception with a clear message when the condition does not hold.

![The result from the code under test goes to an Assert method which returns quietly when the condition holds and throws an assertion exception when it fails so the runner marks the test failed](../images/csharp-assertions/overview.png)

*An assertion either returns or throws*

This lesson tours the assertion families in xUnit for values and strings and collections and exceptions. You will run six tests against a lentil grading class and learn which assertion gives the most helpful failure.

---

## 1. Why Assertions Matter

A test without the right assertion either passes by accident or fails with a useless message.

### 1.1 A story from Yadgir

> 💡 **Step by Step**
> 
> - Shilpa runs a toor dal processing unit in Yadgir that grades each lot by moisture.
> - Her early tests used only `Assert.True` so failures never said what value had actually come back.
> - Basavaraj rewrote them with Equal and Contains and Throws.
> - Now a failing test says which lot failed and what value was expected and what came back.

### 1.2 Specific beats general

`Assert.True(list.Count == 2)` and `Assert.Equal(2, list.Count)` check the same thing. Only the second one prints both numbers when it fails. The message below is what you see when the list holds two items but the test expected three.

```plaintext
Assert.Equal() Failure: Values differ
Expected: 3
Actual:   2
```

> 💡 **Think of It Like This**
> 
> Think of a quality inspector at a dal mill. One inspector only stamps pass or fail. A better inspector writes that the moisture was 13 percent when the limit is 12. The second report tells you exactly what to fix.
> 
> **The first inspector is Assert.True. The second is a specific assertion like Assert.Equal. The written report is the failure message.**

---

## 2. The Assertion Families

Choose the most specific method for what you are checking.

![Assert families for values and collections and strings and exceptions all lead to picking the most specific one which gives a clear failure message](../images/csharp-assertions/families.png)

*Four families of xUnit assertions*

### 2.1 Values and strings

| Method | Checks |
|---|---|
| `Equal(expected, actual)` | Two values are equal with expected first |
| `Equal(31.67, x, precision: 2)` | Doubles match after rounding |
| `True` and `False` | A condition |
| `Null` and `NotNull` | Whether a reference is null |
| `InRange(x, low, high)` | A value falls between two limits |
| `StartsWith` and `Contains` on strings | Text appears where expected |

### 2.2 Collections

| Method | Checks |
|---|---|
| `Contains(items, predicate)` | At least one item matches |
| `DoesNotContain(items, predicate)` | No item matches |
| `All(items, action)` | Every item passes inner assertions |
| `Empty` and `Single` | The count is zero or exactly one |

---

## 3. Asserting Exceptions

Two methods check thrown exceptions and they differ in one important way.

![When code throws ArgumentNullException then Throws of ArgumentException fails because the type must match exactly while ThrowsAny of ArgumentException passes because subclasses count](../images/csharp-assertions/throws.png)

*Throws needs the exact type and ThrowsAny accepts subclasses*

Both return the exception object so you can check its message or properties. Use `ThrowsAsync` with await for async methods. Both also fail when no exception is thrown at all which catches code that silently accepts bad input.

---

## 4. A Full Demo

The grader assigns grade A up to 10 percent moisture and grade B up to 12 percent and rejects anything wetter. Create the projects with these commands.

```bash
dotnet new classlib -n DalGrading
dotnet new xunit -n DalGrading.Tests
dotnet add DalGrading.Tests/DalGrading.Tests.csproj reference DalGrading/DalGrading.csproj
dotnet test DalGrading.Tests
```

Save the class as `DalGrading/Grader.cs`.

```csharp
namespace DalGrading;

public record Lot(string Id, decimal MoisturePercent, int Bags);

public class Grader
{
    public string Grade(Lot lot) => lot.MoisturePercent switch
    {
        <= 10m => "A",
        <= 12m => "B",
        _ => "Rejected"
    };

    public IReadOnlyList<Lot> Accepted(IEnumerable<Lot> lots) =>
        lots.Where(lot => Grade(lot) != "Rejected").ToList();

    public double AverageBags(IEnumerable<Lot> lots) => lots.Average(lot => lot.Bags);

    public Lot Find(IEnumerable<Lot> lots, string id) =>
        lots.FirstOrDefault(lot => lot.Id == id) ?? throw new KeyNotFoundException(id);
}
```

Save the tests as `DalGrading.Tests/GraderTests.cs`.

```csharp
using DalGrading;

namespace DalGrading.Tests;

public class GraderTests
{
    private readonly Grader _grader = new();
    private readonly List<Lot> _lots =
    [
        new("YG1", 9.5m, 40),
        new("YG2", 11.8m, 25),
        new("YG3", 13.2m, 30),
    ];

    [Fact]
    public void Dry_lot_gets_grade_A()
    {
        Assert.Equal("A", _grader.Grade(_lots[0]));
    }

    [Fact]
    public void Wet_lot_is_rejected()
    {
        string grade = _grader.Grade(_lots[2]);

        Assert.Equal("rejected", grade, ignoreCase: true);
        Assert.StartsWith("Rej", grade);
    }

    [Fact]
    public void Accepted_keeps_only_dry_enough_lots()
    {
        var accepted = _grader.Accepted(_lots);

        Assert.Equal(2, accepted.Count);
        Assert.Contains(accepted, lot => lot.Id == "YG2");
        Assert.DoesNotContain(accepted, lot => lot.Id == "YG3");
        Assert.All(accepted, lot => Assert.True(lot.MoisturePercent <= 12m));
    }

    [Fact]
    public void Average_bags_is_close_to_31_67()
    {
        double average = _grader.AverageBags(_lots);

        Assert.Equal(31.67, average, precision: 2);
        Assert.InRange(average, 30, 35);
    }

    [Fact]
    public void Empty_list_has_no_average()
    {
        Assert.Throws<InvalidOperationException>(() => _grader.AverageBags([]));
    }

    [Fact]
    public void Unknown_id_throws_a_lookup_error()
    {
        var ex = Assert.Throws<KeyNotFoundException>(() => _grader.Find(_lots, "YG9"));

        Assert.Equal("YG9", ex.Message);
    }
}
```

Running the tests prints this summary. Your duration will differ.

```plaintext
Passed!  - Failed:     0, Passed:     6, Skipped:     0, Total:     6, Duration: 21 ms - DalGrading.Tests.dll (net10.0)
```

1. Lot YG1 has 9.5 percent moisture so it gets grade A.
2. Lot YG3 at 13.2 percent is Rejected and the ignoreCase option accepts lower case in the expected text.
3. Two lots pass and All checks that each one is at or below 12 percent.
4. 40 and 25 and 30 bags average to about 31.67 which matches at two decimal places.
5. Average on an empty list throws InvalidOperationException.
6. The returned KeyNotFoundException carries the missing id as its message.

Try these changes yourself.

- Change the expected count to 3 and read the failure message.
- Replace Throws with ThrowsAny of SystemException in the last test.
- Add a test that uses `Assert.Single` on lots with grade A.

---

## 5. Common Mistakes

Small assertion habits make a big difference.

- Putting the actual value first in Equal so messages are backwards.
- Comparing doubles with plain Equal and failing on tiny rounding.
- Using True for everything and getting vague messages.
- Using Throws when the code throws a subclass of the expected type.
- Writing a test with no assertion at all.

> **Golden Rule**
> 
> Use the most specific assertion and put the expected value first. Check exceptions with Throws for an exact type and ThrowsAny when subclasses are fine.

---

## 6. Interview Questions

Interviewers often ask about assertion choices.

| Question | Short answer |
|---|---|
| Why put expected first in Equal? | So the failure message labels the values correctly |
| How do you compare doubles? | Use Equal with a precision or a tolerance |
| Throws versus ThrowsAny? | Throws needs the exact type while ThrowsAny accepts derived types |
| How do you test async exceptions? | await Assert.ThrowsAsync |
| What does Assert.All do? | Runs inner assertions on every item of a collection |

---

## 7. Quick Revision

Remember these points.

- Assertions throw when a condition is false and that fails the test.
- Equal takes expected first and actual second.
- Collection asserts include Contains and DoesNotContain and All.
- Throws checks an exact type and returns the exception.
- Specific assertions give clear failure messages.

The next lesson **Theory Tests** shows how to run one test with many sets of input data.

