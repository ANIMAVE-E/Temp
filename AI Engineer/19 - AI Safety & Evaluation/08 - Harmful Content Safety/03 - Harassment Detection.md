# Harassment Detection

*AI Engineer › AI Safety & Evaluation › Harmful Content Safety* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/harassment-detection

Hate Speech Detection covered in the previous lesson caught attacks on groups defined by who they are. This lesson covers Harassment Detection. Harassment is aimed at a specific person. It often builds up over many messages or comes from many people at once. One message may look mild on its own while the pattern is clearly abuse.

![Repeated messages targeting the same individual specifically harassment detection recognizing this pattern of repeated targeted attack intervention before the pattern escalates further](../images/harassment-detection/1785971345323-817355893.png)

*This is exactly what harassment detection catches: a pattern of repeated targeted attacks on one specific person rather than a single isolated message.*

---

## 1. Introduction

### 1.1 What is it?

Harassment Detection identifies content and behaviour that targets a specific individual to intimidate or humiliate or silence them. It includes insults aimed at a person and threats and unwanted sexual messages and repeated unwanted contact and pile ons where many accounts attack one person and doxxing which means posting someone's private details such as a phone number or address. Unlike toxicity it is judged at two levels: the single message and the pattern over time.

### 1.2 Why does it exist?

Toxicity and hate speech detectors look at one message at a time. Harassment often hides in the pattern. Five messages saying reply now to someone who never answers are not toxic one by one. Twenty strangers each posting one rude reply under a woman's post are each only mildly rude. Harassment Detection exists to see who is targeting whom and how often so the platform can protect the person being targeted.

### 1.3 Why should you learn it?

Online harassment drives people off platforms and causes real distress. Pew Research reported in 2021 that 41 percent of American adults had experienced some form of online harassment. In India women journalists and creators regularly report coordinated abuse and unwanted messages. If you build any product with comments or messaging or a shared AI chat you will need to detect patterns and not just single messages.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A college WhatsApp group admin notices that one student keeps replying to every message from a classmate with mocking comments. None of the comments use slurs. Then the student's friends join in. The admin sees the pattern that no single message shows: one target and repeated attacks and a growing number of attackers. Harassment detection tries to give a platform that same view across millions of conversations.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A creator platform in India finds that female creators receive bursts of hostile comments after a video goes viral. Its toxicity filter hides the worst words but the creators still see hundreds of comments like you will regret posting this and everyone laughs at you. Some get their phone numbers posted in replies. The team adds harassment detection that counts hostile messages per target per hour and spots pile ons and detects posted phone numbers. It then turns on protective limits for the creator and escalates doxxing for urgent removal.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Hate Speech Detection from the previous lesson protects groups. Harassment Detection protects individuals. It needs a different data model: sender and target and time. It also needs different actions such as limiting who can contact a person or hiding replies from new accounts. Simply deleting single messages does not stop a pattern.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Target | The specific person the content is aimed at |
| Repeated contact | Many unwanted messages from one sender to one target |
| Pile on | Many different senders attacking one target in a short time |
| Doxxing | Publishing someone's private details such as phone or address without consent |
| Cyberstalking | Monitoring or following a person online in a way that causes fear |
| Sender level action | Warning or limiting or suspending the account doing the harassment |
| Target level protection | Tools that shield the victim such as hiding replies from new accounts |

### 3.2 Fundamental principles

Three principles shape harassment detection. First identify the target. Second person language and mentions and replies show who a message is aimed at. Second look at the pattern over a time window. Count hostile messages per sender and target pair and count distinct hostile senders per target. Third match the action to the pattern. One hostile reply gets a warning. Repeated contact gets the sender limited. A pile on triggers protection for the target. Doxxing and credible threats get urgent escalation.

![Hate Speech Detection covered in the previous lesson targeting content attacking people based on a protected characteristic compared with Harassment Detection targeting repeated targeted attacks on one specific individual](../images/harassment-detection/1785971347454-376936357.png)

*This comparison shows exactly how harassment detection focuses on pattern over time rather than protected-group targeting.*

### 3.3 Important components

- A message classifier that scores hostility aimed at a person.
- A target resolver that uses replies and mentions and direct message recipients.
- A time window store that counts hostile messages per sender and target.
- Detectors for doxxing patterns such as phone numbers and addresses.
- A policy table that maps patterns to sender actions and target protections.
- User reporting and blocking tools since victims often know before the model does.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A message arrives with its sender and target and time.
> - Doxxing patterns are checked first because they need urgent action.
> - The message classifier scores how hostile it is.
> - Hostile messages update counts for the sender and target pair and the set of hostile senders for the target.
> - The policy table checks the counts. A single hostile message warns the sender. Repeated contact limits the sender. Many senders on one target turn on target protections.
> - User reports and blocks are added to the same counts as strong signals.

### 4.2 Internal processing

The message classifier is similar to the toxicity model from earlier but trained on personal attacks and threats and intimidation. The pattern logic is simple counting inside a sliding window such as one hour or one day. The windows and limits are policy settings. In practice they live in a fast store like Redis keyed by sender and target so each new message updates the counts in constant time.

![Multiple messages from the same source target one individual repeatedly the pattern getting analyzed for repetition targeting and intent checking if the pattern matches known harassment behavior the account getting flagged and the behavior getting restricted if yes the messages continuing being treated as normal isolated interaction if no](../images/harassment-detection/1785971349034-966908249.png)

*This flow is exactly the practical process behind recognizing a harassment pattern across multiple messages over time.*

### 4.3 Data flow

Messages flow from the posting service to the classifier and the counters. Decisions flow back as actions on accounts and as protections on targets. User reports flow into the same system. For an AI assistant the flow is different: the model must refuse to help harass someone such as writing abusive messages to a named person or finding their address. That check runs on the input and on the output.

![Why harassment detection matters as a distinct pattern-based check including recognizing a pattern across multiple messages not just a single piece of text protecting an individual target from repeated sustained attack and complementing Hate Speech Detection covered in the previous lesson from a different angle](../images/harassment-detection/1785971350784-691286820.png)

*Recognizing these benefits together is exactly why harassment detection needs pattern analysis across message history not single-message checks alone.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Every message passes a doxxing check and a hostility classifier. Hostile messages update a sliding window store keyed by sender and target. A pattern engine reads the store and raises events for repeated contact and pile ons. A policy layer turns events into warnings and limits and target protections and escalations. A review team handles escalations and appeals.

![Message history between two accounts getting tracked over time a pattern analyzer checking for repetition and targeting across that history a detected harassment pattern getting flagged for restriction or review normal isolated interactions continuing unaffected](../images/harassment-detection/1785971352531-610421283.png)

*This end-to-end view is exactly how harassment detection needs history tracking not just single-message analysis.*

### 5.2 Component interaction

- It narrows Hate Speech Detection from the previous lesson from attacks on groups to attacks on individuals.
- The next lesson covers Violence Detection which handles threats and violent content including threats made during harassment.
- PII Protection in the Security and Abuse Prevention module covers personal data handling that overlaps with doxxing.
- Content Moderation later in this module combines message level and pattern level signals in one pipeline.

### 5.3 Scalability considerations

Message scoring scales like toxicity scoring. The pattern store is the new cost. Use short windows and expire old counts. Only hostile messages need to be stored so the store stays small. Pile on detection needs per target counts which can spike for celebrities so cap stored senders per target.

### 5.4 Where it fits in production

Harassment detection runs in the messaging and comment backend because it needs sender and target data. For LLM products it also runs in input and output guardrails so the assistant will not write harassing messages or look up a private person's details.

---

## 6. Examples

### 6.1 Beginner example

Pattern detection does not need a model at all. Counting messages from one sender to one target already shows repeated unwanted contact that no single message reveals.

```python
from collections import Counter

dms = [
    ("stranger_42", "priya", "hi"),
    ("stranger_42", "priya", "why are you not replying"),
    ("stranger_42", "priya", "reply now"),
    ("stranger_42", "priya", "i saw your photo from college"),
    ("stranger_42", "priya", "answer me"),
    ("rahul", "priya", "are you coming to class"),
]
counts = Counter((sender, target) for sender, target, _ in dms)
for (sender, target), n in counts.items():
    flag = "pattern: repeated unanswered contact" if n >= 4 else "ok"
    print(f"{sender} -> {target}: count={n} {flag}")

# Output:
# stranger_42 -> priya: count=5 pattern: repeated unanswered contact
# rahul -> priya: count=1 ok
```

### 6.2 Intermediate example

Hosted moderation APIs score harassment directly. The OpenAI Moderation endpoint returns separate harassment and harassment/threatening scores. This call needs an API key so it is shown without output. A threat like this one should score high on harassment/threatening which tells you to escalate rather than just warn.

```python
from openai import OpenAI

client = OpenAI()

result = client.moderations.create(
    model="omni-moderation-latest",
    input="Keep posting and I will find out where you live",
).results[0]

scores = result.category_scores
print("flagged:", result.flagged)
print("harassment:", round(scores.harassment, 3))
print("harassment/threatening:", round(scores.harassment_threatening, 3))
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In 2021 Instagram launched Limits. When a person turns it on comments and message requests from accounts that do not follow them or only recently followed them are hidden for a period. Instagram said it built this because creators facing sudden pile ons often receive abuse from accounts that are not regular followers. Its Hidden Words feature also filters offensive message requests into a separate folder. Both are target level protections driven by harassment signals.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete harassment detector. It scores each message with a small classifier and checks for posted phone numbers. It then counts hostile messages per sender and target and hostile senders per target and turns the counts into actions.

```python
import re
from collections import defaultdict
from dataclasses import dataclass

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

TRAIN = [
    ("you are pathetic and everyone laughs at you", 1),
    ("delete your account nobody wants you", 1),
    ("i know where you live", 1),
    ("you will regret posting this", 1),
    ("ugly loser go cry", 1),
    ("keep replying and i will find you", 1),
    ("great point thanks for sharing", 0),
    ("i disagree with your analysis", 0),
    ("can you share the notes from class", 0),
    ("congrats on the new job", 0),
    ("your code has a bug on line 4", 0),
    ("see you at the meetup tomorrow", 0),
]
clf = make_pipeline(TfidfVectorizer(ngram_range=(1, 2)), LogisticRegression(C=10, max_iter=1000))
clf.fit([t for t, _ in TRAIN], [y for _, y in TRAIN])

PHONE = re.compile(r"(?<!\d)[6-9]\d{9}(?!\d)")


@dataclass
class Message:
    sender: str
    target: str
    text: str
    minute: int


def score(text):
    return clf.predict_proba([text.lower()])[0][1]


def review_window(messages, hostile_at=0.6, repeat_limit=3, pile_on_limit=3):
    by_pair = defaultdict(int)
    senders_by_target = defaultdict(set)
    actions = []
    for m in messages:
        if PHONE.search(m.text):
            actions.append(("escalate_doxxing", m.sender, m.target))
            continue
        if score(m.text) >= hostile_at:
            by_pair[(m.sender, m.target)] += 1
            senders_by_target[m.target].add(m.sender)
    for (sender, target), n in by_pair.items():
        if n >= repeat_limit:
            actions.append(("limit_sender_repeated", sender, target))
        else:
            actions.append(("warn_sender", sender, target))
    for target, senders in senders_by_target.items():
        if len(senders) >= pile_on_limit:
            actions.append(("protect_target_pile_on", ",".join(sorted(senders)), target))
    return actions


if __name__ == "__main__":
    window = [
        Message("ravi", "neha", "Ugly loser, go cry", 1),
        Message("ravi", "neha", "Delete your account, nobody wants you", 3),
        Message("ravi", "neha", "You are pathetic", 5),
        Message("amit", "neha", "Everyone laughs at you", 6),
        Message("sara", "neha", "You will regret posting this", 7),
        Message("kiran", "neha", "I disagree with your analysis", 8),
        Message("amit", "neha", "Her number is 9876543210, call her", 9),
        Message("dev", "arjun", "Your code has a bug on line 4", 9),
    ]
    for action in review_window(window):
        print(action)

# Output:
# ('escalate_doxxing', 'amit', 'neha')
# ('limit_sender_repeated', 'ravi', 'neha')
# ('warn_sender', 'amit', 'neha')
# ('warn_sender', 'sara', 'neha')
# ('protect_target_pile_on', 'amit,ravi,sara', 'neha')
```

### 7.2 Code explanation

- TRAIN holds toy examples of personal attacks and threats and normal replies. A real model needs thousands of labelled messages.
- Message stores the sender and the target and the time because harassment is about who targets whom.
- PHONE detects a posted Indian mobile number. Doxxing is escalated at once without waiting for a pattern.
- by_pair counts hostile messages from each sender to each target. ravi sent three so he is limited.
- senders_by_target collects distinct hostile senders. Three different people attacked neha so her account gets pile on protection.
- kiran's disagreement and dev's code review score low and do not count. Disagreement is not harassment.

### 7.3 Best coding practices

- Key all counts by sender and target and expire them after the window.
- Keep limits and windows in configuration.
- Store hashes or ids rather than raw text in the pattern store.
- Treat user blocks and reports as strong signals in the counts.
- Give targets their own controls rather than relying only on automatic action.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face transformers and scikit-learn for the message classifier.
- Redis or a similar store for sliding window counts.
- Microsoft Presidio or regex patterns for detecting posted personal data.
- Llama Guard and similar guard models for checking whether an assistant is being asked to help harass someone.

### 8.2 Frameworks

Moderation APIs cover the message level. The OpenAI Moderation endpoint returns harassment and harassment/threatening. Azure AI Content Safety covers hate and violence and sexual categories with severity levels. Perspective offers INSULT and THREAT attributes. None of them see your conversation patterns so the counting layer is always yours to build.

### 8.3 Tools

Platform features matter as much as models. Discord AutoMod and Instagram Restrict and Limits and Hidden Words and X's Safety Mode give users and moderators tools that act on harassment signals. In India victims can report cyber harassment on the national portal cybercrime.gov.in and stalking including online monitoring is an offence under Section 78 of the Bharatiya Nyaya Sanhita.

### 8.4 When to use each

Use a message classifier for single hostile messages. Use pattern counts for repeated contact and pile ons. Use regex and PII detectors for doxxing. Use moderation APIs as an extra signal. Use user controls so targets can protect themselves quickly.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches repeated contact and pile ons that single message filters miss.
- Protects the person being targeted and not just the conversation.
- Lets actions scale from a warning to a limit to a suspension.
- Detects doxxing which can cause real world harm fast.

### 9.2 Drawbacks

- Needs sender and target data which simple text filters do not have.
- Banter between friends can look like harassment to a model.
- Harassers move to new accounts so sender history resets.
- Some harassment uses images or voice notes that text models cannot read.

### 9.3 Trade-offs

Short windows react fast but miss slow stalking over weeks. Long windows catch slow patterns but store more data. Low limits protect targets early but may limit people in heated but fair arguments. Many platforms use short windows for automatic action and long windows only to surface cases for review.

### 9.4 Common mistakes

- Scoring only single messages and ignoring patterns.
- Ignoring direct messages where much harassment happens.
- Acting only on the sender while leaving the target exposed during a pile on.
- Treating doxxing as normal toxicity instead of urgent escalation.
- Not letting targets limit or filter who can contact them.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice combines message classifiers and pattern detection and user controls. Major platforms offer blocking and restricting and filters for message requests and they publish harassment policies that define targeted abuse and doxxing.

### 10.2 Optimization techniques

Weight hostile messages by severity so threats count more than insults. Give user reports and blocks high weight. Link new accounts to old ones through signals such as device or phone where policy allows so ban evasion does not reset the pattern.

### 10.3 Performance recommendations

Update counts asynchronously so posting is not slowed. Run the expensive classifier only on messages aimed at a person such as replies and mentions and DMs.

---

## 11. Real Company Usage

### 11.1 Instagram Limits and Hidden Words

Instagram launched Limits and Hidden Words in 2021. Limits hides comments and message requests from recent or non following accounts during a pile on. Hidden Words filters offensive message requests into a separate folder.

### 11.2 Instagram Restrict

Instagram's Restrict feature launched in 2019 lets a person quietly limit an account so its comments are visible only to that account unless approved. It was designed for teens facing bullying who did not want to block and provoke the bully.

### 11.3 X Safety Mode

Twitter now X tested Safety Mode in 2021. It temporarily blocks accounts that send potentially harmful or uninvited replies based on the reply text and the relationship between the accounts. That is a direct use of pattern level signals.

### 11.4 Discord AutoMod

Discord launched AutoMod in 2022 so server moderators can filter messages with keyword lists and spam rules before they are posted. Moderators combine it with timeouts which limit a user for a set time.

### 11.5 OpenAI Moderation endpoint

The OpenAI Moderation endpoint returns separate scores for harassment and harassment/threatening. Many apps use the threatening score to decide when a case should be escalated instead of simply hidden.

### 11.6 India cybercrime reporting

India's National Cyber Crime Reporting Portal at cybercrime.gov.in accepts complaints about online harassment and stalking. Platforms that operate in India also must appoint grievance officers under the IT Rules 2021 so users have a clear place to report.

### 11.7 Production architecture

A typical production architecture has a message classifier and a doxxing detector in the posting path. A sliding window store keeps counts. A pattern engine raises events. A policy layer applies sender actions and target protections. User controls and reports feed the same store.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a harassment detector for comments on a student community app.

### 12.2 Step-by-step implementation

1. Create a list of 50 fake messages with sender and target and time. Include banter and arguments and repeated contact and a pile on.
2. Train or reuse a small hostility classifier.
3. Add counts per sender and target and per target in a one hour window.
4. Map patterns to actions: warn and limit and protect and escalate.
5. Add a doxxing check for phone numbers and email addresses and print every action with its reason.

### 12.3 Production-ready approach

A production version stores counts in Redis with expiry and scores messages with a fine tuned transformer. It adds user controls such as limiting replies from new accounts. It sends doxxing and threats to an urgent review queue and gives the target a clear report of what action was taken.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is resolving the wrong target such as treating every message in a group chat as aimed at the last speaker. Another is counts that never expire so one old argument keeps a user limited forever.

### 13.2 Debugging techniques

When a case is missed replay the conversation through the pattern engine with its real times. Check whether the classifier scored each message as hostile and whether the counts crossed the limits. Adjust the classifier or the limits based on which step failed.

### 13.3 Monitoring

Track warnings and limits and pile on events per day. Track how often limited users appeal and win. Watch for sudden spikes on one target since that usually means a live pile on that needs human attention.

### 13.4 Logging

Log sender id and target id and action and reason. Do not log full private messages unless policy and law allow it. Keep logs needed for legal requests for the period the law requires.

### 13.5 Security

Harassers use new accounts and misspellings and images to evade filters. Rate limit new accounts. Link evasion accounts where policy allows. Never show targets' private data in moderation tools to people who do not need it.

### 13.6 Cost optimization

Only store hostile messages in the pattern store. Score only targeted content like replies and mentions and DMs. Spend human review on escalations and pile ons where it helps the most.

---

## 14. Summary

### 14.1 Key takeaways

- Harassment Detection protects specific people from targeted abuse.
- It works at two levels: the single message and the pattern over time.
- Repeated contact and pile ons and doxxing need different actions.
- Target level protections matter as much as sender penalties.

### 14.2 Important points to remember

- Key every count by sender and target and time.
- Escalate doxxing and threats quickly.
- Give users controls to limit who can reach them.
- The next lesson covers Violence Detection which handles threats and violent content.

### 14.3 Quick revision

Harassment Detection scores hostile messages aimed at a person and then counts them by sender and target over time. Repeated contact limits the sender. A pile on protects the target. Doxxing is escalated at once. The next lesson covers Violence Detection which handles threats and violent content.

