# Handling Intermediate Results

*AI Engineer › AI Agent Development › Building AI Agents from Scratch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-handling-intermediate-results

Every tool step produces a result. Some results are tiny such as a delivery time. Others are huge such as a full month of invoices or a long web page. These results sit between steps so they are called intermediate results. How you handle them decides whether the agent stays fast and accurate or drowns in data.

![A tool returns 2140 rows to a result handler. The handler saves every row in a result store under the handle R1 and puts a short summary in the context. The model reads the summary and queries R1 for the mismatches it needs](../images/aad-handling-intermediate-results/overview.png)

*Big results stay in a store. The model gets a summary and a handle to ask for more.*

In this lesson you will build a result handler that keeps every row safe while sending the model only what it needs right now.

---

## 1. Understanding Intermediate Results

An intermediate result is anything a step returns that a later step may need.

### 1.1 Why Big Results Cause Trouble

Everything in the context is sent and processed again on every model call. A huge result makes every later call slow and costly. Prompt caching can cut the cost of repeated text but the model still has to read it all. Important lines get buried in the middle of the text and research on long contexts shows models miss facts placed there more often. Models are also poor at adding up long columns of numbers.

### 1.2 The Main Idea

Keep the full result in your own code and give the model a short view of it. If the model needs more it asks for a specific slice. Code does the counting and adding.

> 💡 **Think of It Like This**
> 
> Think of a busy chartered accountant's office in Vadodara. An article assistant has checked a client's full purchase register for the month. She does not drop the whole thick register on the partner's desk.
> 
> She gives him one page. It says how many invoices there are and the totals and that six of them do not match the GST portal. The register stays in the cabinet with a file number. If the partner wants to see the six entries she brings just those pages.
> 
> **The register is the full tool result. The one page summary is what goes into the context. The file number is the handle. Bringing the six pages is a query on the stored result.**

---

## 2. A Real Story: The GST Check That Missed Mistakes

Accounting work is full of large tables. That makes it a hard test for any agent.

### 2.1 The Setup

Nidhi works at a CA firm in Vadodara. She builds an agent that compares a client's purchase invoices with the GST portal each month. Any invoice where the tax does not match must be flagged before the return is filed.

### 2.2 What Went Wrong

The invoice tool returned all 2,140 rows for October. That was about 100,000 tokens in a single tool result. Every later model call carried all of it. The agent was slow and expensive. Worse it reported only three of the six mismatched invoices and its total for the tax was wrong.

### 2.3 The Result Handler

Nidhi added a result handler. It stores the full rows under a handle such as R1. It works out the counts and totals in code and sends the model a summary of about 60 tokens. The model can call a query tool to fetch the exact rows it needs.

![Comparison of pasting all 2140 invoice rows into the prompt which was slow and missed mismatches against sending a short summary with a handle and querying the stored rows which found all six mismatches](../images/aad-handling-intermediate-results/results-compare.png)

*The model did not need every row. It needed the right numbers and a way to ask for more.*

> 💡 **Step by Step**
> 
> - The invoice tool returns 2,140 rows for October.
> - The handler saves them in the result store as R1.
> - Code adds up the totals and counts six invoices where the portal differs from the books.
> - The model receives a short summary with the counts and totals and the three largest gaps.
> - It calls `query_result` on R1 for mismatches and gets just six rows back.
> - It reports all six invoices and the exact net gap of ₹3,510.

---

## 3. Deciding What the Model Sees

Not every result needs special handling. A small check decides the path for each one.

![A new tool result is checked for size. A small result goes into the context as it is. A large result is stored with a handle and the model gets counts and totals and a few examples](../images/aad-handling-intermediate-results/size-check.png)

*Small results go in whole. Large ones are stored and summarised.*

Set a clear size limit such as a few thousand tokens. Anything below it is passed straight through. Anything above it goes to the store and the model gets a summary instead.

---

## 4. Techniques for Large Results

Mix these techniques to fit the kind of data your tools send back.

- **Shape the fields:** Drop fields the agent never uses such as internal codes. Often half the size goes away at once.
- **Summarise in code:** Counts and totals and averages are worked out exactly by code and sent as small numbers.
- **Show a few examples:** Include the three largest or most recent items so the model has something concrete.
- **Store with a handle:** Keep the full result under a short name like R1 so later steps can refer to it.
- **Offer a query tool:** Let the model ask for a filtered slice such as only mismatches.
- **Mark any cut:** If text is shortened say so clearly so the model never treats a partial result as the whole.

> **Golden Rule**
> 
> Let code do the arithmetic. Send the model totals and counts that code has already worked out instead of asking it to add up long lists.

The query tool is an ordinary tool that you describe to the model like any other. Here is one way to define it in the JSON schema format that tool calling APIs use. The handle and the filter are the only inputs so the model cannot ask for something the store does not support.

```json
{
  "name": "query_result",
  "description": "Fetch rows from a stored tool result. Use the handle given in the summary.",
  "input_schema": {
    "type": "object",
    "properties": {
      "handle": {"type": "string", "description": "Result handle such as R1"},
      "only": {"type": "string", "enum": ["mismatches", "all"]}
    },
    "required": ["handle", "only"]
  }
}
```

If the filter value `all` could return thousands of rows the tool itself should cap the reply. For example return the first 50 rows and say how many more there are. Otherwise the query tool brings back the same flood you were trying to avoid.

---

## 5. Build a Result Handler in Python

Here is Nidhi's result handler. A fake invoice tool returns 2,140 rows with six planted mismatches. The handler stores the rows and builds a summary and answers a query for the mismatched rows.

### 5.1 The Full Code

```python
import json
import random

SUPPLIERS = ["Narmada Textiles", "Alkapuri Traders", "Baroda Chemicals", "Sayaji Packaging", "Makarpura Steel"]


def fetch_invoices(month):
    rng = random.Random(7)
    rows = []
    for n in range(1, 2141):
        taxable = rng.randrange(5000, 90000, 100)
        gst = round(taxable * 0.18)
        rows.append({
            "invoice": f"INV-{n:05d}", "supplier": rng.choice(SUPPLIERS), "month": month,
            "taxable": taxable, "gst_in_books": gst, "gst_on_portal": gst,
            "hsn": rng.choice(["5208", "3824", "4819", "7308"]), "place_of_supply": "Gujarat",
        })
    for index, gap in [(118, 1800), (250, -540), (640, 2250), (977, 360), (1500, -1260), (2051, 900)]:
        rows[index]["gst_on_portal"] += gap
    return rows


class ResultStore:
    def __init__(self):
        self.items = {}

    def put(self, data):
        handle = f"R{len(self.items) + 1}"
        self.items[handle] = data
        return handle

    def query(self, handle, only):
        rows = self.items[handle]
        if only == "mismatches":
            rows = [r for r in rows if r["gst_in_books"] != r["gst_on_portal"]]
        return [{"invoice": r["invoice"], "supplier": r["supplier"], "gap": r["gst_on_portal"] - r["gst_in_books"]} for r in rows]


def tokens(value):
    return len(json.dumps(value)) // 4


def summarise(handle, rows):
    gaps = [r["gst_on_portal"] - r["gst_in_books"] for r in rows]
    mismatched = [(abs(g), r["invoice"]) for g, r in zip(gaps, rows) if g]
    return {
        "handle": handle,
        "invoices": len(rows),
        "taxable_total": sum(r["taxable"] for r in rows),
        "gst_in_books": sum(r["gst_in_books"] for r in rows),
        "gst_on_portal": sum(r["gst_on_portal"] for r in rows),
        "mismatches": len(mismatched),
        "largest_gaps": [inv for _, inv in sorted(mismatched, reverse=True)[:3]],
        "more": f"call query_result with {handle} to see rows",
    }


if __name__ == "__main__":
    store = ResultStore()
    rows = fetch_invoices("October")
    handle = store.put(rows)
    summary = summarise(handle, rows)

    print(f"Raw tool result: {len(rows)} rows and about {tokens(rows):,} tokens")
    print(f"Summary sent to the model: about {tokens(summary)} tokens")
    print(json.dumps(summary, indent=2))
    print()
    print(f"Model asks: query_result({handle}, mismatches)")
    detail = store.query(handle, "mismatches")
    for row in detail:
        sign = "+" if row["gap"] > 0 else "-"
        print(f"  {row['invoice']}  {row['supplier']:17} portal shows {sign}₹{abs(row['gap'])}")
    net = sum(row["gap"] for row in detail)
    print()
    print(f"Agent: {len(detail)} of {len(rows)} invoices differ from the GST portal. The net gap is ₹{net}.")
```

### 5.2 What You Will See

Save the file as `gst_results.py` and run `python gst_results.py`. The token counts are rough estimates of four characters per token.

```text
Raw tool result: 2140 rows and about 99,799 tokens
Summary sent to the model: about 59 tokens
{
  "handle": "R1",
  "invoices": 2140,
  "taxable_total": 100615800,
  "gst_in_books": 18110844,
  "gst_on_portal": 18114354,
  "mismatches": 6,
  "largest_gaps": [
    "INV-00641",
    "INV-00119",
    "INV-01501"
  ],
  "more": "call query_result with R1 to see rows"
}

Model asks: query_result(R1, mismatches)
  INV-00119  Narmada Textiles  portal shows +₹1800
  INV-00251  Baroda Chemicals  portal shows -₹540
  INV-00641  Alkapuri Traders  portal shows +₹2250
  INV-00978  Narmada Textiles  portal shows +₹360
  INV-01501  Makarpura Steel   portal shows -₹1260
  INV-02052  Sayaji Packaging  portal shows +₹900

Agent: 6 of 2140 invoices differ from the GST portal. The net gap is ₹3510.
```

### 5.3 How the Code Works

1. **fetch_invoices.** Builds a month of invoices with a fixed random seed and plants six gaps between the books and the portal.
2. **ResultStore.** Saves each big result under a handle such as R1. Its `query` method returns a small filtered view.
3. **summarise.** Works out counts and totals in code and lists the three largest gaps. It also tells the model how to ask for more.
4. **tokens.** A quick size estimate that shows the drop from about 100,000 tokens to about 60.
5. **The query.** Stands in for the model calling `query_result` and gets exactly the six rows that matter.

### 5.4 Try These Changes Yourself

1. Add a query option that returns all invoices for one supplier.
2. Plant a seventh mismatch and check that the summary and the query both pick it up.
3. Drop the `hsn` and `place_of_supply` fields before storing and see how much smaller the raw result gets.

---

## 6. Common Mistakes

Result handling mistakes are easy to miss in testing because test data is usually small.

### 6.1 Mistakes Teams Make

- Pasting every tool result into the context whatever its size.
- Asking the model to add up long lists of numbers.
- Cutting a result short without telling the model it was cut.
- Throwing away the full result after summarising so later steps cannot check details.
- Testing only with small sample data and meeting real sizes in production.

> **Golden Rule**
> 
> Test every tool with a realistic month of data and not just three sample rows. Size problems only appear at real scale.

---

## 7. Interview Questions

These questions check whether you can keep an agent accurate when data gets large.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an intermediate result? | Anything a step returns that a later step may need. |
| Why not put a huge result in the context? | It slows every later call and costs more and buries the important lines. |
| What is a result handle? | A short name such as R1 that points to the full result kept in code. |
| Who should add up totals? | Code. The model should receive totals that are already worked out. |
| What should happen when a result is cut short? | Say so clearly so the model knows it is seeing only part of it. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- Intermediate results pass between steps of the agent.
- Small results can go into the context as they are.
- Large results are stored under a handle and summarised.
- Code works out counts and totals.
- A query tool lets the model fetch exactly what it needs.
- Always mark a result that has been cut.

### 8.2 What Comes Next

Once results are under control the next question is when the agent should stop. In the next lesson **Defining Stop Conditions** you will list every reason a run can end and handle each one.

