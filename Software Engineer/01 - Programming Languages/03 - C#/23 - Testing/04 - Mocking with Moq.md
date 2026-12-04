# Mocking with Moq

*C# › Testing*

Source: https://algorithmxlr8.io/languages/csharp/module-23-testing/csharp-mocking-with-moq

Real classes talk to databases and payment gateways and SMS providers. A unit test should not. Moq is a popular library that creates fake versions of interfaces at run time so you can control what they return and check how they were called.

![A test creates OrderService and gives it a mock payment gateway and a mock SMS sender from Moq so the real bank and SMS provider are never called](../images/csharp-mocking-with-moq/overview.png)

*Moq fakes replace real dependencies in a test*

This lesson shows how to design code so it can be mocked and how to use Setup and Returns and Verify. You will test an order service four ways without any real payment or message ever being sent.

---

## 1. The Problem Mocking Solves

Code that calls outside systems is hard to test directly.

### 1.1 A story from Zirakpur

> 💡 **Step by Step**
> 
> - Manpreet runs a tiffin delivery service in Zirakpur that charges customers online and sends an SMS for each order.
> - Early tests called the real payment sandbox and failed whenever its network was slow.
> - Rohit put the gateway and the SMS sender behind interfaces and used Moq in the tests.
> - The tests now run in milliseconds and they cover declined payments and timeouts that were hard to trigger before.

### 1.2 Design for testing

Moq works on interfaces and virtual members. The service receives its dependencies through the constructor instead of creating them. That lets a test pass in fakes and the real app pass in real implementations.

> 💡 **Think of It Like This**
> 
> Think of a film shoot where a stunt performer stands in for the hero. The stand in looks right from the camera and does exactly what the director scripts. Nobody risks the real star for a fall scene.
> 
> **The real star is the real payment gateway. The stand in is the mock. The director script is Setup and Returns. Checking that the fall happened on cue is Verify.**

---

## 2. Moq Essentials

A handful of calls cover most tests.

### 2.1 Core API

| Code | Meaning |
|---|---|
| `new Mock<IPaymentGateway>()` | Creates a fake for the interface |
| `mock.Object` | The fake instance you pass to your code |
| `Setup(x => x.Charge(...)).Returns(v)` | Scripts the answer for matching calls |
| `ReturnsAsync(v)` and `ThrowsAsync(ex)` | Scripts results for async methods |
| `It.IsAny<T>()` and `It.Is<T>(pred)` | Match any argument or one that passes a check |
| `Verify(x => ..., Times.Once())` | Fails unless the call happened that many times |

### 2.2 A test from start to end

Most mock based tests follow this path.

![Setup ChargeAsync to return true then call PlaceAsync for 3 meals and the mock answers true so the service sends the SMS and Verify checks Send was called once](../images/csharp-mocking-with-moq/flow.png)

*Setup then act then Verify*

---

## 3. Stubs and Mocks

The same Moq object can play two roles.

![In stub style Setup and Returns feed the input and you assert on the result while in mock style you run the code and Verify that a call happened](../images/csharp-mocking-with-moq/stub.png)

*A stub feeds data and a mock checks calls*

Moq builds these fakes at run time with a dynamic proxy so you never write fake classes by hand. Use stub style when the dependency provides data. Use Verify when the important outcome is a side effect such as an SMS. Verifying every call makes tests brittle so check only calls that matter.

---

## 4. A Full Demo

Set up the projects and add the Moq package with these commands.

```bash
dotnet new classlib -n Tiffin
dotnet new xunit -n Tiffin.Tests
dotnet add Tiffin.Tests/Tiffin.Tests.csproj reference Tiffin/Tiffin.csproj
dotnet add Tiffin.Tests/Tiffin.Tests.csproj package Moq
dotnet test Tiffin.Tests
```

Save the service as `Tiffin/OrderService.cs`.

```csharp
namespace Tiffin;

public interface IPaymentGateway
{
    Task<bool> ChargeAsync(string customer, decimal amount);
}

public interface ISmsSender
{
    void Send(string phone, string message);
}

public class OrderService(IPaymentGateway payments, ISmsSender sms)
{
    public const decimal PricePerMeal = 120m;

    public async Task<string> PlaceAsync(string customer, string phone, int meals)
    {
        if (meals <= 0)
        {
            throw new ArgumentOutOfRangeException(nameof(meals));
        }

        decimal amount = meals * PricePerMeal;
        bool paid = await payments.ChargeAsync(customer, amount);
        if (!paid)
        {
            return "Payment declined";
        }

        sms.Send(phone, $"Your {meals} tiffins are on the way");
        return $"Confirmed Rs {amount}";
    }
}
```

Save the tests as `Tiffin.Tests/OrderServiceTests.cs`.

```csharp
using Moq;
using Tiffin;

namespace Tiffin.Tests;

public class OrderServiceTests
{
    private readonly Mock<IPaymentGateway> _payments = new();
    private readonly Mock<ISmsSender> _sms = new();

    private OrderService CreateService() => new(_payments.Object, _sms.Object);

    [Fact]
    public async Task Paid_order_is_confirmed_and_sms_is_sent()
    {
        _payments.Setup(p => p.ChargeAsync("C101", 360m)).ReturnsAsync(true);

        string result = await CreateService().PlaceAsync("C101", "98140", 3);

        Assert.Equal("Confirmed Rs 360", result);
        _sms.Verify(s => s.Send("98140", "Your 3 tiffins are on the way"), Times.Once());
    }

    [Fact]
    public async Task Declined_payment_sends_no_sms()
    {
        _payments.Setup(p => p.ChargeAsync(It.IsAny<string>(), It.IsAny<decimal>())).ReturnsAsync(false);

        string result = await CreateService().PlaceAsync("C101", "98140", 2);

        Assert.Equal("Payment declined", result);
        _sms.Verify(s => s.Send(It.IsAny<string>(), It.IsAny<string>()), Times.Never());
    }

    [Fact]
    public async Task Gateway_error_bubbles_up()
    {
        _payments.Setup(p => p.ChargeAsync(It.IsAny<string>(), It.Is<decimal>(a => a > 0)))
            .ThrowsAsync(new TimeoutException("Gateway timed out"));

        var ex = await Assert.ThrowsAsync<TimeoutException>(() => CreateService().PlaceAsync("C101", "98140", 1));

        Assert.Equal("Gateway timed out", ex.Message);
    }

    [Fact]
    public async Task Zero_meals_never_reaches_the_gateway()
    {
        await Assert.ThrowsAsync<ArgumentOutOfRangeException>(() => CreateService().PlaceAsync("C101", "98140", 0));

        _payments.Verify(p => p.ChargeAsync(It.IsAny<string>(), It.IsAny<decimal>()), Times.Never());
    }
}
```

All four tests pass. Your duration will differ.

```plaintext
Passed!  - Failed:     0, Passed:     4, Skipped:     0, Total:     4, Duration: 64 ms - Tiffin.Tests.dll (net10.0)
```

1. Three meals at Rs 120 is Rs 360 so the setup matches and the mock reports a successful charge.
2. Verify confirms the exact SMS text was sent once.
3. A declined payment returns early and Times.Never proves no SMS went out.
4. ThrowsAsync makes the fake gateway time out and the test checks the message.
5. Zero meals fails validation so the gateway is never touched.

Try these changes yourself.

- Change the first setup amount to 350 and see why the test fails.
- Verify that ChargeAsync was called with an amount above 300.
- Create the payment mock with `MockBehavior.Strict` and remove its setup.

---

## 5. Common Mistakes

Mocking is powerful and easy to overdo.

- Mocking concrete types with non virtual methods which Moq cannot intercept.
- Mocking types you do not own such as HttpClient instead of wrapping them.
- Verifying every single call and breaking tests on harmless refactors.
- Setting up a call with exact arguments that never match the real ones.
- Testing the mock instead of the code under test.

> **Golden Rule**
> 
> Hide outside systems behind small interfaces and mock only those. Assert on results where you can and Verify only the side effects that matter.

---

## 6. Interview Questions

Mocking questions are standard in .NET interviews.

| Question | Short answer |
|---|---|
| Why mock dependencies? | To keep unit tests fast and isolated and to control outside behaviour |
| Stub versus mock? | A stub returns data and a mock is checked for calls |
| What does mock.Object give you? | The fake instance that implements the interface |
| Loose versus strict mock? | Loose returns defaults for unset calls and strict throws |
| Can Moq fake a sealed class? | No. It needs interfaces or virtual members |

---

## 7. Quick Revision

Remember these points.

- Inject dependencies through interfaces so tests can pass fakes.
- Setup with Returns or ReturnsAsync scripts the fake answers.
- It.IsAny and It.Is match arguments.
- Verify with Times checks that side effects happened.
- Mock what you own and keep verification focused.

The next lesson **Code Coverage** shows how to measure which lines your tests actually run.

