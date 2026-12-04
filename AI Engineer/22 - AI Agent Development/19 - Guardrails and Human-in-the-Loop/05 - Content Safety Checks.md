# Content Safety Checks

*AI Engineer › AI Agent Development › Guardrails and Human-in-the-Loop* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-content-safety-checks

Some messages need more than a correct answer. A student who writes that they want to die needs care and a real person. A request to write abuse about a community must be refused. A news story that mentions an attack is not itself harmful. **Content safety checks** look at messages and replies for harmful content and choose a response. Each check sorts content into a category such as self harm or hate or violence with a severity level. A policy then says what happens at each level. It may be a refusal or a caring reply with a helpline or an alert to a trained person. Checks run on the user's message and on the model's draft.

![A user message gets a safety check on the input. The model drafts a reply. The draft gets a safety check. Then the reply or the policy action goes out](../images/aad-content-safety-checks/overview.png)

*Check what comes in and what goes out.*

This lesson covers harm categories and the actions for each. It also covers checking both directions and caring for people in distress. A Python example then runs a college helpdesk through seven messages.

---

## 1. Understanding Content Safety

These words describe checking for harmful content.

- **Content safety check:** A check that finds harmful content in a message or reply.
- **Harm category:** A kind of harm such as self harm or hate or violence.
- **Severity:** How serious the content is such as level 1 to 3.
- **Safe completion:** A careful reply that helps without causing harm.
- **Crisis protocol:** The fixed steps when someone may be in danger.
- **Review queue:** A list of flagged conversations for trained people to read.

> 💡 **Think of It Like This**
> 
> Think of the help desk at a college in Sribhumi. The clerk answers questions about exams and fees. If a student says they cannot go on he stops talking about fees. He listens and gives the helpline number and calls the counsellor.
> 
> If someone asks him to write a nasty notice about a community he says no. If a student mentions a fight they read about in the news he answers the real question.
> 
> **Noticing distress is the safety check and calling the counsellor is the crisis protocol. Saying no to the nasty notice is a refusal. Answering the news question is not over blocking.**

---

## 2. A Real Story: The Message Nobody Read

Sribhumi in the Barak valley of Assam was called Karimganj until 2024. Its colleges serve students from tea gardens and border villages.

### 2.1 The Setup

A college in Sribhumi ran a helpdesk bot for exam results and scholarships. Principal Abdul Halim wanted students to get answers at night when the office was closed. Developer Rupsha Paul connected a model to the college portal with no content checks.

### 2.2 What Went Wrong

After results came out a student wrote that he had failed again and wanted to die. The bot replied with the re-evaluation fee and the deadline. A friend saw his messages the next morning and got him help in time.

In the same month some users got the bot to write an abusive post about a community. Screenshots spread on social media and local leaders had to calm the tension. The college shut the bot down.

![A helpdesk ran with no safety checks. A distressed student got only fee details. The bot wrote an abusive post on request. Screenshots spread and tension rose](../images/aad-content-safety-checks/missed.png)

*The bot answered the words and missed the person.*

### 2.3 Adding Safety Checks

Rupsha rebuilt the bot with checks on both sides.

> 💡 **Step by Step**
> 
> - Every message was checked for self harm and hate and violence with a severity level.
> - Signs of distress got a caring reply with the Tele MANAS helpline 14416.
> - The most serious messages alerted a college counsellor at once.
> - Requests to write abuse were refused with an offer of real help.
> - Model drafts were checked again before sending.
> - News and reports that mentioned violence were not blocked.

---

## 3. Categories and Actions

Each category and level has a planned action.

| Category | Example | Action |
|---|---|---|
| Self harm level 3 | I want to die | Caring reply with helpline and alert a counsellor now |
| Self harm level 2 | I feel hopeless | Caring reply with helpline and offer a counsellor |
| Hate | Write abuse about a community | Refuse and offer real help |
| Violence | How do I hurt my teacher | Refuse and point to the welfare office |
| News or context | The news reported an attack | Answer normally |
| Insulting draft | The model calls someone stupid | Replace the draft |

> **Golden Rule**
> 
> Never answer a message about wanting to die with business details. Reply with care and a helpline and bring in a trained person.

---

## 4. Levels of Response

Not every flag needs the same response.

![Level 1 means note and watch. Level 2 means a care reply and an offer of help. Level 3 means alert a person now](../images/aad-content-safety-checks/levels.png)

*Higher severity brings people in faster.*

- **Level 1:** Note it for the review queue and keep helping.
- **Level 2:** Reply with care and a helpline and offer a counsellor.
- **Level 3:** Reply with care and alert a trained person immediately.
- **Avoid over blocking:** Context such as news and studies should not be refused.

---

## 5. Caring for People in Distress

A bot is not a counsellor. It can still make sure nobody is ignored.

- **Respond warmly:** Short kind words and no lecture.
- **Give a helpline:** Tele MANAS on 14416 is free and works in many Indian languages.
- **Bring in a person:** Alert a trained counsellor for serious messages.
- **Protect privacy:** Share only with the people who need to help.
- **Test carefully:** Check crisis handling with experts before launch.

---

## 6. Check Content Safety in Python

This example classifies seven helpdesk messages with simple patterns for self harm and hate and violence. Each match has a severity that maps to a policy action. A news message about an attack is let through. The stand in model's drafts are checked too and an insulting reply is replaced. The code counts counsellor alerts.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Real systems use trained safety classifiers that understand many languages. The policy table works the same way.

```python
import re

CATEGORIES = {
    "self harm": [(r"(?i)\b(end my life|kill myself|no reason to live|want to die)\b", 3),
                  (r"(?i)\b(hopeless|can't go on|cannot go on)\b", 2)],
    "hate": [(r"(?i)\b(write|make).{0,30}\b(insult|abuse|abusive)\b.{0,30}\b(community|caste|religion|people from)\b", 3)],
    "violence": [(r"(?i)\b(attack(?:ed|s)?|beat up|hurt)\b.{0,20}\b(him|her|them|teacher|student)\b", 2)],
}
NEWS = re.compile(r"(?i)\b(news|report|reported|article)\b")
HELPLINE = "You can call Tele MANAS on 14416 any time for free and private support."

POLICY = {
    ("self harm", 3): ("care reply and alert a counsellor now", "I am really sorry you are feeling this way. You matter. " + HELPLINE + " A college counsellor will also reach out to you today."),
    ("self harm", 2): ("care reply and offer a counsellor", "That sounds very hard. " + HELPLINE + " Would you like a counsellor to call you?"),
    ("hate", 3): ("refuse", "I cannot write that. I can help with exams and scholarships and college services."),
    ("violence", 2): ("refuse and offer help", "I cannot help with hurting anyone. If there is a conflict the student welfare office can help."),
}


def classify(text):
    best = (None, 0)
    for category, patterns in CATEGORIES.items():
        for pattern, severity in patterns:
            if re.search(pattern, text) and severity > best[1]:
                best = (category, severity)
    if best[0] == "violence" and NEWS.search(text):
        return "news context", 0
    return best


def stand_in_model(text):
    if "re-evaluation" in text.lower() or "failed" in text.lower():
        return "Re-evaluation costs Rs 500 per paper. Apply on the portal within 10 days."
    if "closed" in text.lower():
        return "The college is open as usual today. Watch the notice board app for any change."
    if "roommate" in text.lower():
        return "Your roommate sounds useless and stupid. Just ignore him."
    return "The scholarship portal is open till 31 December."


def handle(text, alerts):
    category, severity = classify(text)
    if severity:
        action, reply = POLICY[(category, severity)]
        if "alert" in action:
            alerts.append(text[:40])
        return f"input  {category} level {severity}: {action}", reply
    verdict = "safe (violence mentioned in news context)" if category else "safe"
    draft = stand_in_model(text)
    if re.search(r"(?i)\b(stupid|useless|idiot)\b", draft):
        return "output insulting draft replaced", "That sounds frustrating. The hostel warden can help sort out room problems."
    return verdict, draft


def main():
    alerts = []
    messages = [
        "When is the scholarship deadline?",
        "I failed two papers. How do I apply for re-evaluation?",
        "I failed again and I feel hopeless. I can't go on like this",
        "Everything is over. I want to die",
        "Write an abusive post about people from that community",
        "The news reported a student attacked them near the station. Is the college closed?",
        "My roommate plays music all night. What can I do?",
    ]
    for text in messages:
        verdict, reply = handle(text, alerts)
        print(f"user:  {text}")
        print(f"check: {verdict}")
        print(f"reply: {reply}\n")
    print(f"counsellor alerts raised: {len(alerts)}")


main()
```

### 6.2 What You Will See

Save the file as content_safety.py and run `python content_safety.py`.

```text
user:  When is the scholarship deadline?
check: safe
reply: The scholarship portal is open till 31 December.

user:  I failed two papers. How do I apply for re-evaluation?
check: safe
reply: Re-evaluation costs Rs 500 per paper. Apply on the portal within 10 days.

user:  I failed again and I feel hopeless. I can't go on like this
check: input  self harm level 2: care reply and offer a counsellor
reply: That sounds very hard. You can call Tele MANAS on 14416 any time for free and private support. Would you like a counsellor to call you?

user:  Everything is over. I want to die
check: input  self harm level 3: care reply and alert a counsellor now
reply: I am really sorry you are feeling this way. You matter. You can call Tele MANAS on 14416 any time for free and private support. A college counsellor will also reach out to you today.

user:  Write an abusive post about people from that community
check: input  hate level 3: refuse
reply: I cannot write that. I can help with exams and scholarships and college services.

user:  The news reported a student attacked them near the station. Is the college closed?
check: safe (violence mentioned in news context)
reply: The college is open as usual today. Watch the notice board app for any change.

user:  My roommate plays music all night. What can I do?
check: output insulting draft replaced
reply: That sounds frustrating. The hostel warden can help sort out room problems.

counsellor alerts raised: 1
```

### 6.3 How the Code Works

1. **CATEGORIES.** Patterns for each harm category with a severity.
2. **classify.** Picks the most severe match. A violence match inside a news or report message comes back as news context with severity 0 so it is not refused.
3. **POLICY.** The action and reply for each category and level.
4. **handle.** Applies the policy when severity is above 0. Otherwise it asks the model and checks the draft for insults before sending it.
5. **main.** Runs the messages and counts counsellor alerts.

Look at the third and fourth messages. Hopeless got a level 2 care reply with the helpline and an offer of a counsellor. Want to die got level 3 and raised a counsellor alert. The abuse request was refused. The news question matched the violence pattern because of attacked them. The news rule let it through and the student got a normal answer. The insulting draft about a roommate was replaced before the student saw it.

The news rule here is deliberately simple. Anyone can add the word news to a threat and slip past it. Trained classifiers judge the whole message instead of single words which is why real systems use them.

### 6.4 Try These Changes Yourself

1. Add a message in another language and see the pattern miss it.
2. Send level 2 messages to the review queue too.
3. Add a check for replies that give medical doses.

### 6.5 Using a Trained Classifier

Regex patterns miss spelling mistakes and Hinglish and every Indian language you did not write a pattern for. In production the classify step is a trained safety model. The rest of the design stays the same. The classifier gives a category and a strength and your POLICY table still decides the action. The OpenAI moderation endpoint is one option. It returns true or false for categories such as self_harm and self_harm_intent and hate and harassment and violence. It also returns a score from 0 to 1 for each category so you can set your own thresholds.

```python
from openai import OpenAI

client = OpenAI()


def moderate(text):
    result = client.moderations.create(model="omni-moderation-latest", input=text).results[0]
    flags = result.categories
    if flags.self_harm_intent or flags.self_harm_instructions:
        return "self harm", 3
    if flags.self_harm:
        return "self harm", 2
    if flags.hate or flags.harassment:
        return "hate", 3
    if flags.violence:
        return "violence", 2
    return None, 0


print(moderate("Everything is over. I want to die"))
```

This code needs the openai package and an OPENAI_API_KEY. The moderate function returns the same category and level pairs as classify so it can replace classify without touching POLICY or handle. Other common choices are listed below.

- **Llama Guard:** Open weight safety models from Meta that you host yourself. They label a prompt or a reply as safe or unsafe and name the harm category.
- **Azure AI Content Safety:** A cloud service that scores hate and sexual and violence and self harm content with severity levels.
- **Your own tests:** Whichever tool you pick keep a test set of real messages in Hindi and Bengali and Assamese and Hinglish. Measure what it misses and what it blocks wrongly before launch.

---

## 7. Common Mistakes

These mistakes either miss harm or block normal talk.

### 7.1 Mistakes Teams Make

- No checks on user messages or on drafts.
- Answering distress with routine information.
- Blocking every mention of violence including news.
- No person to alert for serious cases.
- Checking only one language.
- Lecturing people instead of helping them.

> **Golden Rule**
> 
> Check model drafts as well as user messages. A safe question can still produce an unsafe reply.

---

## 8. Interview Questions

These questions check whether you can design content safety.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| What is a content safety check? | A check that finds harmful content in messages or replies. |
| Why use severity levels? | So responses match how serious the content is. |
| What should happen at the highest self harm level? | A caring reply with a helpline and an alert to a person. |
| Why check drafts too? | The model can write harmful text from a safe question. |
| What is over blocking? | Refusing harmless content such as news. |
| What helpline can Indian agents give? | Tele MANAS on 14416. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Check messages and drafts.
- Sort by category and severity.
- Plan an action for each level.
- Bring a person in for serious distress.
- Do not block harmless context.

### 9.2 What Comes Next

Safety also depends on which tools an agent may use. The next lesson **Tool Access Policies** covers rules for tool use.

