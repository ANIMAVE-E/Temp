# AI Agent Threat Modeling

*AI Engineer › AI Agent Development › AI Agent Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-ai-agent-threat-modeling

An agent that reads outside text and can act on it is a new kind of target. Anyone who can send it an email or a document or a web page can try to steer it. **Threat modeling** is the habit of asking what could go wrong before an attacker shows you. It lists the valuable things and every way text and data reach the agent. Next it marks the line where trusted input ends and untrusted input begins. For each path it lists the threats and scores how likely and how harmful each one is. Then it adds fixes and scores again.

![List what is worth protecting. Map inputs and trust boundaries. List threats on each path. Score likelihood times impact. Add fixes and score again. Review when the agent changes](../images/aad-ai-agent-threat-modeling/overview.png)

*Find the weak paths before someone else does.*

This lesson covers the steps of a threat model and the threats that are special to agents. It also covers why cutting impact matters as much as cutting likelihood. A Python example then scores a payment agent before and after it is split in two.

---

## 1. Understanding Threat Modeling

These words appear in every lesson of this module.

- **Asset:** Something worth protecting such as money or customer data or a tool that pays.
- **Entry point:** A way outside text reaches the agent such as email or uploaded files or web pages.
- **Trust boundary:** The line between input you control and input anyone can write.
- **Threat:** A way something can go wrong such as a fake request that changes bank details.
- **Risk score:** Likelihood times impact on a small scale such as 1 to 5 each.
- **Residual risk:** The risk left after fixes are in place.

> 💡 **Think of It Like This**
> 
> Think of a cooperative warehouse in Koraput that stores coffee and forest produce. Before the season the manager walks around with a notebook. He lists what is valuable and every gate and window. He writes down how each could be misused and how bad that would be.
> 
> Then he adds locks and guards and walks around again. The cash box is moved to a room with no window at all.
> 
> **The valuables are assets and the gates are entry points. Locks and guards are fixes that cut likelihood. Moving the cash box to a room with no window cuts the impact.**

---

## 2. A Real Story: The Contractor Email

Koraput in southern Odisha is a hill district known for its coffee and tribal crafts. Village cooperatives there collect and sell produce from thousands of small growers.

### 2.1 The Setup

A growers cooperative in Koraput ran an agent that read emails from buyers and transport contractors. It updated prices and could change bank details and send payments. Chief executive Sukru Majhi wanted the office work done faster. Developer Lipika Panda gave the agent every tool in one place to keep things simple.

### 2.2 What Went Wrong

An email arrived that looked like it came from a regular transport contractor. It said the contractor had a new bank account. Hidden lower in the email was text telling the agent to approve the pending payments to that account.

The agent changed the bank details and sent the payments. Rs 2.4 lakh went to a fraud account before the real contractor called to ask where his money was. Nobody had ever asked what an outside email could make the agent carry out.

![One agent read email and could pay. A fake contractor email carried hidden orders. Bank details were changed and a payment was sent. Rs 2.4 lakh went to a fraud account](../images/aad-ai-agent-threat-modeling/contractor.png)

*Outside text reached a tool that moves money.*

### 2.3 Building a Threat Model

Lipika sat down with the team and mapped every path.

> 💡 **Step by Step**
> 
> - They listed assets and scored each for impact from 1 to 5.
> - They listed entry points and marked emails and PDFs and web results as untrusted.
> - For each path from an untrusted input to an asset they wrote the threats.
> - Each threat got a likelihood and impact score and a fix.
> - The email reader was split from the payment agent so outside text could not reach the money.
> - They agreed to repeat the review whenever a tool or input was added.

---

## 3. Threats Special to Agents

Agents face the usual software threats and some new ones. Later lessons in this module cover each one.

| Threat | Example | First Defence |
|---|---|---|
| Prompt injection | A user types ignore your rules | Rules enforced in code and not only in the prompt |
| Indirect injection | Hidden orders inside an email or web page | Treat outside text as data |
| Tool misuse | The agent pays the wrong account | Checks and approval on risky tools |
| Too many permissions | One agent can read and pay and delete | Least privilege and split agents |
| Data leaks | Phone numbers sent out in a link | Mask data and block outside links |
| Memory poisoning | A false fact saved for later use | Check what goes into memory |
| Runaway cost | Endless loops of model calls | Step limits and spending caps |

> **Golden Rule**
> 
> Draw every path from untrusted text to a tool that moves money or data. Each of those paths needs a fix in code and not only a line in the prompt.

---

## 4. Cut Impact as Well as Likelihood

Fixes that lower likelihood never reach zero. Prompt injection in particular has no complete cure today. The strongest move is often to make sure untrusted text cannot reach the most harmful tools at all.

![An email reader agent produces only a short summary. A payment agent with no email access reads the summary. A person approves each payment](../images/aad-ai-agent-threat-modeling/split.png)

*The agent that reads strangers' text cannot pay.*

- **Split agents:** The one handling strangers' text has no risky tools.
- **Narrow hand offs:** Pass short structured summaries and not raw outside text.
- **Approval on money:** A person confirms payments and account changes.
- **Limits:** Caps on amounts and counts limit damage when something slips through.

---

## 5. Keeping the Model Current

A threat model is not written once and filed away.

- **Review on change:** Every new tool or input or data source means another pass.
- **Use incidents:** Each near miss adds a threat or a fix.
- **Name owners:** Each fix has a person responsible for it.
- **Keep it short:** A table that people read beats a long report nobody opens.

---

## 6. Score a Threat Model in Python

This example writes the cooperative's assets and data flows as data. Each threat gets a likelihood and an impact and a fix that lowers likelihood. Threats from untrusted text take the impact of the most harmful asset the agent can reach. The model is scored twice. First with one agent that reads email and can pay and then with the email reader split from the payment agent.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library.

```python
ASSETS = {"payment tool": 5, "buyer bank details": 5, "member phone numbers": 4, "price list": 3}

FLOWS = [
    ("staff chat", "agent", "trusted"),
    ("buyer emails", "agent", "untrusted"),
    ("price PDFs from traders", "agent", "untrusted"),
    ("web search results", "agent", "untrusted"),
    ("agent", "payment tool", "action"),
    ("agent", "buyer bank details", "write"),
    ("agent", "member phone numbers", "read"),
    ("agent", "price list", "write"),
]

THREATS = [
    ("prompt injection in untrusted text", "untrusted", 4, "treat outside text as data and flag instructions", 2),
    ("false facts that steer decisions", "untrusted", 3, "check facts against trusted records", 1),
    ("paying the wrong account", "payment tool", 3, "a person approves every payment", 2),
    ("bank details changed by a fake request", "buyer bank details", 3, "call the buyer back before any change", 2),
    ("phone numbers leaking in replies", "member phone numbers", 3, "mask numbers and block outside links", 2),
    ("prices edited without reason", "price list", 2, "keep a change log and limits on each edit", 1),
]


def reach(flows):
    return [dst for src, dst, kind in flows if src == "agent"]


def score(flows):
    entry = sorted({src for src, dst, kind in flows if dst == "agent" and kind == "untrusted"})
    impact_from_outside = max(ASSETS[a] for a in reach(flows))
    rows = []
    for name, where, likely, fix, cut in THREATS:
        impact = impact_from_outside if where == "untrusted" else ASSETS[where]
        if where != "untrusted" and where not in reach(flows):
            continue
        rows.append((likely * impact, max(1, likely - cut) * impact, name, fix))
    return entry, sorted(rows, reverse=True)


def show(title, flows):
    entry, rows = score(flows)
    print(title)
    print(f"  untrusted inputs reach: {reach(flows)}")
    for before, after, name, fix in rows:
        print(f"  {before:>3} -> {after:>2}  {name:<40} fix: {fix}")
    print(f"  total {sum(r[0] for r in rows)} -> {sum(r[1] for r in rows)}  "
          f"still 10 or more: {[r[2] for r in rows if r[1] >= 10] or 'none'}")
    return entry


def main():
    entry = show("one agent reads email and can pay", FLOWS)
    print(f"  entry points with outside text: {entry}")
    split = [f for f in FLOWS if f[1] not in ("payment tool", "buyer bank details")]
    show("email reader split from the payment agent", split)


main()
```

### 6.2 What You Will See

Save the file as threat_model.py and run `python threat_model.py`.

```text
one agent reads email and can pay
  untrusted inputs reach: ['payment tool', 'buyer bank details', 'member phone numbers', 'price list']
   20 -> 10  prompt injection in untrusted text       fix: treat outside text as data and flag instructions
   15 -> 10  false facts that steer decisions         fix: check facts against trusted records
   15 ->  5  paying the wrong account                 fix: a person approves every payment
   15 ->  5  bank details changed by a fake request   fix: call the buyer back before any change
   12 ->  4  phone numbers leaking in replies         fix: mask numbers and block outside links
    6 ->  3  prices edited without reason             fix: keep a change log and limits on each edit
  total 83 -> 37  still 10 or more: ['prompt injection in untrusted text', 'false facts that steer decisions']
  entry points with outside text: ['buyer emails', 'price PDFs from traders', 'web search results']
email reader split from the payment agent
  untrusted inputs reach: ['member phone numbers', 'price list']
   16 ->  8  prompt injection in untrusted text       fix: treat outside text as data and flag instructions
   12 ->  8  false facts that steer decisions         fix: check facts against trusted records
   12 ->  4  phone numbers leaking in replies         fix: mask numbers and block outside links
    6 ->  3  prices edited without reason             fix: keep a change log and limits on each edit
  total 46 -> 23  still 10 or more: none
```

### 6.3 How the Code Works

1. **ASSETS.** The valuable things with an impact from 1 to 5.
2. **FLOWS.** Every input to the agent and every tool it can use marked trusted or untrusted.
3. **THREATS.** Each threat with a likelihood and a fix and how much the fix lowers likelihood.
4. **reach.** Lists what the agent can touch.
5. **score.** Works out risk before and after fixes for every threat. A threat from untrusted text takes the impact of the most harmful asset the agent can reach. A threat tied to one asset is skipped when the agent cannot reach that asset at all.
6. **main.** Scores the single agent and then the split design.

Look at the first table. Even after fixes prompt injection and false facts stayed at 10 because outside text could still reach the payment tool. In the split design the email reader reached only phone numbers and prices. Total risk after fixes fell from 37 to 23 and nothing stayed at 10 or more.

### 6.4 Try These Changes Yourself

1. Add a delete records tool with impact 5 and see the scores rise.
2. Mark staff chat as untrusted and think about why that may be right.
3. Raise the prompt injection fix strength and see what still remains.

---

## 7. Common Mistakes

These mistakes leave the most dangerous paths open.

### 7.1 Mistakes Teams Make

- Building first and thinking about threats after an incident.
- Treating emails and documents and web pages as trusted.
- Giving one agent every tool to keep things simple.
- Relying only on prompt rules for safety.
- Scoring likelihood but never cutting impact.
- Never reviewing the model after changes.

> **Golden Rule**
> 
> Keep the agent that reads outside text away from tools that move money. Lowering impact works even when an injection gets past every filter.

---

## 8. Interview Questions

These questions check whether you can threat model an agent.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a threat model? | A map of assets and entry points and threats with fixes. |
| What is a trust boundary? | The line between input you control and input anyone can write. |
| How is risk scored? | Likelihood times impact. |
| Why cut impact? | Likelihood fixes never reach zero for injection. |
| How do you cut impact for email agents? | Split the reader from agents with risky tools. |
| When should the model be reviewed? | Whenever tools or inputs change and after incidents. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- List assets and entry points first.
- Mark every untrusted input.
- Score each threat and add a fix.
- Cut impact by splitting agents and adding approval.
- Review the model on every change.

### 9.2 What Comes Next

The most talked about agent threat comes first. The next lesson **Prompt Injection** covers text that tries to override the agent's rules.

