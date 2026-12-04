# Sequential Workflow Pattern

*AI Engineer › AI Agent Development › Agentic Workflows and Orchestration* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-sequential-workflow-pattern

The simplest agentic workflow runs its steps one after another. Each step takes the output of the one before it and passes its own result forward. This is the **sequential workflow pattern**. It is also called prompt chaining when most steps are LLM calls. The idea is simple but the details decide whether it works. Each step should have one clear job. A check called a gate sits between steps so that a bad value stops the chain early.

![Sequential chain. The spec sheet goes to an extract step using the LLM. Its output passes a gate and reaches a write step using the LLM. Another gate checks that before a format step in code produces an upload row. When either gate fails the chain stops and reports the step and the reason](../images/aad-sequential-workflow-pattern/overview.png)

*Two LLM steps with a gate after each. A failed gate stops the chain with a clear reason.*

This lesson shows why splitting work into steps beats one large prompt. You will learn how to design the handoff between steps and what a good gate checks. You will then build the listing chain from the story in Python.

---

## 1. Understanding the Sequential Pattern

A few words come up again and again when building chains.

- **Sequential workflow:** Steps that run in a fixed order where each one needs the output of the one before it.
- **Prompt chaining:** A sequential workflow where most steps are LLM calls with small focused prompts.
- **Handoff:** The data one step passes to the next. It works best as structured data with known fields.
- **Gate:** A code check between steps. It lets good output through and stops bad output with a reason.
- **Fail fast:** Stopping at the first bad value instead of letting it travel to later steps.
- **Step trace:** A record of what each step received and returned. It shows exactly where a run went wrong.

> 💡 **Think of It Like This**
> 
> Think of a jeans factory in Ballari. Fabric moves from cutting to stitching to washing to finishing. A checker stands after stitching and looks at every seam before the jeans go into the washing drum.
> 
> A bad seam caught at that point costs one minute of rework. The same seam found after stone wash means the pair is wasted along with the water and chemicals used on it.
> 
> **The production line is the chain. Each station does one job. The checker after stitching is the gate that stops a fault before it costs more.**

---

## 2. A Real Story: One Prompt for Every Listing

Ballari is often called the jeans capital of India. Thousands of small units in the town stitch and wash denim for brands and for their own labels.

### 2.1 The Setup

Mallikarjun Gowda runs a jeans unit in Ballari that started selling its own label on online marketplaces. Each new style needed a listing with a title and three bullet points and a size list. His nephew Pradeep wrote one long prompt. It took the factory spec sheet and returned the whole upload row in one go.

### 2.2 What Went Wrong

The first 400 listings went up in a week. The marketplace rejected 31 of them because the titles crossed the length limit. Worse problems surfaced later. The prompt added the word Stretch to most slim and skinny styles. Some of those were rigid 100 percent cotton denim. Within two weeks returns marked not stretchable started piling up. When Pradeep changed the prompt to fix one problem another one came back. He could not tell which part of the long prompt caused which mistake.

![Comparison of two builds. One big prompt had 31 of 400 titles rejected for length and listed rigid cotton jeans as stretch and saw returns rise with no way to tell which part failed. A five step chain caught missing GSM before writing and checked stretch claims against elastane and title length before upload and named the step and reason for every stopped listing](../images/aad-sequential-workflow-pattern/prompt-vs-chain.png)

*The model wrote the same kind of text in both builds. The chain gave each step one job and checked it.*

### 2.3 Breaking It Into Steps

A friend who built software for a textile exporter suggested splitting the prompt.

> 💡 **Step by Step**
> 
> - The first LLM step only pulls attributes out of the spec sheet as JSON. Fit and elastane and GSM and wash and sizes.
> - A gate checks that every attribute is present and that GSM falls in a sane range for denim.
> - The second LLM step only writes the title and bullets from those attributes.
> - A second gate checks the title length and compares every claim against the attributes. Stretch needs elastane above zero.
> - A code step formats the upload row. No model is needed for that.
> - Any listing that stops shows the step and the reason. Pradeep fixes only that step.

---

## 3. Why Steps Beat One Big Prompt

Splitting a job into steps adds a little code. It brings several gains.

- **Focused prompts:** A prompt with one job is easier for the model to follow than one with five jobs.
- **Testing each step:** You can give the extract step ten spec sheets and check its JSON without writing any listing.
- **Finding faults:** The step trace points at the step that produced a bad value.
- **Right model per step:** A small cheap model can extract attributes while a stronger one writes the copy.
- **Early stops:** A gate that fails after the first step saves every call after it.

There is also a hidden risk in chains. Errors add up as steps are added. Suppose each step is right 95 times out of 100 and nothing checks the output. The whole chain is then right less often with every extra step.

| Steps in the Chain | Chance Every Step Is Right With No Gates |
|---|---|
| 1 | 95.0 percent |
| 3 | 85.7 percent |
| 5 | 77.4 percent |
| 8 | 66.3 percent |

Gates change this picture. A wrong value is stopped where it appears instead of quietly spoiling every later step. That is why a chain without gates can be worse than one prompt.

> **Golden Rule**
> 
> Put a gate after every LLM step whose output feeds another step. A chain without gates only spreads mistakes further.

---

## 4. Designing the Handoff

The handoff is the contract between two steps. Most chains fail at a loose handoff.

![Handoff contract. Output of the extract step is JSON. Its contract lists line and fit and GSM and wash and sizes. The write step reads only these fields. When the shape is wrong the chain stops before the next model call](../images/aad-sequential-workflow-pattern/handoff.png)

*The next step reads only the fields in the contract. A wrong shape stops the chain before another model call is spent.*

Good handoffs follow a few habits.

- **Structured data:** Pass JSON with named fields instead of free text the next step has to read again.
- **Only what is needed:** The writer needs attributes. It does not need the full spec sheet with supplier names.
- **Source kept nearby:** Keep the original input in the state so a gate can compare a claim against it.
- **Shape checked first:** Confirm every field exists and has the right type before checking meaning.
- **Each output saved:** Store what every step returned so a failed run can be replayed from the step that broke.

---

## 5. What a Good Gate Checks

Gates are plain code. They are cheap and fast and they never get tired.

| Kind of Check | Example From the Story | What Happens on Failure |
|---|---|---|
| Shape | Every attribute field is present | Stop and send the spec back to the factory |
| Range | GSM is between 250 and 500 | Stop and flag the spec for a person |
| Claim against source | Stretch only when elastane is above zero | Stop or retry the write step once with the reason |
| Format | Title within the marketplace limit | Retry once with the limit in the prompt |

A gate can do one of three things when a check fails. It can stop the chain and report. It can retry the step once with the failure reason added to the prompt. Or it can pass the item to a person. Retries are covered in **Workflow Retries and Recovery** later in this module.

---

## 6. Build the Listing Chain in Python

This example runs the listing chain from the story on three spec sheets. The model is a scripted stand in so it runs without an API key. Like a real model it sometimes adds the word Stretch where it should not.

### 6.1 The Full Code

The code needs only Python 3.9 or newer.

```python
import re

TITLE_LIMIT = 80
CALLS = {"n": 0}

SPECS = {
    "BLR-501": "Mens slim fit jeans. Cotton 98 percent elastane 2 percent. Fabric 380 GSM. Stone wash. Sizes 30 32 34 36.",
    "BLR-502": "Mens skinny fit jeans. Cotton 100 percent. Fabric 410 GSM. Dark rinse. Sizes 28 30 32.",
    "BLR-503": "Womens straight fit jeans. Cotton 99 percent elastane 1 percent. Mid blue. Sizes 26 28 30.",
}


def find(pattern, text):
    m = re.search(pattern, text)
    return m.group(1) if m else None


def llm(task, data):
    CALLS["n"] += 1
    if task == "extract":
        gsm = find(r"(\d+) GSM", data)
        return {
            "line": find(r"^(Mens|Womens)", data),
            "fit": find(r"(\w+) fit", data),
            "elastane": int(find(r"elastane (\d+)", data) or 0),
            "gsm": int(gsm) if gsm else None,
            "wash": find(r"(Stone wash|Dark rinse|Mid blue)", data),
            "sizes": find(r"Sizes ([\d ]+)", data).split(),
        }
    if task == "write":
        stretch = " Stretch" if data["fit"] in ("slim", "skinny") else ""
        title = f"{data['line']} {data['fit'].title()} Fit{stretch} Denim Jeans {data['wash']} {data['gsm']} GSM"
        bullets = [f"{data['gsm']} GSM denim", f"{data['wash']} finish", f"Sizes {data['sizes'][0]} to {data['sizes'][-1]}"]
        return {"title": title, "bullets": bullets}
    raise ValueError(task)


def extract(state):
    state["attrs"] = llm("extract", state["spec"])
    return True, state["attrs"]


def check_attributes(state):
    a = state["attrs"]
    missing = [k for k in ("line", "fit", "gsm", "wash") if not a[k]]
    if missing:
        return False, f"missing {' and '.join(missing)} so send back to the factory"
    if not 250 <= a["gsm"] <= 500:
        return False, f"GSM {a['gsm']} is outside 250 to 500"
    return True, "all attributes present and in range"


def write_listing(state):
    state["listing"] = llm("write", state["attrs"])
    return True, state["listing"]["title"]


def check_claims(state):
    title = state["listing"]["title"]
    if len(title) > TITLE_LIMIT:
        return False, f"title has {len(title)} characters and the limit is {TITLE_LIMIT}"
    if "Stretch" in title and state["attrs"]["elastane"] == 0:
        return False, "title says Stretch but the fabric has 0 percent elastane"
    return True, f"title {len(title)} characters and every claim matches the spec"


def format_row(state):
    a, l = state["attrs"], state["listing"]
    state["row"] = f"{state['sku']}|{l['title']}|{'; '.join(l['bullets'])}|{','.join(a['sizes'])}"
    return True, "row ready for upload"


CHAIN = [
    ("extract", "LLM", extract),
    ("check_attributes", "GATE", check_attributes),
    ("write_listing", "LLM", write_listing),
    ("check_claims", "GATE", check_claims),
    ("format_row", "CODE", format_row),
]


def run_chain(sku, spec):
    state = {"sku": sku, "spec": spec}
    for i, (name, kind, step) in enumerate(CHAIN, 1):
        ok, out = step(state)
        print(f"  {i}. {kind:<4} {name:<16} {out}")
        if not ok:
            return f"STOPPED at {name}"
    return state["row"]


for sku, spec in SPECS.items():
    CALLS["n"] = 0
    print(f"== {sku}")
    result = run_chain(sku, spec)
    print(f"  RESULT {result}")
    print(f"  model calls {CALLS['n']}")
    print()
```

### 6.2 What You Will See

Save the file as `listing_chain.py` and run `python listing_chain.py`.

```text
== BLR-501
  1. LLM  extract          {'line': 'Mens', 'fit': 'slim', 'elastane': 2, 'gsm': 380, 'wash': 'Stone wash', 'sizes': ['30', '32', '34', '36']}
  2. GATE check_attributes all attributes present and in range
  3. LLM  write_listing    Mens Slim Fit Stretch Denim Jeans Stone wash 380 GSM
  4. GATE check_claims     title 52 characters and every claim matches the spec
  5. CODE format_row       row ready for upload
  RESULT BLR-501|Mens Slim Fit Stretch Denim Jeans Stone wash 380 GSM|380 GSM denim; Stone wash finish; Sizes 30 to 36|30,32,34,36
  model calls 2

== BLR-502
  1. LLM  extract          {'line': 'Mens', 'fit': 'skinny', 'elastane': 0, 'gsm': 410, 'wash': 'Dark rinse', 'sizes': ['28', '30', '32']}
  2. GATE check_attributes all attributes present and in range
  3. LLM  write_listing    Mens Skinny Fit Stretch Denim Jeans Dark rinse 410 GSM
  4. GATE check_claims     title says Stretch but the fabric has 0 percent elastane
  RESULT STOPPED at check_claims
  model calls 2

== BLR-503
  1. LLM  extract          {'line': 'Womens', 'fit': 'straight', 'elastane': 1, 'gsm': None, 'wash': 'Mid blue', 'sizes': ['26', '28', '30']}
  2. GATE check_attributes missing gsm so send back to the factory
  RESULT STOPPED at check_attributes
  model calls 1
```

### 6.3 How the Code Works

1. **CHAIN.** A list of five steps with their kind. Order in the list is the order of the run.
2. **extract and write_listing.** The two LLM steps. Each sends one small task to the model.
3. **check_attributes.** The first gate. It checks for missing fields and a sane GSM range.
4. **check_claims.** The second gate. It checks the title length and refuses Stretch when elastane is zero.
5. **run_chain.** Runs each step and prints its result. It stops at the first step that returns not ok.

Look at the three results. BLR-501 went through all five steps. BLR-502 stopped at the claim gate after two model calls. BLR-503 stopped at the first gate after only one call because the GSM was missing.

### 6.4 Try These Changes Yourself

1. Set `TITLE_LIMIT` to 50 and see which listing now fails and at which gate.
2. Change the second gate to retry `write_listing` once with Stretch removed from the title.
3. Remove both gates and look at which bad rows would have been uploaded.

---

## 7. When Sequential Is Not the Right Fit

A chain is the right shape only when each step truly needs the one before it.

- **Independent steps:** A Hindi listing and a Kannada listing written from the same attributes do not depend on each other. Run them side by side as in **Parallel Workflow Pattern**.
- **Different paths for different inputs:** Kids jeans may need a size chart step that adult jeans skip. That is a branch as in **Conditional Workflow Pattern**.
- **Tight time limits:** Every step adds its own delay. A user waiting on a chat reply may not accept six model calls in a row.

---

## 8. Common Mistakes

Chains are easy to build and easy to build badly.

### 8.1 Mistakes Teams Make

- Splitting into steps but adding no gates between them.
- Passing free text between steps so every step has to read the last one again.
- Giving the later steps the whole input instead of only the fields they need.
- Letting a format step that code could handle go to the model.
- Logging only the final output so a bad run cannot be traced.
- Adding steps until the chain is too slow for the people waiting on it.

> **Golden Rule**
> 
> Give every step one job and one gate. If you cannot write the gate for a step then its job is not clear enough yet.

---

## 9. Interview Questions

These questions check whether you can design a chain that holds up.

### 9.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is prompt chaining? | A sequential workflow where each LLM step does one small job and passes its output on. |
| Why can a chain be worse than one prompt? | Errors add up across steps when nothing checks the output in between. |
| What is a gate? | A code check between steps that stops bad output with a reason. |
| What should a handoff look like? | Structured data with named fields and only what the next step needs. |
| When should steps not be sequential? | When they are independent or when the path changes by input. |
| What three things can a gate do on failure? | Stop and report or retry once with the reason or pass to a person. |

---

## 10. Quick Revision

Here is the lesson in a few lines.

### 10.1 Points to Remember

- A sequential workflow runs steps in order where each needs the last one.
- Small focused steps beat one big prompt for accuracy and testing.
- Errors add up across steps unless gates stop them early.
- Handoffs should be structured data with only the needed fields.
- Every stopped run should name the step and the reason.

### 10.2 What Comes Next

Some steps need nothing from each other. The next lesson **Parallel Workflow Pattern** shows how to run them at the same time and join the results.

