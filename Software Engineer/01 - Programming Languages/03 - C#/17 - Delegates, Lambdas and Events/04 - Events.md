# Events

*C# › Delegates, Lambdas and Events*

Source: https://algorithmxlr8.io/languages/csharp/module-17-delegates-lambdas-and-events/csharp-events

An event lets an object announce that something happened without knowing who is listening. Other objects subscribe with `+=` and get a call whenever the event is raised. Events are built on delegates but add rules that keep outside code from misusing them.

![The Harbour publisher raises the BoatArrived event when a boat docks and it notifies the ice plant buyer and the notice board](../images/csharp-events/overview.png)

*One publisher and two subscribers*

This lesson shows how to declare and raise events with the standard EventHandler pattern. You will subscribe and unsubscribe handlers and learn why the event keyword is safer than a public delegate field.

---

## 1. The Problem Events Solve

A class that calls every interested party directly becomes tied to all of them.

### 1.1 A story from Ramanathapuram

> 💡 **Step by Step**
> 
> - Divya runs the software for a fishing harbour in Ramanathapuram where boats come in at dawn.
> - Her Harbour class called the ice plant and the notice board and the billing desk directly in its Dock method.
> - Each new listener meant editing Harbour and a bug in one listener could break docking for everyone.
> - Her developer Karthik added a BoatArrived event and each listener now subscribes on its own.

### 1.2 A temple bell

> 💡 **Think of It Like This**
> 
> Think of a bell rung at a harbour when the boats come back. The bell ringer does not know who is listening. Traders and ice suppliers and families hear it and each one does its own work.
> 
> **The bell ringer is the publisher. Ringing the bell is raising the event. Everyone who chose to listen is a subscriber with a handler.**

---

## 2. Declaring and Raising an Event

The standard pattern uses `EventHandler<TEventArgs>` with a sender and an arguments object.

```csharp
class BoatEventArgs(string boat, int kg) : EventArgs
{
    public string Boat { get; } = boat;
    public int Kg { get; } = kg;
}

class Harbour
{
    public event EventHandler<BoatEventArgs>? BoatArrived;

    public void Dock(string boat, int kg) =>
        BoatArrived?.Invoke(this, new BoatEventArgs(boat, kg));
}
```

### 2.1 The parts of the pattern

Each piece has a clear job.

| Part | Job |
|---|---|
| event keyword | Limits outside code to += and -= |
| EventHandler | Standard delegate with sender and args |
| sender | The object that raised the event |
| EventArgs subclass | Carries the data about what happened |
| ?.Invoke | Raises it only if someone subscribed |

### 2.2 Subscribing

Subscribers attach a method or a lambda with `+=` and detach with `-=`. Handlers run in the order they were added. Removing a lambda only works if you kept a reference to that same delegate.

### 2.3 Events without extra data

When an event carries no data use the plain `EventHandler` type and pass `EventArgs.Empty` as the second argument. Keep the sender argument even if subscribers ignore it. It lets one handler serve several publishers and tells it which one fired. Name events with a verb in the past or present tense like BoatArrived or Closing so the timing is clear to readers.

---

## 3. Why the event Keyword Matters

A public delegate field would let anyone call it or wipe out every subscriber.

![Code outside Harbour may only subscribe with += or unsubscribe with -= while invoking or assigning is blocked and only code inside Harbour raises the event](../images/csharp-events/rules.png)

*What the event keyword allows*

1. Outside code can add or remove its own handler.
2. Outside code cannot raise the event so fake notifications are impossible.
3. Outside code cannot assign with `=` so it cannot remove other subscribers by accident.
4. Only the declaring class decides when the event fires.

---

## 4. Full Demo Program

This program announces docking boats to two subscribers. It needs .NET 10 or newer.

```csharp
var harbour = new Harbour();
var buyer = new Buyer("Ice plant");

harbour.BoatArrived += buyer.OnBoatArrived;
harbour.BoatArrived += (sender, e) => Console.WriteLine($"board: {e.Boat} with {e.Kg} kg");

harbour.Dock("Sea Queen", 800);

harbour.BoatArrived -= buyer.OnBoatArrived;
harbour.Dock("Blue Wave", 450);

class BoatEventArgs(string boat, int kg) : EventArgs
{
    public string Boat { get; } = boat;
    public int Kg { get; } = kg;
}

class Harbour
{
    public event EventHandler<BoatEventArgs>? BoatArrived;

    public void Dock(string boat, int kg)
    {
        Console.WriteLine($"{boat} docked");
        BoatArrived?.Invoke(this, new BoatEventArgs(boat, kg));
    }
}

class Buyer(string name)
{
    public void OnBoatArrived(object? sender, BoatEventArgs e) =>
        Console.WriteLine($"{name} sends a truck for {e.Kg} kg");
}
```

Save it as harbour.cs and run `dotnet run harbour.cs` to see this output.

```plaintext
Sea Queen docked
Ice plant sends a truck for 800 kg
board: Sea Queen with 800 kg
Blue Wave docked
board: Blue Wave with 450 kg
```

1. Two handlers subscribe and they are a method on the buyer and a lambda for the board.
2. Docking Sea Queen prints the docked line and then raises the event.
3. Both handlers run in the order they were added.
4. The buyer unsubscribes with `-=` so only the board reacts to Blue Wave.

Try these changes yourself.

- Write `harbour.BoatArrived = null;` outside the class and read the error.
- Add a billing handler that prints the price at 300 rupees per kg.
- Store the board lambda in a variable so you can unsubscribe it later.

---

## 5. Common Mistakes

These mistakes cause leaks and crashes with events.

- Raising an event without `?.Invoke` and crashing when nobody subscribed.
- Forgetting to unsubscribe a short lived object from a long lived publisher which keeps it in memory.
- Trying to unsubscribe a lambda by writing the same lambda again.
- Exposing a plain delegate field to the world instead of an event.

> **Golden Rule**
> 
> Raise events with `?.Invoke(this, args)` and always unsubscribe when a subscriber is finished. A publisher holds a reference to every handler target.

---

## 6. Interview Questions

Event questions check both syntax and memory awareness.

| Question | Short answer |
|---|---|
| What is the difference between an event and a delegate field? | An event allows only += and -= from outside |
| What signature does EventHandler of T use? | object sender and T args |
| Why use ?.Invoke to raise an event? | The event is null when there are no subscribers |
| How can events cause memory leaks? | The publisher keeps subscribers alive until they unsubscribe |
| In what order do handlers run? | In the order they subscribed |

---

## 7. Quick Revision

Remember these points.

- Events let a publisher notify subscribers it does not know.
- Subscribers use += and -= and nothing else from outside.
- Use EventHandler of T with an EventArgs subclass.
- Raise events with ?.Invoke.
- Unsubscribe to avoid memory leaks.

The next lesson **Multicast Delegates** explains how one delegate holds a list of methods which is what makes events work.

