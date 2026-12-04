# Unit Testing with xUnit

*C# › Testing*

Source: https://algorithmxlr8.io/languages/csharp/module-23-testing/csharp-unit-testing-with-xunit

A unit test is a small piece of code that calls your code and checks the result. xUnit is the most popular test framework for modern .NET and the one ASP.NET Core itself uses. You mark a method with `[Fact]` and the runner calls it and reports pass or fail.

![A solution holds the Soya class library and the Soya.Tests project and dotnet test runs the xUnit runner which finds every Fact and reports passes or a failure with expected and actual values](../images/csharp-unit-testing-with-xunit/overview.png)

*dotnet test runs every Fact in the test project*

This lesson sets up a class library and a test project from the command line. You will write four tests using the Arrange Act Assert shape and run them with `dotnet test`. You will also learn how xUnit creates a fresh object for every test.

---

## 1. Why Write Unit Tests

Manual checking does not scale as code grows.

### 1.1 A story from Washim

> 💡 **Step by Step**
> 
> - Varsha runs a soybean trading desk in Washim that bills farmers with a small commission.
> - A change to the rounding code once billed every farmer two percent too much for a week.
> - Her developer Sandeep added unit tests for every billing rule.
> - Now any change that breaks a rule fails a test in seconds before it reaches a single farmer.

### 1.2 What a good unit test looks like

It tests one behaviour and runs in milliseconds. It needs no database or network. It gives the same answer every time. A suite of such tests also works as living documentation because each test name states one rule of the system.

> 💡 **Think of It Like This**
> 
> Think of the weighbridge at a mandi. Each morning the operator places a known 100 kg weight on it and checks the reading. If the reading is off the bridge is fixed before any farmer is weighed.
> 
> **The known weight is your test input. The expected reading is the assertion. The morning check is dotnet test. Fixing the bridge first is fixing code before release.**

---

## 2. Setting Up the Projects

Tests live in their own project that references the code under test.

```bash
dotnet new classlib -n Soya
dotnet new xunit -n Soya.Tests
dotnet add Soya.Tests/Soya.Tests.csproj reference Soya/Soya.csproj
dotnet test Soya.Tests
```

1. `dotnet new classlib` creates the library that holds MandiPrice.
2. `dotnet new xunit` creates a test project with xUnit and the test runner packages.
3. `dotnet add reference` lets the tests see the library.
4. `dotnet test` builds both projects and runs every test.

The xunit template adds a global using for the Xunit namespace so Fact and Assert work without extra imports.

---

## 3. The Code Under Test

MandiPrice works out a bill with a commission and rejects bad input.

```csharp
namespace Soya;

public class MandiPrice
{
    private readonly decimal _commissionRate;

    public MandiPrice(decimal commissionRate)
    {
        if (commissionRate < 0)
        {
            throw new ArgumentOutOfRangeException(nameof(commissionRate));
        }
        _commissionRate = commissionRate;
    }

    public decimal Total(decimal quintals, decimal ratePerQuintal)
    {
        if (quintals <= 0)
        {
            throw new ArgumentException("Quantity must be positive", nameof(quintals));
        }
        decimal amount = quintals * ratePerQuintal;
        return amount + amount * _commissionRate;
    }
}
```

Save it as `Soya/MandiPrice.cs`. It is plain code with no knowledge of tests.

---

## 4. Writing Tests

Every test follows the same three step shape.

![Arrange creates a MandiPrice of 0.02 then Act calls Total of 10 and 4500 then Assert checks Equal 45900 and the test passes when it matches and fails when it differs](../images/csharp-unit-testing-with-xunit/aaa.png)

*Arrange then Act then Assert*

```csharp
using Soya;

namespace Soya.Tests;

public class MandiPriceTests
{
    private readonly MandiPrice _price = new(0.02m);

    [Fact]
    public void Total_adds_two_percent_commission()
    {
        decimal total = _price.Total(10m, 4500m);

        Assert.Equal(45900m, total);
    }

    [Fact]
    public void Total_with_zero_commission_is_plain_amount()
    {
        var noCommission = new MandiPrice(0m);

        decimal total = noCommission.Total(2m, 4600m);

        Assert.Equal(9200m, total);
    }

    [Fact]
    public void Total_rejects_zero_quantity()
    {
        Assert.Throws<ArgumentException>(() => _price.Total(0m, 4500m));
    }

    [Fact]
    public void Negative_commission_is_rejected()
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => new MandiPrice(-0.01m));
    }
}
```

Save it as `Soya.Tests/MandiPriceTests.cs`. Run `dotnet test Soya.Tests` and you get this summary line.

```plaintext
Passed!  - Failed:     0, Passed:     4, Skipped:     0, Total:     4, Duration: 18 ms - Soya.Tests.dll (net10.0)
```

The duration will be different on your machine. Everything else matches.

1. 10 quintals at Rs 4500 is 45000 and two percent adds 900 so the total is 45900.
2. With zero commission 2 quintals at Rs 4600 give exactly 9200.
3. `Assert.Throws` passes only when the exact exception type is thrown.
4. Test names read like sentences so a failure explains itself.

Try these changes yourself.

- Change the expected value in the first test to 45000 and read the failure message.
- Add a test for 5 quintals at Rs 4400 with two percent commission.
- Run `dotnet test --filter Total` to run only tests whose names contain Total.

---

## 5. One Object per Test

xUnit creates a new instance of the test class for every single test.

![The xUnit runner creates a new MandiPriceTests object for test 1 and another new object for test 2 so no state leaks between tests](../images/csharp-unit-testing-with-xunit/instance.png)

*A fresh test class object for each Fact*

That is why the `_price` field is safe to share in the demo. Use the constructor for setup. Implement IDisposable on the test class when you need cleanup after each test.

---

## 6. Common Mistakes

These make test suites slow or flaky.

- Testing many behaviours in one test so a failure is hard to read.
- Calling real databases or web APIs from unit tests.
- Using static fields that carry state between tests.
- Writing tests that depend on the current time or random values.
- Asserting nothing and passing by accident.

> **Golden Rule**
> 
> One behaviour per test with a clear name and the Arrange Act Assert shape. Keep unit tests fast and free of outside systems.

---

## 7. Interview Questions

Testing questions come up in nearly every backend interview.

| Question | Short answer |
|---|---|
| What does Fact mean in xUnit? | A test method with no parameters that is always run |
| How does xUnit do setup? | Through the test class constructor |
| How is teardown done? | Implement IDisposable on the test class |
| Does xUnit share one instance across tests? | No. It creates a new instance per test |
| What is Arrange Act Assert? | Set up the inputs then call the code then check the result |

---

## 8. Quick Revision

Remember these points.

- Create tests with dotnet new xunit and reference the code project.
- Mark tests with Fact and run them with dotnet test.
- Follow Arrange Act Assert in every test.
- xUnit builds a new test class object for every test.
- Good unit tests are fast and isolated and repeatable.

The next lesson **Assertions** covers the full set of Assert methods for checking results.

