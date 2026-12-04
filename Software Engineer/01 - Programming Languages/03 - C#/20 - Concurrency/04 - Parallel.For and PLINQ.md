# Parallel.For and PLINQ

*C# › Concurrency*

Source: https://algorithmxlr8.io/languages/csharp/module-20-concurrency/csharp-parallel-for-and-plinq

Some work is pure computation on many items. `Parallel.For` and `Parallel.ForEach` split such loops across every CPU core. PLINQ does the same for LINQ queries with one extra call to `AsParallel`.

![Parallel.For splits eight cardamom lot weights across two CPU cores and each core writes its own slot in the grades array](../images/csharp-parallel-for-and-plinq/overview.png)

*Parallel.For spreads loop iterations across cores*

This lesson covers both tools for CPU bound work. You will learn how to combine results safely with thread local totals and how to keep PLINQ output in source order. You will also see when parallel loops make things slower.

---

## 1. The Problem Parallel Loops Solve

A normal loop runs on one core even when the machine has eight.

### 1.1 A story from Theni

> 💡 **Step by Step**
> 
> - Selvi runs a cardamom trading firm in Theni that grades thousands of lots before each auction.
> - Her grading report scored every lot in a plain for loop and took twenty minutes.
> - Murugan switched the loop to Parallel.For since each lot is graded on its own.
> - The report finished in a fraction of the time on the same office machine.

### 1.2 Data parallelism

When each item can be processed without looking at the others the work is called data parallel. Splitting it across cores gives a speedup close to the number of cores for heavy enough items.

> 💡 **Think of It Like This**
> 
> Think of an auction yard with one big heap of cardamom sacks. One grader takes all day. Four graders each take a share of the heap and finish by lunch. A supervisor adds up their tally sheets at the end.
> 
> **The heap is your collection. Each grader is a worker thread from the pool. Each tally sheet is a thread local total. The supervisor adding sheets is localFinally.**

---

## 2. Parallel.For and Parallel.ForEach

Both live in `System.Threading.Tasks` and block until every iteration is done.

### 2.1 The main methods

| Method | Use it for |
|---|---|
| `Parallel.For(0, n, i => ...)` | Index based loops over arrays |
| `Parallel.ForEach(items, item => ...)` | Any collection of items |
| `ParallelOptions.MaxDegreeOfParallelism` | Capping how many workers run |
| `Parallel.ForEachAsync` | Async I/O work per item with a limit |

### 2.2 Combining results safely

Adding to one shared total from every iteration needs a lock each time and kills the speedup. The overload with localInit and localFinally gives each worker its own running total.

![Worker A and worker B each keep a local sum and add it once to the shared total with Interlocked.Add in localFinally giving 500500](../images/csharp-parallel-for-and-plinq/local.png)

*Thread local totals merged once per worker*

---

## 3. PLINQ

PLINQ is parallel LINQ. Add `AsParallel()` and the rest of the query runs across cores.

![The weights array goes through AsParallel into partitions across cores then Where and Select with AsOrdered keeping source order and ToArray gives 114 122 100 132](../images/csharp-parallel-for-and-plinq/plinq.png)

*A PLINQ query that keeps source order*

1. `AsParallel` splits the source into partitions.
2. Each operator runs on several threads at once.
3. Without `AsOrdered` results may come back in any order.
4. `AsOrdered` costs a little extra but keeps the original order.
5. Aggregates like Sum and Count give the same answer either way.

---

## 4. A Full Demo Program

This program grades cardamom lots and sums numbers and runs two PLINQ queries. Run it with `dotnet run cardamom.cs` on .NET 10 or newer.

```csharp
int[] weights = [42, 57, 38, 61, 45, 50, 39, 66];
int[] grades = new int[weights.Length];

Parallel.For(0, weights.Length, i =>
{
    grades[i] = weights[i] >= 50 ? 1 : 2;
});
Console.WriteLine($"Grades: {string.Join(" ", grades)}");

long total = 0;
Parallel.For(1, 1_001,
    () => 0L,
    (i, state, local) => local + i,
    local => Interlocked.Add(ref total, local));
Console.WriteLine($"Sum 1 to 1000: {total}");

int[] heavy = weights.AsParallel().AsOrdered().Where(w => w >= 50).Select(w => w * 2).ToArray();
Console.WriteLine($"Heavy lots doubled: {string.Join(" ", heavy)}");

int above40 = weights.AsParallel().Where(w => w > 40).Sum();
Console.WriteLine($"Total above 40 kg: {above40}");

var options = new ParallelOptions { MaxDegreeOfParallelism = 2 };
int checkedLots = 0;
Parallel.ForEach(weights, options, w => Interlocked.Increment(ref checkedLots));
Console.WriteLine($"Lots checked: {checkedLots}");
```

The output is fixed because every result is either written to its own slot or ordered or summed.

```plaintext
Grades: 2 1 2 1 2 1 2 1
Sum 1 to 1000: 500500
Heavy lots doubled: 114 122 100 132
Total above 40 kg: 321
Lots checked: 8
```

1. Lots of 50 kg or more get grade 1 and the rest get grade 2 in their own array slot.
2. Each worker sums part of 1 to 1000 and adds its share once so the total is 500500.
3. The heavy lots 57 and 61 and 50 and 66 are doubled and AsOrdered keeps them in array order.
4. The lots above 40 kg add up to 321.
5. MaxDegreeOfParallelism caps the workers at two and all eight lots are still checked.

Try these changes yourself.

- Remove AsOrdered and run it several times to see the order change.
- Set MaxDegreeOfParallelism to 1 and think about what the loop becomes.
- Add a ninth lot of 70 kg and predict every line.

---

## 5. When Not to Go Parallel

Parallel code has overhead for splitting and merging.

| Good fit | Poor fit |
|---|---|
| Heavy CPU work per item | Tiny work per item like adding two numbers |
| Thousands of independent items | A handful of items |
| Items that do not share state | Iterations that all update one shared object |
| Image or report processing | Network calls which need async instead |

Measure before and after. A parallel loop over tiny items is often slower than a plain loop.

---

## 6. Common Mistakes

These turn a speedup into a bug.

- Adding to a shared `List<T>` from parallel iterations without a lock.
- Expecting PLINQ results in source order without AsOrdered.
- Using Parallel.ForEach for HTTP calls instead of Parallel.ForEachAsync or WhenAll.
- Printing inside the loop and expecting a fixed order.
- Parallelising work that is too small to cover the overhead.

> **Golden Rule**
> 
> Use parallel loops only for independent CPU heavy work. Give each iteration its own output slot or a thread local total.

---

## 7. Interview Questions

These test whether you know when parallelism helps.

| Question | Short answer |
|---|---|
| Parallel.For versus Task.WhenAll? | Parallel.For is for CPU work and WhenAll is for async I/O |
| Does PLINQ keep order? | Only when you add AsOrdered |
| How do you limit cores? | ParallelOptions.MaxDegreeOfParallelism or WithDegreeOfParallelism |
| Why use localInit and localFinally? | Each worker keeps its own total so the shared one is touched rarely |
| Does Parallel.For block? | Yes. It returns after every iteration finishes |

---

## 8. Quick Revision

Remember these points.

- Parallel.For and Parallel.ForEach split CPU work across cores.
- Each iteration should write to its own slot or a local total.
- PLINQ starts with AsParallel and needs AsOrdered to keep order.
- MaxDegreeOfParallelism caps the number of workers.
- Small or I/O bound work is a poor fit for parallel loops.

The next lesson **System.Threading.Channels** shows how producers and consumers pass items safely through a queue.

