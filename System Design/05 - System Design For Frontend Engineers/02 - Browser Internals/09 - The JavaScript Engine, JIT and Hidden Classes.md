# The JavaScript Engine, JIT and Hidden Classes

*System Design For Frontend Engineers › Browser Internals*

Source: https://algorithmxlr8.io/frontend-system-design/the-javascript-engine-jit-and-hidden-classes

Every line of JavaScript you ship runs inside an engine in the browser. A modern engine does not simply read your code line by line. It watches how the code behaves and compiles the busy parts into fast machine code while the page is running. That is **just in time compilation** or JIT. The fast code rests on guesses about the shape of your objects. Engines track those shapes with **hidden classes**. When objects keep one shape the guesses hold and hot loops fly. When shapes keep changing the engine falls back to slower general code. This explains why the same filter function can be quick in one app and sluggish in another.

![Your JavaScript goes to the parser which builds a syntax tree. Ignition runs bytecode and records the types it sees. If a function is called often Maglev and TurboFan compile fast code from that feedback. If a guess fails the code is deoptimized back to bytecode](../images/the-javascript-engine-jit-and-hidden-classes/overview.png)

*V8 starts slow and safe and then speeds up the code that runs most.*

This lesson walks through how V8 turns source code into bytecode and then into optimized machine code. It explains hidden classes and inline caches and what makes the engine give up its fast path. You will read how an onion price dashboard in Nashik made its filters three times faster by building every row the same way. A JavaScript demo models hidden classes and shows a property read going from megamorphic to monomorphic.

---

## 1. Understanding the JavaScript Engine

These terms come up whenever people talk about engine performance.

- **JavaScript engine:** The program that runs your code. V8 runs in Chrome and Edge and Node.js. SpiderMonkey runs in Firefox and JavaScriptCore runs in Safari.
- **Bytecode:** A compact list of simple instructions made from your source. It is quick to produce and slower to run than machine code.
- **JIT compiler:** A compiler that turns hot functions into machine code while the page runs. It uses what it saw the code do so far.
- **Hidden class:** The engine's private record of which fields an object has and where each one sits in memory. V8 calls it a map.
- **Inline cache:** A small memory at each property read in your code. It remembers the hidden classes seen there and where the field was found.
- **Deoptimization:** Throwing away optimized code when one of its guesses turns out wrong and going back to bytecode.

> 💡 **Think of It Like This**
> 
> Think about the dabbawalas of Mumbai who carry lunch boxes from homes to offices every day. Each box has a short code painted on the lid. The code always sits in the same spot. A sorter at a crowded station glances at a lid and knows where it goes.
> 
> A new dabbawala reads every lid slowly on his first day. After a few weeks on the same route he knows the patterns by heart and sorts a whole crate in seconds.
> 
> Now imagine some homes start painting the code on the side of the box and others on the bottom. The sorter can no longer trust his habit and has to turn each box around. With codes in five different places he drops the habit and checks every box the slow way.
> 
> **The code in a fixed spot is the hidden class of each box. The new dabbawala is the interpreter and the expert is the JIT compiler. The sorter's habit is an inline cache. Codes in five places make that cache megamorphic.**

---

## 2. From Source Code to Machine Code

V8 runs your code through several tiers. Each tier trades compile time for speed.

1. **Parse.** The parser turns source into a syntax tree. Functions that are not called right away are only checked quickly and fully compiled on their first call.
2. **Ignition.** The interpreter turns the tree into bytecode and starts running at once. It also records the types and shapes it meets at every operation.
3. **Sparkplug.** A baseline compiler that turns bytecode into machine code very quickly without optimizing it.
4. **Maglev.** A fast optimizing compiler for warm functions. It uses the recorded feedback to make guesses.
5. **TurboFan.** The top tier for the hottest functions. It takes longest to compile and produces the fastest code.

Optimized code is only as good as its guesses. If a function has only ever seen rows of one shape the compiler builds code for that shape alone. When a row of a new shape arrives the guess fails. The engine deoptimizes and runs the function from bytecode again until it has new feedback.

Firefox and Safari follow the same broad plan with their own names. Each has an interpreter and more than one JIT tier. Parsing and compiling are never free. A large bundle costs CPU time before any of its code does useful work.

---

## 3. Hidden Classes

JavaScript objects can gain and lose fields at any time. Looking up every field by name in a dictionary would be slow. So the engine gives each object a hidden class that lists its fields and their slots. Objects that get the same fields in the same order end up sharing one hidden class and one set of slots. A read can then jump straight to the right slot.

![An empty object that gets mandi and then price moves to a shape with mandi then price. An empty object that gets price and then mandi moves to a different shape with price then mandi](../images/the-javascript-engine-jit-and-hidden-classes/shapes.png)

*The order of the fields decides which hidden class an object gets.*

Here is how four small objects end up in V8.

```js
const a = { mandi: "Lasalgaon", price: 1800 };
const b = { mandi: "Pimpalgaon", price: 1750 };
const c = { price: 1700, mandi: "Yeola" };
const d = { mandi: "Chandwad" };
d.price = 1650;
```

`a` and `b` end up sharing one hidden class in V8. `c` has the same two fields in another order and gets a different one. `d` also ends up with a different one because its price was added after the object was created. All four look identical when you print them. The engine sees three different shapes.

The `delete` operator is harsher still. Removing a field usually moves the object out of fast fixed slots into a slow dictionary of properties. Setting the field to undefined keeps the shape intact.

---

## 4. Inline Caches and the Fast Path

Every property read in your code has its own inline cache. The first time a read runs it notes the hidden class and the slot where the field was found. Next time it first compares the hidden class of the object with the one it noted. If they match it reads the slot directly.

![A read site that has seen just one shape is monomorphic and costs one check then a direct read. Two to four shapes make it polymorphic with a short list of checks. More than four shapes make it megamorphic with a slow general lookup](../images/the-javascript-engine-jit-and-hidden-classes/states.png)

*In V8 a read that has seen more than four shapes falls back to a general lookup.*

A monomorphic read is also what the optimizing compilers love most. They can turn it into a single check and a load. A megamorphic read gives them nothing to build on. Inside a loop over forty thousand rows that difference adds up quickly.

- **Shape Friendly**: Rows built by one function with every field set in one order. Missing values are set to null on purpose. Fields are never deleted. Hot reads stay monomorphic.
- **Shape Hostile**: Rows built in many places with fields in many orders. Optional fields appear only sometimes. Temporary fields are deleted later. Hot reads turn megamorphic.

> **Golden Rule**
> 
> Build objects of one kind in one place with every field in the same order. Hot code stays fast when it keeps seeing one shape.

---

## 5. A Real Story: The Onion Price Filter

Nashik district grows a large share of India's onions. Lasalgaon nearby is often called the biggest onion market in Asia. A startup in Nashik runs a price dashboard for onion traders. It shows arrivals and prices from dozens of markets over the last few months. Traders filter and sort around forty thousand rows on mid range phones.

Founder Sanjay Jadhav kept hearing that the price filter felt sticky. Each tap froze the screen for close to half a second. The rows came from three places. The live API sent fresh prices. The phone cache held rows saved on earlier visits. Field agents uploaded CSV files from smaller markets.

Frontend developer Pranali Shinde profiled a filter tap in the Chrome DevTools Performance panel. Most of the time sat inside the filter callback and the compare function of the sort. Both did nothing more than read price and mandi from each row. The code was simple. The objects were not.

> 💡 **Step by Step**
> 
> - She listed how each source built its rows. The API added grade only for export quality onions. The cache stored rows with the keys sorted. The CSV parser added a temporary id and deleted it later.
> - She copied the three builders into a small Node script and checked them with the test helpers that V8 exposes behind a flag. Rows from different sources had different hidden classes. The CSV rows had dropped to slow dictionary properties.
> - She wrote one makeRow function that sets every field in the same order with null or false for missing values.
> - She changed the CSV parser to keep the temporary id in a separate map so no field was ever deleted from a row.
> - She profiled the same tap on the same phone. The filter and sort now took about 150 ms instead of about 450 ms.

![Row builders moved from three sources with three field orders to one makeRow for every source. Optional fields moved from being added only when present to always being set with a default value. The temporary id moved from added and then deleted to never added to the row. Filter and sort on a phone went from about 450 ms to about 150 ms](../images/the-javascript-engine-jit-and-hidden-classes/story.png)

*The algorithm stayed the same. The engine got to keep its fast path.*

No algorithm changed. The filter still walked every row and the sort still compared prices. Traders noticed the difference within a day.

---

## 6. Model Hidden Classes in Code

This demo models what the engine does. Each object carries a shape that grows as fields are added. A read site remembers the shapes it has seen. It builds forty rows the way the three sources did and then rebuilds them through makeRow.

The code needs Node.js 18 or newer and uses no packages.

```js
let nextId = 0;

class Shape {
  constructor(keys) {
    this.id = nextId++;
    this.keys = keys;
    this.next = new Map();
  }
  with(key) {
    if (!this.next.has(key)) this.next.set(key, new Shape([...this.keys, key]));
    return this.next.get(key);
  }
}

const EMPTY = new Shape([]);
const DICTIONARY = { id: "dict", keys: ["slow dictionary after delete"] };

function makeObject(pairs) {
  const obj = { shape: EMPTY, values: {} };
  for (const [key, value] of pairs) {
    obj.shape = obj.shape.with(key);
    obj.values[key] = value;
  }
  return obj;
}

function deleteKey(obj, key) {
  delete obj.values[key];
  obj.shape = DICTIONARY;
}

class ReadSite {
  constructor(label) {
    this.label = label;
    this.shapes = new Map();
  }
  read(obj, key) {
    this.shapes.set(obj.shape.id, obj.shape);
    return obj.values[key];
  }
  state() {
    const n = this.shapes.size;
    if (n === 1) return "monomorphic";
    return n <= 4 ? "polymorphic" : "megamorphic";
  }
}

const MANDIS = ["Lasalgaon", "Pimpalgaon", "Yeola", "Chandwad", "Nashik"];
const price = (i) => 1500 + ((i * 37) % 600);
const arrivals = (i) => 80 + ((i * 53) % 400);

function rowsAsTheyArrive() {
  const rows = [];
  for (let i = 0; i < 40; i++) {
    const mandi = MANDIS[i % MANDIS.length];
    if (i % 4 === 0) {
      rows.push({ from: "live API", row: makeObject([["mandi", mandi], ["variety", "red"], ["price", price(i)], ["arrivals", arrivals(i)]]) });
    } else if (i % 4 === 1) {
      const row = makeObject([["mandi", mandi], ["variety", "red"], ["price", price(i)], ["arrivals", arrivals(i)]]);
      row.shape = row.shape.with("grade");
      row.values.grade = "export";
      rows.push({ from: "live API with grade", row });
    } else if (i % 4 === 2) {
      const row = makeObject([["arrivals", arrivals(i)], ["mandi", mandi], ["price", price(i)], ["variety", "red"]]);
      if (i % 8 === 2) {
        row.shape = row.shape.with("stale");
        row.values.stale = true;
      }
      rows.push({ from: i % 8 === 2 ? "phone cache marked stale" : "phone cache", row });
    } else {
      const row = makeObject([["mandi", mandi], ["arrivals", arrivals(i)], ["price", price(i)], ["variety", "red"], ["tempId", i]]);
      deleteKey(row, "tempId");
      rows.push({ from: "agent CSV upload", row });
    }
  }
  return rows;
}

function makeRow(src) {
  return makeObject([
    ["mandi", src.values.mandi],
    ["variety", src.values.variety],
    ["grade", src.values.grade ?? null],
    ["price", src.values.price],
    ["arrivals", src.values.arrivals],
    ["stale", src.values.stale ?? false],
  ]);
}

function filterCheap(rows, site) {
  return rows.filter((r) => site.read(r, "price") < 1800);
}

function report(title, rows, site) {
  console.log(title);
  const groups = new Map();
  for (const { from, row } of rows) {
    const g = groups.get(row.shape.id) ?? { keys: row.shape.keys, from: new Set(), count: 0 };
    g.from.add(from);
    g.count++;
    groups.set(row.shape.id, g);
  }
  for (const g of groups.values()) {
    console.log(`   ${g.keys.join(" ").padEnd(42)}${String(g.count).padStart(3)} rows   ${[...g.from].join(" and ")}`);
  }
  const cheap = filterCheap(rows.map((x) => x.row), site);
  console.log(`   ${site.label} saw ${site.shapes.size} shape${site.shapes.size === 1 ? "" : "s"} so it is ${site.state()}`);
  console.log(`   rows under 1800 rupees a quintal: ${cheap.length}\n`);
}

const raw = rowsAsTheyArrive();
report("Before: each source builds rows its own way", raw, new ReadSite("row.price in the filter"));

const clean = raw.map(({ row }) => ({ from: "makeRow", row: makeRow(row) }));
report("After: every row goes through makeRow", clean, new ReadSite("row.price in the filter"));
```

Save the file as shapes.mjs and run `node shapes.mjs` in a terminal.

```plaintext
Before: each source builds rows its own way
   mandi variety price arrivals               10 rows   live API
   mandi variety price arrivals grade         10 rows   live API with grade
   arrivals mandi price variety stale          5 rows   phone cache marked stale
   slow dictionary after delete               10 rows   agent CSV upload
   arrivals mandi price variety                5 rows   phone cache
   row.price in the filter saw 5 shapes so it is megamorphic
   rows under 1800 rupees a quintal: 24

After: every row goes through makeRow
   mandi variety grade price arrivals stale   40 rows   makeRow
   row.price in the filter saw 1 shape so it is monomorphic
   rows under 1800 rupees a quintal: 24
```

Here is what each part of the code does.

1. **Shape.** Stands for one hidden class in the model. Its `with` method returns the next shape for one more field and reuses it if it already exists.
2. **makeObject.** Builds an object one field at a time the way an engine sees it.
3. **deleteKey.** Removes a field and drops the object into a slow dictionary shape.
4. **ReadSite.** One property read in your code. It reports its state from the number of shapes it has seen.
5. **makeRow.** The fix from the story.

Before the fix the read of price sees five shapes and turns megamorphic. After it there is one shape and the read is monomorphic. Both versions find the same 24 cheap rows. This is a model and not V8 itself. Its thresholds match the ones V8 uses.

You can also ask V8 directly. Node has a flag that turns on internal helpers meant for engine tests. Use them only to learn and never in real code.

```js
const api = { mandi: "Lasalgaon", price: 1800 };
const csv = { price: 1750, mandi: "Pimpalgaon" };
const same = { mandi: "Yeola", price: 1700 };
const temp = { mandi: "Chandwad", price: 1650, tempId: 7 };
delete temp.tempId;
console.log("api and csv share a hidden class:", %HaveSameMap(api, csv));
console.log("api and same share a hidden class:", %HaveSameMap(api, same));
console.log("temp still has fast properties:", %HasFastProperties(temp));
```

Save it as check_shapes.js and run `node --allow-natives-syntax check_shapes.js` to see the real answers.

```plaintext
api and csv share a hidden class: false
api and same share a hidden class: true
temp still has fast properties: false
```

---

## 7. Common Mistakes

These habits quietly push hot code off the fast path.

- Building objects of one kind in many places with fields in different orders.
- Adding optional fields only when they have a value.
- Using `delete` on objects that hot code reads again and again.
- Storing a number in a field for some rows and a string for others.
- Filling arrays with holes or mixing numbers and strings in one array.
- Tuning code for the engine before a profile shows that it is actually hot.

---

## 8. Interview Questions

These questions check whether you can explain what the engine does with your code.

| Question | Short Answer |
|---|---|
| What is JIT compilation? | Compiling hot code into machine code while it runs. The compiler uses feedback about the types the code has seen. |
| Which tiers does V8 use? | Ignition interprets bytecode. Sparkplug compiles quickly without optimizing. Maglev and TurboFan produce optimized code. |
| What is a hidden class? | An internal record of an object's fields and where each one sits. Objects built the same way share one. |
| Why does the order of fields matter? | The same fields added in a different order produce a different hidden class. |
| What is an inline cache? | A small cache at each property read that remembers the shapes seen there and where the field sits. |
| Monomorphic or megamorphic? | Monomorphic has seen one shape and is fastest. Megamorphic has seen more than four in V8 and uses a slow general lookup. |
| What is deoptimization? | Dropping optimized code when a guess fails and going back to bytecode. |
| Why avoid delete on hot objects? | It usually moves the object to slow dictionary properties. |

---

## 9. Quick Revision

Here is the whole lesson in a few lines.

- Engines start in an interpreter and compile hot functions while the page runs.
- V8 tiers are Ignition and Sparkplug and Maglev and TurboFan.
- Optimized code rests on guesses and a failed guess means deoptimization.
- Same fields in the same order means the same hidden class for every object.
- Inline caches are fastest when a read sees one shape.
- Build rows in one place and never delete fields from hot objects.

The next lesson **Event Loop, Microtasks and requestAnimationFrame** shows when the engine gets to run your code and how that work shares the main thread with rendering.
