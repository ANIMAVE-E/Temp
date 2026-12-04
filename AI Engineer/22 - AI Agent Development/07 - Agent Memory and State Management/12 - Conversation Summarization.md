# Conversation Summarization

*AI Engineer › AI Agent Development › Agent Memory and State Management* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-conversation-summarization

Some conversations go on for weeks. A trade deal moves through prices and counter offers and delivery terms and payment rules over a hundred messages or more. No context window can hold all of that on every turn. Even if it could the cost would be high. The usual answer is to replace older messages with a short summary and keep only the recent ones in full. The danger is that a summary can quietly lose or blur the one number that matters most.

![Older messages are checked for whether each holds a decision or a number or a promise or an open question. Those are kept word for word with their message ID. The rest are folded into a one line gist. Both form the summary that goes with the recent messages](../images/aad-conversation-summarization/overview.png)

*Facts stay exactly as written with their message IDs. Everything else becomes a short gist.*

This lesson explains what a conversation summary must keep and what it can safely fold away. You will see why prose summaries drift each time they are rewritten. You will learn to build structured summaries instead. At the end you will compare a rolling summary with a structured one in Python and check which facts survive.

---

## 1. Understanding Conversation Summarization

These words describe how long chats are made shorter.

- **Summary:** A short text that stands in for older messages in the context.
- **Rolling summary:** A summary that is rewritten every few messages from the old summary and the newest messages.
- **Structured summary:** A summary with fixed sections for decisions and figures and commitments and what is still open.
- **Word for word:** Copied exactly from the message with no rounding or rewording.
- **Drift:** The slow loss of detail as a summary is summarised again and again.
- **Message ID:** A number that points back to the original message so any fact can be checked.

> 💡 **Think of It Like This**
> 
> Think of the secretary of a traders' association in Bhavnagar writing the minutes of a two hour meeting. She does not write down every speech. She writes one line about what was discussed.
> 
> Decisions are different. Membership fee raised to Rs 2,500 from April. Mr Shah to file the GST reply by 15 June. These are written exactly with the names and numbers. Questions left open are listed at the end so the next meeting picks them up.
> 
> **The minutes are a structured summary. Exact decisions are facts copied as they were said. Its one line about the discussion is the gist. A list of open questions keeps loose ends from getting lost.**

---

## 2. A Real Story: The Price That Became About Rs 38,000

Alang near Bhavnagar is one of the largest ship recycling yards in the world. Steel scrap from broken ships is sold to re rolling mills across Gujarat.

### 2.1 The Setup

A scrap trading firm at Alang runs a sales agent on WhatsApp. A mill buyer negotiated 400 tonnes of melting scrap with the agent over three weeks. The chat ran past a hundred messages. To keep the context small the agent rewrote a rolling summary every few messages and dropped the older messages.

### 2.2 What Went Wrong

The seller first asked Rs 38,900 a tonne and the buyer offered Rs 38,000. They agreed on Rs 38,450 in message eight. The buyer said his own crane team would do the loading. Each time the summary was rewritten the model rounded the numbers and shortened the details. By the end it said the final price was about Rs 38,000 and said nothing about loading. The invoice went out at Rs 38,000 a tonne with a loading charge from the seller. The firm lost Rs 1,80,000 on price alone and the buyer disputed the loading charge.

![Comparison of two summaries. The rolling summary rounded Rs 38,450 down to the buyer's offer and dropped the buyer's crane team so the invoice had the wrong price and a wrong loading charge. The structured summary kept the final price and loading and tolerance and payment exactly and marked earlier offers as replaced and kept the open question about 40 more tonnes](../images/aad-conversation-summarization/summary-compare.png)

*Both summaries were short. Only the structured one kept every number the invoice needed.*

### 2.3 A Structured Summary

The team replaced the prose summary with sections that keep facts exactly.

> 💡 **Step by Step**
> 
> - Each older message is checked for a decision or a number or a promise or an open question.
> - Message eight goes into the summary word for word. Final price Rs 38,450 a tonne agreed.
> - The two earlier offers are kept under replaced offers so the model knows they no longer apply.
> - Loading by the buyer and the 2 percent tolerance and payment within 7 days are kept with their message IDs.
> - The question about 40 more tonnes for December is kept as open.
> - Photos and greetings are folded into the gist line.
> - The invoice is drafted from the summary and every number matches the chat.

---

## 3. What a Summary Must Keep

Not every part of a chat deserves the same treatment. Sort each kind and handle it in its own way.

| Kind | Example | How to Keep It |
|---|---|---|
| Decisions | Final price Rs 38,450 a tonne agreed | Word for word with message ID |
| Numbers and dates | Payment within 7 days of the weighbridge slip | Word for word. Never round |
| Promises | I will confirm the extra 40 tonnes next week | Word for word with who promised |
| Open questions | Can you hold 40 more tonnes for December? | Word for word in an open list |
| Replaced offers | Rs 38,900 and then Rs 38,000 | Listed as replaced so they are not used |
| Small talk and logistics chatter | Photos sent | Folded into a one line gist |

> **Golden Rule**
> 
> Never let a summary round or reword a number. Copy every agreed figure exactly with the ID of the message it came from.

---

## 4. Why Prose Summaries Drift

A rolling summary is rewritten from the previous summary each time. Every rewrite is a chance to lose a little more.

![Message 8 says Rs 38,450 agreed. Summary 1 rounds it down. Summary 2 says price agreed and summary 3 says price discussed](../images/aad-conversation-summarization/drift.png)

*Each rewrite loses a little. After three rounds the agreed price is gone.*

- **Rebuild from the source:** Build the fact sections from the original messages and not from the last summary.
- **Keep facts out of the rewrite:** Only the gist is rewritten. Fact lines are copied forward unchanged.
- **Keep the raw chat:** Store every message in the file store or the database. The summary is a view of the chat and never its only copy.
- **Check the summary:** After each rewrite test that every number in the fact list still appears in the original message it points to.

---

## 5. When to Summarise

Summarising too early throws away detail the agent still needs. Summarising too late fills the context.

| Trigger | What Happens |
|---|---|
| History passes its share of the budget | The oldest messages beyond the recent window are folded into the summary |
| A topic is closed | The finished topic such as price is folded and the open one stays in full |
| The session ends | A summary is saved for the next session to start from |
| Handover to a person | The person gets a summary with the facts list at the top |

A recent window should still hold the last several messages in full. The summary covers only what came before them.

### 5.1 Doing This With a Real Model

In production a model writes the summary. The same rules still apply and you enforce them in code around the model.

- **Ask for structure:** Use structured output with a schema that has lists for decisions and figures and promises and open questions. Each item carries the message ID it came from.
- **Verify every figure:** After the model replies check in code that each quoted number appears exactly in the message it cites. Reject or retry the summary if one does not.
- **Use framework helpers with care:** LangChain 1.x ships `SummarizationMiddleware` for agents. You set a `trigger` such as a token count and how many recent messages to `keep`. Its default prompt writes prose sections so give it your own `summary_prompt` that demands exact figures and message IDs.

---

## 6. Build a Structured Summary in Python

This example summarises the Alang chat in two ways and checks which facts survive.

### 6.1 The Full Code

```python
import re

MESSAGES = [
    (1, "buyer", "Hello. We need about 400 tonnes of melting scrap for our re rolling mill in Bhavnagar."),
    (2, "agent", "We have HMS 1 and 2 in an 80 to 20 ratio from the last ship at the yard."),
    (3, "buyer", "Send photos of the stack please."),
    (4, "agent", "Photos sent. The stack is near plot 112."),
    (5, "agent", "Our price is Rs 38,900 a tonne."),
    (6, "buyer", "We can offer Rs 38,000 a tonne."),
    (7, "agent", "Let me check with the owner."),
    (8, "agent", "Final price Rs 38,450 a tonne agreed."),
    (9, "buyer", "Loading will be done by our own crane team."),
    (10, "agent", "Weight tolerance is 2 percent either way."),
    (11, "buyer", "Thanks. Our truck schedule will follow."),
    (12, "agent", "Payment within 7 days of the weighbridge slip."),
    (13, "buyer", "Open question: can you hold another 40 tonnes for December?"),
    (14, "agent", "Noted. I will confirm the extra 40 tonnes next week."),
]
CHUNK = 4
SUMMARY_WORDS = 40
CHECKS = {
    "price": r"38,450",
    "loading by buyer": r"crane team|loading.*buyer",
    "tolerance": r"2 percent",
    "payment terms": r"7 days",
    "open question": r"40 tonnes",
}
FACT_RE = re.compile(r"Rs [\d,]+|\d+ percent|\d+ days|\d+ tonnes|agreed|will be done by|open question", re.I)


def blur(text):
    return re.sub(r"(?<!about )Rs ([\d,]+)", lambda m: f"about Rs {round(int(m.group(1).replace(',', '')) / 1000) * 1000:,}", text)


def keep_recent(text, n):
    return " ".join(text.split()[-n:])


def naive_rolling(messages):
    summary, rounds = "", []
    for i in range(0, len(messages), CHUNK):
        chunk = " ".join(text for _, _, text in messages[i:i + CHUNK])
        summary = keep_recent(blur(f"{summary} {chunk}".strip()), SUMMARY_WORDS)
        rounds.append(summary)
    return rounds


def structured(messages):
    facts, gist = [], []
    for mid, who, text in messages:
        if FACT_RE.search(text):
            facts.append(f"[m{mid}] {text}")
        else:
            gist.append(text.split(".")[0].lower())
    agreed = max(i for i, f in enumerate(facts) if "agreed" in f.lower() and "Rs " in f)
    superseded = [f for f in facts[:agreed] if "Rs " in f]
    kept = [f for f in facts if f not in superseded]
    return {"facts": kept, "superseded": superseded, "gist": "; ".join(gist)}


def report(name, text):
    print(name)
    for label, pattern in CHECKS.items():
        print(f"  {label:<17} {'kept' if re.search(pattern, text, re.I) else 'LOST'}")


rounds = naive_rolling(MESSAGES)
naive = rounds[-1]
print(f"Rolling summary rewritten every {CHUNK} messages and kept to {SUMMARY_WORDS} words")
for n, text in enumerate(rounds, 1):
    print(f"  round {n}: {text}")
print()
report("Facts in the rolling summary", naive)
print()
s = structured(MESSAGES)
print("Structured summary:")
for line in s["facts"]:
    print(f"  {line}")
print(f"  replaced offers: {', '.join(x.split('] ')[1] for x in s['superseded'])}")
print(f"  gist: {s['gist']}")
print()
report("Facts in the structured summary", " ".join(s["facts"]))
```

### 6.2 What You Will See

Save the file as `summarize_chat.py` and run `python summarize_chat.py`.

```text
Rolling summary rewritten every 4 messages and kept to 40 words
  round 1: for our re rolling mill in Bhavnagar. We have HMS 1 and 2 in an 80 to 20 ratio from the last ship at the yard. Send photos of the stack please. Photos sent. The stack is near plot 112.
  round 2: stack please. Photos sent. The stack is near plot 112. Our price is about Rs 39,000 a tonne. We can offer about Rs 38,000 a tonne. Let me check with the owner. Final price about Rs 38,000 a tonne agreed.
  round 3: the owner. Final price about Rs 38,000 a tonne agreed. Loading will be done by our own crane team. Weight tolerance is 2 percent either way. Thanks. Our truck schedule will follow. Payment within 7 days of the weighbridge slip.
  round 4: tolerance is 2 percent either way. Thanks. Our truck schedule will follow. Payment within 7 days of the weighbridge slip. Open question: can you hold another 40 tonnes for December? Noted. I will confirm the extra 40 tonnes next week.

Facts in the rolling summary
  price             LOST
  loading by buyer  LOST
  tolerance         kept
  payment terms     kept
  open question     kept

Structured summary:
  [m1] Hello. We need about 400 tonnes of melting scrap for our re rolling mill in Bhavnagar.
  [m8] Final price Rs 38,450 a tonne agreed.
  [m9] Loading will be done by our own crane team.
  [m10] Weight tolerance is 2 percent either way.
  [m12] Payment within 7 days of the weighbridge slip.
  [m13] Open question: can you hold another 40 tonnes for December?
  [m14] Noted. I will confirm the extra 40 tonnes next week.
  replaced offers: Our price is Rs 38,900 a tonne., We can offer Rs 38,000 a tonne.
  gist: we have hms 1 and 2 in an 80 to 20 ratio from the last ship at the yard; send photos of the stack please; photos sent; let me check with the owner; thanks

Facts in the structured summary
  price             kept
  loading by buyer  kept
  tolerance         kept
  payment terms     kept
  open question     kept
```

### 6.3 How the Code Works

1. **MESSAGES.** Fourteen messages from the chat with an ID and a speaker for each.
2. **blur and keep_recent.** Stand in for a model rewriting a prose summary. Prices are rounded and only the most recent words are kept.
3. **naive_rolling.** Rewrites the summary every four messages from the old summary and the new chunk.
4. **structured.** Keeps any message with a price or a percent or days or tonnes or a decision word exactly with its ID. Any price quoted before the last agreed price is marked as a replaced offer.
5. **report.** Checks each summary for the five facts the invoice needs.

### 6.4 Try These Changes Yourself

1. Raise `SUMMARY_WORDS` to 80 and see whether the rolling summary still loses the price.
2. Add a message that says loading charges are Rs 150 a tonne and check that the structured summary keeps it.
3. Change `structured` so it returns every fact as kept with no replaced list and see the old prices sit next to the agreed one.

---

## 7. Common Mistakes

Summary errors are dangerous because the summary looks tidy and trustworthy.

### 7.1 Mistakes Teams Make

- Rewriting a prose summary from the last summary again and again.
- Letting the model round numbers in a summary.
- Dropping message IDs so nobody can check where a fact came from.
- Keeping old offers next to the agreed price without marking them.
- Deleting the raw chat once it has been summarised.
- Summarising the recent messages that the agent still needs in full.

> **Golden Rule**
> 
> Keep the full chat stored even after it is summarised. A summary is a shortcut for the model and never the record of what was agreed.

---

## 8. Interview Questions

These questions check whether you can shorten long chats safely.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why summarise a conversation? | To fit long chats into the context at a sensible cost. |
| What is summary drift? | Details blur or vanish each time a summary is rewritten from the last one. |
| What should a summary keep word for word? | Decisions and numbers and dates and promises and open questions. |
| How do you stop drift? | Build facts from the original messages and copy them forward unchanged. |
| Why keep message IDs? | So any fact in the summary can be checked against the original message. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Summaries let long chats fit the context.
- Prose summaries drift each time they are rewritten.
- Keep decisions and numbers and promises and open questions word for word.
- Mark replaced offers and fold small talk into a gist.
- Store the raw chat and keep message IDs for checking.

### 9.2 What Comes Next

Summaries shrink a single chat. Memory as a whole also needs to shrink over time. The next lesson **Memory Pruning and Expiration** covers what to delete and when.

