# Queue and Stack

*C# › Collections*

Source: https://algorithmxlr8.io/languages/csharp/module-15-collections/csharp-queue-and-stack

`Queue<T>` and `Stack<T>` hand items back in a fixed order. A queue is first in first out like a line at a counter. A stack is last in first out like a pile of plates. Both add and remove items in constant time.

![A queue adds at the back and removes T1 tractor from the front while a stack pushes and pops add brake pads at the top](../images/csharp-queue-and-stack/overview.png)

*Queue order versus stack order*

This lesson covers the main methods of both collections and the safe Try versions. You will build an undo list with a stack and a bracket checker that interviewers love to ask about.

---

## 1. The Problem They Solve

Many tasks care only about which item comes out next.

### 1.1 A story from Palwal

> 💡 **Step by Step**
> 
> - Sunita runs a vehicle service garage on the highway at Palwal.
> - Customers got tokens but the old app picked the next vehicle from a list by hand and sometimes skipped people.
> - The billing screen also had no undo so a wrong part meant redoing the whole bill.
> - Her developer Naresh used a Queue for tokens and a Stack for bill edits and both problems went away.

### 1.2 Lines and piles

> 💡 **Think of It Like This**
> 
> Think of a ticket line at a railway counter and a pile of plates at a wedding buffet. The person who joined the line first is served first. The plate placed last on the pile is picked up first.
> 
> **The ticket line is a Queue with Enqueue and Dequeue. The plate pile is a Stack with Push and Pop. Looking without taking is Peek for both.**

---

## 2. Methods You Will Use

The two classes have matching method names for their own order.

| Task | Queue | Stack |
|---|---|---|
| Add an item | Enqueue(x) at the back | Push(x) on the top |
| Remove the next item | Dequeue() from the front | Pop() from the top |
| Look at the next item | Peek() | Peek() |
| Safe remove | TryDequeue(out x) | TryPop(out x) |
| Order in foreach | Front to back | Top to bottom |

### 2.1 Empty collections

`Dequeue` and `Pop` and `Peek` throw InvalidOperationException when the collection is empty. Use the Try versions in loops or whenever an empty collection is normal.

### 2.2 Where each one fits

Queues suit work that must be handled in arrival order such as print jobs and breadth first search. Stacks suit anything that must be reversed or nested such as undo history and expression parsing and depth first search. When items need a priority instead of arrival order .NET also offers `PriorityQueue<TElement, TPriority>`.

---

## 3. Checking Brackets with a Stack

Matching brackets is the classic stack problem because the last bracket opened must be the first one closed.

![Each opening bracket is pushed and each closing bracket pops the stack and compares with its pair and an empty stack or wrong pair means not balanced](../images/csharp-queue-and-stack/brackets.png)

*How a stack checks brackets*

1. Read the text one character at a time.
2. Push every opening bracket on the stack.
3. On a closing bracket pop the top and check it is the matching opener.
4. At the end the text is balanced only if the stack is empty.

---

## 4. Full Demo Program

This program serves garage tokens with a queue and undoes bill edits with a stack. It needs .NET 10 or newer.

```csharp
var tokens = new Queue<string>();
tokens.Enqueue("T1 tractor");
tokens.Enqueue("T2 car");
tokens.Enqueue("T3 bike");

Console.WriteLine(tokens.Peek());
Console.WriteLine(tokens.Dequeue());
Console.WriteLine(tokens.Count);
Console.WriteLine(string.Join(", ", tokens));

var undo = new Stack<string>();
undo.Push("add oil");
undo.Push("add filter");
undo.Push("add brake pads");

Console.WriteLine(undo.Peek());
Console.WriteLine(undo.Pop());
Console.WriteLine(string.Join(", ", undo));

while (tokens.TryDequeue(out var next))
    Console.WriteLine($"serving {next}");

Console.WriteLine(tokens.TryDequeue(out _));
Console.WriteLine(Balanced("(a[b]c)"));
Console.WriteLine(Balanced("(a[b)c]"));

static bool Balanced(string text)
{
    var open = new Stack<char>();
    foreach (var ch in text)
    {
        if (ch is '(' or '[')
            open.Push(ch);
        else if (ch == ')' && (!open.TryPop(out var o1) || o1 != '('))
            return false;
        else if (ch == ']' && (!open.TryPop(out var o2) || o2 != '['))
            return false;
    }
    return open.Count == 0;
}
```

Save it as garage.cs and run `dotnet run garage.cs` to see this output.

```plaintext
T1 tractor
T1 tractor
2
T2 car, T3 bike
add brake pads
add brake pads
add filter, add oil
serving T2 car
serving T3 bike
False
True
False
```

1. Peek shows T1 tractor without removing it and Dequeue then removes it.
2. Two tokens remain and foreach lists them from front to back.
3. The stack holds three edits and Peek and Pop both give the last one added.
4. Joining the stack lists add filter before add oil because it goes from top to bottom.
5. The while loop serves the remaining tokens and TryDequeue then returns False on the empty queue.
6. The bracket checker accepts the nested text and rejects the crossed one.

Try these changes yourself.

- Call `tokens.Dequeue()` on the empty queue and read the exception.
- Add curly braces to the bracket checker.
- Replace the stack with a queue and watch the undo order go wrong.

---

## 5. Common Mistakes

These errors show up in both interviews and production code.

- Calling Pop or Dequeue without checking Count or using the Try version.
- Expecting foreach over a stack to list items in the order they were pushed.
- Using a List and removing index 0 as a queue which costs O(n) per removal.
- Sharing a plain Queue between threads instead of a concurrent queue.

> **Golden Rule**
> 
> Pick a Queue when arrival order matters and a Stack when the newest item must come out first. Use TryDequeue and TryPop when the collection can be empty.

---

## 6. Interview Questions

These two collections appear in many coding rounds.

| Question | Short answer |
|---|---|
| What order does a Queue follow? | First in first out |
| What order does a Stack follow? | Last in first out |
| What happens on Pop of an empty stack? | InvalidOperationException unless you use TryPop |
| Which one fits breadth first search? | A Queue |
| How do you check balanced brackets? | Push openers and pop on each closer to compare pairs |

---

## 7. Quick Revision

Remember these points.

- Queue adds at the back and removes from the front.
- Stack adds and removes at the top.
- Peek looks at the next item without removing it.
- Try versions avoid exceptions on empty collections.
- Foreach over a stack goes from top to bottom.

The next lesson **LinkedList** covers a collection that inserts and removes in the middle without shifting items.

