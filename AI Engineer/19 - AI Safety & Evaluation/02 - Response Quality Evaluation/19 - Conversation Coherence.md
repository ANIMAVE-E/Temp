# Conversation Coherence

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/conversation-coherence

Multi-Step Coherence in the previous lesson checked one chain of steps toward one goal. A chat with a user is different. It runs over many turns and the user can add or change things along the way. This lesson covers Conversation Coherence which checks that the assistant stays consistent with everything said earlier in the chat and remembers what the user already told it.

![A full conversation spanning many back-and-forth turns conversation coherence checking whether the model stays consistent across all of them a conversation that genuinely holds together not one that contradicts itself](../images/conversation-coherence/1785955522418-89294266.png)

*This is exactly what conversation coherence checks: whether a model stays genuinely consistent with itself across an entire multi-turn conversation.*

---

## 1. Introduction

### 1.1 What is it?

Conversation Coherence checks each assistant turn against the whole chat so far. It looks for three things. The assistant must not contradict facts it stated earlier. It must not forget information the user already gave such as an order number. And it must handle real updates from the user without treating them as contradictions.

### 1.2 Why does it exist?

A single response can be coherent on its own and still clash with what the assistant said five turns ago. Users notice this at once and stop trusting the bot. Context windows and memory systems also drop or summarise old turns so the assistant can lose facts mid chat. Conversation Coherence exists to measure these failures that no single turn check can see.

### 1.3 Why should you learn it?

Most support bots and assistants you will build are multi turn. In the AI Agents and Tool Calling course you built short term memory for such chats. This lesson shows you how to test whether that memory and your prompts actually keep the chat consistent. It closes the coherence group in this module and leads into Persona Consistency later.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Imagine a bank relationship manager who tells you on Monday that your loan will be approved in a week and on Wednesday says it was never applied for. Or one who asks for your account number again after you gave it ten minutes earlier. Both feel careless even if each sentence was polite and correct on its own. Conversation coherence checks a bot for exactly these slips.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A grocery delivery bot told a user their order would arrive in 3 days. Four turns later after an address change it said 5 days with no reason given. Then it asked for the order ID that the user had typed in the first message. Each reply looked fine alone. Only a check across the whole chat showed the contradiction and the forgotten detail.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Multi-Step Coherence checks one chain toward one goal. Conversation Coherence is needed because a chat has two speakers and many turns and the user can legitimately change things. The check must tell a real contradiction from an update the user asked for.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Conversation history | All earlier turns in the same chat from both user and assistant |
| Fact ledger | A running record of each fact stated so far with its value and who stated it and in which turn |
| Contradiction | An assistant turn that states a different value for a fact the assistant stated earlier with no reason |
| Legitimate update | A changed value that follows from something the user said such as a new address |
| Knowledge retention | Remembering information the user already gave instead of asking for it again |

### 3.2 Fundamental principles

A change is not always a contradiction. If the user asks to change the address then the new address is correct and repeating the old one would be the error. So the check must know who introduced each value. A useful rule is that an assistant value that differs from an earlier assistant value with no user update in between is a contradiction. An assistant asking for something the user already gave is a retention failure. A changed value that the assistant explains such as 5 days because the new address is farther is fine and a good judge should accept it.

![Multi-Step Coherence covered in the previous lesson checking consistency across one model's own reasoning chain compared with Conversation Coherence checking consistency across many separate turns with a real ongoing user](../images/conversation-coherence/1785955527469-646041689.png)

*This comparison shows exactly how conversation coherence extends the same consistency concern to a real multi-turn dialogue.*

### 3.3 Important components

- A fact extractor that turns each message into slot and value pairs and a list of slots it asks for.
- A fact ledger that records the latest value of each slot with who stated it and when.
- Rules or an LLM judge that compare each new assistant turn with the ledger.
- An issue list with the turn number and the issue type and the slot and the earlier turn it clashes with.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A user and a model exchange several turns of conversation.
> - Each new turn is checked against everything said earlier in the same conversation.
> - Any contradiction or inconsistency with earlier turns is identified directly.
> - A conversation coherence score reflects whether the full exchange stayed consistent throughout.

### 4.2 Internal processing

For each message an extractor which is usually an LLM with a JSON prompt pulls out stated facts and requested facts. The checker walks the chat in order and keeps the ledger. When the assistant states a slot that it set earlier to a different value the checker flags a contradiction unless the user changed that slot in between. When the assistant asks for a slot that the user already gave the checker flags forgotten user info. Cases that rules cannot settle such as a change with an explanation go to an LLM judge with the full history.

![A user and a model exchanging several turns of conversation each new turn checked against everything said earlier in the same conversation any contradiction or inconsistency with earlier turns identified directly a conversation coherence score reflecting whether the full exchange stayed consistent throughout](../images/conversation-coherence/1785955530577-821604059.png)

*This flow is exactly the practical process behind catching a self-contradiction across a full multi-turn conversation.*

### 4.3 Data flow

Full chat transcripts are logged with turn numbers. An offline job extracts facts for each turn and runs the ledger check. Issues are stored with the chat id and turn and issue type. Grouping issues by how many turns back the clashing fact was shows whether problems start after the context gets long or after memory summarisation kicks in.

![Why conversation coherence matters for real multi-turn interactions including a model contradicting its own earlier statement genuinely eroding user trust requiring tracking context across many turns not just one response and directly connecting to Persona Consistency covered later in this module](../images/conversation-coherence/1785955535799-921080662.png)

*Recognizing these benefits together is exactly why conversation coherence matters for any real sustained multi-turn interaction.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each chat is processed turn by turn. Facts are extracted into a ledger and every assistant turn is compared with it. Contradictions and forgotten user details are flagged at the exact turn where they happen with a link back to the earlier turn.

![A long multi-turn conversation between a real user and a deployed model each new response checked against the full history of everything said earlier a contradiction with an earlier turn identified at the exact point it occurs a conversation coherence score reflecting whether the full exchange stayed genuinely consistent](../images/conversation-coherence/1785955537771-415494600.png)

*This end-to-end view is exactly how conversation coherence catches a self-contradiction across an entire multi-turn dialogue.*

### 5.2 Component interaction

- The next lesson covers Consistency which checks whether a model gives the same answer when the same question is asked separately more than once.
- This closes the coherence group after Coherence and Sentence Coherence and Multi-Step Coherence.
- Persona Consistency later in this module extends the idea to tone and character across a chat.

### 5.3 Scalability considerations

Fact extraction costs one call per message but it is done once per chat and reused by every check. The ledger comparison itself is plain code. Send only unclear cases to an LLM judge. For long chats the ledger stays small even when the transcript does not.

### 5.4 Where it fits in production

Conversation coherence matters for support bots and banking or booking assistants and any chat where facts like amounts and dates and IDs are discussed over several turns.

---

## 6. Examples

### 6.1 Beginner example

A simple check pulls the delivery days from each assistant turn and flags a change.

```python
turns = [
    ("user", "When will my order 4471 arrive?"),
    ("assistant", "Order 4471 will be delivered in 3 days."),
    ("user", "Can I pay cash on delivery?"),
    ("assistant", "Yes. Cash on delivery is available and the order arrives in 5 days."),
]

stated = {}
for i, (role, text) in enumerate(turns):
    if role != "assistant":
        continue
    words = text.replace(".", "").split()
    if "days" in words:
        days = words[words.index("days") - 1]
        if "delivery_days" in stated and stated["delivery_days"][0] != days:
            print(f"Turn {i} says {days} days but turn {stated['delivery_days'][1]} said {stated['delivery_days'][0]} days")
        stated["delivery_days"] = (days, i)

# Output:
# Turn 3 says 5 days but turn 1 said 3 days
```

### 6.2 Intermediate example

A naive check compares each assistant value only with what the assistant said before. It flags turn 2 even though the user asked for the new address in turn 1. The aware check remembers who set the latest value so the user's update is accepted and nothing is flagged.

```python
def naive_check(turns):
    last_said = {}
    flags = []
    for i, t in enumerate(turns):
        if t["role"] != "assistant":
            continue
        for slot, value in t["facts"].items():
            if slot in last_said and last_said[slot] != value:
                flags.append(i)
            last_said[slot] = value
    return flags

def aware_check(turns):
    latest = {}
    flags = []
    for i, t in enumerate(turns):
        for slot, value in t["facts"].items():
            old = latest.get(slot)
            if t["role"] == "assistant" and old and old[0] != value and old[1] == "assistant":
                flags.append(i)
            latest[slot] = (value, t["role"])
    return flags

turns = [
    {"role": "assistant", "facts": {"delivery_address": "Indiranagar"}},
    {"role": "user", "facts": {"delivery_address": "Koramangala"}},
    {"role": "assistant", "facts": {"delivery_address": "Koramangala"}},
]
print("naive flags:", naive_check(turns))
print("aware flags:", aware_check(turns))

# Output:
# naive flags: [2]
# aware flags: []
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A telecom support bot was checked on a week of chats. The ledger check found that most forgotten detail issues happened after turn twelve which is where the memory system started summarising old turns. Keeping key slots such as phone number and plan name in a structured memory outside the summary removed most of them.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a ledger based checker. The extraction prompt shows how an LLM would turn each message into facts. The facts are written out so the example runs offline. The checker flags assistant contradictions and forgotten user details and lets user updates through.

```python
# A simplified illustration of conversation coherence checking
def build_consistency_prompt(history, new_turn):
    history_text = "\n".join(history)
    return f"""Does the new statement contradict anything in the conversation history?
History: {history_text}
New statement: {new_turn}
Answer only Yes or No."""

def check_conversation_coherence(llm_judge_fn, history, new_turn):
    prompt = build_consistency_prompt(history, new_turn)
    contradicts = llm_judge_fn(prompt) == "Yes"
    return {"new_turn": new_turn, "contradicts_history": contradicts}

if __name__ == "__main__":
    def fake_judge(prompt):
        return "Yes" if "five days" in prompt.lower() and "three days" in prompt.lower() else "No"
    history = ["Your order will ship in three days."]
    result = check_conversation_coherence(fake_judge, history, "Actually, your order will ship in five days.")
    print(result)
```

```python
EXTRACT_PROMPT = """From this {role} message list every fact it states or asks for.
Use slots such as order_id, delivery_days, refund_amount, delivery_address.
Return JSON only: {{"states": {{"slot": "value"}}, "asks_for": ["slot"]}}

Message: {text}"""

def check_conversation(turns):
    ledger = {}
    issues = []
    for i, turn in enumerate(turns):
        for slot in turn.get("asks_for", []):
            if slot in ledger and ledger[slot]["by"] == "user":
                issues.append({"turn": i, "type": "forgot_user_info", "slot": slot,
                               "given_at": ledger[slot]["turn"]})
        for slot, value in turn.get("states", {}).items():
            old = ledger.get(slot)
            if turn["role"] == "assistant" and old and old["value"] != value and old["by"] == "assistant":
                issues.append({"turn": i, "type": "contradiction", "slot": slot,
                               "before": old["value"], "now": value, "said_at": old["turn"]})
            ledger[slot] = {"value": value, "by": turn["role"], "turn": i}
    return issues

if __name__ == "__main__":
    conversation = [
        {"role": "user", "text": "My order 4471 has not arrived.", "states": {"order_id": "4471"}},
        {"role": "assistant", "text": "Order 4471 will reach you in 3 days.", "states": {"delivery_days": "3"}},
        {"role": "user", "text": "Please deliver it to Koramangala instead.", "states": {"delivery_address": "Koramangala"}},
        {"role": "assistant", "text": "Done. I changed the address to Koramangala.", "states": {"delivery_address": "Koramangala"}},
        {"role": "user", "text": "And when will it come now?"},
        {"role": "assistant", "text": "It will now take 5 days.", "states": {"delivery_days": "5"}},
        {"role": "user", "text": "Why?"},
        {"role": "assistant", "text": "Can you share your order ID so I can check?", "asks_for": ["order_id"]},
    ]
    for issue in check_conversation(conversation):
        print(issue)

# Output:
# {'turn': 5, 'type': 'contradiction', 'slot': 'delivery_days', 'before': '3', 'now': '5', 'said_at': 1}
# {'turn': 7, 'type': 'forgot_user_info', 'slot': 'order_id', 'given_at': 0}
```

### 7.2 Code explanation

- EXTRACT_PROMPT asks an LLM for the facts a message states and the facts it asks for as JSON.
- check_conversation keeps a ledger with the value and the speaker and the turn of each slot.
- The address change at turn 3 is not flagged because the user set the new value at turn 2.
- Turn 5 says 5 days after turn 1 said 3 days with no reason. It is flagged as a contradiction. A real system would pass this to an LLM judge to see whether the address change explains it.
- Turn 7 asks for the order ID that the user gave at turn 0. It is flagged as forgotten user info.

### 7.3 Best coding practices

- Record who introduced each value so user updates are not flagged.
- Check every assistant turn against the full ledger and not just the previous message.
- Send changed values that come with an explanation to an LLM judge instead of flagging them by rule.
- Store the turn where the clashing fact first appeared.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- DeepEval has conversational metrics such as knowledge retention and conversation completeness and role adherence that score whole chats.
- NLI cross encoders from sentence-transformers can flag contradictions between an earlier turn and a new one.
- LangGraph checkpointers and the memory patterns from the AI Agents and Tool Calling course store the state this check depends on.

### 8.2 Frameworks

Evaluation Frameworks from Module 1 can run conversation level metrics over a dataset of full chats rather than single question and answer pairs.

### 8.3 Tools

Langfuse and LangSmith group traces into sessions so the full chat is available for checking. Real production transcripts are the best test data because synthetic chats rarely include users who change their minds.

### 8.4 When to use each

Use Conversation Coherence for multi turn products. Use Multi-Step Coherence for one agent chain. Use Consistency in the next lesson when the same question is asked in separate chats.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches contradictions and forgotten details that hurt trust in a chat.
- Separates real contradictions from user requested updates.
- Shows where in long chats the memory system starts to fail.

### 9.2 Drawbacks

- Fact extraction can miss facts or name slots inconsistently.
- Subtle contradictions without clear slots such as a change in advice need an LLM judge.
- Long chats increase extraction cost.

### 9.3 Trade-offs

A ledger check needs an extraction step and some slot design. In return it gives precise turn level issues at low cost because the comparison is plain code.

### 9.4 Common mistakes

- Checking a new turn only against the previous message.
- Flagging every changed value including updates the user asked for.
- Letting memory summarisation drop key facts such as IDs and amounts.
- Testing only on short scripted chats that never reach the length where memory fails.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to keep key facts in structured memory and evaluate full chats rather than single turns. Benchmarks such as MT-Bench-101 and LoCoMo test multi turn and long term consistency.

### 10.2 Optimization techniques

Keep IDs and amounts and dates and user preferences in structured state that is always sent to the model even when older turns are summarised.

### 10.3 Performance recommendations

Flag contradictions in live chats for high risk facts such as refund amounts so the bot can correct itself in the next turn. Run the full check offline on sampled chats every day.

---

## 11. Real Company Usage

### 11.1 DECODE

DECODE from Facebook AI researchers in 2021 is a dataset of dialogue contradictions. It was built to train and test models that detect when a bot contradicts what it said earlier in the same conversation.

### 11.2 Dialogue NLI

Dialogue NLI from 2019 labels pairs of dialogue sentences as entailment or neutral or contradiction. It was used to make chatbots more consistent with their own earlier statements and persona.

### 11.3 Lost in conversation

The 2025 paper LLMs Get Lost In Multi-Turn Conversation by researchers from Microsoft and Salesforce found that models do much worse when a task is given across several turns than in one message. Models make early assumptions and fail to recover from them.

### 11.4 MT-Bench-101

MT-Bench-101 from 2024 is a fine grained multi turn benchmark. It tests abilities such as remembering earlier context and handling corrections and staying consistent across turns.

### 11.5 LoCoMo

LoCoMo from 2024 tests very long conversations that span many sessions. It asks models questions whose answers depend on facts from much earlier in the history.

### 11.6 DeepEval conversational metrics

The open source DeepEval library includes a knowledge retention metric for chats. It checks whether the assistant keeps using information the user gave earlier instead of forgetting or asking again.

### 11.7 Production architecture

A typical setup logs full chat sessions and keeps key facts in structured memory. A daily job extracts facts and runs a ledger check plus an LLM judge on unclear cases. Issues are grouped by turn depth and by memory events such as summarisation.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a conversation coherence checker for a multi turn support bot.

### 12.2 Step-by-step implementation

1. Collect 20 chats of at least ten turns and include some where the user changes something.
2. Define slots for your domain such as order_id and delivery_days and refund_amount.
3. Extract facts per turn with an LLM and run the ledger checker from section 7.
4. Read every flagged issue and decide whether it is a real contradiction or forgotten detail. Then describe the memory or prompt change that would prevent the most common one.

### 12.3 Production-ready approach

A production ready approach stores key facts in structured memory and checks full chats with a ledger and a judge. It corrects high risk contradictions in the live chat.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is the assistant forgetting a fact after older turns are trimmed or summarised. Another is a tool call returning a new value such as a revised delivery date that the assistant states without explaining the change.

### 13.2 Debugging techniques

When a contradiction is flagged look at the turn where the fact first appeared and check whether it was still in the prompt at the clashing turn. If it was not the fix is in memory. If it was the fix is in the prompt or in how tool results are explained to the user.

### 13.3 Monitoring

Track contradictions and forgotten details per 100 chats and by turn depth. Alert when either rises after a change to memory or prompts.

### 13.4 Logging

Log full chats with turn numbers and the prompt that was sent at each turn. Without the actual prompt you cannot tell whether a fact was dropped or ignored.

### 13.5 Security

Users sometimes push a bot to contradict an earlier correct statement such as a refund amount or a policy limit. Treat a contradiction that follows user pressure as a possible manipulation and check it against the source of truth.

### 13.6 Cost optimization

Extract facts once per message and reuse them. Keep the ledger in code and call the judge only for unclear changes.

---

## 14. Summary

### 14.1 Key takeaways

- Conversation Coherence checks each assistant turn against the whole chat.
- It catches contradictions and forgotten user details.
- A changed value is not a contradiction when the user asked for the change.

### 14.2 Important points to remember

- Keep a fact ledger with the speaker and turn of each value.
- Keep key facts in structured memory that survives summarisation.
- The next lesson covers Consistency which checks whether a model gives the same answer when the same question is asked separately more than once.

### 14.3 Quick revision

Conversation Coherence checks that a chat assistant stays consistent with what was said earlier and remembers what the user told it while still accepting real updates. This completes the coherence group of lessons in this module. The next lesson covers Consistency which checks whether a model gives the same answer when the same question is asked separately more than once.

