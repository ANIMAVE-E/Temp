# Dependency Injection

*C# › ASP.NET Core Basics*

Source: https://algorithmxlr8.io/languages/csharp/module-24-aspdotnet-core-basics/csharp-dependency-injection

Dependency injection means a class receives the objects it needs instead of creating them itself. ASP.NET Core has a built in container. You register services once at startup and the framework passes them into controllers and handlers and other services.

![Registrations in builder.Services build a service container and when a request for /fare/10 needs IFareCalculator the container creates a FareCalculator and passes it in](../images/csharp-dependency-injection/overview.png)

*The container supplies what each handler needs*

This lesson covers registering services with the three lifetimes and receiving them through parameters and constructors. You will watch a singleton counter and a scoped log behave across two requests. You will also learn the captive dependency trap.

---

## 1. The Problem DI Solves

Code that builds its own dependencies is hard to change and hard to test.

### 1.1 A story from Kotdwar

> 💡 **Step by Step**
> 
> - Sunita runs a shared taxi stand in Kotdwar that quotes fares to the hill towns through a small web API.
> - Every endpoint created its own fare calculator with the rates written inside it.
> - When fuel prices rose the rates had to be changed in five places and one was missed.
> - Ajay registered one IFareCalculator service so every endpoint now asked for it and the rates lived in one place.

### 1.2 Depend on abstractions

Handlers ask for an interface such as IFareCalculator. The container decides which class to supply. Tests can pass a fake and production can pass the real one without touching the handler. The container also disposes the services it created when their lifetime ends.

> 💡 **Think of It Like This**
> 
> Think of a taxi stand dispatcher. Drivers do not buy their own fuel cards or radios. The dispatcher hands each driver what the shift needs as the driver arrives.
> 
> **The dispatcher is the service container. The fuel card and radio are services. Registering them at the start of the day is builder.Services. Handing them over is injection.**

---

## 2. Registering Services

Registrations go on `builder.Services` before `Build`.

### 2.1 The three lifetimes

| Method | Lifetime | Good for |
|---|---|---|
| `AddSingleton` | One instance for the whole app | Caches and counters and config |
| `AddScoped` | One instance per HTTP request | Database contexts and request state |
| `AddTransient` | A new instance every time it is asked for | Small stateless helpers |

![One VisitCounter singleton serves request 1 and request 2 while each request gets its own RequestLog and a transient is new on every ask](../images/csharp-dependency-injection/lifetimes.png)

*Singleton and scoped and transient lifetimes*

### 2.2 Receiving services

Minimal API handlers list services as parameters. Controllers and other services take them in the constructor.

```csharp
public class FareController(IFareCalculator calculator) : ControllerBase
{
    [HttpGet("{km:int}")]
    public int Get(int km) => calculator.Fare(km);
}
```

---

## 3. A Full Demo

Create an empty web app and replace Program.cs with the file below. It needs .NET 10 or newer.

```bash
dotnet new web -n TaxiFares
cd TaxiFares
dotnet run --urls http://localhost:5000
```

```csharp
var builder = WebApplication.CreateBuilder(args);
builder.Services.AddSingleton<VisitCounter>();
builder.Services.AddScoped<RequestLog>();
builder.Services.AddTransient<IFareCalculator, FareCalculator>();

var app = builder.Build();

app.MapGet("/fare/{km:int}", (int km, IFareCalculator calculator, VisitCounter counter, RequestLog log, RequestLog sameLog) =>
{
    int visit = counter.Next();
    log.Add("fare checked");
    sameLog.Add("total ready");
    return $"Visit {visit}: {km} km costs Rs {calculator.Fare(km)} and the log has {log.Count} entries";
});

app.Run();

class VisitCounter
{
    private int _count;

    public int Next() => Interlocked.Increment(ref _count);
}

class RequestLog
{
    private readonly List<string> _lines = [];

    public void Add(string line) => _lines.Add(line);

    public int Count => _lines.Count;
}

interface IFareCalculator
{
    int Fare(int km);
}

class FareCalculator : IFareCalculator
{
    public int Fare(int km) => 50 + km * 12;
}
```

Call the endpoint twice from a second terminal.

```bash
curl -s http://localhost:5000/fare/10
curl -s http://localhost:5000/fare/25
```

Each response is shown on its own line.

```plaintext
Visit 1: 10 km costs Rs 170 and the log has 2 entries
Visit 2: 25 km costs Rs 350 and the log has 2 entries
```

1. The fare is Rs 50 plus Rs 12 per km so 10 km costs 170 and 25 km costs 350.
2. VisitCounter is a singleton so the count carries over from 1 to 2.
3. RequestLog is scoped so log and sameLog are the same object within one request.
4. Both Add calls land in that one log so its count is 2.
5. The second request gets a brand new log so the count is 2 again and not 4.

Try these changes yourself.

- Register RequestLog as transient and predict the log count.
- Register VisitCounter as scoped and predict both visit numbers.
- Add a second implementation of IFareCalculator with night rates and swap it in one line.

---

## 4. The Captive Dependency Trap

A longer lived service must not hold a shorter lived one.

![A singleton that lives forever holds on to a scoped service from request 1 so request 2 sees stale or disposed data and the fix is to inject the scoped service where it is used](../images/csharp-dependency-injection/captive.png)

*A singleton must not capture a scoped service*

In development ASP.NET Core checks scopes and throws at startup when a singleton depends on a scoped service. Fix it by changing the lifetimes or by creating a scope inside the singleton when it truly needs one.

---

## 5. Common Mistakes

These cause bugs that only show up under load.

- Injecting a scoped service such as a database context into a singleton.
- Registering services with state as transient and losing that state.
- Calling `new` on a service instead of asking for it.
- Asking the IServiceProvider for services everywhere instead of using constructors.
- Making singletons that change shared fields without any locking.

> **Golden Rule**
> 
> Ask for interfaces in constructors or handler parameters and pick the shortest lifetime that works. Never let a singleton hold a scoped service.

---

## 6. Interview Questions

DI lifetimes are among the most asked ASP.NET Core topics.

| Question | Short answer |
|---|---|
| Singleton versus scoped versus transient? | One per app versus one per request versus one per resolve |
| What lifetime does a DbContext use? | Scoped |
| What is a captive dependency? | A longer lived service holding a shorter lived one |
| How do controllers receive services? | Through constructor parameters |
| Why inject interfaces? | So implementations can be swapped and faked in tests |

---

## 7. Quick Revision

Remember these points.

- Register services on builder.Services before Build.
- Singleton is one per app and scoped is one per request and transient is new each time.
- Handlers get services as parameters and classes get them in constructors.
- Depend on interfaces so implementations can change.
- Never inject a scoped service into a singleton.

The next lesson **Middleware** shows the pipeline every request passes through before it reaches your handler.

