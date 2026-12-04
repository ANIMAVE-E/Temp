# Sequential Tool Execution

*AI Engineer › AI Agent Development › Tool Calling and Function Execution* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-sequential-tool-execution

Many real jobs are a chain of tools. The first tool finds something that the second tool needs. The second produces a value the third depends on. Running such a chain sounds easy. In practice tools get called in the wrong order or a later tool gets the wrong input or the chain keeps going after an earlier step failed. Sequential tool execution is about running these chains safely.

![A chain of four tools. verify_address passes the pole and transformer to check_feasibility. That passes on when spare load is fine to generate_demand_note. That passes the note and amount to send_sms shown in red because it reaches the applicant](../images/aad-sequential-tool-execution/overview.png)

*Each arrow carries data from one tool to the next. The last step reaches a real person so it is shown in red.*

This lesson builds a chain where every step takes named values from earlier results and the chain stops at the first failure.

---

## 1. Understanding Sequential Execution

Tools run in sequence when a later tool needs something that only an earlier tool can give.

### 1.1 What Makes a Chain

A chain is a fixed list of steps. Each step names a tool and says where each input comes from. Some inputs come from the user's request. Others come from fields in the results of earlier steps.

### 1.2 Who Decides the Order

For open questions the model can choose the next tool each time. For a fixed business process such as a new electricity connection the order should be written in code. The model can still collect the request and explain the result. It should not decide whether a payment request can skip a safety check.

When the model picks the order each link in the chain costs one full model call. The model asks for a tool and the runtime runs it and sends the result back and the model then decides the next tool. That is flexible but slow and every step is a fresh chance to go wrong. For a fixed process a common pattern is to give the model one tool such as `process_new_connection`. The model decides when to call it and code inside runs all four steps in the right order.

> 💡 **Think of It Like This**
> 
> Think of a passport application in Ranchi. First the documents are checked at the passport office. Then the police verify the address. Only after that is the passport printed and finally it is sent by post.
> 
> If the police verification fails nothing is printed and nothing is posted. Nobody prints a passport first and checks the address later.
> 
> **The passport process is a tool chain. The police verification is a gate. A failure stops every later step including the ones that reach the person.**

---

## 2. A Real Story: The Demand Note That Should Not Exist

Utility companies run long chains of checks. A step done out of order can cost a family money and weeks of follow up.

### 2.1 The Setup

Abhishek builds an agent for a power distribution company in Ranchi. It handles applications for new household connections. Four tools are involved. The first verifies the address and finds the nearest pole. The second checks that the transformer has spare load. The third generates a demand note with the fee. The fourth sends the applicant an SMS to pay.

### 2.2 What Went Wrong

The first version let the model choose the order. Sometimes it generated the demand note before checking feasibility. Once it passed the address text where a pole ID was needed. Worst of all after a feasibility check failed it still sent the payment SMS. Imran Ansari paid the fee for a connection his area's transformer could not support. The refund took weeks.

### 2.3 A Fixed Chain With Gates

Abhishek wrote the chain in code. Each step lists its inputs as references to earlier results such as the transformer from the verify step. After every step the chain checks the result. The first failure stops everything after it.

![Comparison of letting the model pick the tool order which sent a payment SMS after a failed check against a fixed chain that passes named fields between steps and stops at the first failure](../images/aad-sequential-tool-execution/chain-compare.png)

*Same tools. A fixed order with a gate after each step stopped wrong payment requests.*

> 💡 **Step by Step**
> 
> - The chain starts with Imran's application ID APP-7782.
> - Step one verifies the address and returns pole BRT-P-042 and transformer BRT-T-02 and a load of 5 kW.
> - Step two takes the transformer and the load from step one and checks spare capacity.
> - The transformer has only 2 kW spare so the step fails with TRANSFORMER_FULL.
> - The chain stops at once. The demand note and the SMS are never created.
> - The agent tells Imran the area needs a transformer upgrade and no payment is requested.

---

## 3. Passing Data Between Steps

The hardest part of a chain is moving the right values from one step to the next.

- **Name each step:** verify and feasible and note and sms make results easy to refer to.
- **Refer to fields and not to text:** Use the transformer field from verify instead of asking the model to copy it from a sentence.
- **Keep values typed:** A load of 5 should arrive as the number 5 and not as the text 5 kW.
- **Build messages last:** Fill text such as the SMS from fields only after every value is known.

> **Golden Rule**
> 
> Pass values between steps by field name and never by copying text. Copying invites typing mistakes and wrong values.

---

## 4. Stopping at the First Failure

A chain is only safe if a failure stops every step after it.

![verify_address succeeds and check_feasibility fails because the transformer is full. The chain stops and reports that no note and no SMS were made](../images/aad-sequential-tool-execution/stop.png)

*One failed gate stops the rest of the chain.*

When the chain stops it should report three things.

| Report | Why It Matters | Imran's Case |
|---|---|---|
| Steps that finished | Shows what was already done | verify |
| The step that failed and why | Gives the reason to explain to the user | feasible because the transformer is full |
| Steps that never ran | Confirms nothing harmful happened | note and sms |

Place write steps such as payments and messages at the end of a chain. Then a failure in any check stops them automatically.

---

## 5. Build a Tool Chain in Python

Here is Abhishek's chain with four tools and two applications. One passes every step. The other stops at the feasibility check.

### 5.1 The Full Code

```python
import re

APPLICATIONS = {
    "APP-7781": {"name": "Sunita Oraon", "area": "Kokar", "phone": "9431012345", "load_kw": 3},
    "APP-7782": {"name": "Imran Ansari", "area": "Bariatu", "phone": "9431054321", "load_kw": 5},
}
POLES = {"Kokar": {"pole_id": "KKR-P-118", "transformer": "KKR-T-07"},
         "Bariatu": {"pole_id": "BRT-P-042", "transformer": "BRT-T-02"}}
SPARE_KW = {"KKR-T-07": 40, "BRT-T-02": 2}


def ok(data):
    return {"ok": True, "data": data}


def fail(code, message):
    return {"ok": False, "error": {"code": code, "message": message}}


def verify_address(application_id):
    app = APPLICATIONS.get(application_id)
    if not app:
        return fail("NOT_FOUND", f"no application {application_id}")
    return ok({**POLES[app["area"]], "load_kw": app["load_kw"], "phone": app["phone"]})


def check_feasibility(transformer, load_kw):
    spare = SPARE_KW[transformer]
    if spare < load_kw:
        return fail("TRANSFORMER_FULL", f"{transformer} has only {spare} kW spare and {load_kw} kW is needed")
    return ok({"transformer": transformer, "spare_after_kw": spare - load_kw})


def generate_demand_note(application_id, load_kw):
    return ok({"note_id": "DN-" + application_id[-4:], "amount_rupees": 1500 + 600 * load_kw})


def send_sms(phone, text):
    return ok({"to": phone, "text": text})


TOOLS = {f.__name__: f for f in (verify_address, check_feasibility, generate_demand_note, send_sms)}

CHAIN = [
    ("verify", "verify_address", {"application_id": "$input.application_id"}),
    ("feasible", "check_feasibility", {"transformer": "$verify.transformer", "load_kw": "$verify.load_kw"}),
    ("note", "generate_demand_note", {"application_id": "$input.application_id", "load_kw": "$verify.load_kw"}),
    ("sms", "send_sms", {"phone": "$verify.phone", "text": "Pay demand note $note.note_id of Rs $note.amount_rupees"}),
]
REF = re.compile(r"\$(\w+)\.(\w+)")


def resolve(value, results):
    if not isinstance(value, str):
        return value
    whole = REF.fullmatch(value)
    if whole:
        return results[whole.group(1)][whole.group(2)]
    return REF.sub(lambda m: str(results[m.group(1)][m.group(2)]), value)


def run_chain(application_id):
    results = {"input": {"application_id": application_id}}
    for step, tool, inputs in CHAIN:
        args = {key: resolve(value, results) for key, value in inputs.items()}
        outcome = TOOLS[tool](**args)
        if not outcome["ok"]:
            print(f"  {step:8} {tool:22} failed: {outcome['error']['message']}")
            done = [name for name, _, _ in CHAIN if name in results]
            skipped = [name for name, _, _ in CHAIN if name not in results and name != step]
            return f"Stopped at {step}. Done {done}. Not run {skipped}."
        results[step] = outcome["data"]
        print(f"  {step:8} {tool:22} {outcome['data']}")
    return "All steps finished."


if __name__ == "__main__":
    for application_id in APPLICATIONS:
        print(f"{application_id} for {APPLICATIONS[application_id]['name']}")
        print(f"  result: {run_chain(application_id)}")
        print()
```

### 5.2 What You Will See

Save the file as `connection_chain.py` and run `python connection_chain.py`.

```text
APP-7781 for Sunita Oraon
  verify   verify_address         {'pole_id': 'KKR-P-118', 'transformer': 'KKR-T-07', 'load_kw': 3, 'phone': '9431012345'}
  feasible check_feasibility      {'transformer': 'KKR-T-07', 'spare_after_kw': 37}
  note     generate_demand_note   {'note_id': 'DN-7781', 'amount_rupees': 3300}
  sms      send_sms               {'to': '9431012345', 'text': 'Pay demand note DN-7781 of Rs 3300'}
  result: All steps finished.

APP-7782 for Imran Ansari
  verify   verify_address         {'pole_id': 'BRT-P-042', 'transformer': 'BRT-T-02', 'load_kw': 5, 'phone': '9431054321'}
  feasible check_feasibility      failed: BRT-T-02 has only 2 kW spare and 5 kW is needed
  result: Stopped at feasible. Done ['verify']. Not run ['note', 'sms'].
```

### 5.3 How the Code Works

1. **CHAIN.** Four named steps. Each input is either a literal value or a reference such as $verify.transformer.
2. **resolve.** Replaces references with real values. A reference on its own keeps its type so 5 stays a number.
3. **run_chain.** Runs each step in order and stores its data under the step name.
4. **The gate.** If any result is not ok the chain stops and lists the steps done and the steps never run.
5. **The SMS.** It is built from the note fields only after the note exists.

### 5.4 Try These Changes Yourself

1. Raise the spare load of BRT-T-02 to 10 kW and watch Imran's chain finish.
2. Add a step that books an engineer visit after the demand note is paid.
3. Pass a wrong reference such as $verify.pole and you get a raw KeyError. Change resolve so it raises a clear message naming the missing field and the step.

---

## 6. Common Mistakes

Chain bugs often hit the last step which is usually the one that reaches the user.

### 6.1 Mistakes Teams Make

- Letting the model choose the order of a fixed business process.
- Copying values between steps as text instead of by field name.
- Carrying on after a step fails.
- Putting a payment or message step before the checks it depends on.
- Reporting only that the chain failed without saying where.

> **Golden Rule**
> 
> Put every action that reaches a person or moves money at the end of the chain. Then any earlier failure keeps it from happening.

---

## 7. Interview Questions

Chain questions test whether you can turn a business process into safe tool calls.

### 7.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When must tools run in sequence? | When a later tool needs a value that only an earlier tool can provide. |
| Who should decide the order of a fixed process? | Code. The model can collect inputs and explain results. |
| How should data move between steps? | By named fields from earlier results and not by copied text. |
| What should happen when a step fails? | Stop the chain and report what finished and what failed and what never ran. |
| Where should payment or message steps go? | At the end after every check has passed. |

---

## 8. Quick Revision

Here is the lesson in a few lines.

### 8.1 Points to Remember

- A chain runs tools in a fixed order where each feeds the next.
- Write the order of business processes in code.
- Pass values by field name and keep their types.
- Check every result before moving on.
- Stop at the first failure and report clearly.
- Keep actions that reach people for the very end.

### 8.2 What Comes Next

Not every set of tools needs to wait for each other. In the next lesson **Parallel Tool Execution** you will run independent tools at the same time and handle the results safely.

