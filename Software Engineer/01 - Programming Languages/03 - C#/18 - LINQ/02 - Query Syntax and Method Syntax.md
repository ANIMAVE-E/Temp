# Query Syntax and Method Syntax

*C# › LINQ*

Source: https://algorithmxlr8.io/languages/csharp/module-18-linq/csharp-query-syntax-and-method-syntax

LINQ queries can be written in two styles. Query syntax uses keywords like `from` and `where` and `select` and looks a little like SQL. Method syntax chains calls like `Where` and `Select` with lambdas. The compiler turns query syntax into method calls so both run the same way.

![Query syntax with from where select is translated by the compiler into the same method calls that method syntax writes directly](../images/csharp-query-syntax-and-method-syntax/overview.png)

*Two styles that compile to the same calls*

This lesson puts the two styles side by side and shows how each query clause maps to a method. You will learn which tasks need method syntax and when query syntax reads better.

---

## 1. Why Two Styles Exist

Some queries read better as sentences and others as a chain of steps.

### 1.1 A story from Roorkee

> 💡 **Step by Step**
> 
> - Neha maintains the results portal for an engineering college in Roorkee.
> - One teammate wrote every query in query syntax and another wrote everything as method chains.
> - Code reviews turned into arguments about style and some queries mixed both in confusing ways.
> - Her lead Ashish set a simple rule about when to use each style and the reviews became quick again.

### 1.2 Two ways to give directions

> 💡 **Think of It Like This**
> 
> Think of giving directions to the college library. You can say from the main gate go past the canteen and stop at the library. Or you can list turn left then walk straight then turn right.
> 
> **The sentence form is query syntax. The step list is method syntax. Both lead to the same library which is the same compiled method calls.**

---

## 2. The Same Query Both Ways

Here is one query written in each style.

```csharp
var q1 = from s in students
         where s.Marks >= 75
         orderby s.Marks descending
         select s.Roll;

var m1 = students
    .Where(s => s.Marks >= 75)
    .OrderByDescending(s => s.Marks)
    .Select(s => s.Roll);
```

### 2.1 Clause to method map

Each query keyword becomes a specific method.

| Query syntax | Method syntax |
|---|---|
| where condition | Where(x => condition) |
| select value | Select(x => value) |
| orderby key | OrderBy(x => key) |
| orderby key descending | OrderByDescending(x => key) |
| orderby a then b | OrderBy then ThenBy |
| group x by key | GroupBy(x => key) |
| join on equals | Join(...) |
| let name = value | Select into an anonymous type |

### 2.2 What only methods can do

Query syntax has no keywords for `Count` or `Sum` or `Take` or `Skip` or `Distinct` or `First`. You wrap the query in brackets and call the method on it. Many teams use method syntax by default for this reason.

### 2.3 Choosing a style

Query syntax shines when a query has several range variables. Joins and let clauses and nested from clauses read far more clearly as keywords than as nested lambdas. Method syntax shines for short filters and for anything that ends in a single value. Both styles work with IQueryable sources such as EF Core so the database side does not change your choice.

---

## 3. How the Compiler Translates

Query syntax is pure sugar and the compiler rewrites it before building IL.

![Each query clause where orderby descending and select is rewritten as the matching Where OrderByDescending and Select method call](../images/csharp-query-syntax-and-method-syntax/translate.png)

*Clause by clause translation*

1. The compiler reads the query from top to bottom.
2. Each clause becomes a method call on the result of the clause before it.
3. The range variable s becomes the lambda parameter in every call.
4. A `let` clause becomes a Select that carries the extra value along.

---

## 4. Full Demo Program

This program writes student result queries in both styles. It needs .NET 10 or newer.

```csharp
List<Student> students =
[
    new("CE01", "Civil", 82),
    new("EE02", "Electrical", 91),
    new("CE03", "Civil", 67),
    new("ME04", "Mechanical", 88),
    new("EE05", "Electrical", 74),
];

var q1 = from s in students
         where s.Marks >= 75
         orderby s.Marks descending
         select $"{s.Roll} {s.Marks}";

var m1 = students
    .Where(s => s.Marks >= 75)
    .OrderByDescending(s => s.Marks)
    .Select(s => $"{s.Roll} {s.Marks}");

Console.WriteLine(string.Join(", ", q1));
Console.WriteLine(string.Join(", ", m1));

var withGrade = from s in students
                let grade = s.Marks >= 85 ? "A" : "B"
                where grade == "A"
                select s.Roll;
Console.WriteLine(string.Join(", ", withGrade));

var topTwo = (from s in students orderby s.Marks descending select s.Roll).Take(2);
Console.WriteLine(string.Join(", ", topTwo));

var branches = students.Select(s => s.Branch).Distinct().Count();
Console.WriteLine(branches);

record Student(string Roll, string Branch, int Marks);
```

Save it as marks.cs and run `dotnet run marks.cs` to see this output.

```plaintext
EE02 91, ME04 88, CE01 82
EE02 91, ME04 88, CE01 82
EE02, ME04
EE02, ME04
3
```

1. The query syntax and method syntax versions print the same three students in the same order.
2. The `let` clause computes a grade once and the where clause filters on it.
3. Two students reach grade A and they appear in their original order.
4. `Take(2)` needs brackets around the query because query syntax has no take keyword.
5. Distinct and Count are method only so the branch count uses method syntax.

Try these changes yourself.

- Rewrite the let query in method syntax with an anonymous type.
- Add a second sort key with `orderby s.Branch, s.Marks` and compare with ThenBy.
- Write the branch count with query syntax and brackets.

---

## 5. Common Mistakes

Style choices cause these common problems.

- Mixing both styles in one long expression so readers lose track.
- Thinking query syntax is slower or faster when both compile to the same calls.
- Forgetting the brackets before calling Count or Take on a query expression.
- Writing orderby twice instead of one orderby with two keys.

> **Golden Rule**
> 
> Pick one style per query. Use query syntax for joins and let clauses and method syntax for short chains and anything with Count or Take.

---

## 6. Interview Questions

These questions check that you understand both styles.

| Question | Short answer |
|---|---|
| Is query syntax faster than method syntax? | No they compile to the same method calls |
| Which keyword starts every query expression? | from |
| Which keyword must end a query expression? | select or group |
| How do you use Take with query syntax? | Wrap the query in brackets and call Take |
| What does let do in a query? | Stores a computed value for later clauses |

---

## 7. Quick Revision

Remember these points.

- Query syntax starts with from and ends with select or group.
- Method syntax chains calls with lambdas.
- The compiler turns query syntax into method calls.
- Count and Take and Distinct exist only as methods.
- Choose one style per query for clarity.

The next lesson **Filtering and Projection** goes deeper into Where and Select and their relatives.

