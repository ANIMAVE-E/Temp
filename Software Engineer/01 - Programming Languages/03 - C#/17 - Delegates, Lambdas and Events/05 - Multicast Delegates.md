# Multicast Delegates

*C# › Delegates, Lambdas and Events*

Source: https://algorithmxlr8.io/languages/csharp/module-17-delegates-lambdas-and-events/csharp-multicast-delegates

A multicast delegate holds a list of methods instead of just one. Calling it runs every method in the list one after another. Every C# delegate can be multicast and the `+=` operator adds methods to the list.

![Calling alert with a coal truck message walks the invocation list and runs SmsAlert first then EmailAlert then SirenAlert](../images/csharp-multicast-delegates/overview.png)

*A delegate with three methods in its list*

This lesson shows how the invocation list is built and run step by step. You will see what happens to return values and exceptions and how to call each method on its own when you need control.

---

## 1. The Problem Multicast Delegates Solve

One trigger often needs to start several independent actions.

### 1.1 A story from Ramgarh

> 💡 **Step by Step**
> 
> - Rekha manages the gate system at a coal depot near Ramgarh where trucks arrive day and night.
> - When a truck arrived the app had to send an SMS and an email and sound a siren.
> - Her developer Sanjay first wrote three calls in a row and every new alert meant editing the gate code.
> - He switched to one Action that alerts subscribe to with `+=` and the gate code now makes a single call.

### 1.2 A phone tree

> 💡 **Think of It Like This**
> 
> Think of a school phone tree for a rain holiday. The principal makes one announcement and the list of parents gets called in order. Parents can join or leave the list without the principal changing anything.
> 
> **The announcement is calling the delegate. The list of parents is the invocation list. Joining and leaving are the plus equals and minus equals operators.**

---

## 2. Building the Invocation List

Combining delegates creates a new delegate whose list is the two lists joined.

```csharp
Action<string> alert = SmsAlert;
alert += EmailAlert;
alert += SirenAlert;
alert -= EmailAlert;
```

### 2.1 Rules of the list

These rules explain most multicast behaviour.

| Rule | What it means |
|---|---|
| Order | Methods run in the order they were added |
| Immutability | += builds a new delegate and leaves the old one unchanged |
| Removal | -= removes the last matching entry and does nothing if there is none |
| Return value | Only the result of the last method is returned |
| Exceptions | An exception stops the rest of the list from running |
| Inspection | GetInvocationList returns each entry as its own delegate |

### 2.2 Link to events

An event is a multicast delegate with access rules on top. Each `+=` on an event adds to the same kind of invocation list. That is why event handlers run in subscription order and why one failing handler stops the ones after it. Removing works the same way on events and on plain delegates. When the last method is removed the delegate becomes null again so any call site still needs the null check.

---

## 3. When One Method Fails

A plain call runs the list in one go so an exception ends it early.

![Step one prints and step two throws so with a plain call step three never runs but a loop over GetInvocationList can catch the error and run step three](../images/csharp-multicast-delegates/failure.png)

*Handling failures in an invocation list*

1. The runtime calls each method in turn on the same thread.
2. If one throws the exception goes straight to the caller.
3. Methods after the failing one are skipped.
4. Looping over `GetInvocationList` lets you wrap each call in its own try block.

---

## 4. Full Demo Program

This program alerts a coal depot gate and shows return values and failures. It needs .NET 10 or newer.

```csharp
Action<string> alert = SmsAlert;
alert += EmailAlert;
alert += SirenAlert;
alert("coal truck at gate 2");

Console.WriteLine(alert.GetInvocationList().Length);

alert -= EmailAlert;
alert("shift change");

Func<int> reading = () => 10;
reading += () => 20;
reading += () => 30;
Console.WriteLine(reading());

var results = reading.GetInvocationList().Select(d => ((Func<int>)d)());
Console.WriteLine(string.Join(" ", results));

Action risky = () => Console.WriteLine("step one");
risky += () => throw new InvalidOperationException("sensor down");
risky += () => Console.WriteLine("step three");

try
{
    risky();
}
catch (InvalidOperationException ex)
{
    Console.WriteLine($"stopped: {ex.Message}");
}

foreach (var step in risky.GetInvocationList())
{
    try
    {
        ((Action)step)();
    }
    catch (InvalidOperationException ex)
    {
        Console.WriteLine($"skipped: {ex.Message}");
    }
}

static void SmsAlert(string m) => Console.WriteLine($"sms: {m}");
static void EmailAlert(string m) => Console.WriteLine($"email: {m}");
static void SirenAlert(string m) => Console.WriteLine($"siren: {m}");
```

Save it as depot.cs and run `dotnet run depot.cs` to see this output.

```plaintext
sms: coal truck at gate 2
email: coal truck at gate 2
siren: coal truck at gate 2
3
sms: shift change
siren: shift change
30
10 20 30
step one
stopped: sensor down
step one
skipped: sensor down
step three
```

1. One call to alert runs the SMS and email and siren methods in order.
2. The invocation list holds three entries.
3. After removing EmailAlert only the SMS and siren lines print.
4. Calling the multicast Func returns 30 which is the result of the last lambda only.
5. Looping over the list collects every result so all three numbers appear.
6. The plain call to risky stops after step one because step two throws an exception.
7. The loop with its own try block reports the failure and still runs step three.

Try these changes yourself.

- Add SmsAlert twice and remove it once and count the entries.
- Use `Delegate.Combine` instead of `+=` and cast the result.
- Change the order of the risky steps so the failing one comes last.

---

## 5. Common Mistakes

These surprises catch many developers.

- Expecting a multicast Func to return every result instead of the last one.
- Assuming every method runs even when an earlier one throws an exception.
- Thinking `+=` changes the original delegate object in place.
- Removing a lambda by writing it again which creates a different delegate.

> **Golden Rule**
> 
> Use multicast delegates for fire and forget notifications that return nothing. Loop over GetInvocationList when you need every result or must survive a failing method.

---

## 6. Interview Questions

These questions test delegate internals.

| Question | Short answer |
|---|---|
| What is a multicast delegate? | A delegate whose invocation list holds several methods |
| What does a multicast Func return? | The result of the last method in the list |
| What happens if one method throws? | The rest of the list does not run |
| Are delegates mutable? | No because += creates a new delegate |
| How do you call each method separately? | Loop over GetInvocationList and invoke each entry |

---

## 7. Quick Revision

Remember these points.

- += adds a method and -= removes the last match.
- Methods run in the order they were added.
- Only the last return value comes back.
- One exception stops the remaining methods.
- GetInvocationList gives control over each call.

This completes Module 17. The next lesson **Introduction to LINQ** uses lambdas and delegates to query data in a few clear lines.

