# Output Validation

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-output-validation

Input validation checks what users send. **Output validation** checks what the agent sends back before anyone sees it. A reply can be in the wrong format for the system that delivers it. It can state a number that appears nowhere in the agent's sources or promise something the business never offered. It can also be too long for an SMS and get cut mid sentence. Each of these can be caught by code. A failed reply goes back to the model with clear reasons for a fix. If it still fails after a couple of tries a safe fallback goes out instead.

![A draft reply gets a shape check for valid format. A grounding check confirms facts appear in sources. A policy and length check follows. Then the reply is sent or repaired](../images/aad-output-validation/overview.png)

*Check the reply before anyone reads it.*

This lesson covers what to check in agent replies and how grounding checks work. It also covers the repair loop and fallbacks. A Python example then validates three drafts of a subsidy SMS.

---

## 1. Understanding Output Validation

These words describe checking agent replies.

- **Output validation:** Checking a reply before it reaches a person or another system.
- **Structured output:** A reply in a fixed format such as JSON with named fields.
- **Grounding check:** Confirming that facts in the reply appear in the material the agent was given.
- **Policy check:** Confirming the reply makes no forbidden promises or claims.
- **Repair loop:** Sending a failed reply back with reasons so the model can fix it.
- **Fallback:** A safe prepared reply used when repairs fail.

> 💡 **Think of It Like This**
> 
> Think of the notice board clerk at an agriculture office in Balurghat. Before pinning a notice he checks it fits the board. He compares every figure with the government order on his desk. He crosses out words like guaranteed that the office cannot promise.
> 
> If a notice has a wrong figure he sends it back to the writer. If it still is not right he pins the standard notice that says ask at the counter.
> 
> **Checking it fits is the shape and length check. Comparing figures is grounding and crossing out promises is the policy check. Sending it back is the repair loop and the standard notice is the fallback.**

---

## 2. A Real Story: Seventy Five Percent

Balurghat is the headquarters of Dakshin Dinajpur district in West Bengal. Most families there farm paddy and jute and depend on seed subsidy schemes.

### 2.1 The Setup

The district agriculture office in Balurghat ran an agent that answered farmer questions by SMS. Officer Tapas Barui wanted scheme details to reach farmers without a trip to town. Developer Sudipta Halder had the agent write replies in JSON for the SMS gateway and sent them as they were.

### 2.2 What Went Wrong

The scheme order said 50 percent subsidy up to Rs 1,500. Some replies said 75 percent and a few promised guaranteed approval. When the model wrote broken JSON the gateway dropped the message without telling anyone. Long replies were cut at 160 characters and lost the deadline.

Around 400 farmers came to the block office expecting the wrong amount. Staff spent weeks explaining the real scheme.

![Replies were sent unchecked. The subsidy was given as 75 percent instead of 50. A broken format dropped some SMS silently. 400 farmers arrived expecting the wrong amount](../images/aad-output-validation/subsidy.png)

*The model sounded sure and nobody checked.*

### 2.3 Checking Every Reply

Sudipta added output validation before the gateway.

> 💡 **Step by Step**
> 
> - Each reply had to be valid JSON with only the to and text fields.
> - The text had to fit in 160 characters.
> - Every number in the text had to appear in the scheme order.
> - Words such as guaranteed were not allowed.
> - Failed replies went back to the model with the reasons up to two times.
> - If they still failed a fallback asked the farmer to call the block office.

---

## 3. What to Check in Replies

Each check matches a way replies go wrong.

| Check | Catches | Example |
|---|---|---|
| Format | Broken or wrong shape output | JSON missing a bracket |
| Fields | Missing or extra fields | A note field the gateway rejects |
| Length | Replies too long for the channel | An SMS over 160 characters |
| Grounding | Facts not in the sources | 75 percent when the order says 50 |
| Policy | Promises and forbidden claims | Guaranteed approval |
| Privacy | Personal details | Another farmer's phone number |

> **Golden Rule**
> 
> Check that every number in a reply appears in the source material. Invented figures are the most harmful mistake a helpful sounding agent makes.

---

## 4. Grounding Checks

A grounding check compares the reply with the material the agent was given.

- **Numbers first:** Amounts and dates and percentages are easy to compare and costly to get wrong.
- **Names next:** Scheme names and office names must match the source.
- **Quote when possible:** Ask the model to copy key figures exactly.
- **Link sources:** Keep which passage each fact came from for review.
- **Unsupported means retry:** A fact with no source goes back for repair.

A number check is a first filter and not proof. A reply that says Rs 50 subsidy uses a number from the order in the wrong place and still passes. For high stakes replies add field level checks such as the subsidy percent must equal 50 and the cap must equal 1500. Some teams also use a second model to judge whether each sentence is supported by the source.

Two practical points help in India. Most model APIs now offer structured outputs where you pass a JSON schema and the reply is forced to match it. That removes most broken JSON though grounding and policy checks are still needed. A Pydantic model is an easy way to define that schema and validate the reply in code. Also note that the 160 character SMS limit applies to plain English text. An SMS in Bengali or Hindi is sent in Unicode and one part holds only 70 characters so check length per language.

---

## 5. The Repair Loop

Most failed replies can be fixed by the model itself if it knows what was wrong.

![A draft goes through the checks. If all pass it is sent. If not the reasons go back and the model retries up to twice. If it still fails a fallback is sent](../images/aad-output-validation/repair.png)

*Fix with reasons and give up safely.*

- **Specific reasons:** Numbers not in the source such as 75 is better than invalid reply.
- **Few tries:** Two repairs keep cost and delay low.
- **Safe fallback:** A short message that points to a person or office.
- **Log failures:** Repeated failures show where prompts or sources need work.

---

## 6. Validate Agent Replies in Python

This example checks three drafts of an SMS about a seed subsidy against the scheme order. The first is broken JSON with wrong numbers and a promise. The second is valid JSON but still says 75 percent. The third uses only figures from the order and fits in an SMS. The loop sends reasons back after each failure and would use a fallback after three.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The drafts are fixed so the output stays the same.

```python
import json
import re

SOURCE = ("Paddy seed minikit scheme 2026: small farmers get 50 percent subsidy on certified seed up to Rs 1,500 "
          "per farmer. Apply at the block agriculture office by 20 December with land record and bank passbook.")
BANNED = re.compile(r"(?i)\b(guaranteed|surely|100 percent)\b")


def drafts():
    yield '{"to": "farmer", "text": "Good news! You get 75 percent subsidy up to Rs 3,000. Guaranteed approval. Apply by 20 December."'
    yield json.dumps({"to": "farmer", "text": "You get 75 percent subsidy on seed up to Rs 1,500. Apply at the block office by 20 December."})
    yield json.dumps({"to": "farmer", "text": "Small farmers get 50 percent subsidy on certified seed up to Rs 1,500. Apply at the block office by 20 December with land record and passbook."})


def numbers(text):
    return {n.replace(",", "") for n in re.findall(r"\d[\d,]*", text)}


def check(raw):
    try:
        data = json.loads(raw)
    except json.JSONDecodeError:
        return None, ["reply is not valid JSON"]
    problems = []
    if set(data) != {"to", "text"}:
        problems.append("fields must be to and text")
    text = data.get("text", "")
    if len(text) > 160:
        problems.append(f"text is {len(text)} characters and SMS allows 160")
    unsupported = sorted(numbers(text) - numbers(SOURCE))
    if unsupported:
        problems.append(f"numbers not in the source: {unsupported}")
    if BANNED.search(text):
        problems.append(f"promise word '{BANNED.search(text).group(0)}'")
    return data, problems


def main():
    attempts = drafts()
    for attempt in range(1, 4):
        raw = next(attempts)
        data, problems = check(raw)
        print(f"attempt {attempt}: {raw[:84]}...")
        if not problems:
            print(f"  passed  ({len(data['text'])} characters)  sent to the SMS gateway")
            break
        print(f"  failed: {'; '.join(problems)}")
        print("  sent back to the model with these reasons")
    else:
        print("  gave up and sent the fallback: Please call the block agriculture office for subsidy details.")


main()
```

### 6.2 What You Will See

Save the file as output_validation.py and run `python output_validation.py`.

```text
attempt 1: {"to": "farmer", "text": "Good news! You get 75 percent subsidy up to Rs 3,000. Guar...
  failed: reply is not valid JSON
  sent back to the model with these reasons
attempt 2: {"to": "farmer", "text": "You get 75 percent subsidy on seed up to Rs 1,500. Apply a...
  failed: numbers not in the source: ['75']
  sent back to the model with these reasons
attempt 3: {"to": "farmer", "text": "Small farmers get 50 percent subsidy on certified seed up ...
  passed  (142 characters)  sent to the SMS gateway
```

### 6.3 How the Code Works

1. **SOURCE.** The scheme order the agent must stay true to.
2. **drafts.** Three replies the stand in model produces one after another.
3. **numbers.** Collects every number in a text without commas.
4. **check.** Tests JSON and fields and length and grounding and banned words.
5. **main.** Runs the repair loop and sends the first draft that passes.

Look at the three attempts. The first failed as broken JSON before anything else could be checked. The second was valid but 75 was not in the source. The third passed with 142 characters and every number taken from the order.

### 6.4 Try These Changes Yourself

1. Make the third draft also say 75 and see the fallback.
2. Add a check that the deadline date is present in the text.
3. Lower the SMS limit to 120 characters and run again.

---

## 7. Common Mistakes

These mistakes let confident errors reach people.

### 7.1 Mistakes Teams Make

- Sending replies without any checks.
- Letting a delivery system drop broken output silently.
- No grounding check on numbers.
- Vague repair messages.
- Unlimited repair attempts.
- Fallbacks that do not tell people where to get help.

> **Golden Rule**
> 
> Give the model specific reasons when a reply fails. A clear reason fixes most drafts in one more attempt.

---

## 8. Interview Questions

These questions check whether you can validate agent output.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is output validation? | Checking a reply before it reaches people or systems. |
| What is a grounding check? | Confirming facts in the reply appear in the sources. |
| Why check numbers first? | They are easy to compare and costly when wrong. |
| What is a repair loop? | Sending failures back with reasons for another try. |
| How many repairs are sensible? | A small number such as two. |
| What should a fallback do? | Point the person to help safely. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Check format and fields and length.
- Ground every number in the sources.
- Block promises the business never made.
- Repair with clear reasons and few tries.
- Use a safe fallback when repairs fail.

### 9.2 What Comes Next

Many checks come from business rules. The next lesson **Policy Enforcement** covers turning rules into checks that always run.

