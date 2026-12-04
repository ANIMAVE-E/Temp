# Data Analysis Agents

*AI Engineer › AI Agent Development › Specialized AI Agent Applications* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-data-analysis-agents

People often ask questions of their data in plain words. How much paddy did each centre buy last month. Which month was lowest. A **data analysis agent** answers such questions by writing and running code on the data. Models are good at writing that code but real data is messy. Units are mixed and values are missing and rows are repeated. An agent that sums a column without looking gives a confident wrong number. A careful agent first profiles the data to find such problems. It cleans them and then runs the analysis in a sandbox. It checks the results against simple sense rules and shows its method along with the finding.

![A question about data comes in. The agent profiles the data first. Units and gaps and duplicates are cleaned. It runs code and checks results. It gives a finding with the method shown](../images/aad-data-analysis-agents/overview.png)

*Look at the data before adding it up.*

This lesson covers the steps such an agent follows and the tools it needs. It also covers the checks that catch wrong numbers. A Python example then analyses paddy procurement data with mixed units and gaps.

---

## 1. Understanding Data Analysis Agents

These words describe agents that work with tables of data.

- **Data analysis agent:** An agent that answers questions by running code on data.
- **Data profile:** A summary of columns and types and gaps and odd values.
- **Data cleaning:** Fixing units and removing duplicates and handling gaps.
- **Sandbox:** A safe place to run generated code away from real systems.
- **Sanity check:** A simple test that a result makes sense.
- **Method note:** A short account of how the number was found.

> 💡 **Think of It Like This**
> 
> Think of a clerk at the district supply office in Bhawanipatna adding up paddy bought at each centre. Before adding she looks at every sheet.
> 
> One centre wrote kilograms instead of quintals. Another sent the same sheet twice. A third left one month blank. She fixes these first and writes a note on what she changed before giving the total.
> 
> **Looking at every sheet is the profile. Fixing them is cleaning. Her note is the method.**

---

## 2. A Real Story: A Thirty Six Times Jump

Bhawanipatna is the headquarters of Kalahandi district in Odisha. Kalahandi now grows large amounts of paddy and is sometimes called a rice bowl of the state.

### 2.1 The Setup

A paddy procurement society in Bhawanipatna asked an agent to summarise purchases at three centres each month. Secretary Dillip Naik wanted a monthly report without spreadsheets. Developer Lipsa Sahu gave the agent the data file and a code tool.

### 2.2 What Went Wrong

The agent summed the quantity column by month. Some centres had entered kilograms instead of quintals. One row was repeated and one was blank. The agent reported that November purchases were thirty six times October.

The report went to the district office before anyone noticed. A second corrected report had to follow with an apology.

![Kg and quintal rows were mixed. The agent summed the column. It reported a 36 times jump. Wrong numbers were sent to the district](../images/aad-data-analysis-agents/jump.png)

*Summing without looking.*

### 2.3 Profile Then Analyse

Lipsa changed the steps the agent followed.

> 💡 **Step by Step**
> 
> - The agent first listed columns and units and blank values.
> - It found repeated rows by month and centre and amount.
> - Kilograms were converted to quintals.
> - Repeats and blanks were removed and listed.
> - Totals were checked for missing centres.
> - The report showed the finding and every change made.

---

## 3. Tools the Agent Needs

Code alone is not enough. The agent needs ways to look and check and explain.

![The agent reads the schema and a sample and runs code in a sandbox and makes sanity checks and explains its method](../images/aad-data-analysis-agents/tools.png)

*Look then run then check then explain.*

| Tool | Use |
|---|---|
| Schema reader | Column names and types |
| Sample viewer | A few real rows to spot odd values |
| Code runner | Run analysis in a sandbox with limits |
| Checks | Ranges and counts and totals that must match |
| Chart or table writer | Show results clearly |

### 3.1 What a Sandbox Must Block

Code written by a model can be wrong and it can also be steered by text inside the data, such as a cell that says delete the file. The sandbox is what keeps a bad script harmless. Hosted code execution tools offered by model providers and a locked down container that you run yourself both work if they have these limits.

- **No network:** The script cannot send data out or download anything.
- **A copy of the data:** The script reads a copy and never the live database or the only file.
- **Time and memory caps:** A runaway loop is killed after a few seconds.
- **Fresh state per task:** Files from one user's analysis are never visible to the next user.

> **Golden Rule**
> 
> Profile the data before any analysis. Mixed units and repeated rows are found in seconds by looking and are very costly to find after a report goes out.

---

## 4. Sanity Checks

Simple checks catch most wrong numbers.

- **Ranges:** A month total ten times the usual is suspect.
- **Counts:** Every centre should report every month.
- **Totals match:** Parts should add up to the whole.
- **Units:** One unit per column after cleaning.
- **Compare with last report:** Big changes need a reason.

---

## 5. Showing the Method

A finding is only trusted when people can see how it was made.

| Show | Example |
|---|---|
| Cleaning steps | Converted 2 rows from kg and dropped 1 repeat |
| Gaps | November missing one centre |
| Code | The query or script that was run |
| Limits | Finding covers three centres only |

---

## 6. A Data Analysis Agent in Python

This example totals paddy purchases at three centres over three months. Two rows are in kilograms and one is blank and one is repeated. The naive analysis sums the column and claims a huge jump. The agent profiles the data and cleans it and totals it. It then checks that every centre reported each month.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The data is a small sample written into the file.

```python
import csv
import io
from collections import defaultdict

DATA = """id,month,centre,qty,unit
1,Oct,Dharamgarh,420,quintal
2,Oct,Junagarh,380,quintal
3,Oct,Kesinga,350,quintal
4,Nov,Dharamgarh,41000,kg
5,Nov,Junagarh,395,quintal
6,Nov,Kesinga,,quintal
7,Nov,Junagarh,395,quintal
8,Dec,Dharamgarh,430,quintal
9,Dec,Junagarh,37500,kg
10,Dec,Kesinga,360,quintal
"""


def load():
    return list(csv.DictReader(io.StringIO(DATA)))


def naive(rows):
    totals = defaultdict(float)
    for r in rows:
        totals[r["month"]] += float(r["qty"] or 0)
    return dict(totals)


def profile(rows):
    issues = []
    units = sorted({r["unit"] for r in rows})
    if len(units) > 1:
        issues.append(f"mixed units {units}")
    missing = [r["id"] for r in rows if not r["qty"]]
    if missing:
        issues.append(f"missing qty in rows {missing}")
    seen = {}
    dups = []
    for r in rows:
        key = (r["month"], r["centre"], r["qty"], r["unit"])
        if key in seen:
            dups.append(r["id"])
        seen[key] = r["id"]
    if dups:
        issues.append(f"duplicate rows {dups}")
    return issues, set(dups)


def clean(rows, dups):
    out = []
    for r in rows:
        if r["id"] in dups or not r["qty"]:
            continue
        q = float(r["qty"])
        if r["unit"] == "kg":
            q = q / 100
        out.append({**r, "qty": q, "unit": "quintal"})
    return out


def analyse(rows):
    totals = defaultdict(float)
    centres = defaultdict(set)
    for r in rows:
        totals[r["month"]] += r["qty"]
        centres[r["month"]].add(r["centre"])
    return totals, centres


def sanity(totals, centres, expected_centres=3):
    notes = []
    for month in totals:
        if len(centres[month]) < expected_centres:
            missing = expected_centres - len(centres[month])
            notes.append(f"{month} total covers only {len(centres[month])} centres so {missing} is missing")
    return notes


def main():
    rows = load()
    print("Naive analysis (sum the qty column)")
    n = naive(rows)
    for m, v in n.items():
        print(f"  {m}  {v:>9.0f}")
    print(f"  claim: November is {n['Nov'] / n['Oct']:.0f} times October")
    print()
    print("Analysis agent")
    issues, dups = profile(rows)
    print("  profile:")
    for i in issues:
        print("   ", i)
    cleaned = clean(rows, dups)
    totals, centres = analyse(cleaned)
    print("  totals in quintal:")
    for m in ("Oct", "Nov", "Dec"):
        print(f"    {m}  {totals[m]:>6.0f}  from {len(centres[m])} centres")
    print("  checks:")
    for note in sanity(totals, centres):
        print("   ", note)
    print(f"  finding: Dec is {totals['Dec'] / totals['Oct'] - 1:+.1%} on Oct with all three centres reporting")


main()
```

### 6.2 What You Will See

Save the file as data_agent.py and run `python data_agent.py`.

```text
Naive analysis (sum the qty column)
  Oct       1150
  Nov      41790
  Dec      38290
  claim: November is 36 times October

Analysis agent
  profile:
    mixed units ['kg', 'quintal']
    missing qty in rows ['6']
    duplicate rows ['7']
  totals in quintal:
    Oct    1150  from 3 centres
    Nov     805  from 2 centres
    Dec    1165  from 3 centres
  checks:
    Nov total covers only 2 centres so 1 is missing
  finding: Dec is +1.3% on Oct with all three centres reporting
```

### 6.3 How the Code Works

1. **naive.** Sums the quantity column by month with no checks.
2. **profile.** Finds mixed units and empty cells and repeated rows.
3. **clean.** Converts kilograms and drops repeats and blanks.
4. **analyse.** Totals by month and notes which centres reported.
5. **sanity.** Flags months where a centre is missing.

Look at the naive totals. November looks thirty six times October only because of kilogram rows. After cleaning the months are close to each other. The check shows November has only two centres so its lower total is a gap in data and not a fall in buying.

### 6.4 Try These Changes Yourself

1. Add a row in tonnes and convert it.
2. Flag any month total more than twice the median.
3. Print the cleaning steps as a method note.

### 6.5 The Same Checks in pandas

A real analysis agent usually writes pandas code and not plain loops, because models have seen a great deal of pandas. The block below is the kind of code a good agent should write for this question. It profiles first and cleans second and only then groups. It needs pandas installed with `pip install pandas`.

```python
import io

import pandas as pd

DATA = """id,month,centre,qty,unit
1,Oct,Dharamgarh,420,quintal
2,Oct,Junagarh,380,quintal
3,Oct,Kesinga,350,quintal
4,Nov,Dharamgarh,41000,kg
5,Nov,Junagarh,395,quintal
6,Nov,Kesinga,,quintal
7,Nov,Junagarh,395,quintal
8,Dec,Dharamgarh,430,quintal
9,Dec,Junagarh,37500,kg
10,Dec,Kesinga,360,quintal
"""

df = pd.read_csv(io.StringIO(DATA))
print(df.dtypes.to_string())
print("units:", df["unit"].value_counts().to_dict())
print("missing qty:", df.loc[df["qty"].isna(), "id"].tolist())
dup = df.duplicated(subset=["month", "centre", "qty", "unit"])
print("duplicates:", df.loc[dup, "id"].tolist())

clean = df[~dup].dropna(subset=["qty"]).copy()
clean.loc[clean["unit"] == "kg", "qty"] = clean["qty"] / 100
clean["unit"] = "quintal"
summary = clean.groupby("month", sort=False).agg(total=("qty", "sum"), centres=("centre", "nunique"))
print(summary)
```

Running it prints the following.

```text
id          int64
month         str
centre        str
qty       float64
unit          str
units: {'quintal': 8, 'kg': 2}
missing qty: [6]
duplicates: [7]
        total  centres
month                 
Oct    1150.0        3
Nov     805.0        2
Dec    1165.0        3
```

Notice that the qty column was read as float64 and not as whole numbers. That happens because one cell is blank and pandas stores a blank number as NaN, which is a float. A dtype that is not what you expected is often the first sign of dirty data, so a good agent prints dtypes before anything else. The totals match the plain Python version exactly.

---

## 7. Common Mistakes

These mistakes produce confident wrong numbers.

### 7.1 Mistakes Teams Make

- Running analysis without looking at the data.
- Ignoring units and empty cells.
- Not removing repeated rows.
- Running generated code outside a sandbox.
- Reporting a number with no method.
- Reading a data gap as a real change.

> **Golden Rule**
> 
> Show what was cleaned along with the finding. People trust a number more when they can see what was fixed to get it.

---

## 8. Interview Questions

These questions check whether you understand data analysis agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is the job of an analysis agent? | Answers questions by running code on data. |
| What is a data profile? | A summary of columns and gaps and odd values. |
| Why use a sandbox? | Generated code must not touch real systems. |
| Name two sanity checks. | Ranges and counts per group. |
| Why show the method? | So people can trust and check the finding. |
| What can mixed units cause? | Totals that are wrong by large factors. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Profile before you analyse.
- Clean units and gaps and repeats.
- Run code in a sandbox.
- Check results with simple rules.
- Show the method and limits.

### 9.2 What Comes Next

Much business data lives in databases. The next lesson **Database Assistant Agents** covers agents that answer questions with SQL safely.

