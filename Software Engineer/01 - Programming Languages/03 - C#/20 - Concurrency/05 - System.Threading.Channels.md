# System.Threading.Channels

*C# › Concurrency*

Source: https://algorithmxlr8.io/languages/csharp/module-20-concurrency/csharp-system-threading-channels

A channel is a thread safe queue built for async code. Producers write items into it and consumers read them out with await. The `System.Threading.Channels` namespace ships with .NET and is the modern way to build a producer and consumer pipeline.

![A producer task writes orders into a channel with WriteAsync and a consumer task reads them with ReadAllAsync and the producer calls Complete at the end](../images/csharp-system-threading-channels/overview.png)

*A producer and a consumer joined by a channel*

This lesson shows how to create bounded and unbounded channels and how to write and read and complete them. You will see backpressure in action and run a small order packing pipeline.

---

## 1. The Problem Channels Solve

Work often arrives at one speed and gets processed at another.

### 1.1 A story from Tikamgarh

> 💡 **Step by Step**
> 
> - Anjali runs a fertiliser depot in Tikamgarh that takes orders from nearby villages over the phone.
> - Her clerk typed orders into the app while a packing screen fetched them from a shared list.
> - The shared list needed locks everywhere and the packing screen kept polling it every second.
> - Mohit replaced the list with a channel so the packer simply awaited the next order and woke up only when one arrived.

### 1.2 Why not a list with a lock

A list gives no way to wait for the next item. You end up polling in a loop or juggling signals. A channel handles locking and waiting and the end of the stream for you.

> 💡 **Think of It Like This**
> 
> Think of a conveyor belt between the order desk and the packing table. The desk places slips on the belt and the packer picks them off. If the belt is full the desk waits. When the shop closes the desk puts up a closed sign.
> 
> **The belt is the channel. Placing a slip is WriteAsync. Picking it off is reading. A full belt is a bounded channel at capacity. The closed sign is Writer.Complete.**

---

## 2. Creating a Channel

A channel has a Writer side and a Reader side.

### 2.1 The factory methods

| Code | Behaviour |
|---|---|
| `Channel.CreateUnbounded<T>()` | No limit and writes never wait |
| `Channel.CreateBounded<T>(10)` | At most 10 items and writers wait when full |
| `BoundedChannelFullMode.Wait` | Writer awaits a free spot |
| `BoundedChannelFullMode.DropOldest` | Oldest item is thrown away to make room |

### 2.2 Writer and Reader members

| Member | Purpose |
|---|---|
| `Writer.WriteAsync(item)` | Adds an item and waits if the channel is full |
| `Writer.Complete()` | Says no more items will come |
| `Reader.ReadAllAsync()` | Async stream of items until completion |
| `Reader.Completion` | A task that finishes when all items are read |

---

## 3. Backpressure

A bounded channel stops a fast producer from flooding memory.

![When the bounded channel is not full the item is added at once and when it is full with FullMode Wait the producer awaits until the consumer reads one](../images/csharp-system-threading-channels/bounded.png)

*A full bounded channel makes the producer wait*

This waiting is called backpressure. The slow side sets the pace and memory use stays flat. Use an unbounded channel only when you know the producer cannot outrun the consumer for a long time.

---

## 4. Completing a Channel

The reader needs to know when the stream is over.

![After the last order the producer calls Writer.Complete so the consumer drains the rest and await foreach ends while without Complete the consumer waits forever](../images/csharp-system-threading-channels/complete.png)

*Complete tells the consumer the stream is finished*

1. The producer writes its last item.
2. It calls `Writer.Complete()` to close the channel for writing.
3. The consumer keeps reading until the channel is empty.
4. ReadAllAsync then ends and the Completion task finishes.

---

## 5. A Full Demo Program

One task takes five village orders and the main code packs them through a bounded channel of two. Run it with `dotnet run orders.cs` on .NET 10 or newer.

```csharp
using System.Threading.Channels;

var channel = Channel.CreateBounded<Order>(new BoundedChannelOptions(2)
{
    FullMode = BoundedChannelFullMode.Wait
});

Task producer = Task.Run(async () =>
{
    string[] villages = ["Jatara", "Palera", "Baldeogarh", "Prithvipur", "Mohangarh"];
    for (int i = 0; i < villages.Length; i++)
    {
        await channel.Writer.WriteAsync(new Order(i + 1, villages[i], (i + 1) * 3));
    }
    channel.Writer.Complete();
});

int totalBags = 0;
await foreach (var order in channel.Reader.ReadAllAsync())
{
    totalBags += order.Bags;
    Console.WriteLine($"Packed order {order.Id} for {order.Village}: {order.Bags} bags");
}

await producer;
Console.WriteLine($"All orders packed: {totalBags} bags");
Console.WriteLine($"Reader completed: {channel.Reader.Completion.IsCompleted}");

record Order(int Id, string Village, int Bags);
```

The output is fixed because only the consumer prints and a channel keeps items in order.

```plaintext
Packed order 1 for Jatara: 3 bags
Packed order 2 for Palera: 6 bags
Packed order 3 for Baldeogarh: 9 bags
Packed order 4 for Prithvipur: 12 bags
Packed order 5 for Mohangarh: 15 bags
All orders packed: 45 bags
Reader completed: True
```

1. The channel holds at most two orders so the producer pauses when the packer falls behind.
2. Each order carries a bag count of its number times 3.
3. The consumer reads with await foreach and adds up 3 and 6 and 9 and 12 and 15 to get 45.
4. The producer calls Complete after the fifth order so the loop ends.
5. Reader.Completion is finished because the writer completed and every item was read.

Try these changes yourself.

- Remove the Complete call and predict how the program behaves.
- Switch to `Channel.CreateUnbounded<Order>()` and check that the output stays the same.
- Add a second consumer task and think about why the print order could change.

---

## 6. Common Mistakes

Most channel bugs are about the end of the stream.

- Forgetting Writer.Complete so consumers wait forever.
- Calling WriteAsync after Complete which throws an exception.
- Using an unbounded channel with a fast producer and running out of memory.
- Expecting a fixed print order with several consumers.
- Swallowing producer exceptions instead of passing them to Complete.

> **Golden Rule**
> 
> Prefer a bounded channel and always complete the writer. Pass an exception to Complete when the producer fails so readers see it.

---

## 7. Interview Questions

Channels come up in questions about background processing.

| Question | Short answer |
|---|---|
| What is a channel? | A thread safe async queue with a writer side and a reader side |
| Bounded versus unbounded? | Bounded has a capacity and applies backpressure while unbounded never waits |
| How does a consumer know to stop? | The writer calls Complete and ReadAllAsync ends after the last item |
| What is backpressure? | A slow consumer making a fast producer wait |
| Channel versus BlockingCollection? | Channels are async and BlockingCollection blocks threads |

---

## 8. Quick Revision

Remember these points.

- A channel connects producers and consumers with an async queue.
- WriteAsync adds items and ReadAllAsync streams them out.
- A bounded channel makes producers wait when it is full.
- Writer.Complete ends the stream for every reader.
- Items come out in the order they went in.

This completes Module 20. The next lesson **File and Directory Classes** starts the file handling module with reading and writing files on disk.

