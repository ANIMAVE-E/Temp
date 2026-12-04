# Tool-Call Tracing

*AI Engineer › AI Agent Development › Agent Observability and AgentOps* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-tool-call-tracing

Tools are where an agent touches the real world. It looks up records and sends messages and books slots through them. Most wrong answers start here. A tool gets a badly formed argument or returns nothing or times out. The model then builds a confident reply on top of that bad input. **Tool-call tracing** records every call an agent makes to a tool. Each record holds the tool name and the arguments the model chose and the result or a summary of it. It also holds how long the call took and whether it failed. With these records a team can count failures and blank replies for each tool. They can also see the exact arguments behind each wrong answer.

![The agent picks a tool. A wrapper records the name and arguments. The tool runs and returns. The wrapper records the result and the time. Stats per tool show failures and blank replies](../images/aad-tool-call-tracing/overview.png)

*Watch the place where the agent meets the world.*

This lesson covers what to record for each tool call and how to wrap tools so no call is missed. It also covers the numbers worth tracking per tool. A Python example then traces a seed allotment agent whose lookups come back empty.

---

## 1. Understanding Tool-Call Tracing

These words describe how tool calls are recorded.

- **Tool call:** One request from the agent to a tool with chosen arguments.
- **Wrapper:** Code placed around a tool that records each call.
- **Arguments:** The values the model passed to the tool.
- **Empty result:** A call that worked but returned nothing useful.
- **Error rate:** The share of calls that failed.
- **Retry count:** How many times the same call was tried again.

> 💡 **Think of It Like This**
> 
> Think of the counter at a block office in Pherzawl where a helper fetches files for visitors. A visitor asks for the seed list of a village and the helper walks to the shelf.
> 
> A careful officer keeps a slip for each trip. It says what name the helper searched for and what came back and how long it took. When many slips say nothing found the officer checks the names written on them.
> 
> **Each slip is a tool call record. The searched name is the argument. The pile of nothing found slips is the empty result count.**

---

## 2. A Real Story: No Seeds for Parbung

Pherzawl is a hill district in south western Manipur on the border with Mizoram. Its villages grow paddy and maize and ginger on hill slopes.

### 2.1 The Setup

The agriculture office in Pherzawl used an agent to tell farmers which seeds had been allotted to their village. The agent looked up the allotment list and sent an SMS. District officer Lalthanpuia Infimate wanted farmers to stop travelling to the office just to ask. Developer Zothanmawii Ralte tested it with village names typed in small letters.

### 2.2 What Went Wrong

Farmers typed village names with capital letters and extra spaces. The allotment table used lower case names so most lookups came back empty. The agent told those farmers that no seeds were allotted. The tool never threw an error so nothing looked broken.

Many farmers skipped the distribution day. Seed bags sat unclaimed in the store for weeks.

![A farmer typed Parbung. The tool got the wrong spelling. Its lookup returned an empty list. So the farmer was told there were no seeds for the village](../images/aad-tool-call-tracing/empty.png)

*No error does not mean a good result.*

### 2.3 Recording Every Call

Zothanmawii wrapped every tool so each call left a record.

> 💡 **Step by Step**
> 
> - A wrapper saved the tool name and arguments for each call.
> - It saved the result size and the time taken.
> - Failures were saved with the error type.
> - A daily report counted calls and failures and blank lookups for each tool.
> - Empty lookups were listed with the arguments that caused them.
> - The list showed capital letters and spaces so names were cleaned before lookup.

---

## 3. What to Record per Call

A good record answers what was asked and what came back.

![One tool call record holds the tool name and arguments and the result size or summary and the time taken and status and the error type and retry count](../images/aad-tool-call-tracing/fields.png)

*Enough to replay the call later.*

| Field | Example |
|---|---|
| tool | lookup_allotment |
| args | village Parbung |
| status | ok |
| result_size | 0 |
| ms | 158 |
| error | TimeoutError on a failed SMS |

> **Golden Rule**
> 
> Count empty results as a warning sign and not as success. A tool that quietly returns nothing can mislead the model more than one that fails loudly.

---

## 4. Wrapping Tools

Tracing works only if every call passes through the same wrapper.

- **One place:** Wrap tools where they are registered so no call skips the record.
- **Always write:** Save the record in a finally block so errors are recorded too.
- **Mask arguments:** Hide phone numbers and secrets before saving.
- **Summarise results:** Save the size or the first few items and not huge payloads.
- **Link to the run:** Attach the run id so calls join the trace.

### 4.1 Following a Standard Format

Most teams send these records to a tracing tool built on OpenTelemetry. Its GenAI semantic conventions describe a tool call as its own span with the operation name `execute_tool`. The span carries attributes such as `gen_ai.tool.name` and `gen_ai.tool.call.id`. The call id is the id the model gave to that tool call in its reply. It lets you join the model step that asked for the tool with the span that ran it. Recording full arguments and results is opt in because they can hold personal data. Using these standard names means LangSmith or Langfuse or Phoenix or any OpenTelemetry backend can read your tool spans without custom code.

The convention is still marked as in development so some attribute names may change between versions. Keep your own wrapper as the one place that sets them. Then a rename is a one line change and not a hunt through every tool.

---

## 5. Numbers to Track per Tool

Per tool numbers show which tool is hurting the agent.

| Number | What a Rise Means |
|---|---|
| Error rate | The service is failing or arguments are malformed |
| Empty result rate | Arguments do not match the data |
| Slowest call time and p95 time | The service is slow or overloaded |
| Retries per call | Short lived failures such as timeouts are common |
| Calls per run | The agent may be looping |

---

## 6. Tool-Call Tracing in Python

This example answers six farmers who type village names in different ways. A decorator wraps two tools. One looks up the allotment and one sends an SMS that sometimes times out and is retried. The first pass passes names as typed. The second cleans them first. A report prints the totals for each tool.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seed is fixed and a fake clock keeps times stable.

```python
import functools
import random

CALLS = []


class FakeClock:
    def __init__(self):
        self.ms = 0


CLOCK = FakeClock()


def traced(tool):
    @functools.wraps(tool)
    def wrapper(**args):
        record = {"tool": tool.__name__, "args": dict(args), "start": CLOCK.ms}
        try:
            result = tool(**args)
            record["status"] = "ok"
            record["result_size"] = len(result)
            return result
        except Exception as exc:
            record["status"] = "error"
            record["error"] = type(exc).__name__
            raise
        finally:
            record["ms"] = CLOCK.ms - record["start"]
            CALLS.append(record)

    return wrapper


ALLOTMENT = {
    "parbung": ["paddy seed 20 kg", "maize seed 5 kg"],
    "tipaimukh": ["paddy seed 15 kg"],
    "vangai": ["ginger seed 30 kg"],
}

RNG = random.Random(11)


@traced
def lookup_allotment(village):
    CLOCK.ms += RNG.randint(80, 160)
    return ALLOTMENT.get(village, [])


@traced
def send_sms(phone, text):
    CLOCK.ms += RNG.randint(200, 400)
    if RNG.random() < 0.2:
        raise TimeoutError("sms gateway")
    return "queued"


def agent(village_as_typed, phone, fixed):
    village = village_as_typed.strip().lower() if fixed else village_as_typed
    items = lookup_allotment(village=village)
    text = f"Seeds for you: {', '.join(items)}" if items else "No seeds allotted to your village"
    for _ in range(3):
        try:
            send_sms(phone=phone, text=text)
            break
        except TimeoutError:
            pass
    return text


REQUESTS = [("Parbung", "98"), ("Tipaimukh", "97"), ("vangai", "96"), ("Parbung ", "95"), ("Vangai", "94"), ("tipaimukh", "93")]


def report(title):
    print(title)
    stats = {}
    for c in CALLS:
        s = stats.setdefault(c["tool"], {"calls": 0, "errors": 0, "empty": 0, "ms": []})
        s["calls"] += 1
        s["errors"] += c["status"] == "error"
        s["empty"] += c.get("result_size") == 0
        s["ms"].append(c["ms"])
    print("  tool               calls  errors  empty  max ms")
    for name, s in stats.items():
        print(f"  {name:<18} {s['calls']:>5}  {s['errors']:>6}  {s['empty']:>5}  {max(s['ms']):>6}")
    empties = [c["args"]["village"] for c in CALLS if c["tool"] == "lookup_allotment" and c["result_size"] == 0]
    print("  empty lookups for:", empties)


def main():
    for fixed in (False, True):
        CALLS.clear()
        answers = [agent(v, p, fixed) for v, p in REQUESTS]
        wrong = sum(a.startswith("No seeds") for a in answers)
        report("After the fix" if fixed else "Before the fix")
        print(f"  farmers told no seeds: {wrong} of {len(answers)}")
        print()


main()
```

### 6.2 What You Will See

Save the file as tool_tracing.py and run `python tool_tracing.py`.

```text
Before the fix
  tool               calls  errors  empty  max ms
  lookup_allotment       6       0      4     158
  send_sms               9       3      0     367
  empty lookups for: ['Parbung', 'Tipaimukh', 'Parbung ', 'Vangai']
  farmers told no seeds: 4 of 6

After the fix
  tool               calls  errors  empty  max ms
  lookup_allotment       6       0      0     155
  send_sms              10       5      0     381
  empty lookups for: []
  farmers told no seeds: 0 of 6
```

### 6.3 How the Code Works

1. **traced.** A decorator that records name and arguments and result size and time and status.
2. **lookup_allotment.** Returns the seed list for a village name or an empty list.
3. **send_sms.** Sends a message and sometimes raises a timeout.
4. **agent.** Looks up seeds and sends the SMS with up to three tries.
5. **report.** Groups records per tool and lists the arguments of empty lookups.

Look at the first report. Four of six lookups returned nothing and four farmers were told there were no seeds. The list of empty lookups shows capital letters and a trailing space. After cleaning names every lookup found the seeds. The SMS errors are short lived timeouts that the retries absorbed. Every farmer still got a message. Without per tool numbers both problems would hide inside one total error count.

### 6.4 Try These Changes Yourself

1. Mask the phone argument in each record.
2. Print the average number of SMS tries per farmer.
3. Add an alert when the empty result rate passes 20 percent.

---

## 7. Common Mistakes

These mistakes hide the most common cause of bad answers.

### 7.1 Mistakes Teams Make

- Recording that a tool was called but not its arguments.
- Treating empty results as success.
- Saving records only when a call succeeds.
- Saving whole payloads with personal data.
- Tools called from places that skip the wrapper.
- No per tool numbers so a bad tool hides in the totals.

> **Golden Rule**
> 
> Save the exact arguments the model chose. Many tool failures are argument failures and you can only see them in the arguments.

---

## 8. Interview Questions

These questions check whether you understand tool-call tracing.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is tool-call tracing? | Recording every call an agent makes to a tool. |
| Why record arguments? | Many failures come from wrong arguments. |
| Why watch empty results? | A call can succeed and still give nothing useful. |
| Where should the wrapper go? | Where tools are registered so no call is missed. |
| Why use a finally block? | So failed calls are recorded too. |
| What does a rise in calls per run suggest? | The agent may be looping. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Wrap every tool in one place.
- Record name and arguments and result size and time.
- Treat empty results as a warning.
- Mask personal data in arguments.
- Track numbers per tool.

### 9.2 What Comes Next

Agents often call other services that call more services. The next lesson **Distributed Tracing** covers following one request across many of them.

