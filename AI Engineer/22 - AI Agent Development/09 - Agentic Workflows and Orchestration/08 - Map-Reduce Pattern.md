# Map-Reduce Pattern

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-map-reduce-pattern

Some jobs repeat one small task over hundreds of items. Read 640 survey forms. Summarise 300 customer reviews. Check 1,000 invoices for one field. Pasting everything into one long prompt looks easy but it gives rough answers that change from run to run. The **map reduce pattern** splits the work in two. First a map step handles each item by itself. A reduce step then combines all the results into one answer.

![A map reduce workflow. 640 survey forms each go to their own extract step from form 1 to form 640. All results go to a reduce step that counts and groups in code. The reduce step produces a report with counts and household IDs](../images/aad-map-reduce-pattern/overview.png)

*Each form is read by itself. Counting happens in code and keeps the IDs behind every number.*

This lesson shows why one long prompt is poor at counting and how to design both steps. You will see when the reduce step needs code and when it needs an LLM. A Python example then maps 640 survey forms and reduces them to a report where every number can be traced.

---

## 1. Understanding Map and Reduce

These words describe the parts of the pattern.

- **Item:** One unit of input such as a form or a review or an invoice.
- **Map step:** The same small task run on each item on its own. It returns a structured result per item.
- **Reduce step:** The step that combines all map results into one answer.
- **Structured map output:** JSON with fixed fields so the reduce step can count and group without reading text.
- **Tree reduce:** Combining results in groups and then combining the group results. It is used when the results are text.
- **Trace back:** Keeping item IDs next to every number so anyone can check where it came from.

> 💡 **Think of It Like This**
> 
> Think of the counting day after an election in Sambalpur. Nobody counts every vote in the district at one table. Each counting table takes its own machines and writes its total on a sheet.
> 
> The returning officer adds the sheets from all the tables. When a candidate questions a number the officer can go back to the sheet for that table and check it.
> 
> **Each counting table is the map step. Adding the sheets is the reduce step. Keeping every sheet is the trace back that lets anyone check a number.**

---

## 2. A Real Story: The Survey That Said 150

Sambalpur is known across India for its handwoven ikat sarees. Thousands of weaver families work on looms at home in the villages around the town.

### 2.1 The Setup

A weavers cooperative near Sambalpur wanted to apply to the state handloom department for new looms and better lighting. Its secretary Pradeep Meher had volunteers visit 640 member households. Each visit produced a short form about the loom and yarn supply and health problems. The forms were typed into a spreadsheet.

### 2.2 What Went Wrong

A volunteer pasted all 640 forms into one long prompt and asked how many households wanted new looms and what the main problems were. The model answered about 150 households and listed yarn delays and back pain. Asked again the next day it said about 180. Pradeep could not show the department which forms the number came from.

A field officer who had visited many homes said the numbers felt wrong. Many weavers had complained about eye strain from working under one weak bulb. The model had not mentioned it at all. Most of those forms sat in the middle of the long prompt.

![Comparison of two methods. One long prompt said about 150 households wanted new looms and left out eye strain and gave a different count when asked again with no link to forms. Map and reduce found 265 households asking for a new loom and eye strain in 234 forms with the same counts every time and every number linked to household IDs](../images/aad-map-reduce-pattern/prompt-vs-mapreduce.png)

*The forms did not change. Reading them one at a time and counting in code gave numbers the department could check.*

### 2.3 Reading One Form at a Time

Sushree Panda from a Bhubaneswar nonprofit rebuilt the job as map and reduce.

> 💡 **Step by Step**
> 
> - The map prompt reads one form and returns JSON. Loom age and new loom asked or not and yarn delay in days and a list of problems.
> - Problems are chosen from a fixed list so the same problem is always written the same way.
> - Forms are mapped eight at a time in parallel. A reply that is not valid JSON is asked again once.
> - Any form that still fails is listed by its ID for a volunteer to type in by hand.
> - Code counts and groups the JSON results. No model is involved in the counting.
> - An LLM writes the cover letter at the end using only the counted numbers.

---

## 3. Why One Long Prompt Fails at Counting

A long prompt asks the model to read everything and count at once. Models are weak at exactly that job.

| Need | One Long Prompt | Map and Reduce |
|---|---|---|
| Exact counts | Rough guesses that change between runs | Exact counts from code |
| Items in the middle | Often given less attention | Every item gets its own call |
| Input larger than the context | Fails or gets cut | No limit on the number of items |
| Checking a number | Not possible | Item IDs kept next to every count |
| Fixing one bad item | Run everything again | Run that one item again |

Map reduce uses more model calls. In the Python example later in this lesson the 640 forms take 646 small calls instead of one large one. The instructions are repeated in every call so the total tokens go up. A small cheap model is usually enough for each call so the bill often stays lower than one huge prompt on a strong model. The results can also be checked.

> **Golden Rule**
> 
> Never ask a model to count across many items. Ask it to read one item and let code do the counting.

---

## 4. Designing the Map Step

The map step runs hundreds of times. Small flaws in it become large flaws in the result.

- **One prompt for all items:** Every item gets the same instructions so results can be compared.
- **Fixed fields:** Return JSON with named fields. Use a fixed list for things like problems.
- **Validation:** Check every result. A reply that is not valid JSON is asked again once.
- **Failures listed:** Items that still fail are named by ID and never silently dropped.
- **A cap on parallel calls:** Run a fixed number at a time to stay under rate limits.
- **A small model:** Pulling fields from one short form rarely needs the strongest model.

---

## 5. Designing the Reduce Step

When map results are structured the reduce step is plain code. Counts and sums and groups and averages come out exact.

Sometimes the map results are text such as a short note on each review. Text cannot be added up so an LLM has to combine it. When there are too many notes for one prompt use a tree reduce.

![A tree reduce. 640 short notes from the map step are split into groups of 20. Each group gets a summary such as notes 1 to 20 and notes 21 to 40 and notes 621 to 640. All group summaries feed one final summary that keeps the group IDs](../images/aad-map-reduce-pattern/tree-reduce.png)

*Text is combined in groups and then the groups are combined. Keeping group IDs lets a reader trace any point back.*

Tree reduce has a cost. Each level of summary drops some detail. A problem mentioned in only a few notes can vanish by the top. Two habits help.

- **Count first:** Pull countable fields in the map step even when notes are also needed. Counts survive every level.
- **Keep IDs:** Each group summary lists the item IDs behind each point so the final report can cite them.

---

## 6. Map and Reduce the Survey in Python

This example builds 640 survey forms with a fixed random seed so the output is the same every time. It maps each form with a scripted stand in model. A few forms get a bad reply on the first attempt. Code then reduces the results into a report.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import json
import random
import re
from collections import Counter
from concurrent.futures import ThreadPoolExecutor

ISSUES = ["yarn delay", "eye strain from poor light", "back pain", "low price from traders", "loom repairs"]
WEIGHTS = [60, 30, 22, 18, 14]
ATTEMPTS = Counter()


def make_forms(n, seed=11):
    rng = random.Random(seed)
    forms = {}
    for i in range(1, n + 1):
        age = rng.randint(2, 30)
        wants = age > 15 and rng.random() < 0.85
        delay = rng.choice([0, 0, 3, 7, 10, 14, 21])
        issues = sorted(set(rng.choices(ISSUES, WEIGHTS, k=rng.randint(1, 3))))
        if delay:
            issues = sorted(set(issues) | {"yarn delay"})
        forms[i] = (f"Household {i}. Loom is {age} years old. {'Wants a new loom' if wants else 'Loom is fine'}. "
                    f"Yarn came {delay} days late. Problems: {', '.join(issues)}.")
    return forms


def llm_extract(form_id, text):
    ATTEMPTS[form_id] += 1
    if form_id % 97 == 0 and (ATTEMPTS[form_id] == 1 or form_id == 582):
        return "Sure. Here is what I found in the form"
    return json.dumps({
        "loom_age": int(re.search(r"(\d+) years", text).group(1)),
        "wants_new_loom": "Wants a new loom" in text,
        "yarn_delay_days": int(re.search(r"(\d+) days late", text).group(1)),
        "issues": re.search(r"Problems: (.+)\.$", text).group(1).split(", "),
    })


def map_one(item):
    form_id, text = item
    for _ in range(2):
        try:
            return form_id, json.loads(llm_extract(form_id, text))
        except json.JSONDecodeError:
            continue
    return form_id, None


def reduce_all(mapped):
    good = {fid: r for fid, r in mapped.items() if r}
    issue_forms = {}
    for fid, r in good.items():
        for issue in r["issues"]:
            issue_forms.setdefault(issue, []).append(fid)
    delays = [r["yarn_delay_days"] for r in good.values() if r["yarn_delay_days"]]
    return {
        "forms used": len(good),
        "looms older than 15 years": sum(r["loom_age"] > 15 for r in good.values()),
        "asked for a new loom": sum(r["wants_new_loom"] for r in good.values()),
        "average yarn delay when late": f"{sum(delays) / len(delays):.1f} days",
        "issues": sorted(issue_forms.items(), key=lambda x: -len(x[1])),
    }


forms = make_forms(640)
with ThreadPoolExecutor(max_workers=8) as pool:
    mapped = dict(pool.map(map_one, forms.items()))

bad_first = sum(1 for fid in forms if fid % 97 == 0)
failed = [fid for fid, r in mapped.items() if r is None]
print("Map step")
print(f"  forms {len(forms)}   model calls {sum(ATTEMPTS.values())}   bad JSON on first try {bad_first}")
print(f"  fixed on retry {bad_first - len(failed)}   sent to a person {failed}")
print()
summary = reduce_all(mapped)
print("Reduce step in code")
for key in ["forms used", "looms older than 15 years", "asked for a new loom", "average yarn delay when late"]:
    print(f"  {key:<30} {summary[key]}")
print("  problems by number of households")
for issue, ids in summary["issues"]:
    print(f"    {issue:<27} {len(ids):>3}   for example households {ids[0]} and {ids[1]}")
```

### 6.2 What You Will See

Save the file as `survey_map_reduce.py` and run `python survey_map_reduce.py`.

```text
Map step
  forms 640   model calls 646   bad JSON on first try 6
  fixed on retry 5   sent to a person [582]

Reduce step in code
  forms used                     639
  looms older than 15 years      317
  asked for a new loom           265
  average yarn delay when late   11.3 days
  problems by number of households
    yarn delay                  571   for example households 1 and 2
    eye strain from poor light  234   for example households 1 and 2
    back pain                   166   for example households 3 and 4
    loom repairs                138   for example households 13 and 14
    low price from traders      131   for example households 1 and 3
```

### 6.3 How the Code Works

1. **make_forms.** Creates 640 forms from a seeded random generator so every run sees the same data.
2. **llm_extract.** The stand in model. It returns JSON for each form but gives a chatty sentence for a few forms at the first attempt.
3. **map_one.** Tries each form at most twice. A form that fails both times comes back as None.
4. **ThreadPoolExecutor.** Maps eight forms at a time.
5. **reduce_all.** Counts and groups in plain code. It keeps the household IDs for every problem.

Look at the map line. Six replies were bad on the first try and five were fixed on retry. Household 582 was named for a person to check instead of being dropped.

### 6.4 Try These Changes Yourself

1. Change the seed in `make_forms` and check that the counts change but stay exact.
2. Add a field for children in the household and count homes where children help at the loom.
3. Remove the retry in `map_one` and see how many forms are lost.

---

## 7. Common Mistakes

Map reduce is simple to describe. These are the places it goes wrong.

### 7.1 Mistakes Teams Make

- Asking the model to count or add across many items in one prompt.
- Letting the map step return free text that the reduce step must read again.
- Dropping failed items quietly so the totals look complete when they are not.
- Writing the same problem in many different ways because there is no fixed list.
- Losing item IDs so no number in the report can be checked.
- Using a tree reduce for numbers that code could have added exactly.

> **Golden Rule**
> 
> Every number in a map reduce report must point back to the item IDs behind it. A number nobody can trace is a guess.

---

## 8. Interview Questions

These questions check whether you can apply map reduce to LLM work.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What does the map step do? | Handles each item on its own and returns a structured result. |
| What does the reduce step do? | Merges every map result into the final output. Usually with code. |
| Why not one long prompt? | Counts are rough and change between runs. Middle items get less attention. |
| When does the reduce step need an LLM? | When the map results are text that cannot be counted. |
| What is a tree reduce? | Summarising in groups and then summarising the group summaries. |
| How do you handle a failed item? | Retry once and then list it by ID for a person. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Map runs one small task per item and reduce combines the results.
- Return structured fields from the map step so code can count them.
- Never ask a model to count across many items.
- Retry failed items once and list any that still fail.
- Keep item IDs next to every number in the final report.

### 9.2 What Comes Next

Some outputs get better when they are reviewed and improved. The next lesson **Reflection Workflow** shows how to build a review loop with a clear limit.

