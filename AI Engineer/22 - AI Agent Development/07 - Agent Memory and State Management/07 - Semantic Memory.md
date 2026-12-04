# Semantic Memory

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-semantic-memory

After enough time with a customer you stop remembering each conversation and start simply knowing things. This buyer always wants a test certificate. That one pays late but always pays. Nobody recalls the exact email where they learned it. The knowledge has been pulled out of many events into a plain fact. An agent can do the same. Memory of general facts with no date attached is called semantic memory.

![Past episodes are grouped by buyer and topic. Claims that are clear and repeated go into the fact store and unclear ones go to a person. The agent reads the buyer facts from the store](../images/aad-semantic-memory/overview.png)

*Many episodes become a few facts. Only clear and repeated claims make it into the fact store.*

This lesson explains how semantic memory differs from episodic memory and how facts are built from episodes. You will learn how much evidence a fact needs and what to do when a new event disagrees with an old fact. At the end you will build a small consolidation job in Python that turns nine orders into three reliable facts.

---

## 1. Understanding Semantic Memory

These words describe how general facts are kept.

- **Semantic memory:** General facts about a user or a product or a domain. It holds what is true and not when it was learned.
- **Fact:** One subject with one attribute and one value. Kessler needs a RoHS certificate.
- **Consolidation:** The job of turning many episodes into a few facts. It usually runs on a schedule.
- **Support:** How many episodes back a fact. Three of three orders is strong support.
- **Exception:** An episode that disagreed once without changing the fact.
- **Conflict:** Evidence that is split so no value can be trusted. A person decides.

> 💡 **Think of It Like This**
> 
> Think of a class teacher at a school in Jamnagar. In June she knows nothing about her new students. Every day she sees small events. Riya solved the geometry sum faster once the figure was drawn. Riya got lost again when the same idea came as words alone.
> 
> By August she does not recall each of those days. She simply knows that Riya learns best with diagrams. When Riya gets a sum wrong once even with a figure she does not change her view.
> 
> **Each class is an episode. Riya learns best with diagrams is a fact in semantic memory. Arriving at that view from many days is consolidation. The one wrong sum is an exception.**

---

## 2. A Real Story: The Lot That Waited in Hamburg

Jamnagar makes a large share of India's brass parts. Many small factories there export to buyers in Europe who have strict paperwork needs.

### 2.1 The Setup

A brass parts maker in Jamnagar uses an agent to draft quotes for its export buyers. One of its regular buyers is Kessler GmbH in Germany. In January and February and March Kessler asked for a RoHS certificate with every lot. Later orders did not mention it again because the buyer assumed it was understood.

### 2.2 What Went Wrong

To draft a quote the agent read the last five orders from the buyer. None of them mentioned the certificate. In November the quote went out without it and the lot shipped without it. Kessler's receiving team in Hamburg would not accept the parts. The lot sat in a warehouse for nine days until the certificate was arranged and couriered.

![Comparison of two ways to prepare a quote. Reading recent emails missed the RoHS need last mentioned in March so the lot sat in a Hamburg warehouse for nine days. Reading buyer facts showed the RoHS need and wooden crates with one exception and the new payment terms in three short facts](../images/aad-semantic-memory/quote-compare.png)

*The need was in the history all along. Only the buyer facts kept it in view.*

### 2.3 Building Buyer Facts

The team added a nightly job that reads every past order and builds a short list of facts for each buyer. The agent reads these facts before it drafts any quote.

> 💡 **Step by Step**
> 
> - Each past order has its claims pulled out. RoHS needed and packing and payment terms.
> - The job groups the claims by buyer and topic.
> - RoHS needed appears in three of three orders that mention it. It becomes a fact.
> - Wooden crates appear in three of four packing claims. The July cartons are kept as an exception.
> - Payment was LC at 60 days three times and then 30 percent advance in the last two orders. The fact is replaced and the old terms are kept as history.
> - The November quote reads three facts and includes the certificate.

---

## 3. What a Fact Looks Like

A fact is small but it carries enough detail to be trusted and checked.

| Field | What It Holds | Example |
|---|---|---|
| Subject | Who or what the fact is about | Kessler GmbH |
| Attribute | Which property | RoHS certificate |
| Value | The current answer | Needed on every lot |
| Support | How many episodes back it | 3 of 3 orders |
| Exceptions | Episodes that disagreed once | None |
| Sources | Links to the backing episodes | Orders from Jan and Feb and Mar |
| History | Values it had before | None |

Facts are cheap to read. A buyer with hundreds of emails may have only a dozen facts. The agent can load all of them for every quote. It never has to dig through old messages. The subject attribute value shape is also the shape of a knowledge graph triple so facts can later move into a graph store if relationships between buyers and products start to matter.

> **Golden Rule**
> 
> Turn repeated needs into facts. A need that buyers state once and then assume must not depend on the agent finding an old email.

---

## 4. Building Facts From Episodes

Consolidation is the step that turns many events into a few facts. It should be strict because a wrong fact misleads every later task.

- **Ask for enough support:** One mention is not a fact. Three or more is a reasonable start.
- **Ask for a clear majority:** Three crates against one carton passes. Two against two does not.
- **Keep the links:** Every fact points to the episodes behind it so anyone can check it.
- **Run it on a schedule:** A nightly job is common. It keeps facts fresh without slowing every chat.
- **Let people correct it:** A sales manager who knows better can fix a fact and the fix is kept.

A model is good at pulling claims out of messy emails. Code is better at counting support and applying the rules. Use each for what it does well.

Open source memory layers follow a similar two step pattern. Mem0 for example first asks a model to extract candidate facts from a conversation. It then compares each candidate with the closest existing memories and picks one of four operations. Add a new memory. Update an old one. Delete one that is now false. Or do nothing. Whatever tool you use the same questions remain. How much evidence is enough and what happens when evidence disagrees.

---

## 5. When New Evidence Disagrees

Buyers change their terms and products change their specs. A fact has to change too without flipping on every odd event.

![When a new order says something different the agent checks whether it happened once or again. Once means keep the fact and note the exception. Twice in a row means replace the fact and keep the old value as history. An even split goes to a person](../images/aad-semantic-memory/change.png)

*One odd order is an exception. Two in a row is a change. An even split needs a person.*

| Situation | What to Do | Example |
|---|---|---|
| Same value again | Raise the support | Another order with crates |
| One different value | Keep the fact and note the exception | Cartons in July when crates ran short |
| New value twice in a row | Replace the fact and keep the old one as history | Payment moved to 30 percent advance |
| Evenly split values | Mark the fact unclear and ask a person | Two orders say sea freight and two say air |
| The user states a change | Replace at once | From now on we pay 30 percent advance |

> **Golden Rule**
> 
> A fact changes when the evidence changes again and again or when the user says so. A single odd event is only an exception.

---

## 6. Build a Consolidation Job in Python

This example turns nine Kessler orders into buyer facts. It then checks a November quote built from recent orders against one built from those facts.

### 6.1 The Full Code

```python
from collections import Counter

EPISODES = [
    ("Jan", {"rohs_certificate": "needed", "payment": "LC at 60 days"}),
    ("Feb", {"rohs_certificate": "needed", "packing": "wooden crates"}),
    ("Mar", {"rohs_certificate": "needed", "payment": "LC at 60 days"}),
    ("May", {"packing": "wooden crates"}),
    ("Jun", {"payment": "LC at 60 days"}),
    ("Jul", {"packing": "cartons on pallets"}),
    ("Aug", {"packing": "wooden crates"}),
    ("Sep", {"payment": "30 percent advance"}),
    ("Oct", {"payment": "30 percent advance"}),
]
MIN_SUPPORT = 3
MIN_SHARE = 0.75
NEEDED_ON_QUOTE = ["rohs_certificate", "packing", "payment"]
TRUTH = {"rohs_certificate": "needed", "packing": "wooden crates", "payment": "30 percent advance"}


def consolidate(episodes):
    seen = {}
    for month, claims in episodes:
        for attr, value in claims.items():
            seen.setdefault(attr, []).append((month, value))
    facts, notes = {}, []
    for attr, history in seen.items():
        values = [v for _, v in history]
        top, count = Counter(values).most_common(1)[0]
        last_two = values[-2:]
        if len(last_two) == 2 and last_two[0] == last_two[1] != top:
            sources = [m for m, v in history[-2:]]
            facts[attr] = {"value": last_two[0], "support": 2, "status": f"changed from {top}", "sources": sources, "history": top}
            notes.append(f"{attr}: last two orders say {last_two[0]} so the old value {top} is replaced")
        elif count >= MIN_SUPPORT and count / len(values) >= MIN_SHARE:
            sources = [m for m, v in history if v == top]
            facts[attr] = {"value": top, "support": count, "status": f"{count} of {len(values)} orders", "sources": sources}
            odd = [f"{m} {v}" for m, v in history if v != top]
            if odd:
                notes.append(f"{attr}: kept {top} and noted the exception {', '.join(odd)}")
        else:
            notes.append(f"{attr}: no clear value so a person should check")
    return facts, notes


def recent_reader(episodes, n=5):
    known = {}
    for _, claims in episodes[-n:]:
        known.update(claims)
    return known


def check(name, known):
    print(name)
    for attr in NEEDED_ON_QUOTE:
        value = known.get(attr, "MISSING")
        mark = "ok" if value == TRUTH[attr] else "WRONG"
        print(f"  {attr:<17} {value:<20} {mark}")
    print()


facts, notes = consolidate(EPISODES)
print("Facts for Kessler GmbH after consolidating 9 orders")
for attr, f in facts.items():
    print(f"  {attr:<17} {f['value']:<20} {f['status']:<27} from {' '.join(f['sources'])}")
for line in notes:
    print(f"  note  {line}")
print()
check("Quote in November using the last 5 orders", recent_reader(EPISODES))
check("Quote in November using the buyer facts", {attr: f["value"] for attr, f in facts.items()})
```

### 6.2 What You Will See

Save the file as `semantic_memory.py` and run `python semantic_memory.py`.

```text
Facts for Kessler GmbH after consolidating 9 orders
  rohs_certificate  needed               3 of 3 orders               from Jan Feb Mar
  payment           30 percent advance   changed from LC at 60 days  from Sep Oct
  packing           wooden crates        3 of 4 orders               from Feb May Aug
  note  payment: last two orders say 30 percent advance so the old value LC at 60 days is replaced
  note  packing: kept wooden crates and noted the exception Jul cartons on pallets

Quote in November using the last 5 orders
  rohs_certificate  MISSING              WRONG
  packing           wooden crates        ok
  payment           30 percent advance   ok

Quote in November using the buyer facts
  rohs_certificate  needed               ok
  packing           wooden crates        ok
  payment           30 percent advance   ok
```

### 6.3 How the Code Works

1. **EPISODES.** Nine orders with the claims pulled out of each. Not every order mentions every topic.
2. **consolidate.** Groups claims by topic. It replaces a fact when the last two orders agree on a new value. Otherwise it needs `MIN_SUPPORT` mentions and a `MIN_SHARE` majority. Every fact keeps the months that back it as its sources and a changed fact keeps its old value as history.
3. **recent_reader.** Builds what the agent knows from only the last five orders.
4. **check.** Compares what each approach knows with the true needs for the November quote.

### 6.4 Try These Changes Yourself

1. Add a tenth order with payment as LC at 60 days and see what happens to the payment fact.
2. Set `MIN_SHARE` to 0.8 and see whether wooden crates still pass.
3. Change the July packing to wooden crates and check that the exception note goes away.

---

## 7. Common Mistakes

Semantic memory fails when facts are made too easily or never changed.

### 7.1 Mistakes Teams Make

- Turning a single mention into a lasting fact.
- Building facts with no links to the episodes behind them.
- Flipping a fact every time one order disagrees.
- Never replacing a fact after the buyer has clearly changed terms.
- Reading only recent messages and trusting that old needs will show up.
- Letting the model count support instead of code.

> **Golden Rule**
> 
> Every fact must link to the episodes that support it. A fact nobody can trace is a fact nobody can fix.

---

## 8. Interview Questions

These questions test whether you can turn experience into reliable knowledge.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is semantic memory? | General facts with no date attached. Built from many episodes. |
| What is consolidation? | A job that groups claims from episodes and writes facts that are clear and repeated. |
| How much support does a fact need? | Several mentions and a clear majority. Three of four is a common bar. |
| How is a changed fact handled? | Replace it when new evidence repeats or the user says so. Keep the old value as history. |
| Why keep links to episodes? | So people can check a fact and fix it when it is wrong. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Semantic memory holds general facts and episodic memory holds events.
- Consolidation turns many episodes into a few facts on a schedule.
- A fact needs repeated support and a clear majority.
- One odd event is an exception. Repeated new evidence replaces the fact.
- Facts are small so the agent can read all of them for every task.

### 9.2 What Comes Next

Episodes and facts and sessions all have to be stored somewhere. The next lesson **External Memory Systems** compares the kinds of stores agents use and what each one is good at.

