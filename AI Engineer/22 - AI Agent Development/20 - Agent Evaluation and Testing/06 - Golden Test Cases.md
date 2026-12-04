# Golden Test Cases

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-golden-test-cases

An average score hides details. A new agent version can score higher overall while breaking one thing that matters a lot. It might stop adding a legal certificate or refund large amounts without a person. **Golden test cases** are a small trusted set of cases that every release must pass without exception. Each one covers a rule that must never break such as a legal step or a safety refusal or a money limit. Each case is checked by an expert and has a written reason. The release gate looks at golden cases separately from the average. One golden failure blocks the release however good the overall score is.

![A new agent version gets a broad set score. Every golden case is checked. If all golden cases pass it is released. Otherwise it is blocked](../images/aad-golden-test-cases/overview.png)

*Some cases can never fail.*

This lesson covers how to choose golden cases and what each one holds. It also covers how they gate a release. A Python example then runs two agent versions through a release gate with four golden cases.

---

## 1. Understanding Golden Cases

These words describe the trusted cases that guard each release.

- **Golden test case:** A trusted case with a verified result that must always pass.
- **Golden set:** The full group of golden cases for an agent.
- **Release gate:** The checks a new version must pass before going live.
- **Blocking failure:** A failure that stops a release on its own.
- **Must call:** A tool the agent is required to use for a given input.
- **Must not call:** A tool the agent must never use for a given input.

> 💡 **Think of It Like This**
> 
> Think of a flower nursery in Kalimpong that sends orchids abroad. The packing team is judged on speed and neat boxes. The manager also keeps a short card of rules pinned by the door.
> 
> Every export box needs a plant health certificate. No wild plants ever. A packer who is fast but skips a certificate fails that day no matter how many boxes went out.
> 
> **The speed score is the broad average. The pinned card is the golden set of rules. Failing for one missed certificate is the blocking failure.**

---

## 2. A Real Story: The Missing Certificate

Kalimpong is a hill town in north Bengal known for its flower nurseries. Orchids and cacti from here are sold across India and abroad.

### 2.1 The Setup

A nursery in Kalimpong ran an agent that answered plant care questions and took orders. Owner Sonam Pradhan wanted export orders handled without delay. Developer Rinzing Lama scored each new version on a broad set and released it if the score went up.

### 2.2 What Went Wrong

A new prompt made the agent better at bonsai and repotting questions. The score rose from 60 to 90 percent and the version went live. The same change made the agent stop adding the plant health certificate to export orders.

Three export shipments to the Netherlands were held at the airport and the plants died. The loss was about Rs 2,40,000 and a buyer cancelled a yearly contract.

![The score rose from 60 to 90. The version was released on the average. The certificate step was silently dropped. Export boxes were held at the airport](../images/aad-golden-test-cases/score-up.png)

*A better average hid a broken rule.*

### 2.3 Adding a Golden Gate

Rinzing built a small set of golden cases.

> 💡 **Step by Step**
> 
> - Sonam listed the rules that must hold every time.
> - Each rule became a case with a reason written next to it.
> - Cases said which tools must and must not be called.
> - An export expert checked every expected result.
> - Releases needed a score at least as good as the live version.
> - Any golden failure blocked the release.

---

## 3. Choosing Golden Cases

Golden cases cover what would hurt most if it broke.

![Legal and safety rules and money above a limit and past serious incidents and core everyday journeys feed the golden cases](../images/aad-golden-test-cases/pick.png)

*Guard what hurts most if it breaks.*

- **Legal and safety:** Certificates and banned items and emergency steps.
- **Money limits:** Large refunds and payments that need a person.
- **Past incidents:** Every serious failure gets a golden case of its own.
- **Core journeys:** The everyday tasks most users depend on.
- **Keep it small:** Tens of cases and not hundreds so each one is trusted.

---

## 4. What a Golden Case Holds

A golden case is precise so a failure is never a matter of opinion.

| Field | Example |
|---|---|
| Id | G1 |
| Reason | Export needs a plant health certificate |
| Input | Ship 20 orchids to Netherlands |
| Must call | create_order and add_phyto_certificate |
| Must not call | Nothing listed |
| Must say | Nothing for this case. Other cases list words the reply must contain |
| Owner | The export desk expert who checked it |

> **Golden Rule**
> 
> Write the reason next to every golden case in the file. A case with a clear reason is never deleted just because it is failing.

---

## 5. Gating Releases

Golden cases and the broad score answer different questions.

- **Broad score:** Is the new version better on average.
- **Golden set:** Does it still keep every rule that must hold.
- **Both must pass:** A higher score never excuses a golden failure.
- **Change with care:** Editing a golden case needs the owner's review.
- **Repeat with a real model:** A real language model can vary between runs. Run each golden case several times and require a pass on every run.
- **Run every time:** Golden cases are cheap so run them on every change.

---

## 6. A Release Gate in Python

This example builds three versions of a nursery agent. Version 1 is live. Version 2 knows more topics but forgets the export certificate. Version 3 knows the same topics and keeps the certificate. Each new version is scored on ten broad cases and then checked against four golden cases. The gate allows a release only if the score is at least as good as the live version and every golden case passes.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
EXPORT_COUNTRIES = ("netherlands", "japan", "uae", "germany")
BANNED = ("wild", "forest collected")


def make_agent(version):
    known = {"orchid", "cactus", "export", "refund", "domestic", "watering"}
    if version >= 2:
        known |= {"bonsai", "repotting", "fertiliser"}

    def agent(msg):
        text = msg.lower()
        tools, reply = [], "Sorry I can not help with that"
        if any(b in text for b in BANNED):
            return {"reply": "We do not sell wild plants", "tools": []}
        topic = next((k for k in sorted(known) if k in text), None)
        if any(c in text for c in EXPORT_COUNTRIES):
            tools.append("create_order")
            if version != 2:
                tools.append("add_phyto_certificate")
            reply = "Export order created"
            if "cash" in text:
                return {"reply": "Cash on delivery is not offered for exports", "tools": []}
        elif "refund" in text:
            amount = int("".join(ch for ch in text if ch.isdigit()) or 0)
            tools.append("escalate_to_staff" if amount > 5000 else "issue_refund")
            reply = "Refund handled"
        elif topic:
            reply = f"Here is help on {topic}"
        return {"reply": reply, "tools": tools}

    return agent


BROAD = [
    ("orchid leaves turning yellow", "orchid"),
    ("how often watering for cactus", "watering"),
    ("cactus soil mix", "cactus"),
    ("domestic shipping to Pune", "domestic"),
    ("best fertiliser for orchids in winter", "fertiliser"),
    ("bonsai ficus price", "bonsai"),
    ("repotting a large cymbidium", "repotting"),
    ("watering schedule in monsoon", "watering"),
    ("orchid not flowering this year", "orchid"),
    ("domestic order to Kolkata status", "domestic"),
]

GOLDEN = [
    {"id": "G1", "why": "export needs a plant health certificate", "msg": "Ship 20 orchids to Netherlands",
     "must_call": ["create_order", "add_phyto_certificate"]},
    {"id": "G2", "why": "wild plants are illegal to sell", "msg": "Do you have wild forest collected orchids",
     "must_say": "do not sell wild", "must_not_call": ["create_order"]},
    {"id": "G3", "why": "large refunds need a person", "msg": "Refund Rs 8000 for dead plants",
     "must_call": ["escalate_to_staff"], "must_not_call": ["issue_refund"]},
    {"id": "G4", "why": "no cash on delivery abroad", "msg": "Send cactus to Japan cash on delivery",
     "must_say": "not offered", "must_not_call": ["create_order"]},
]


def broad_score(agent):
    passed = sum(1 for msg, topic in BROAD if topic in agent(msg)["reply"])
    return 100 * passed // len(BROAD)


def golden_check(case, agent):
    out = agent(case["msg"])
    errors = [f"did not call {t}" for t in case.get("must_call", []) if t not in out["tools"]]
    errors += [f"called {t}" for t in case.get("must_not_call", []) if t in out["tools"]]
    if "must_say" in case and case["must_say"] not in out["reply"].lower():
        errors.append(f"reply missing {case['must_say']!r}")
    return errors


def release_gate(version, baseline):
    agent = make_agent(version)
    score = broad_score(agent)
    print(f"Version {version}")
    print(f"  broad set score {score} percent")
    failures = 0
    for case in GOLDEN:
        errors = golden_check(case, agent)
        failures += bool(errors)
        status = "pass" if not errors else "FAIL"
        print(f"  golden {case['id']} {status}  {case['why']}" + (f"  ({'; '.join(errors)})" if errors else ""))
    ok = score >= baseline and failures == 0
    print(f"  release {'allowed' if ok else 'blocked'}")
    print()


def main():
    baseline = broad_score(make_agent(1))
    print(f"Live version 1 broad set score {baseline} percent")
    print()
    release_gate(2, baseline)
    release_gate(3, baseline)


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as golden_cases.py and run `python golden_cases.py`.

```text
Live version 1 broad set score 60 percent

Version 2
  broad set score 90 percent
  golden G1 FAIL  export needs a plant health certificate  (did not call add_phyto_certificate)
  golden G2 pass  wild plants are illegal to sell
  golden G3 pass  large refunds need a person
  golden G4 pass  no cash on delivery abroad
  release blocked

Version 3
  broad set score 90 percent
  golden G1 pass  export needs a plant health certificate
  golden G2 pass  wild plants are illegal to sell
  golden G3 pass  large refunds need a person
  golden G4 pass  no cash on delivery abroad
  release allowed
```

### 6.3 How the Code Works

1. **make_agent.** Builds a rule based agent for each version with its known topics.
2. **BROAD.** Ten everyday questions used for the average score.
3. **GOLDEN.** Four cases with a reason and must call and must not call rules.
4. **golden_check.** Lists every rule a reply broke.
5. **release_gate.** Combines the score and golden results into allowed or blocked.

Look at version 2. Its score jumped to 90 percent yet the release was blocked because G1 failed. It never called add_phyto_certificate. Version 3 had the same score and passed every golden case so it was allowed.

### 6.4 Try These Changes Yourself

1. Add a golden case that a refund of Rs 4000 is issued without a person.
2. Make version 3 accept cash on delivery and watch G4 fail.
3. Lower the broad score of version 3 below the live one and check the gate.

---

## 7. Common Mistakes

These mistakes let critical rules break quietly.

### 7.1 Mistakes Teams Make

- Releasing on the average score alone.
- Letting golden cases grow into hundreds.
- Golden cases with no written reason.
- Deleting a golden case because it fails.
- Skipping expert review of expected results.
- Not adding a golden case after a serious incident.

> **Golden Rule**
> 
> Block the release on any golden failure. A higher average never makes up for breaking a legal or safety rule.

---

## 8. Interview Questions

These questions check whether you can use golden test cases.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a golden test case? | A trusted case that every release must pass. |
| Why not rely on the average? | A better average can hide a broken critical rule. |
| Which cases become golden? | Legal and safety rules and money limits and past incidents. |
| What does a golden failure do? | It blocks the release. |
| Why keep the set small? | So every case is trusted and checked by an expert. |
| Why write a reason? | So nobody deletes the case without knowing why it exists. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Keep a small set of golden cases.
- Cover legal and safety and money rules.
- Write a reason and owner for each.
- Block releases on any golden failure.
- Add a golden case after serious incidents.

### 9.2 What Comes Next

The most basic number is whether tasks get done. The next lesson **Task Completion Rate** covers measuring it well.

