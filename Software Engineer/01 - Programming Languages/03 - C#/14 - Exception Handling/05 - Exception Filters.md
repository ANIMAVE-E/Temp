# Exception Filters

*C# › Exception Handling*

Source: https://algorithmxlr8.io/languages/csharp/module-14-exception-handling/csharp-exception-filters

An exception filter adds a condition to a catch block with the `when` keyword. The catch block runs only if the exception type matches and the condition holds. If the condition is false C# keeps looking at the next catch block as if this one did not exist.

![An SmsException with code 503 fails the filter for 429 and passes the filter for 500 or more so the backup provider block runs](../images/csharp-exception-filters/overview.png)

*Filters choose between catch blocks of the same type*

This lesson shows how to write filters and why they are better than an if statement inside a catch block. You will see how filters run before the stack unwinds and how a logging filter can record every error without handling it.

---

## 1. The Problem Filters Solve

One exception type often covers several situations that need different handling.

### 1.1 A story from Nawada

> 💡 **Step by Step**
> 
> - Shalini runs a coaching centre in Nawada that sends exam alerts to parents by SMS.
> - The SMS gateway threw one exception type for every failure with a status code inside it.
> - Her developer Pankaj first caught it once and used a long if chain that rethrew the cases he could not handle.
> - Those rethrows made crash logs point at his catch block so he switched to filters and the logs became clear.

### 1.2 A guard at the gate

> 💡 **Think of It Like This**
> 
> Think of a hospital reception with several counters for patients. A guard at each counter checks a slip before letting someone join that line. Someone who does not fit walks on to the next counter.
> 
> **The counters are catch blocks. The slip check is the when filter. Walking on to the next counter is C# moving to the next catch when a filter says no.**

---

## 2. Writing a Filter

Put `when` and a bool expression after the catch declaration.

```csharp
catch (SmsException ex) when (ex.Code == 429)
{
    Console.WriteLine("wait and retry");
}
catch (SmsException ex) when (ex.Code >= 500)
{
    Console.WriteLine("use backup provider");
}
```

### 2.1 Filter versus if inside catch

The two styles look similar but behave differently.

| Point | Filter with when | if inside catch |
|---|---|---|
| When the check runs | Before the stack unwinds | After the stack unwinds |
| If the check fails | Next catch is tried | You must rethrow by hand |
| Stack trace in a crash dump | Points at the real throw | Can point at the rethrow |
| Several handlers for one type | Easy and readable | Long if chains |

### 2.2 The logging trick

A filter can call a method that logs the exception and then returns `false`. The error is recorded but no catch handles it so it carries on to the next block or to the caller.

```csharp
catch (Exception ex) when (Log(ex))
{
}
```

---

## 3. Why Filters Run Early

.NET handles exceptions in two passes and filters belong to the first one.

![In pass one the runtime finds a catch whose type fits and runs its filter with the stack intact and in pass two it runs finally blocks and enters the chosen catch](../images/csharp-exception-filters/unwind.png)

*The two passes of exception handling*

1. In the first pass the runtime walks up the stack and tests each catch type and its filter.
2. Nothing has been unwound yet so a debugger or crash dump still sees every frame.
3. Once a filter returns true the second pass runs the finally blocks in between.
4. Only then does the chosen catch block start.

Keep filters free of side effects other than logging. A filter that throws is treated as false and the exception from it is swallowed.

---

## 4. Full Demo Program

This program sends four alerts that fail with different status codes. It needs .NET 10 or newer.

```csharp
int[] codes = [429, 401, 500, 503];
foreach (var code in codes)
{
    try
    {
        Send(code);
    }
    catch (SmsException ex) when (ex.Code == 429)
    {
        Console.WriteLine($"{ex.Code}: wait and retry");
    }
    catch (SmsException ex) when (ex.Code >= 500 && Log(ex))
    {
        Console.WriteLine("never printed");
    }
    catch (SmsException ex) when (ex.Code >= 500)
    {
        Console.WriteLine($"{ex.Code}: provider down, use backup");
    }
    catch (SmsException ex)
    {
        Console.WriteLine($"{ex.Code}: fix the request");
    }
}

static void Send(int status) => throw new SmsException(status);

static bool Log(Exception error)
{
    Console.WriteLine($"log: {error.Message}");
    return false;
}

class SmsException(int code) : Exception($"gateway returned {code}")
{
    public int Code { get; } = code;
}
```

Save it as sms.cs and run `dotnet run sms.cs` to see this output.

```plaintext
429: wait and retry
401: fix the request
log: gateway returned 500
500: provider down, use backup
log: gateway returned 503
503: provider down, use backup
```

1. Code 429 matches the first filter and prints the retry message.
2. Code 401 fails every filter and lands in the plain catch at the end.
3. Code 500 reaches the second filter which calls Log and returns false so never printed stays hidden.
4. The third filter then matches 500 and prints the backup message.
5. Code 503 follows the same path as 500.
6. For 401 the `&&` stops early so Log is not called at all.

Try these changes yourself.

- Change Log to return true and predict which messages change.
- Add a filter for codes 400 to 499 that prints a different message.
- Make the filter call a method that throws and confirm the next catch still runs.

---

## 5. Common Mistakes

Filters are simple but these slips appear in reviews.

- Catching once and rethrowing from an if chain when a filter would be cleaner.
- Putting slow work such as network calls inside a filter.
- Writing a filter that changes program state and surprises the next reader.
- Placing a general unfiltered catch above the filtered ones so they never run.

> **Golden Rule**
> 
> Use when filters to choose between handlers of the same type. Keep each filter a quick pure check or a logging call that returns `false`.

---

## 6. Interview Questions

Filters are a favourite question for senior C# roles.

| Question | Short answer |
|---|---|
| What is an exception filter? | A when condition on a catch block that must be true for it to run |
| What happens when a filter returns false? | The runtime moves on to the next catch as if this one did not match |
| Why is a filter better than an if and rethrow? | It runs before unwinding so the original stack is kept |
| What if a filter throws? | Its exception is swallowed and the filter counts as false |
| How can filters help logging? | Call a log method that returns false so every error is logged and not handled |

---

## 7. Quick Revision

Remember these points.

- Write filters with the when keyword after the catch declaration.
- A false filter sends the search to the next catch block.
- Filters run while every stack frame is still in place.
- A logging filter returns false to record without handling.
- Keep filters fast and free of side effects.

The next lesson **The using Statement** shows how C# cleans up resources automatically and closes Module 14.

