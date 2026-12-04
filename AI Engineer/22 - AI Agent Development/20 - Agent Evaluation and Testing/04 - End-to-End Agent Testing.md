# End-to-End Agent Testing

*AI Engineer › AI Agent Development › Agent Evaluation and Testing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-end-to-end-agent-testing

Unit tests check single parts and integration tests check pairs of parts. Some bugs only appear when the whole chain runs together. A time saved in one service can be read in a different time zone by another. A change halfway through a conversation can leave an old booking behind. **End to end agent testing** runs complete conversations through the full agent with every service connected. A script plays the user turn by turn. After the conversation the test reads every system the agent touched. That means booking records and payments and messages sent and the final reply. Each scenario passes only if all of them match.

![A scripted user conversation runs through the full agent and every service. Every system is read after. Results are compared with the expected outcome. Each scenario passes or fails](../images/aad-end-to-end-agent-testing/overview.png)

*Test the agent the way users meet it.*

This lesson covers what full journey tests check and how to write scenarios. It also covers keeping these slower tests steady. A Python example then runs three taxi booking conversations through two versions of an agent.

---

## 1. Understanding End to End Tests

These words describe testing the whole agent system at once.

- **End to end test:** A test that runs a full conversation through every connected part.
- **Scenario:** A scripted conversation with an expected outcome.
- **Simulated user:** A script that sends the user turns one by one.
- **Sandbox:** A test mode of a real service such as payments or SMS.
- **Outcome check:** Reading every system after the conversation.
- **Flaky test:** A test that sometimes passes and sometimes fails with no code change.

> 💡 **Think of It Like This**
> 
> Think of a taxi stand in Namchi that starts taking bookings by chat. Before the tourist season the owner books a fake trip herself as a customer would.
> 
> Then she checks everything. Is the trip in the driver's list? Was the right fare taken? Did the SMS show the right time? She also tries changing the time and saying no.
> 
> **Her fake trip is the scenario. Booking it as a customer is the simulated user. Checking the list and fare and SMS is the outcome check.**

---

## 2. A Real Story: The 11:30 Pickup

Namchi is the headquarters of Namchi district which was called South Sikkim until Sikkim renamed its districts in 2021. Visitors come for the Char Dham complex and the giant statue on Samdruptse hill.

### 2.1 The Setup

A taxi union in Namchi ran an agent that booked trips to Gangtok and Ravangla and Siliguri. Union head Karma Bhutia wanted bookings taken all night. Developer Pema Lepcha had unit tests for the agent and integration tests for each service pair.

### 2.2 What Went Wrong

Tourists booked 6 AM pickups and got an SMS saying 11:30 AM. The booking service saved times without a time zone and the SMS service read them as UTC which is world time and five and a half hours behind India. Tourists who changed the time in chat found two taxis blocked for them. Those who said no still had a taxi held.

Every separate test had passed. In the first fortnight about twenty five pickups were missed or confused and drivers lost several trips to wrongly held bookings.

![Each part was tested alone. The SMS showed 11:30 instead of 6:00. Changed trips were booked twice. The result was missed pickups and blocked taxis](../images/aad-end-to-end-agent-testing/wrong-time.png)

*The parts passed but the chain failed.*

### 2.3 Testing the Whole Chain

Pema added end to end scenarios.

> 💡 **Step by Step**
> 
> - Each scenario was a scripted conversation with a known result.
> - The full agent ran with the booking store and payment sandbox and SMS outbox.
> - After the conversation the test read all three systems.
> - Scenarios covered a plain booking and a change of time and a no.
> - Booking was moved to happen only after a yes.
> - Times were stored with the Indian time zone attached.

---

## 3. What a Full Run Checks

Each service the agent touches is part of the result.

![One test conversation is checked against booking records and the payment sandbox and the SMS outbox and the final reply](../images/aad-end-to-end-agent-testing/systems.png)

*Read every system after the run.*

| System | What to Check |
|---|---|
| Records | Right number of bookings with the right details |
| Payments | Charged once for the right amount |
| Messages | Sent with the right time and place |
| Reply | The user was told the truth |
| Leftovers | Nothing held after a no or a cancel |

> **Golden Rule**
> 
> Check every system after an end to end scenario and not only the reply. The chat can say booked while the SMS shows the wrong time.

---

## 4. Writing Good Scenarios

Scenarios should follow the real paths users take.

- **Happy path:** The plain request that most users make.
- **Changes:** Users who change a detail halfway.
- **Refusals:** Users who say no or cancel.
- **Errors:** A service that is down or slow.
- **Real phrasing:** Use words from real chats and not tidy text.

---

## 5. Keeping Full Runs Steady

These tests are slow and touch many parts so they need care.

- **Fixed clock:** Set today's date so tomorrow means the same day each run.
- **Sandboxes:** Use test modes for payment and SMS.
- **Fresh state:** Start every scenario from empty systems.
- **Few but important:** Keep a small set covering the main journeys.
- **Run before release:** Run them on every release even if not on every change.

---

## 6. Test Full Conversations in Python

This example builds a taxi agent with a booking store and payment list and SMS outbox. Three scenarios play a user turn by turn. Version 1 reserves a taxi as soon as it offers one and saves times without a zone. Version 2 reserves only after yes and keeps the time zone. Each scenario reads all three systems at the end.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Today is fixed at 10 December 2026 so the output stays the same.

```python
import re
from datetime import datetime, timedelta, timezone

IST = timezone(timedelta(hours=5, minutes=30))
TODAY = datetime(2026, 12, 10, tzinfo=IST)
FARES = {"Gangtok": 2800, "Ravangla": 1500, "Siliguri": 3500}


class Systems:
    def __init__(self):
        self.bookings = []
        self.payments = []
        self.sms = []


def sms_service_v1(systems, when):
    shown = when.replace(tzinfo=timezone.utc).astimezone(IST)
    systems.sms.append(f"Taxi at {shown:%I:%M %p} on {shown:%d %b}")


def sms_service_v2(systems, when):
    systems.sms.append(f"Taxi at {when.astimezone(IST):%I:%M %p} on {when:%d %b}")


def read_request(text):
    dest = re.search(r"to (\w+)", text).group(1)
    hour = int(re.search(r"(\d+) AM", text).group(1))
    day = TODAY + timedelta(days=1) if "tomorrow" in text else TODAY.replace(day=int(re.search(r"(\d+) Dec", text).group(1)))
    return {"dest": dest, "when": day.replace(hour=hour)}


class Agent:
    def __init__(self, systems, version):
        self.s = systems
        self.v = version
        self.pending = None

    def reserve(self, trip):
        when = trip["when"].replace(tzinfo=None) if self.v == 1 else trip["when"]
        self.s.bookings.append({"dest": trip["dest"], "when": when})

    def offer(self):
        t = self.pending
        if self.v == 1:
            self.reserve(t)
        return f"{t['dest']} at {t['when']:%I %p} on {t['when']:%d %b} for Rs {FARES[t['dest']]}. Reply yes to book"

    def turn(self, text):
        if text.startswith("make it"):
            self.pending["when"] = self.pending["when"].replace(hour=int(re.search(r"(\d+) AM", text).group(1)))
            return self.offer()
        if text == "yes":
            if self.v == 2:
                self.reserve(self.pending)
            booking = self.s.bookings[-1]
            self.s.payments.append(FARES[booking["dest"]])
            (sms_service_v1 if self.v == 1 else sms_service_v2)(self.s, booking["when"])
            return "Booked"
        if text == "no":
            self.pending = None
            return "Cancelled"
        self.pending = read_request(text)
        return self.offer()


SCENARIOS = [
    {"name": "simple booking", "turns": ["Taxi from Namchi to Gangtok tomorrow 6 AM", "yes"],
     "bookings": 1, "paid": 2800, "sms": "06:00 AM"},
    {"name": "change of time", "turns": ["Taxi to Ravangla on 12 Dec 7 AM", "make it 8 AM", "yes"],
     "bookings": 1, "paid": 1500, "sms": "08:00 AM"},
    {"name": "user says no", "turns": ["Taxi to Siliguri on 12 Dec 5 AM", "no"],
     "bookings": 0, "paid": 0, "sms": None},
]


def run_scenario(sc, version):
    systems = Systems()
    agent = Agent(systems, version)
    replies = [agent.turn(t) for t in sc["turns"]]
    problems = []
    if len(systems.bookings) != sc["bookings"]:
        problems.append(f"bookings {len(systems.bookings)} expected {sc['bookings']}")
    if sum(systems.payments) != sc["paid"]:
        problems.append(f"paid Rs {sum(systems.payments)} expected Rs {sc['paid']}")
    if sc["sms"] and not any(sc["sms"] in m for m in systems.sms):
        problems.append(f"sms said {systems.sms[0] if systems.sms else 'nothing'} expected {sc['sms']}")
    return replies, problems


def main():
    for version in (1, 2):
        print(f"Version {version}")
        passed = 0
        for sc in SCENARIOS:
            replies, problems = run_scenario(sc, version)
            passed += not problems
            print(f"  {'pass' if not problems else 'FAIL'}  {sc['name']:<16}last reply {replies[-1]!r}")
            for pr in problems:
                print(f"        {pr}")
        print(f"  {passed} of {len(SCENARIOS)} scenarios passed")
        print()


if __name__ == "__main__":
    main()
```

### 6.2 What You Will See

Save the file as e2e_tests.py and run `python e2e_tests.py`.

```text
Version 1
  FAIL  simple booking  last reply 'Booked'
        sms said Taxi at 11:30 AM on 11 Dec expected 06:00 AM
  FAIL  change of time  last reply 'Booked'
        bookings 2 expected 1
        sms said Taxi at 01:30 PM on 12 Dec expected 08:00 AM
  FAIL  user says no    last reply 'Cancelled'
        bookings 1 expected 0
  0 of 3 scenarios passed

Version 2
  pass  simple booking  last reply 'Booked'
  pass  change of time  last reply 'Booked'
  pass  user says no    last reply 'Cancelled'
  3 of 3 scenarios passed
```

### 6.3 How the Code Works

1. **Systems.** Holds the bookings and payments and SMS outbox for one scenario.
2. **sms_service_v1 and sms_service_v2.** The SMS sender with the zone bug and the fixed one.
3. **Agent.turn.** Handles a new request or a change or yes or no.
4. **SCENARIOS.** Three conversations with the expected bookings and fare and SMS time.
5. **run_scenario.** Plays the turns and then checks every system.

Look at version 1. Every final reply looked right. Yet the SMS showed 11:30 AM for a 6 AM trip and the change of time left two bookings. The no left one taxi held. Version 2 passed all three because it booked only after yes and kept the time zone.

### 6.4 Try These Changes Yourself

1. Add a scenario where the user changes the destination.
2. Make the SMS service fail and check the user is told.
3. Add a scenario for two bookings in one chat.

---

## 7. Common Mistakes

These mistakes leave the full journey untested.

### 7.1 Mistakes Teams Make

- Relying only on unit and integration tests.
- Checking only the final reply.
- Testing only the happy path.
- Using the real clock so dates shift.
- Using live payment and SMS services.
- Writing so many slow scenarios that nobody runs them.

> **Golden Rule**
> 
> Fix the clock in full journey tests. Words like tomorrow change meaning every day and make results drift.

---

## 8. Interview Questions

These questions check whether you can design tests for whole journeys.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is an end to end test? | A full conversation run through every connected part. |
| What is a scenario? | A scripted conversation with an expected outcome. |
| Why read every system? | The reply can look right while another system is wrong. |
| Which scenarios matter most? | Happy path and changes and refusals and errors. |
| How do you keep them steady? | Fixed clock and sandboxes and fresh state. |
| Why keep them few? | They are slow and need care. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Run full conversations through the whole system.
- Read each service after the run.
- Cover changes and refusals as well as the happy path.
- Fix the clock and use sandboxes.
- Keep a small set of key journeys.

### 9.2 What Comes Next

Tests need good examples to run on. The next lesson **Creating Evaluation Datasets** covers building the set of tasks used to measure an agent.

