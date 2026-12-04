# Peer-to-Peer Agent Collaboration

*AI Engineer › AI Agent Development › Multi-Agent Systems Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-peer-to-peer-agent-collaboration

In a supervisor design every piece of work goes through one lead. In a peer-to-peer design there is no lead. Agents pass work straight to each other as equals. A writer sends a draft to a checker and the checker sends it back with notes. A translator picks it up once it passes. This works well for back and forth work such as drafting and reviewing. It also removes the cost of a lead on every step. The risk is that nobody is in charge of stopping. Two agents can pass the same work between them forever.

![Peer agents. A writer agent and a checker agent and a translator agent pass work to each other in both directions. Each one writes to a shared log of every hop](../images/aad-peer-to-peer-agent-collaboration/overview.png)

*No agent is in charge. A shared log is what lets anyone follow the work.*

This lesson shows how peers pass work and when a peer design fits better than a supervisor. You will also learn the safeguards that stop peers from looping. A Python example then runs a writer and a checker with no safeguards and with two kinds of safeguard.

---

## 1. Understanding Peer-to-Peer Collaboration

These words describe agents that work as equals.

- **Peer agent:** An agent that can pass work to another agent without a lead.
- **Hop:** One pass of work from one agent to another.
- **Review pair:** Two peers where one makes and the other checks.
- **Shared board:** A common place where agents post work and pick up tasks.
- **Ping pong:** Two agents sending the same work back and forth with no progress.
- **Hop limit:** The most passes allowed before the work goes to a person.
- **Protected content:** Text that one peer marks as required so the other may not remove it.

> 💡 **Think of It Like This**
> 
> Think of two clerks at a printing press in Dewas preparing a wedding card. One sets the text and the other proofreads it. They pass the proof across the table with no manager between them.
> 
> That works until the setter keeps cutting the venue line to fit the card while the proofreader keeps asking for it back. The owner has a rule. After two rounds on the same point they must come to him. And the venue line is circled in red so nobody can cut it.
> 
> **The two clerks are peer agents and each pass across the table is a hop. The two round rule is the hop limit and the circled line is protected content.**

---

## 2. A Real Story: The Leaflet That Went Back and Forth

Dewas is an industrial town near Indore with several medicine makers. Every medicine pack carries a printed leaflet that must include the right dose and warnings.

### 2.1 The Setup

A medicine maker in Dewas drafted leaflet text with two peer agents. Quality head Dr Alka Pandit wanted every leaflet checked before it went to print. Developer Nitin Malviya built a writer agent that kept text within the leaflet's space. A checker agent made sure the required warnings were there. They passed drafts directly to each other with no lead.

### 2.2 What Went Wrong

A leaflet for paracetamol tablets had room for 34 words. The writer cut sentences to fit and the newest sentence was the first to go. Each time the checker sent the draft back to add the warning about the daily limit of eight tablets. So the writer added it and went over the limit and cut it again.

The pair went back and forth thirty times in one night. Each round cost two model calls and no leaflet came out. The print run for that batch missed its slot at the press.

![The writer cuts the warning to fit the length and sends the draft. The checker asks for the warning again and rejects it. After 30 rounds there is no leaflet](../images/aad-peer-to-peer-agent-collaboration/ping-pong.png)

*Each agent did its own job correctly. Together they never finished.*

### 2.3 Adding Safeguards

Nitin kept the peer design and added rules for stopping.

> 💡 **Step by Step**
> 
> - Every hop was written to a shared log with the leaflet ID.
> - Code compared each draft with earlier ones. A draft seen before meant the pair was looping.
> - The checker could lock a sentence so the writer had to cut some other line.
> - After a limit of six hops the leaflet went to Dr Pandit with the log attached.
> - The checker alone could mark a leaflet as approved.

---

## 3. How Peers Pass Work

Peer systems usually follow one of three patterns.

- **Direct handoff:** Each agent knows which peer comes next and passes the work on.
- **Review pair:** A maker and a checker pass work back and forth until the checker approves.
- **Shared board:** Agents post tasks and results in one place. Any agent that fits a task can pick it up.

In all three the agents decide among themselves who acts next. That is the main difference from a supervisor. No single agent sees every decision unless you build a shared log. Real frameworks support this style. The OpenAI Agents SDK lets one agent hand control straight to another through handoffs. LangGraph has a swarm pattern where the agent that is active decides which peer takes over next.

---

## 4. When a Peer Design Fits

Peers fit some jobs better than a lead does.

| Situation | Peers | Supervisor |
|---|---|---|
| Back and forth review | Natural fit | Adds a lead call on every round |
| Fixed order of steps | Works with direct handoff | Also works |
| Many agents and unclear order | Hard to follow | Better because one place decides |
| Strict control of actions | Weak | Strong |
| Finding out why a run went wrong | Needs a shared log | One trace already exists |

A useful rule is to keep peer groups small. Two or three peers with a clear finish rule work well. Larger groups usually need a lead.

---

## 5. Keeping Peers From Looping

Without a lead the stopping rules must be built into the system.

![Peers working without a lead need four safeguards. A hop limit and a repeat check and protected content and escalation to a person](../images/aad-peer-to-peer-agent-collaboration/safeguards.png)

*Each safeguard stops a different kind of endless loop.*

- **Hop limit:** Count passes and stop at a fixed number.
- **Repeat check:** Compare each piece of work with earlier versions. A repeat means no progress.
- **Protected content:** Let the checker lock what it requires so the maker cannot undo it.
- **One finish owner:** Decide which agent can declare the work done.
- **Escalation:** Send stuck work to a person with the log attached.

> **Golden Rule**
> 
> Give every peer group a hop limit and one agent that can declare the work finished. Without both nothing stops a loop.

---

## 6. Run a Review Pair in Python

This example runs a writer and a checker on a 34 word leaflet three ways. First with no safeguards and then with a repeat check. Last the checker locks the warning so it cannot be cut. The writer and checker are scripted stand ins for LLM agents.

### 6.1 The Full Code

The code needs only Python 3.9 or newer. HOP_CAP only stops the first run so the example can finish.

```python
MAX_WORDS, HOP_CAP = 34, 20
WARNING = "Do not take more than eight tablets in a day."
BASE = [
    "Paracetamol 500 mg tablets relieve fever and mild pain.",
    "Adults take one tablet every six hours.",
    "Store below 25 degrees away from children.",
    "Made with care at our Dewas plant since 1998.",
]
LEAST_NEEDED = ["Made with care at our Dewas plant since 1998.", "Store below 25 degrees away from children."]


def words(draft):
    return sum(len(s.split()) for s in draft)


def writer(draft, request, protected):
    draft = draft + ([request] if request else [])
    while words(draft) > MAX_WORDS:
        if request in protected:
            cut = next(s for s in LEAST_NEEDED if s in draft)
        else:
            cut = draft[-1]
        draft = [s for s in draft if s != cut]
    return draft


def checker(draft):
    if WARNING not in draft:
        return False, WARNING
    return True, None


def run(mode):
    draft, hops, seen, log = writer(BASE, None, set()), 0, set(), []
    protected = set()
    while hops < HOP_CAP:
        hops += 1
        ok, need = checker(draft)
        log.append(f"hop {hops:>2}  writer -> checker  {words(draft)} words  {'approved' if ok else 'rejected: warning missing'}")
        if ok:
            return hops, "approved", log
        key = tuple(draft)
        if mode == "repeat check" and key in seen:
            return hops, "same draft came back so a person is asked", log
        seen.add(key)
        if mode == "protected":
            protected.add(need)
        hops += 1
        draft = writer(draft, need, protected)
        log.append(f"hop {hops:>2}  checker -> writer  asks to add the warning{' as protected' if need in protected else ''}")
    return hops, "still looping with no leaflet", log


results = {}
for mode in ["no safeguards", "repeat check", "protected"]:
    hops, outcome, log = run(mode)
    results[mode] = (hops, outcome)
    if mode != "no safeguards":
        print(f"== {mode}")
        for line in log:
            print(f"  {line}")
        print()
print(f"{'safeguard':<15} {'hops':<6} outcome")
for mode, (hops, outcome) in results.items():
    print(f"{mode:<15} {hops:<6} {outcome}")
```

### 6.2 What You Will See

Save the file as leaflet_peers.py and run `python leaflet_peers.py`.

```text
== repeat check
  hop  1  writer -> checker  32 words  rejected: warning missing
  hop  2  checker -> writer  asks to add the warning
  hop  3  writer -> checker  32 words  rejected: warning missing

== protected
  hop  1  writer -> checker  32 words  rejected: warning missing
  hop  2  checker -> writer  asks to add the warning as protected
  hop  3  writer -> checker  33 words  approved

safeguard       hops   outcome
no safeguards   20     still looping with no leaflet
repeat check    3      same draft came back so a person is asked
protected       3      approved
```

### 6.3 How the Code Works

1. **writer.** Adds what the checker asked for and cuts sentences to fit. It cuts the newest sentence unless that sentence is locked.
2. **checker.** Rejects any draft without the warning.
3. **run.** Passes the draft back and forth and counts hops. The mode decides which safeguard is on.
4. **The repeat check.** Stores each draft and stops when one comes back.
5. **The protected mode.** Locks the warning so the writer cuts the plant sentence instead.

Look at the table at the end. With no safeguards the pair was still looping at hop 20. The repeat check stopped it at hop 3 and asked a person. Protecting the warning fixed the real problem and the leaflet was approved at hop 3 with 33 words.

### 6.4 Try These Changes Yourself

1. Raise MAX_WORDS to 45 and see the first run approved without any safeguard.
2. Make the checker also require the storage line and see what the writer cuts.
3. Add a translator peer that runs only after the checker approves.

---

## 7. Common Mistakes

Peer designs fail quietly when stopping rules are missing.

### 7.1 Mistakes Teams Make

- Letting peers pass work with no hop limit.
- Having no shared log so nobody can follow a run.
- Letting either peer declare the work finished.
- Giving the maker freedom to undo what the checker requires.
- Building large peer groups with no clear order.
- Counting a loop as normal work because each agent looks busy.

> **Golden Rule**
> 
> Log every hop with the work's ID. A peer system with no shared log cannot be debugged.

---

## 8. Interview Questions

These questions check whether you can build peers that finish.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is peer-to-peer collaboration? | Agents passing work directly to each other with no lead. |
| Where does it fit best? | Small groups doing back and forth work such as review. |
| What is the main risk? | Ping pong loops because nobody is in charge of stopping. |
| How do you detect a loop? | Compare each piece of work with earlier versions and count hops. |
| What is protected content? | Text the checker locks so the maker cannot remove it. |
| Why add a shared log? | So a run can be followed and stuck work can be escalated. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Peers pass work as equals with no lead.
- Review pairs and shared boards are common patterns.
- Keep peer groups small with one finish owner.
- Use a hop limit and a repeat check and protected content.
- Log every hop and escalate stuck work.

### 9.2 What Comes Next

Sometimes one agent needs another to do part of its job and report back. The next lesson **Agent Delegation** covers how to hand off a piece of work safely.

