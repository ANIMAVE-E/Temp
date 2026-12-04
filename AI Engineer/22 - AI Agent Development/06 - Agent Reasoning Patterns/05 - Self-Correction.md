# Self-Correction

*AI Engineer › AI Agent Development › Agent Reasoning Patterns* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-self-correction

Agents make mistakes all the time. A query names a column that does not exist. A tool call sends a date in the wrong format. A total comes out far too large. What separates a useful agent from a frustrating one is what happens next. Self-Correction is the pattern where the agent reads a real signal that something went wrong and uses it to fix its own attempt.

![The agent makes an attempt and runs it in the real system. If there is an error or a failed check it feeds the exact message back and makes a new attempt. If not it gives the answer. When the attempt limit is hit it hands over to a person](../images/aad-self-correction/overview.png)

*Try and run and read the signal. Fix and try again until it passes or the limit is reached.*

This lesson explains how self-correction differs from reflection and which signals are worth feeding back. You will see why silent failures are the hardest case and how simple sanity checks catch them. You will also build an agent that writes SQL against a real SQLite database and fixes two different mistakes.

---

## 1. Understanding Self-Correction

Self-correction depends on one idea. The judgement that something is wrong comes from outside the model.

- **Attempt:** One try at the task. It could be a SQL query or a tool call or a piece of code.
- **Signal:** Any message from the real world that says the attempt failed. It could be an error or a failed check or a complaint.
- **Hard error:** A failure the system reports by itself. The database refuses the query or the API returns an error code.
- **Sanity check:** A test you write that catches answers that ran fine but cannot be right.
- **Correction:** The next attempt made with the signal in front of the model.
- **Attempt limit:** The most tries allowed before the agent stops and asks a person.

> 💡 **Think of It Like This**
> 
> Think of a tailor in Solapur stitching a blouse. The first stitch is done from the measurements. At the trial the customer says it feels tight at the shoulders.
> 
> The tailor does not guess what else might be wrong. They open the shoulder seam by exactly the amount needed and leave the rest alone. A second trial confirms the fit.
> 
> **The first stitch is the attempt. The tightness the customer feels is the signal. Opening that one seam is the correction. A tailor who stitches without any trial is an agent with no signal at all.**

---

## 2. A Real Story: The Sales Figure That Was Too Big

Solapur is known across India for its terry towels and chaddars. Mills there sell to dealers in many states and owners want quick answers about sales.

### 2.1 The Setup

Ashwini Mane handles sales at a towel mill in Solapur. The mill built a reports agent that turns plain questions into SQL on its billing database. Before a dealer meeting Ashwini asks for total towel sales to Maharashtra dealers in September.

### 2.2 What Went Wrong

The first version ran one query and reported the result. When the query failed it simply said it could not answer. Worse were the queries that ran fine and gave a wrong number. One evening it reported more than seven lakh rupees for this exact question. Ashwini quoted the figure in the meeting. The real figure was less than half of that.

### 2.3 Feeding Back the Real Signal

The team added two things. Any database error now goes back to the model word for word. Every result that runs also passes through a sanity check. Towel sales to Maharashtra cannot be more than all invoices to Maharashtra in the same month.

![A self-correction run for the towel sales question. Attempt one fails with no such column d.state. Attempt two uses the right column and returns Rs 7,01,500 but fails the check because that is larger than all Maharashtra September invoices. Attempt three sums the item values and returns Rs 3,11,000 which passes](../images/aad-self-correction/sales-run.png)

*The first mistake was loud and the second was silent. The sanity check caught the silent one.*

> 💡 **Step by Step**
> 
> - The model writes a query that filters on a column called state.
> - SQLite refuses it with the error no such column d.state.
> - That exact error goes back to the model. It switches to dealer_state and adds a filter for towels.
> - This second query runs and returns Rs 7,01,500.
> - The sanity check finds that all September invoices to Maharashtra total only Rs 5,16,500. So the result cannot be right.
> - The check message goes back and says the join may count an invoice more than once.
> - Now the model sums quantity times rate for each towel line. The result is Rs 3,11,000 and the check passes.

---

## 3. Reflection Versus Self-Correction

The two patterns look alike because both revise an attempt. They differ in where the judgement comes from.

| Point | Reflection | Self-Correction |
|---|---|---|
| Who says it is wrong | The model reviewing its own draft | The real system or a check or a person |
| Typical signal | A checklist item the draft misses | An error message or a failed test |
| Strength | Catches missing items before anything runs | Catches what only shows up when the attempt runs |
| Weakness | Shares the model's blind spots | Needs the attempt to be safe to run |
| Good fit | Letters and replies and documents | Queries and code and tool calls |

Asking a model to correct itself with no new signal often makes things worse. Ask a model whether it is sure about a right answer and it may change it to a wrong one. The model has no new facts so it is only guessing again.

> **Golden Rule**
> 
> Only correct an attempt when there is a real signal. A model asked to try again with nothing new is just guessing again.

---

## 4. Signals Worth Feeding Back

Signals come in three kinds. The best agents use all of them.

![Three kinds of signals lead to the next attempt. Hard errors such as a SQL error or a failed API call. Failed checks such as bounds and totals and tests. Outside feedback where a user or reviewer says the answer is wrong](../images/aad-self-correction/signals.png)

*Errors and checks and people all tell the agent what to fix.*

- **Send the exact message:** An error that names the missing column tells the model exactly what to fix. Something went wrong tells it nothing.
- **Say what was expected:** A check message should name the expected limit and the actual value. Larger than 5,16,500 is clear.
- **Keep earlier attempts visible:** The model should see what it already tried so it does not repeat a failed idea.
- **Add a hint when you know the cause:** The join may count an invoice more than once points straight at the bug.
- **Never send secrets:** Strip passwords and internal hostnames from error text before it reaches the model.
- **Make attempts safe to run:** Give a SQL agent a read only database user or connection. In SQLite that is `sqlite3.connect("file:billing.db?mode=ro", uri=True)`. A wrong attempt can then fail loudly without changing any data.

---

## 5. Catching Silent Failures

A loud error is easy because the system announces it. The dangerous case is an attempt that runs fine and returns a wrong answer. Only checks you design will catch it.

| Check | What It Catches | Towel Mill Example |
|---|---|---|
| Upper and lower bounds | Totals that are impossibly large or below zero | Towel sales cannot exceed all invoices |
| Cross totals | Two ways of computing the same thing that disagree | Item lines must add up to the invoice amount |
| Row counts | Joins that duplicate or drop rows | One row per invoice before summing |
| Known answers | Logic that is wrong in general | Last month's figure from the audited report |
| Empty results | Filters that match nothing | A month with no sales at all is suspicious |

Checks do not need to be clever. The bound that caught Ashwini's wrong figure is a single query. It still stopped a number that was more than twice the truth.

> **Golden Rule**
> 
> Every answer built from a query or a calculation needs at least one sanity check. A query that runs is not a query that is right.

---

## 6. Build Self-Correction in Python

This example uses Python's built in SQLite with a small billing database. A scripted model writes three queries in turn. The database errors and the sanity check are real.

### 6.1 The Full Code

```python
import sqlite3

db = sqlite3.connect(":memory:")
db.executescript("""
CREATE TABLE dealers (id INTEGER, name TEXT, dealer_state TEXT);
CREATE TABLE invoices (id INTEGER, dealer_id INTEGER, inv_date TEXT, amount INTEGER);
CREATE TABLE invoice_items (invoice_id INTEGER, product TEXT, qty INTEGER, rate INTEGER);
INSERT INTO dealers VALUES (1, 'Pune Linen House', 'Maharashtra'), (2, 'Nashik Home Store', 'Maharashtra'), (3, 'Kalaburagi Textiles', 'Karnataka');
INSERT INTO invoices VALUES (101, 1, '2026-09-04', 169500), (102, 2, '2026-09-11', 185000), (103, 3, '2026-09-15', 90000), (104, 1, '2026-09-22', 162000), (105, 2, '2026-08-28', 70000);
INSERT INTO invoice_items VALUES
  (101, 'Towel', 400, 180), (101, 'Bedsheet', 150, 650),
  (102, 'Towel', 600, 175), (102, 'Towel', 250, 320),
  (103, 'Towel', 500, 180),
  (104, 'Towel', 300, 180), (104, 'Chaddar', 200, 540),
  (105, 'Towel', 400, 175);
""")

QUESTION = "Total towel sales to Maharashtra dealers in September 2026"

ATTEMPTS = [
    """SELECT SUM(i.amount) FROM invoices i JOIN dealers d ON d.id = i.dealer_id
WHERE d.state = 'Maharashtra' AND i.inv_date LIKE '2026-09%'""",
    """SELECT SUM(i.amount) FROM invoices i JOIN dealers d ON d.id = i.dealer_id
JOIN invoice_items t ON t.invoice_id = i.id
WHERE d.dealer_state = 'Maharashtra' AND t.product = 'Towel' AND i.inv_date LIKE '2026-09%'""",
    """SELECT SUM(t.qty * t.rate) FROM invoice_items t JOIN invoices i ON i.id = t.invoice_id
JOIN dealers d ON d.id = i.dealer_id
WHERE d.dealer_state = 'Maharashtra' AND t.product = 'Towel' AND i.inv_date LIKE '2026-09%'""",
]


def fake_model(question, feedback):
    return ATTEMPTS[len(feedback)]


def upper_bound():
    sql = """SELECT SUM(i.amount) FROM invoices i JOIN dealers d ON d.id = i.dealer_id
WHERE d.dealer_state = 'Maharashtra' AND i.inv_date LIKE '2026-09%'"""
    return db.execute(sql).fetchone()[0]


def sanity_check(value):
    if value is None:
        return "The query returned nothing. Check the filters."
    limit = upper_bound()
    if value > limit:
        return f"Result {value} is larger than all September invoices to Maharashtra dealers ({limit}). The join may count an invoice more than once."
    return None


def answer_with_self_correction(question, max_attempts=3):
    feedback = []
    for n in range(1, max_attempts + 1):
        sql = fake_model(question, feedback)
        print(f"Attempt {n}")
        try:
            value = db.execute(sql).fetchone()[0]
        except sqlite3.Error as err:
            message = f"SQL error: {err}"
            print(f"  {message}")
            feedback.append(message)
            continue
        print(f"  Query ran. Result {value}")
        problem = sanity_check(value)
        if problem:
            print(f"  Check failed: {problem}")
            feedback.append(problem)
            continue
        print("  Check passed")
        return value
    return None


print(f"Question: {QUESTION}\n")
result = answer_with_self_correction(QUESTION)
if result is None:
    print("\nNo trusted answer. Sent to the accounts team")
else:
    print(f"\nAnswer for Ashwini: Rs {result}")
```

### 6.2 What You Will See

Save the file as `towel_sales.py` and run `python towel_sales.py`.

```text
Question: Total towel sales to Maharashtra dealers in September 2026

Attempt 1
  SQL error: no such column: d.state
Attempt 2
  Query ran. Result 701500
  Check failed: Result 701500 is larger than all September invoices to Maharashtra dealers (516500). The join may count an invoice more than once.
Attempt 3
  Query ran. Result 311000
  Check passed

Answer for Ashwini: Rs 311000
```

### 6.3 How the Code Works

1. **The database.** Three tables for dealers and invoices and invoice lines. Two invoices mix towels with other goods.
2. **fake_model.** Returns the next scripted query based on how many feedback messages it has received.
3. **upper_bound.** Totals every September invoice to Maharashtra dealers. Towel sales can never be larger.
4. **sanity_check.** Flags an empty result or one above the bound with a message that explains the likely cause.
5. **answer_with_self_correction.** Runs each attempt. Database errors and failed checks both become feedback for the next attempt. It gives up after three tries.

### 6.4 Try These Changes Yourself

1. Remove the sanity check and see the agent report Rs 701500 as the answer.
2. Set `max_attempts` to 2 and watch the question go to the accounts team.
3. Add a cross total check that compares the item lines with each invoice amount.

---

## 7. Common Mistakes

Most self-correction failures come from weak signals or from no signal at all.

### 7.1 Mistakes Teams Make

- Replacing the real error with a vague message before sending it to the model.
- Treating a query that ran as a query that is correct.
- Asking the model to try again with no new information.
- Retrying forever when the same error keeps coming back.
- Running attempts that change data without a safe way to undo them.
- Hiding the earlier attempts so the model repeats the same mistake.

> **Golden Rule**
> 
> Self-correct only on attempts that are safe to repeat. Anything that changes data needs a dry run or an approval first.

---

## 8. Interview Questions

These questions check whether you understand where the correction signal comes from.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is self-correction in an agent? | Fixing an attempt using a real signal such as an error or a failed check. |
| How is it different from reflection? | Reflection judges its own draft. Self-correction uses feedback from outside the model. |
| Why can retrying without a signal hurt? | The model has no new facts and may change a right answer to a wrong one. |
| What is a silent failure? | An attempt that runs without error and still gives a wrong answer. |
| How do you catch silent failures? | Sanity checks such as bounds and cross totals and known answers. |
| What should go back to the model? | The exact error or check message and what was expected along with earlier attempts. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Self-correction fixes attempts using signals from outside the model.
- Feed back the exact error text and the expected value.
- A query or call that runs can still be wrong so add sanity checks.
- Never retry with nothing new and always keep an attempt limit.
- Only self-correct actions that are safe to repeat.

### 9.2 What Comes Next

Some outputs have no error message to read. The next lesson **Generator and Critic Pattern** adds a separate reviewer that judges the work in place of the writer.

