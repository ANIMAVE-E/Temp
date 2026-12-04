# Middleware

*C# › ASP.NET Core Basics*

Source: https://algorithmxlr8.io/languages/csharp/module-24-aspdotnet-core-basics/csharp-middleware

Middleware are small components that every HTTP request passes through on its way to your endpoint and back. Each one can look at the request and change the response and decide whether to call the next one. Together they form the request pipeline of an ASP.NET Core app.

![A GET /tokens request passes middleware A then the ClosedHours check then middleware B to the endpoint and the response flows back through B and then A](../images/csharp-middleware/overview.png)

*A request passes through each middleware and back*

This lesson explains how the pipeline is built with `app.Use` and how order matters. You will write inline middleware and a middleware class and watch one request short circuit. You will also see the usual order of the built in middleware.

---

## 1. The Problem Middleware Solves

Some work must happen for every request no matter which endpoint handles it.

### 1.1 A story from Pithoragarh

> 💡 **Step by Step**
> 
> - Hemlata runs a small clinic in Pithoragarh that hands out appointment tokens through a web API.
> - Every endpoint had copied code for logging and for refusing requests outside clinic hours.
> - One endpoint forgot the hours check and issued tokens at midnight.
> - Dinesh moved logging and the hours check into middleware so every endpoint got them automatically.

### 1.2 Cross cutting concerns

Logging and error handling and authentication and compression apply to all requests. Putting them in middleware keeps endpoints focused on their own job.

> 💡 **Think of It Like This**
> 
> Think of a patient entering the clinic. First the gate guard notes the name. Then the reception checks the timing. Then the nurse takes the temperature. Only then does the doctor see the patient. On the way out the patient passes the same desks in reverse.
> 
> **Each desk is a middleware. Moving to the next desk is calling next. The doctor is the endpoint. A closed reception that sends the patient home is a short circuit.**

---

## 2. Building the Pipeline

Middleware runs in the order you add it.

### 2.1 The main methods

| Method | What it does |
|---|---|
| `app.Use(async (context, next) => ...)` | Adds inline middleware that can call next |
| `app.UseMiddleware<T>()` | Adds a middleware class |
| `app.Run(async context => ...)` | Adds terminal middleware that never calls next |
| `await next(context)` | Passes the request to the following middleware |

### 2.2 Before and after

Code before `await next` runs on the way in. Code after it runs on the way out once later middleware and the endpoint have finished. That is why the last middleware in is the first one out.

---

## 3. Short Circuiting

A middleware can answer the request itself and skip the rest.

![For GET /tokens with closed=true middleware A runs then ClosedHours writes 503 and returns so middleware B and the endpoint are never reached and A logs after 503](../images/csharp-middleware/short.png)

*Returning without calling next ends the pipeline early*

This is how authentication rejects a request and how static files are served without reaching an endpoint.

---

## 4. A Full Demo

Create an empty web app and replace Program.cs with this file. It needs .NET 10 or newer.

```bash
dotnet new web -n ClinicTokens
cd ClinicTokens
dotnet run --urls http://localhost:5000
```

```csharp
var builder = WebApplication.CreateBuilder(args);
builder.Logging.ClearProviders();
var app = builder.Build();

app.Use(async (context, next) =>
{
    Console.WriteLine($"A before {context.Request.Path}");
    await next(context);
    Console.WriteLine($"A after {context.Response.StatusCode}");
});

app.UseMiddleware<ClosedHoursMiddleware>();

app.Use(async (context, next) =>
{
    Console.WriteLine("B before");
    context.Response.Headers["X-Clinic"] = "Pithoragarh";
    await next(context);
    Console.WriteLine("B after");
});

app.MapGet("/tokens", () =>
{
    Console.WriteLine("Endpoint runs");
    return "Token 17 issued";
});

app.Run();

class ClosedHoursMiddleware(RequestDelegate next)
{
    public async Task InvokeAsync(HttpContext context)
    {
        if (context.Request.Query["closed"] == "true")
        {
            Console.WriteLine("Closed: short circuit");
            context.Response.StatusCode = 503;
            await context.Response.WriteAsync("Clinic closed");
            return;
        }
        await next(context);
    }
}
```

Send two requests from a second terminal.

```bash
curl -s http://localhost:5000/tokens
curl -s "http://localhost:5000/tokens?closed=true"
```

curl prints each response body on its own line below.

```plaintext
Token 17 issued
Clinic closed
```

The server terminal shows the order in which the middleware ran.

```plaintext
A before /tokens
B before
Endpoint runs
B after
A after 200
A before /tokens
Closed: short circuit
A after 503
```

1. ClearProviders hides the default startup logs so only our lines appear.
2. The first request goes A then the hours check then B then the endpoint.
3. On the way back B logs first and A logs last with status 200.
4. The second request has closed=true so ClosedHoursMiddleware writes 503 and returns.
5. B and the endpoint never run for that request but A still logs its after line.

Try these changes yourself.

- Move the ClosedHours line below middleware B and predict the server lines.
- Add `app.Run` at the end that returns Not here for unknown paths.
- Print `context.Response.Headers["X-Clinic"]` in middleware A after next.

---

## 5. Order of Built in Middleware

The order of the standard components matters for security and correctness.

![UseExceptionHandler comes first to catch all errors then UseHttpsRedirection then UseStaticFiles then UseAuthentication followed by UseAuthorization and finally the endpoints](../images/csharp-middleware/order.png)

*A typical order for built in middleware*

Authentication must run before authorization because authorization needs to know who the user is. The exception handler goes first so it can catch errors from everything after it.

---

## 6. Common Mistakes

Most middleware bugs are ordering bugs.

- Calling UseAuthorization before UseAuthentication.
- Writing to the response after next has already started sending it.
- Forgetting to call next so every request stops early.
- Putting the exception handler late so early errors are not caught.
- Doing slow blocking work inside middleware that runs for every request.

> **Golden Rule**
> 
> Add middleware in a deliberate order and call next unless you mean to short circuit. Put the exception handler first and authentication before authorization.

---

## 7. Interview Questions

Pipeline questions come up in almost every ASP.NET Core interview.

| Question | Short answer |
|---|---|
| What is middleware? | A component in the request pipeline that can act before and after the next one |
| Use versus Run? | Use can call next while Run is terminal |
| What is short circuiting? | Writing a response and not calling next |
| Why does order matter? | Each middleware only sees what earlier ones allowed through |
| Authentication or authorization first? | Authentication first |

---

## 8. Quick Revision

Remember these points.

- Every request flows through middleware in the order they are added.
- Code before next runs on the way in and code after runs on the way out.
- Skipping next ends the pipeline early.
- Middleware classes have an InvokeAsync method and receive the next delegate.
- Exception handling goes first and authentication goes before authorization.

The next lesson **Configuration** shows how an app reads settings from files and environment variables.

