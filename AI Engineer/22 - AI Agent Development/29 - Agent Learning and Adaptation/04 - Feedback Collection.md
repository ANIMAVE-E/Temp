# Feedback Collection

*AI Engineer › AI Agent Development › Agent Learning and Adaptation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-feedback-collection

Learning from users depends on the feedback you collect. Ask too often and people stop answering. Ask with long forms and only the angriest users reply. Store a rating without the conversation and the prompt version and nobody can tell what it was about. **Feedback collection** is the design of how and when and from whom an agent gathers signals. Good collection asks for one small action at a natural moment from a sample of users. It tags every answer with the run and topic and version. It also uses implicit signals that need no question at all such as a user asking the same thing again.

![The chat ends. One tap is asked of a sample of users. The answer is tagged with version and topic and run id. Implicit signals are added. Everything is stored for review](../images/aad-feedback-collection/overview.png)

*Small asks with rich context.*

This lesson covers when to ask and what to ask and what to store. It also covers bias in who replies. A Python example then compares a long survey with a single tap for a wage helpline.

---

## 1. Understanding Feedback Collection

These words describe how signals are gathered.

- **Response rate:** The share of people asked who actually answer.
- **Survey fatigue:** People ignoring requests because they are asked too often.
- **Response bias:** When those who answer differ from those who do not.
- **Sampling:** Asking only some users so the rest are not bothered.
- **Context tags:** The run id and topic and version saved with feedback.
- **Implicit signal:** Behaviour that hints at satisfaction without asking.

> 💡 **Think of It Like This**
> 
> Think of a ration shop in Alipurduar that wants to know if people are happy. One week the shopkeeper hands every customer a two page form after each item. Almost nobody fills it in except a few who are upset.
> 
> The next week he asks one customer in four a single question at the counter as they leave. Happy or not. He also notices who comes back twice the same day to complain.
> 
> **The single question is a one tap ask. Asking one in four is sampling. People coming back twice is an implicit signal.**

---

## 2. A Real Story: The Five Question Survey

Alipurduar is a district in North Bengal at the foot of the Himalayas. It is home to many tea gardens and the Jaldapara and Buxa forests.

### 2.1 The Setup

A tea workers union in Alipurduar ran a helpline agent that answered questions about wages and leave and ration cards. Union leader Bimal Oraon wanted to know whether workers found it useful. Developer Puja Lohar added a survey with five questions after every message from the agent.

### 2.2 What Went Wrong

Workers chatted on basic phones during short breaks. Few had time for a long form each time the agent spoke. Three percent answered and most of those had a complaint. The union saw a satisfaction rate of thirty percent and nearly shut the helpline down.

Answers also had no link to the chat or the topic so nobody could see what to fix.

![Five questions after every message. Most workers ignored it. Only angry users answered. The numbers painted a false picture](../images/aad-feedback-collection/survey.png)

*Asking badly gives misleading answers.*

### 2.3 Asking Better

Puja redesigned how the helpline gathered feedback.

> 💡 **Step by Step**
> 
> - The survey became one tap at the end of the chat.
> - Only one worker in four was asked so others were not bothered.
> - Each answer was saved with the chat id and topic and prompt version.
> - Long chats with repeated questions were counted as a quiet sign of trouble.
> - A free text box appeared only after a thumbs down.
> - The union read the tagged results each month.

---

## 3. What to Store

A rating with no context is almost useless.

![A feedback record holds the rating or choice and a comment if any and the prompt and model version and the topic and run id](../images/aad-feedback-collection/record.png)

*Context makes feedback actionable.*

| Field | Why It Matters |
|---|---|
| Run id | Open the exact conversation |
| Topic | Group feedback to find weak areas |
| Prompt and model version | Compare versions fairly |
| Rating or choice | The signal itself |
| Comment | The reason in the user's words |

> **Golden Rule**
> 
> Save the run id and version with every rating. Without them you cannot tell which answer or which release the user was judging.

---

## 4. When and How to Ask

Timing and effort decide who answers.

- **At a natural end:** After the task is done and not after each message.
- **One action:** A thumbs up or down or a pick between two answers.
- **Sampled:** Ask a share of users and rotate who is asked.
- **Optional detail:** Ask for words only after a negative tap.
- **Respect privacy:** Tell users how feedback is used and do not store more personal data than you need. In India the Digital Personal Data Protection Act 2023 requires clear notice and consent for personal data.

---

## 5. Implicit Signals

Behaviour speaks even when users do not.

| Signal | Likely Meaning |
|---|---|
| Same question asked again | The answer missed |
| Very long chat | The user is struggling |
| Asking for a person | The agent could not help |
| Copying or saving the answer | The answer was useful |
| Leaving mid task | Confusion or a slow reply |

---

## 6. Collecting Feedback in Python

This example simulates 2000 workers using a helpline. About three in four are happy and unhappy workers send more messages. The first design asks a long survey after every message and happy workers rarely reply. The second asks one tap at the end to one worker in four and tags each answer. Both estimates are compared with the true share of happy workers. Chat length is then checked as an implicit signal.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. The seeds are fixed.

```python
import random

USERS = 2000


def make_users(seed):
    rng = random.Random(seed)
    users = []
    for i in range(USERS):
        happy = rng.random() < 0.72
        users.append({"id": i, "happy": happy, "messages": rng.randint(2, 6) if happy else rng.randint(4, 9)})
    return users


def long_survey(users, rng):
    answers = []
    asked = 0
    for u in users:
        for _ in range(u["messages"]):
            asked += 1
            chance = 0.015 if u["happy"] else 0.06
            if rng.random() < chance:
                answers.append({"user": u["id"], "happy": u["happy"], "version": None, "topic": None})
    return asked, answers


def one_tap(users, rng):
    answers = []
    asked = 0
    for u in users:
        if u["id"] % 4 != 0:
            continue
        asked += 1
        chance = 0.30 if u["happy"] else 0.38
        if rng.random() < chance:
            answers.append({"user": u["id"], "happy": u["happy"], "version": "prompt-v7", "topic": "wages"})
    return asked, answers


def implicit(users):
    long = [u for u in users if u["messages"] >= 6]
    short = [u for u in users if u["messages"] < 6]
    unhappy = lambda group: sum(not u["happy"] for u in group) / len(group)
    return len(long), unhappy(long), unhappy(short)


def report(name, asked, answers, users):
    true_rate = sum(u["happy"] for u in users) / len(users)
    measured = sum(a["happy"] for a in answers) / len(answers)
    people = len({a["user"] for a in answers})
    tagged = sum(1 for a in answers if a["version"]) / len(answers)
    print(f"{name}")
    print(f"  times asked         {asked}")
    print(f"  answers received    {len(answers)} from {people} people  ({len(answers) / asked:.1%})")
    print(f"  measured happy      {measured:.0%}   true happy {true_rate:.0%}   error {abs(measured - true_rate):.0%}")
    print(f"  answers with version and topic  {tagged:.0%}")


def main():
    users = make_users(3)
    rng = random.Random(8)
    report("Five question survey after every message", *long_survey(users, rng), users)
    print()
    report("One tap at the end for one user in four", *one_tap(users, rng), users)
    print()
    n, long_rate, short_rate = implicit(users)
    print(f"Implicit signal from all {len(users)} chats with no question asked")
    print(f"  chats with 6 or more messages {n}   unhappy {long_rate:.0%}   unhappy in shorter chats {short_rate:.0%}")


main()
```

### 6.2 What You Will See

Save the file as feedback_collection.py and run `python feedback_collection.py`.

```text
Five question survey after every message
  times asked         9214
  answers received    281 from 254 people  (3.0%)
  measured happy      30%   true happy 74%   error 45%
  answers with version and topic  0%

One tap at the end for one user in four
  times asked         500
  answers received    153 from 153 people  (30.6%)
  measured happy      68%   true happy 74%   error 6%
  answers with version and topic  100%

Implicit signal from all 2000 chats with no question asked
  chats with 6 or more messages 618   unhappy 57%   unhappy in shorter chats 12%
```

### 6.3 How the Code Works

1. **make_users.** Creates workers who are happy or not with chat lengths to match.
2. **long_survey.** Asks after every message with happy workers far less likely to reply.
3. **one_tap.** Asks a quarter of the workers once and tags the answer with version and topic.
4. **report.** Compares the measured happy share with the true one.
5. **implicit.** Compares unhappy shares in long and short chats.

Look at the long survey. It asked over nine thousand times and got 3 percent replies. It measured 30 percent happy when the truth was 74 percent. The one tap design asked only 500 times and got about 31 percent replies. Its estimate of 68 percent was much closer and every answer carried a version and topic. Long chats had 57 percent unhappy workers against 12 percent in short ones. The one tap estimate is still 6 points low. Unhappy workers in the code reply a little more often than happy ones so some response bias remains. Sampling cures fatigue but not bias. Check the estimate against implicit signals or weight answers by how likely each group is to reply.

### 6.4 Try These Changes Yourself

1. Ask every worker the one tap and compare the error.
2. Make happy and unhappy workers equally likely to reply.
3. Flag chats with eight or more messages for review.

---

## 7. Common Mistakes

These mistakes give too little feedback or the wrong kind.

### 7.1 Mistakes Teams Make

- Asking after every message.
- Long forms on small screens.
- No run id or version saved with ratings.
- Trusting a low response rate as the full picture.
- Ignoring behaviour that hints at trouble.
- Not telling users how feedback is used.

> **Golden Rule**
> 
> Check who answered before trusting the result. A low response rate often means only the unhappy or the very happy replied.

---

## 8. Interview Questions

These questions check whether you can design feedback collection.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is survey fatigue? | People ignoring requests because they are asked too often. |
| What is response bias? | Those who answer differ from those who do not. |
| When should an agent ask for feedback? | At a natural end of the task. |
| What context should be saved? | Run id and topic and version. |
| Give an implicit signal. | The user asks the same question again. |
| Why sample users? | To get answers without bothering everyone. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Ask once at the end with one tap.
- Sample users to avoid fatigue.
- Tag every answer with run and version.
- Use behaviour as a quiet signal.
- Watch who replies before trusting numbers.

### 9.2 What Comes Next

Feedback can also be stored and reused directly. The next lesson **Memory-Based Adaptation** covers changing behaviour through what the agent remembers.

