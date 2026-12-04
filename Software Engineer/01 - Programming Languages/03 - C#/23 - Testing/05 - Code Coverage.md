# Code Coverage

*C# › Testing*

Source: https://algorithmxlr8.io/languages/csharp/module-23-testing/csharp-code-coverage

Code coverage measures how much of your code runs while the tests run. A coverage tool watches every line and every branch and reports which ones were never executed. Those untested parts are where bugs can hide unnoticed.

![dotnet test with XPlat Code Coverage lets coverlet record each line that runs into coverage.cobertura.xml in TestResults and reportgenerator turns it into an HTML report with green and red lines](../images/csharp-code-coverage/overview.png)

*From a test run to a coverage report*

This lesson shows how to collect coverage with coverlet and turn it into a readable report. You will find untested branches in a shawl pricing method and close the gaps with two more tests. You will also learn why a high number alone proves little.

---

## 1. Why Measure Coverage

Tests only protect the code they actually run.

### 1.1 A story from Almora

> 💡 **Step by Step**
> 
> - Deepa runs a handloom shawl cooperative in Almora that sells Pashmina and Merino and cotton blend shawls.
> - Her pricing tests all used Pashmina because it was the best seller.
> - A bulk order of Merino shawls went out at the wrong discount and nobody noticed for a month.
> - Kamal ran a coverage report and saw the Merino line and the discount line in red.

### 1.2 What coverage tells you

Coverage cannot prove code is correct. It shows clearly what is not tested at all. A red line in the report means no test would notice if that line broke.

> 💡 **Think of It Like This**
> 
> Think of a ward inspector walking through a hospital with a floor plan. Every room the inspector enters gets a tick. At the end the plan shows which rooms were never checked.
> 
> **The floor plan is your code. Each tick is a covered line. Unticked rooms are red lines in the report. A tick only means the room was entered and not that everything inside was fine.**

---

## 2. Line and Branch Coverage

Reports usually show two numbers.

| Metric | Counts | Example gap |
|---|---|---|
| Line coverage | Lines that ran at least once | The Merino line never ran |
| Branch coverage | Paths taken at each decision | The discount path when count is 10 or more |
| Method coverage | Methods called at least once | A helper no test calls |

Branch coverage is stricter. A line with an if can run while one of its two paths is never taken.

---

## 3. Collecting Coverage

The xunit template already includes the `coverlet.collector` package.

```bash
dotnet new classlib -n Shawls
dotnet new xunit -n Shawls.Tests
dotnet add Shawls.Tests/Shawls.Tests.csproj reference Shawls/Shawls.csproj
dotnet test Shawls.Tests --collect:"XPlat Code Coverage"
```

The run writes a file named coverage.cobertura.xml inside a new folder under TestResults. Turn it into an HTML report with the ReportGenerator tool.

```bash
dotnet tool install --global dotnet-reportgenerator-globaltool
reportgenerator -reports:"Shawls.Tests/TestResults/*/coverage.cobertura.xml" -targetdir:coverage -reporttypes:Html
```

Open `coverage/index.html` in a browser. Covered lines are green and missed lines are red and partly covered branches are yellow.

---

## 4. Finding the Gaps

Here is the method under test.

```csharp
namespace Shawls;

public static class ShawlPricer
{
    public static decimal Price(string wool, int count)
    {
        if (count <= 0)
        {
            throw new ArgumentOutOfRangeException(nameof(count));
        }

        decimal rate = wool switch
        {
            "Pashmina" => 4200m,
            "Merino" => 1800m,
            _ => 900m
        };

        if (count >= 10)
        {
            rate *= 0.9m;
        }

        return rate * count;
    }
}
```

The first test file checks only Pashmina and the zero count error.

```csharp
using Shawls;

namespace Shawls.Tests;

public class ShawlPricerTests
{
    [Fact]
    public void Two_pashmina_shawls_cost_8400()
    {
        Assert.Equal(8400m, ShawlPricer.Price("Pashmina", 2));
    }

    [Fact]
    public void Zero_shawls_is_rejected()
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => ShawlPricer.Price("Pashmina", 0));
    }
}
```

![The Price call covers the throw and the Pashmina rate of 4200 while the Merino rate of 1800 and the other wool rate of 900 are not covered](../images/csharp-code-coverage/branches.png)

*The report shows which branches no test reached*

1. Two Pashmina shawls cost 4200 times 2 which is 8400 so that path is green.
2. A count of 0 hits the throw so the guard is green.
3. No test uses Merino or another wool so those arms are red.
4. No test orders 10 or more so the discount line is red too.

### 4.1 Closing the gaps

Add these two tests inside the same test file.

```csharp
    [Fact]
    public void Ten_merino_shawls_get_ten_percent_off()
    {
        Assert.Equal(16200m, ShawlPricer.Price("Merino", 10));
    }

    [Fact]
    public void Unknown_wool_uses_the_base_rate()
    {
        Assert.Equal(900m, ShawlPricer.Price("Cotton blend", 1));
    }
```

Ten Merino shawls get 10 percent off 1800 which is 1620 each and 16200 in total. A cotton blend shawl uses the base rate of 900. Run the tests again and you get this summary with every branch now green.

```plaintext
Passed!  - Failed:     0, Passed:     4, Skipped:     0, Total:     4, Duration: 19 ms - Shawls.Tests.dll (net10.0)
```

Your duration will differ.

---

## 5. What a Number Really Means

Coverage shows that code ran and not that it was checked.

![High coverage gives a real safety net only when the tests assert results and otherwise lines ran but bugs still slip through](../images/csharp-code-coverage/meaning.png)

*Coverage counts only matter with real assertions*

A test with no assertion can push coverage to 100 percent and catch nothing. Aim for meaningful tests on business rules first. Many teams pick a floor such as 80 percent and fail the build when coverage drops below it.

---

## 6. Common Mistakes

Coverage targets can backfire.

- Chasing 100 percent by testing trivial getters.
- Writing tests without assertions just to colour lines green.
- Looking only at line coverage and missing untested branches.
- Counting generated code and test projects in the total.
- Treating a green report as proof that the code is correct.

> **Golden Rule**
> 
> Use coverage to find untested code and not as a score to game. Every test that raises coverage must also assert something meaningful.

---

## 7. Interview Questions

Coverage questions test judgement more than tools.

| Question | Short answer |
|---|---|
| What does coverage measure? | How much code runs while the tests run |
| Line versus branch coverage? | Lines executed versus decision paths taken |
| Which tool collects coverage for xUnit? | coverlet through the XPlat Code Coverage collector |
| Is 100 percent coverage enough? | No. Tests still need real assertions |
| How do you exclude code from coverage? | Mark it with the ExcludeFromCodeCoverage attribute |

---

## 8. Quick Revision

Remember these points.

- Coverage shows which lines and branches your tests execute.
- Collect it with dotnet test and the XPlat Code Coverage collector.
- ReportGenerator turns the XML into an HTML report.
- Red lines and branches show where tests are missing.
- High coverage without assertions gives false confidence.

This completes Module 23. The next lesson **Minimal APIs** starts the ASP.NET Core module with your first web API.

