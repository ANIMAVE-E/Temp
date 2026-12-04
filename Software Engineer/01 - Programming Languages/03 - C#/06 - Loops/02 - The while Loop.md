# The while Loop

*C# › Loops*

Source: https://algorithmxlr8.io/languages/csharp/module-6-loops/csharp-the-while-loop

Sometimes you cannot know in advance how many times a job must repeat. Fill a tank until it is full. Ask for input until it is valid. Keep reading until the data runs out. The while loop repeats its body as long as a condition stays True and checks that condition before every pass.

![With tankLitres at 0 the condition checks if the tank is below 10000 litres and while True adds 3500 litres and counts a trip and when False prints the number of trips](../images/csharp-the-while-loop/overview.png)

*A while loop repeats until the condition turns False*

This lesson covers how the while loop runs and why it may run zero times. You will learn how to avoid infinite loops and how to use while for input validation.

---

## 1. Repeating Until Something Happens

Many real tasks stop because of a result and not because of a fixed count.

### 1.1 A story from Dewas

> 💡 **Step by Step**
> 
> - Lokendra runs a water tanker service in Dewas that fills storage tanks at factories.
> - Each trip brings 3500 litres and tank sizes vary from site to site.
> - His planning sheet used a fixed number of trips and sometimes sent one tanker too many.
> - His daughter Garima wrote a while loop that adds trips only until the tank is full.

### 1.2 Condition first

The while loop asks its question before doing any work. If the answer is False at the start the body never runs at all. That makes it safe for cases where nothing needs doing.

> 💡 **Think of It Like This**
> 
> Think of filling buckets from a hand pump in a village. Before each push of the handle you look at the bucket. If it is full you stop. If it is already full when you arrive you do not push even once.
> 
> **Looking at the bucket is the condition. Each push of the handle is one pass of the body. The water rising is the state that changes. Arriving at a full bucket is the case where the loop runs zero times.**

---

## 2. Syntax and Flow

A while loop has only a condition and a body.

```csharp
while (tankLitres < 10000)
{
    tankLitres += 3500;
    trips++;
}
```

| Step | What happens |
|---|---|
| 1 | The condition is checked |
| 2 | If True the body runs once |
| 3 | Control jumps back to step 1 |
| 4 | If False control moves past the loop |

### 2.1 Something must change

The body must change something the condition depends on. If nothing changes the condition stays True forever and the program hangs. This is called an infinite loop and it is the most common while loop bug.

### 2.2 for or while

Use for when you count through a known range such as array positions. Use while when the stop point depends on a result such as a total or valid input. Any for loop can be written as a while loop but the for form keeps counting code in one place.

---

## 3. Input Validation

Asking again until input is valid is a classic while job.

![Read the next entry and check if it parses and is above zero and if not print rejected and move on and read again and if yes use the quantity](../images/csharp-the-while-loop/input.png)

*A while loop that keeps asking until input is valid*

In a real console tool each pass would call Console.ReadLine. The demo uses a fixed array of entries in place of typing so the run is repeatable.

---

## 4. A Demo with Tanker Trips

This program runs four while loops. It needs .NET 10 or newer to run as a single file.

```csharp
int tankLitres = 0;
int trips = 0;
while (tankLitres < 10000)
{
    tankLitres += 3500;
    trips++;
    Console.WriteLine($"Trip {trips}: tank at {tankLitres} litres");
}
Console.WriteLine($"Full after {trips} trips");

int balance = 5000;
int months = 0;
while (balance < 6000)
{
    balance += balance / 10;
    months++;
}
Console.WriteLine($"{months} months to pass 6000 with {balance}");

int stock = 0;
while (stock > 0)
{
    Console.WriteLine("This never prints");
}
Console.WriteLine("Zero passes when the condition starts False");

string[] inputs = ["abc", "", "-3", "12"];
int index = 0;
int qty;
while (!int.TryParse(inputs[index], out qty) || qty <= 0)
{
    Console.WriteLine($"Rejected [{inputs[index]}]");
    index++;
}
Console.WriteLine($"Accepted quantity {qty}");
```

Save it as tanker.cs and run `dotnet run tanker.cs`. The output is below.

```plaintext
Trip 1: tank at 3500 litres
Trip 2: tank at 7000 litres
Trip 3: tank at 10500 litres
Full after 3 trips
2 months to pass 6000 with 6050
Zero passes when the condition starts False
Rejected [abc]
Rejected []
Rejected [-3]
Accepted quantity 12
```

1. The tank reaches 3500 then 7000 then 10500 and the check fails after the third trip.
2. The balance grows by a tenth each month. 5000 becomes 5500 and then 6050 so it takes 2 months.
3. stock starts at 0 so the condition is False and the body never runs.
4. abc and the empty entry fail to parse. -3 parses but is not above zero.
5. 12 parses and is positive so the loop ends and the quantity is accepted.

Try these changes yourself.

- Change the trip size to 2500 and predict the number of trips.
- Remove `index++` from the last loop and see why the program hangs.
- Replace the inputs array with real Console.ReadLine calls.

---

## 5. Common Mistakes

These are the usual while loop traps.

- Forgetting to change the state so the loop never ends.
- Using while for a simple count where a for loop is clearer.
- Reading past the end of an array because the loop has no other stop check.
- Placing a semicolon right after the condition which makes an empty body that loops forever.

> **Golden Rule**
> 
> Before you write a while loop decide what changes inside the body to make the condition False.

---

## 6. Interview Questions

These are standard loop questions.

| Question | Answer |
|---|---|
| When is the while condition checked? | Before every pass including the first |
| Can a while loop run zero times? | Yes when the condition is False at the start |
| What causes an infinite loop? | A condition that never becomes False because nothing changes |
| When do you prefer while over for? | When the number of passes depends on a result and not a count |
| How do you validate input with a loop? | Keep asking while the input fails to parse or is out of range |

---

## 7. Quick Revision

Remember these points.

- while checks its condition before each pass.
- It can run zero times.
- The body must change what the condition depends on.
- Use it when the stop point depends on a result.
- It is the natural choice for input validation loops.

The next lesson **The do while Loop** covers the version that always runs its body at least once.

