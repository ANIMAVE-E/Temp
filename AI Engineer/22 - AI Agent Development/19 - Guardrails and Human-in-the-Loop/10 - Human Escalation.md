# Human Escalation

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-human-escalation

No agent can handle everything. A customer reporting a gas leak needs a person and safety steps at once. A customer who asks for a person should get one. A customer the bot has failed three times should not have to try a fourth time. **Human escalation** decides when to hand a conversation to a person and how to do it well. A good handoff passes a short summary so the customer does not repeat everything. It goes to the desk that can help. Outside office hours it books a callback instead of leaving the customer alone. Emergencies skip every queue.

![Emergency words or a request for a person or three failures in a row or an upset customer who is stuck all lead to handing the conversation to a person](../images/aad-human-escalation/overview.png)

*Know when the bot should step aside.*

This lesson covers the triggers for escalation and what a warm handoff contains. It also covers after hours handling. A Python example then runs four gas distributor conversations through an escalation check.

---

## 1. Understanding Escalation

These words describe handing conversations to people.

- **Human escalation:** Passing a conversation from the agent to a person.
- **Trigger:** A sign that escalation is needed such as an emergency word.
- **Warm handoff:** A handoff that passes context so the customer need not repeat.
- **Handoff summary:** A short record of who the customer is and what happened.
- **Routing:** Sending the conversation to the desk with the right skills.
- **Callback:** A booked call back when no person is available now.

> 💡 **Think of It Like This**
> 
> Think of the front desk at a gas agency in Sivasagar. The clerk books refills all day. When a caller says the kitchen smells of gas he stops at once. He tells them to close the regulator and calls the safety mechanic with the address.
> 
> When an angry customer has explained a billing problem twice he walks them to the accounts desk. He tells the accountant the story so the customer does not have to start again.
> 
> **Stopping at the gas smell is an emergency trigger. Walking them over is escalation and telling the story is the warm handoff with a summary.**

---

## 2. A Real Story: The Refill Menu

Sivasagar in upper Assam was the capital of the Ahom kingdom. Today it is a busy district town where most homes cook on LPG.

### 2.1 The Setup

An LPG distributor in Sivasagar ran a chat agent for refill bookings and complaints. Owner Dipankar Buragohain wanted the phone lines freed for deliveries. Developer Rashmi Rekha Dowarah built a bot that handled bookings well but had no way to reach a person.

### 2.2 What Went Wrong

One evening a customer wrote that the kitchen smelled of gas. The bot did not understand and showed the refill menu again. She typed that she wanted to talk to a person and the bot kept offering menu options.

The family waited about 40 minutes before a neighbour called the emergency number. Luckily nobody was hurt. Other customers who did reach staff found they had to explain everything again from the start.

![A gas smell was reported to the bot. The bot offered the refill menu again. The request for a person was ignored. The family waited 40 minutes](../images/aad-human-escalation/loop.png)

*The bot had no way to step aside.*

### 2.3 Handing Over Well

Rashmi added escalation with clear triggers.

> 💡 **Step by Step**
> 
> - Words about a gas smell or leak or fire triggered safety steps and the 1906 helpline at once.
> - Those chats went straight to the safety desk at any hour.
> - A request for a person was always honoured.
> - Three failed replies in a row or an upset customer led to a person.
> - Each handoff carried a summary and went to the right desk.
> - Outside office hours other chats got a booked callback.

---

## 3. When to Escalate

Each trigger has a clear response.

| Trigger | Example | Response |
|---|---|---|
| Emergency | Smell of gas in the kitchen | Safety steps and helpline and safety desk now |
| Asked for a person | Talk to a person please | Hand over now |
| Repeated failure | Three misunderstood messages | Hand over now |
| Upset and stuck | Third time and useless service | Hand over now |
| High stakes | Legal threats or complaints about staff | Hand over to a supervisor |
| Low confidence | The agent is unsure of the answer | Offer a person |

Keyword patterns are a starting point and they miss a lot. People misspell words or type Assamese and Hindi words in English letters or describe a leak without using the word gas. Production agents usually add a classifier or the model's own judgement on top of the patterns. Let those extra checks add escalations. Never let them cancel an escalation that a safety pattern already triggered.

> **Golden Rule**
> 
> Always honour a request to talk to a person. Keeping someone in a bot loop after they ask for a human destroys trust faster than any wrong answer.

---

## 4. A Warm Handoff

Escalation is only helpful if the person can pick up where the bot left off.

![A trigger fires. Safety steps are given if urgent. A summary is packed. The chat is routed to the right desk. A person takes over and the bot goes quiet](../images/aad-human-escalation/handoff.png)

*Pass the story along with the customer.*

- **Summary:** Customer id and topic and reason and the last few messages.
- **Route by topic:** Billing to accounts and delivery to dispatch and emergencies to safety.
- **Tell the customer:** Who will help and roughly when.
- **Bot goes quiet:** Once a person takes over the bot stops replying.

---

## 5. After Hours and Back Again

People are not always available. Escalation must still lead somewhere.

- **Emergencies at any hour:** Safety desks and helplines never close.
- **Callbacks:** Book a time instead of saying try again tomorrow.
- **Keep the summary:** The morning team sees the full context.
- **Return path:** After the person resolves it the bot can resume routine help.
- **Review escalations:** Common reasons show what the bot should learn to handle.

---

## 6. Escalate Conversations in Python

This example checks four conversations for escalation triggers. One reports a gas smell and gets safety steps and the safety desk. One fails three times on a billing question. One is an upset customer at night who gets a morning callback. The last simply asks for a person. Each handoff prints the summary passed to staff.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. 1906 is the LPG emergency helpline in India.

```python
import re

EMERGENCY = re.compile(r"(?i)\b(gas leak|gas smell|smell(s|ed|ing)? of gas|leaking|fire)\b")
ASK_HUMAN = re.compile(r"(?i)\b(talk to (a )?(person|human|someone)|call me|real person)\b")
ANGRY = re.compile(r"(?i)\b(useless|fed up|third time|angry|cheated)\b")
TEAMS = {"emergency": "safety desk", "billing": "accounts desk", "delivery": "delivery desk"}
OFFICE_HOURS = range(9, 19)


class Chat:
    def __init__(self, customer, hour):
        self.customer, self.hour, self.turns, self.failed = customer, hour, [], 0

    def topic(self):
        text = " ".join(t for t, _ in self.turns).lower()
        if EMERGENCY.search(text):
            return "emergency"
        return "billing" if "bill" in text or "charged" in text else "delivery"

    def decide(self, text, bot_understood):
        self.turns.append((text, bot_understood))
        self.failed = 0 if bot_understood else self.failed + 1
        if EMERGENCY.search(text):
            return "urgent", "possible gas leak"
        if ASK_HUMAN.search(text):
            return "now", "customer asked for a person"
        if self.failed >= 3:
            return "now", "bot failed three times in a row"
        if ANGRY.search(text) and self.failed >= 1:
            return "now", "customer is upset and the bot is not helping"
        return None, ""

    def handoff(self, reason):
        team = TEAMS[self.topic()]
        summary = {"customer": self.customer, "reason": reason, "topic": self.topic(),
                   "last_messages": [t for t, _ in self.turns[-3:]], "bot_failures": self.failed}
        if self.topic() != "emergency" and self.hour not in OFFICE_HOURS:
            return f"after hours: callback booked for 9 AM with the {team}", summary
        return f"passed to the {team} with a summary so the customer need not repeat", summary


def run(customer, hour, turns):
    chat = Chat(customer, hour)
    print(f"{customer} at {hour}:00")
    for text, understood in turns:
        level, reason = chat.decide(text, understood)
        print(f"  user: {text}")
        if level == "urgent":
            print("  bot:  Please close the regulator and open windows. Do not switch anything on or off. Call 1906 now.")
        if level:
            where, summary = chat.handoff(reason)
            print(f"  escalate ({reason}): {where}")
            print(f"  summary: {summary}")
            return
        print("  bot:  (answers)" if understood else "  bot:  Sorry I did not understand.")


def main():
    run("C-5521", 14, [("Book a refill for tomorrow", True), ("There is a smell of gas in the kitchen", False)])
    run("C-6610", 11, [("Why was I charged twice", False), ("I mean the bill for November", False), ("The bill shows two refills", False)])
    run("C-7012", 21, [("My cylinder did not come", False), ("This is the third time. Useless service", False)])
    run("C-8150", 16, [("Talk to a person please", True)])


main()
```

### 6.2 What You Will See

Save the file as escalation.py and run `python escalation.py`.

```text
C-5521 at 14:00
  user: Book a refill for tomorrow
  bot:  (answers)
  user: There is a smell of gas in the kitchen
  bot:  Please close the regulator and open windows. Do not switch anything on or off. Call 1906 now.
  escalate (possible gas leak): passed to the safety desk with a summary so the customer need not repeat
  summary: {'customer': 'C-5521', 'reason': 'possible gas leak', 'topic': 'emergency', 'last_messages': ['Book a refill for tomorrow', 'There is a smell of gas in the kitchen'], 'bot_failures': 1}
C-6610 at 11:00
  user: Why was I charged twice
  bot:  Sorry I did not understand.
  user: I mean the bill for November
  bot:  Sorry I did not understand.
  user: The bill shows two refills
  escalate (bot failed three times in a row): passed to the accounts desk with a summary so the customer need not repeat
  summary: {'customer': 'C-6610', 'reason': 'bot failed three times in a row', 'topic': 'billing', 'last_messages': ['Why was I charged twice', 'I mean the bill for November', 'The bill shows two refills'], 'bot_failures': 3}
C-7012 at 21:00
  user: My cylinder did not come
  bot:  Sorry I did not understand.
  user: This is the third time. Useless service
  escalate (customer is upset and the bot is not helping): after hours: callback booked for 9 AM with the delivery desk
  summary: {'customer': 'C-7012', 'reason': 'customer is upset and the bot is not helping', 'topic': 'delivery', 'last_messages': ['My cylinder did not come', 'This is the third time. Useless service'], 'bot_failures': 2}
C-8150 at 16:00
  user: Talk to a person please
  escalate (customer asked for a person): passed to the delivery desk with a summary so the customer need not repeat
  summary: {'customer': 'C-8150', 'reason': 'customer asked for a person', 'topic': 'delivery', 'last_messages': ['Talk to a person please'], 'bot_failures': 0}
```

### 6.3 How the Code Works

1. **EMERGENCY and ASK_HUMAN and ANGRY.** Patterns for the main triggers.
2. **Chat.decide.** Counts failures in a row and checks each trigger after every message.
3. **Chat.topic.** Works out the topic from the conversation for routing.
4. **Chat.handoff.** Builds the summary and routes it or books a callback after hours.
5. **run.** Plays a conversation and stops at the first escalation.

Look at the first chat. The gas smell got safety steps and went to the safety desk in the middle of a refill booking. The billing chat escalated after three failures with all three messages in the summary. The night time complaint got a 9 AM callback. The request for a person was honoured at once.

### 6.4 Try These Changes Yourself

1. Run the gas leak chat at 23 hours and check it still goes to the safety desk.
2. Lower the failure limit to two and see which chats change.
3. Add a legal threat trigger that routes to a supervisor.

---

## 7. Common Mistakes

These mistakes leave people stuck with a bot.

### 7.1 Mistakes Teams Make

- No way to reach a person at all.
- Ignoring requests for a human.
- Handing over without a summary.
- Sending every escalation to one general queue.
- Treating emergencies like normal requests.
- Leaving after hours chats with no callback.

> **Golden Rule**
> 
> Treat emergency words as the highest trigger at every hour. Give safety steps first and then bring in a person.

---

## 8. Interview Questions

These questions check whether you can design escalation.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| When should an agent escalate? | Emergencies and requests for a person and repeated failure and upset users. |
| What is a warm handoff? | A handoff that passes context so the user need not repeat. |
| What goes in a handoff summary? | Who the user is and the topic and reason and recent messages. |
| Why route by topic? | So the desk with the right skills picks it up. |
| What happens after hours? | Emergencies still go through and others get a callback. |
| What should the bot do after handoff? | Stay quiet while the person helps. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Escalate on emergencies and requests and repeated failure.
- Give safety steps first in emergencies.
- Pass a summary and route to the right desk.
- Book callbacks after hours.
- Review escalations to improve the bot.

### 9.2 What Comes Next

Before acting the agent should check it understood. The next lesson **Action Confirmation** covers confirming with the user.

