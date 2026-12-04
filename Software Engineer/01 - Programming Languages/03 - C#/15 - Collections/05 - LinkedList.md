# LinkedList

*C# › Collections*

Source: https://algorithmxlr8.io/languages/csharp/module-15-collections/csharp-linkedlist

`LinkedList<T>` is a doubly linked list. Each item lives in its own node that points to the next node and the previous node. Once you hold a node you can insert or remove next to it in constant time without shifting anything.

![First points to Solapur which links both ways to Mohol which links both ways to Pandharpur and Last points to Pandharpur](../images/csharp-linkedlist/overview.png)

*Nodes linked in both directions*

This lesson shows how nodes are linked and how to add and remove around a node. You will also learn why a plain List is still faster for most everyday work.

---

## 1. The Problem LinkedList Solves

Inserting in the middle of a List shifts every item that comes after it.

### 1.1 A story from Pandharpur

> 💡 **Step by Step**
> 
> - Madhuri runs a pilgrim bus service that brings devotees to Pandharpur for the yearly Wari.
> - Stops were stored in a List and the dispatch app added and removed stops all day as roads closed.
> - Each change near the start of a long route shifted hundreds of stops in memory.
> - Her developer Sachin kept a reference to each stop node in a LinkedList and every change became a quick relink.

### 1.2 A train of coaches

> 💡 **Think of It Like This**
> 
> Think of a train where each coach is coupled to the one in front and the one behind. To add a pantry car you uncouple two coaches and couple the new one between them. No other coach moves.
> 
> **Each coach is a node. The couplings are the Next and Previous links. Adding a pantry car is AddAfter. Walking from the engine coach by coach is the only way to reach a coach in the middle.**

---

## 2. Working with Nodes

Most methods either take a value or a `LinkedListNode<T>`.

```csharp
var route = new LinkedList<string>();
route.AddLast("Solapur");
LinkedListNode<string> stop = route.AddLast("Mohol");
route.AddAfter(stop, "Kurul");
Console.WriteLine(stop.Next!.Value);
```

### 2.1 Main members

These are the members you will use.

| Member | What it does | Cost |
|---|---|---|
| AddFirst and AddLast | Add at either end | O(1) |
| AddAfter and AddBefore | Add next to a node you hold | O(1) |
| Remove(node) | Unlink a node you hold | O(1) |
| Remove(value) | Find the first match and unlink it | O(n) |
| Find(value) | Walk from the start to find a node | O(n) |
| First and Last | The end nodes or null when empty | O(1) |

### 2.2 What it does not have

There is no index so `route[2]` does not compile. Reaching the middle means walking node by node. Each node is a separate heap object with two extra references so the list uses more memory than a List.

---

## 3. How an Insert Works

Adding next to a known node only changes a few references.

![Before AddAfter Mohol links to Pandharpur and after adding Kurul the links are changed so Mohol links to Kurul which links to Pandharpur](../images/csharp-linkedlist/insert.png)

*AddAfter relinks neighbours only*

1. A new node is created for Kurul.
2. Its Previous is set to Mohol and its Next to Pandharpur.
3. Mohol now points forward to Kurul and Pandharpur points back to Kurul.
4. No other node is touched however long the list is.

In practice a List is often faster even for inserts in small and medium collections. Its items sit next to each other in memory and modern CPUs read such data very quickly. Measure before you change collection types.

---

## 4. Full Demo Program

This program edits a bus route around a node it holds. It runs with .NET 10 or newer.

```csharp
var route = new LinkedList<string>();
route.AddLast("Solapur");
route.AddLast("Mohol");
route.AddLast("Pandharpur");
Print(route);

var mohol = route.Find("Mohol")!;
route.AddAfter(mohol, "Kurul");
route.AddBefore(mohol, "Kondi");
route.AddFirst("Akkalkot");
Print(route);

route.Remove(mohol);
route.RemoveLast();
Print(route);

Console.WriteLine(route.First!.Value);
Console.WriteLine(route.Last!.Value);
Console.WriteLine(route.First!.Next!.Value);
Console.WriteLine(route.Count);

var back = new List<string>();
for (var node = route.Last; node is not null; node = node.Previous)
    back.Add(node.Value);
Console.WriteLine(string.Join(" < ", back));

static void Print(LinkedList<string> list) => Console.WriteLine(string.Join(" > ", list));
```

Save it as route.cs and run `dotnet run route.cs` to see this output.

```plaintext
Solapur > Mohol > Pandharpur
Akkalkot > Solapur > Kondi > Mohol > Kurul > Pandharpur
Akkalkot > Solapur > Kondi > Kurul
Akkalkot
Kurul
Solapur
4
Kurul < Kondi < Solapur < Akkalkot
```

1. Three stops are added at the end in order.
2. `Find` walks to Mohol and returns its node.
3. Kurul goes after Mohol and Kondi goes before it and Akkalkot goes at the front.
4. Removing the held node drops Mohol in O(1) and RemoveLast drops Pandharpur.
5. First and Last and Next read the neighbours directly.
6. The loop walks backwards through Previous links from the last node.

Try these changes yourself.

- Call `route.Find("Pune")` and print whether a node came back.
- Move Akkalkot to the end by removing its node and calling AddLast with it.
- Time 100,000 inserts at the front of a List and a LinkedList.

---

## 5. Common Mistakes

LinkedList is often picked for the wrong reasons.

- Choosing it for fast inserts and then calling Find before every insert which is O(n) anyway.
- Expecting index access and writing loops that count nodes each time.
- Adding a node that already belongs to another list which throws InvalidOperationException.
- Ignoring the extra memory and cache misses that each node brings.

> **Golden Rule**
> 
> Use a LinkedList only when you keep node references and insert or remove around them often. For everything else start with a List.

---

## 6. Interview Questions

Linked list questions test both theory and judgement.

| Question | Short answer |
|---|---|
| Is LinkedList of T singly or doubly linked? | Doubly linked with Next and Previous |
| What is the cost of AddAfter on a known node? | O(1) |
| What is the cost of finding a value? | O(n) because it walks the nodes |
| Why can a List beat a LinkedList for inserts? | Its items are contiguous so the CPU cache works well |
| Does LinkedList support an indexer? | No |

---

## 7. Quick Revision

Remember these points.

- LinkedList is a doubly linked list of nodes.
- Inserts and removals at a known node are O(1).
- Finding a node or value is O(n).
- There is no index access.
- A List is usually the faster first choice.

The next lesson **Sorted Collections** covers collections that keep their items in order automatically.

