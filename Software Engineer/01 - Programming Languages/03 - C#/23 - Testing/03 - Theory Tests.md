# Theory Tests

*C# › Testing*

Source: https://algorithmxlr8.io/languages/csharp/module-23-testing/csharp-theory-tests

A theory is a test that runs many times with different data. You write the test method once with parameters and mark it with `[Theory]`. Attributes such as `[InlineData]` supply each set of arguments and xUnit reports every set as its own test case in the results.

![Three InlineData rows 6 and 38 and 12 and 62 and 18 and 85 each feed one Theory method which runs as three separate test cases](../images/csharp-theory-tests/overview.png)

*One theory method becomes several test cases*

This lesson shows InlineData and MemberData with the typed `TheoryData` helper. You will test a plywood price list with nine cases from three methods and learn how failures are reported per row.

---

## 1. The Problem Theories Solve

Copying a test to change one number makes the suite long and hard to maintain.

### 1.1 A story from Yamunanagar

> 💡 **Step by Step**
> 
> - Kirti runs a plywood trading firm in Yamunanagar with prices for three sheet thicknesses.
> - Her test file had one near identical test per thickness and per order size.
> - When the price list changed she had to edit a dozen copies and missed two of them.
> - Navdeep turned the copies into theories with one row per case and the file shrank to a third of its size.

### 1.2 Data driven testing

The logic of the check stays the same and only the inputs and expected outputs change. A theory keeps the logic in one place and the data in a clear table above it.

> 💡 **Think of It Like This**
> 
> Think of a quality checker with one gauge and a stack of sample sheets. The checking steps never change. Only the sheet on the table changes and each sheet gets its own pass or fail tag.
> 
> **The gauge and the steps are the theory method. Each sample sheet is one data row. The tag on each sheet is the result for one test case in the run.**

---

## 2. Fact Compared With Theory

The two attributes look alike but behave differently.

| Fact | Theory |
|---|---|
| No parameters | Has parameters |
| Runs once | Runs once per data row |
| Always true for the code | True for each set of data given |
| Data written inside the body | Data supplied by attributes |

---

## 3. Data Sources

xUnit offers three ways to supply rows.

![Use InlineData on the method for a few simple constants and MemberData from a static property for decimals or objects and ClassData from its own class when the data is shared](../images/csharp-theory-tests/sources.png)

*Choosing a data source for a theory*

### 3.1 InlineData

InlineData takes constants such as numbers and strings and bools. Attribute arguments cannot be decimals or objects. That is why the demo passes an int and casts it to decimal inside the test.

### 3.2 MemberData with TheoryData

MemberData names a static property or method that returns rows. `TheoryData<T1, T2, T3>` makes those rows strongly typed so a wrong type is a compile error instead of a runtime failure.

---

## 4. A Full Demo

A sheet is 8 by 4 feet which is 32 square feet. The price is the rate per square foot times 32 times the number of sheets. Set up the projects with these commands.

```bash
dotnet new classlib -n Plywood
dotnet new xunit -n Plywood.Tests
dotnet add Plywood.Tests/Plywood.Tests.csproj reference Plywood/Plywood.csproj
dotnet test Plywood.Tests
```

Save the pricer as `Plywood/SheetPricer.cs`.

```csharp
namespace Plywood;

public static class SheetPricer
{
    public const int SquareFeetPerSheet = 32;

    public static decimal RatePerSqFt(int thicknessMm) => thicknessMm switch
    {
        6 => 38m,
        12 => 62m,
        18 => 85m,
        _ => throw new ArgumentOutOfRangeException(nameof(thicknessMm))
    };

    public static decimal Price(int thicknessMm, int sheets) =>
        RatePerSqFt(thicknessMm) * SquareFeetPerSheet * sheets;
}
```

Save the tests as `Plywood.Tests/SheetPricerTests.cs`.

```csharp
using Plywood;

namespace Plywood.Tests;

public class SheetPricerTests
{
    [Theory]
    [InlineData(6, 38)]
    [InlineData(12, 62)]
    [InlineData(18, 85)]
    public void Rate_matches_price_list(int thickness, int expected)
    {
        Assert.Equal((decimal)expected, SheetPricer.RatePerSqFt(thickness));
    }

    [Theory]
    [InlineData(5)]
    [InlineData(10)]
    [InlineData(25)]
    public void Unknown_thickness_is_rejected(int thickness)
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => SheetPricer.RatePerSqFt(thickness));
    }

    public static TheoryData<int, int, decimal> Orders => new()
    {
        { 6, 10, 12160m },
        { 12, 5, 9920m },
        { 18, 2, 5440m },
    };

    [Theory]
    [MemberData(nameof(Orders))]
    public void Price_covers_full_sheets(int thickness, int sheets, decimal expected)
    {
        Assert.Equal(expected, SheetPricer.Price(thickness, sheets));
    }
}
```

The run reports nine tests from three methods. Your duration will differ.

```plaintext
Passed!  - Failed:     0, Passed:     9, Skipped:     0, Total:     9, Duration: 25 ms - Plywood.Tests.dll (net10.0)
```

1. The first theory checks the three rates of 38 and 62 and 85 rupees per square foot.
2. The second theory confirms that 5 and 10 and 25 mm are not on the price list.
3. Ten 6 mm sheets cost 38 times 32 times 10 which is 12160.
4. Five 12 mm sheets cost 9920 and two 18 mm sheets cost 5440.
5. Three methods with three rows each give nine test cases in the summary.

Try these changes yourself.

- Add a 9 mm rate of 50 to the pricer and a matching InlineData row.
- Add a fourth order row for three 12 mm sheets and work out the price first.
- Break one expected value and see that only that row fails.

---

## 5. How Results Are Reported

Each row is reported on its own so one bad row does not hide the others.

![A theory with three rows reports row 6 and row 12 as passed and row 18 as failed with its own message so the summary shows 2 passed and 1 failed](../images/csharp-theory-tests/report.png)

*Every theory row passes or fails on its own*

Test explorers in Visual Studio and Rider show each row with its argument values. That tells you at once which input broke.

---

## 6. Common Mistakes

Theories are simple but a few traps are common.

- Marking a parameterised method with Fact so it never runs with data.
- Trying to pass decimal values in InlineData.
- Pointing MemberData at an instance property instead of a static one.
- Packing unrelated checks into one theory just to share code.
- Putting the expected value in a different position than the parameter list.

> **Golden Rule**
> 
> Use a theory when only the data changes. Keep simple constants in InlineData and move decimals or objects to TheoryData.

---

## 7. Interview Questions

Data driven tests are a common interview topic.

| Question | Short answer |
|---|---|
| Fact versus Theory? | Fact runs once and Theory runs once per data row |
| Name three theory data sources | InlineData and MemberData and ClassData |
| Why can InlineData not hold decimal? | Attribute arguments must be compile time constants of simple types |
| What is TheoryData? | A strongly typed collection of rows for MemberData |
| If one row fails do the others still run? | Yes. Each row is its own test case |

---

## 8. Quick Revision

Remember these points.

- Theory marks a test with parameters that runs once per row.
- InlineData supplies constants right on the method.
- MemberData and TheoryData supply typed rows from a static member.
- Each row passes or fails on its own.
- Use theories when only the data changes between cases.

The next lesson **Mocking with Moq** shows how to replace real dependencies with fakes inside tests.

