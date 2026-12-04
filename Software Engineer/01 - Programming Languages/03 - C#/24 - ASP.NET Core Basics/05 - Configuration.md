# Configuration

*C# › ASP.NET Core Basics*

Source: https://algorithmxlr8.io/languages/csharp/module-24-aspdotnet-core-basics/csharp-configuration

Configuration is how an app gets settings such as connection strings and limits and feature flags without hard coding them. ASP.NET Core reads settings from several sources and merges them into one `IConfiguration`. Later sources override earlier ones so each environment can change only what it needs.

![Settings flow from appsettings.json then appsettings.Development.json then user secrets then environment variables then command line arguments into one merged IConfiguration](../images/csharp-configuration/overview.png)

*Configuration sources in the order they are applied*

This lesson covers the default sources and their order and the key syntax for nested values. You will bind a section to a typed class with the options pattern and override a value with an environment variable.

---

## 1. The Problem Configuration Solves

Settings that change between laptop and server do not belong in code.

### 1.1 A story from Rudrapur

> 💡 **Step by Step**
> 
> - Ritu runs a rice bran oil unit in the Rudrapur industrial area with a shift planning API.
> - The shift length and worker limit were written inside the code.
> - Every change for the night shift meant a new build and a new deployment.
> - Pankaj moved the values to appsettings.json and overrode them with environment variables on the server.

### 1.2 One app and many environments

A developer machine needs a small worker limit for testing while the factory server needs the real number. Configuration lets the same build run in both places with different values.

> 💡 **Think of It Like This**
> 
> Think of the factory notice board. The head office prints a standard sheet of rules. The unit manager pins a few local changes on top. On a special day the shift supervisor writes a note that covers both.
> 
> **The printed sheet is appsettings.json. The pinned changes are the environment file. The supervisor note is an environment variable. Whatever is on top is what workers follow.**

---

## 2. Reading Settings

Nested JSON keys are joined with a colon.

### 2.1 Ways to read values

| Code | Result |
|---|---|
| `config["Factory:Name"]` | The value as a string or null |
| `config.GetValue<int>("Factory:ShiftHours")` | The value converted to int |
| `config.GetSection("Factory")` | A section you can bind to a class |
| `Factory__ShiftHours` as an environment variable | The same key with `__` in place of the colon |

### 2.2 How values merge

Each key is taken from the last source that provides it.

![appsettings.json gives shift 8 and max 120 and the Development file gives max 40 and an environment variable gives shift 12 so the final values are shift 12 and max 40](../images/csharp-configuration/merge.png)

*The last source that sets a key wins*

---

## 3. The Options Pattern

Reading strings by key everywhere is fragile. The options pattern binds a whole section to a typed object.

![The Factory section of IConfiguration is bound into the typed FactoryOptions class with Configure and the handler receives it through IOptions and reads factory.ShiftHours](../images/csharp-configuration/options.png)

*Binding a section to a typed class*

1. Create a class whose properties match the keys in the section.
2. Register it with `builder.Services.Configure<T>(section)`.
3. Inject `IOptions<T>` and read its Value property.
4. Use `IOptionsMonitor<T>` when values must update while the app runs.

---

## 4. A Full Demo

Put these two files in the project folder. The first holds the defaults.

```json
{
  "Factory": {
    "Name": "Rice Bran Unit",
    "ShiftHours": 8,
    "MaxWorkers": 120
  }
}
```

The second applies only in the Development environment.

```json
{
  "Factory": {
    "MaxWorkers": 40
  }
}
```

Replace Program.cs with this code. It needs .NET 10 or newer.

```csharp
using Microsoft.Extensions.Options;

var builder = WebApplication.CreateBuilder(args);
builder.Services.Configure<FactoryOptions>(builder.Configuration.GetSection("Factory"));

var app = builder.Build();

app.MapGet("/settings", (IConfiguration config, IOptions<FactoryOptions> options) =>
{
    FactoryOptions factory = options.Value;
    string name = config["Factory:Name"] ?? "unknown";
    return $"{name} | shift {factory.ShiftHours} hours | max {factory.MaxWorkers} workers | env {app.Environment.EnvironmentName}";
});

app.Run();

class FactoryOptions
{
    public string Name { get; set; } = "";
    public int ShiftHours { get; set; }
    public int MaxWorkers { get; set; }
}
```

Run the app once normally and once with an environment variable. Call the endpoint after each start.

```bash
dotnet new web -n BranUnit
cd BranUnit
dotnet run --urls http://localhost:5000
curl -s http://localhost:5000/settings
Factory__ShiftHours=12 dotnet run --urls http://localhost:5000
curl -s http://localhost:5000/settings
```

The two curl calls print these lines.

```plaintext
Rice Bran Unit | shift 8 hours | max 40 workers | env Development
Rice Bran Unit | shift 12 hours | max 40 workers | env Development
```

1. dotnet run uses the Development environment from the launch profile.
2. The Development file lowers MaxWorkers from 120 to 40.
3. The first run keeps the shift of 8 hours from appsettings.json.
4. In the second run the environment variable sets the shift to 12 hours.
5. Name is read directly by key and the rest through the bound options object.

Try these changes yourself.

- Pass `--Factory:MaxWorkers=60` on the command line and predict the result.
- Set `ASPNETCORE_ENVIRONMENT=Production` and see the limit return to 120.
- Add a Supervisor key to the section and print it through FactoryOptions.

---

## 5. Common Mistakes

Configuration bugs often appear only on the server.

- Using a colon in environment variable names on Linux instead of `__`.
- Committing passwords to appsettings.json instead of using user secrets or a vault.
- Misspelling a key so the property silently keeps its starting value.
- Expecting IOptions to pick up file changes while the app runs.
- Forgetting that the environment name decides which extra file loads.

> **Golden Rule**
> 
> Keep defaults in appsettings.json and override per environment. Bind sections to typed options and keep secrets out of source control.

---

## 6. Interview Questions

These checks come up in ASP.NET Core interviews.

| Question | Short answer |
|---|---|
| What is the default source order? | appsettings then the environment file then user secrets then environment variables then command line |
| How do you write a nested key in an env variable? | Replace the colon with `__` as in Factory__ShiftHours |
| What is the options pattern? | Binding a section to a typed class injected through IOptions |
| IOptions versus IOptionsMonitor? | IOptions is fixed at startup and IOptionsMonitor sees changes |
| Where should secrets go in development? | User secrets and never the committed JSON file |

---

## 7. Quick Revision

Remember these points.

- IConfiguration merges many sources into one view.
- Later sources override earlier ones key by key.
- Use a colon in code and `__` in environment variables.
- Bind sections to classes with Configure and IOptions.
- Keep secrets out of appsettings.json.

The next lesson **Entity Framework Core Basics** connects the API to a real database.

