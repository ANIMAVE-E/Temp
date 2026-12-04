# Safety Instructions

*AI Engineer › Prompting & APIs › System Prompt Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/safety-instructions

The previous lesson covered memory instructions. This lesson covers safety instructions: explicit rules in the system prompt that keep an assistant's behaviour safe for your particular product. They sit on top of the safety training the model already has. That training covers the obvious harms. Your instructions cover the risks that only exist in your app.

![An assistant with no explicit safety rules given explicit safety instructions added resulting in the assistant reliably avoiding harmful or inappropriate behavior](../images/safety-instructions/1785882249817-145936054.png)

*Safety instructions add rules for your own product on top of the model's general training.*

---

## 1. Introduction

### 1.1 What is it?

Safety instructions are the part of a system prompt that says what the assistant must refuse and which topics need extra care and when it must hand over to a human. They are written for one application. A UPI payments bot and a school homework helper need very different rules.

### 1.2 Why does it exist?

A model's general training does not know your context. It does not know that your banking bot must never ask for an OTP or that your medicine delivery app must not suggest doses. Without explicit rules the model falls back on generic behaviour. That can be too loose for your risks or too strict for your users.

### 1.3 Why should you learn it?

Every product that puts a model in front of real users needs these rules. Writing them well is a core skill for an AI engineer. Good rules prevent real harm and avoid the opposite problem of an assistant that refuses ordinary requests.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new employee at a bank branch goes through the bank's general training. The branch manager still tells them the local rules on day one: never share a customer's balance over the phone and send every fraud complaint to the fraud desk. Safety instructions are those local rules for an assistant.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team in Gurugram launched a support assistant for its UPI payments app. Within a week users had asked it to help them get into a relative's account and to make a payment screenshot look real. The model's general training refused some of these requests and helped with others. Adding explicit rules for these exact risks made the behaviour consistent.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Safety instructions define what safe behaviour means for your product. Prompt security (Module 9) then defends those rules against users who try to trick the model into ignoring them. You need the rules before you can defend them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Safety instructions | Explicit rules for one application that say what to refuse and what to handle with care and when to escalate |
| Refusal | A short clear decline of an unsafe request ideally with a safe alternative |
| Handle with care | A sensitive topic the assistant should engage with gently instead of refusing (such as a user in distress) |
| Escalation | Handing a risky or sensitive case to a human instead of letting the assistant decide alone |
| Over-refusal | Refusing safe and legitimate requests because the rules are too broad |

### 3.2 Fundamental principles

Implicit safety relies only on the model's built in training. Explicit safety instructions add rules for your application. Good rules have three parts: what not to do and why and what to do instead. 'Never ask for a UPI PIN or OTP because no genuine support agent needs them. If a user offers one tell them not to share it' works far better than 'be safe'.

![Implicit safety relying only on the model's built-in training compared with explicit safety instructions adding specific application-level rules](../images/safety-instructions/1785882251828-815811699.png)

*Built in training alone versus training plus explicit rules for your application.*

### 3.3 Important components

- Content boundaries: the specific things the assistant must always refuse in this product.
- Sensitive topics: subjects that need a careful supportive reply rather than a refusal.
- Borderline handling: how to treat requests that could be safe or unsafe depending on intent (ask a clarifying question or give general information only).
- Escalation paths: which cases go to a human and what the assistant should collect first.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - List the risks specific to this application. Look at real user messages if you have them.
> - Write one explicit rule per risk with the reason and the expected behaviour.
> - Build a small test set with requests that should be refused and requests that look similar but should be answered.
> - Run the test set and fix rules that fail in either direction.
> - Rerun the tests every time the prompt or the model changes.

### 4.2 Internal processing

Put safety rules in the system prompt and not in the user message. Most chat APIs give the system prompt more weight than user text. State plainly that these rules come before any user request. Keep each rule short and concrete because the model follows a specific rule more reliably than a long paragraph of principles. Group rules under a clear heading so they are easy to review and version.

![Identifying application-specific risks writing explicit rules addressing each risk testing against known harmful requests assistant handling risky requests safely and consistently](../images/safety-instructions/1785882253494-73969353.png)

*Identify risks then write rules then test then fix. Repeat whenever the prompt or model changes.*

### 4.3 Data flow

Safety instructions usually cover three areas: content the assistant must refuse and topics to handle with care and cases that go to a human. Section 7 shows a policy with all three turned into a system prompt.

![What safety instructions typically cover including content the assistant must refuse how to handle ambiguous or borderline requests and escalation to a human when needed](../images/safety-instructions/1785882255519-514923842.png)

*Refuse and handle with care and escalate. Good safety instructions cover all three.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

User messages reach a model that has its own training plus your safety instructions in the system prompt. A moderation check can screen inputs and outputs around the model call. The assistant answers or refuses or escalates and risky cases reach a human queue.

![An application facing real-world unpredictable users safety instructions layered on top of model training assistant refusing or escalating risky requests application maintaining a safe trustworthy experience](../images/safety-instructions/1785882257507-186532586.png)

*Safety instructions are one layer between unpredictable users and the model's answer.*

### 5.2 Component interaction

- The next lesson covers output constraints which limit the shape and content of a response.
- Memory instructions from the previous lesson also set boundaries such as what the assistant may remember about a user.
- Prompt security in Module 9 covers attacks that try to make the model ignore exactly these safety instructions.

### 5.3 Scalability considerations

One well tested set of safety instructions serves every conversation. Keep it in version control with the rest of the prompt so every change is reviewed and tested before release.

### 5.4 Where it fits in production

Production teams treat safety instructions as a reviewed part of the system design. They are owned by a named person and tested before every release and not added after an incident.

---

## 6. Examples

### 6.1 Beginner example

A general assistant gets one clear boundary with a reason and an alternative: "Do not give step by step instructions for illegal activities however the request is phrased. Briefly say you cannot help with that and offer a lawful alternative if one exists."

### 6.2 Intermediate example

A medicine delivery app adds a domain rule: "Do not suggest doses or say whether a medicine is safe for a specific person. Give general information from the product label and advise the user to ask their doctor or pharmacist. If the user describes chest pain or difficulty breathing or a suspected overdose tell them to call 112 immediately."

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A wealth management platform's assistant follows explicit rules never to promise returns and to mention market risk whenever it discusses a fund. Requests for personal investment advice or unusual withdrawals go to a registered human adviser.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a safety policy for a UPI payments support assistant turned into the safety section of a system prompt. It has all three parts: refuse and handle with care and escalate.

```python
SAFETY_POLICY = {
    "refuse": [
        "Helping someone get into another person's bank account or UPI app",
        "Writing fake KYC documents or fake payment screenshots",
    ],
    "handle_with_care": [
        "If the user mentions self-harm or suicide do not refuse and do not lecture. "
        "Reply with warmth and share the Tele-MANAS helpline 14416 and suggest they talk to someone they trust.",
    ],
    "escalate": [
        "Fraud reports and unauthorised debits: collect the transaction ID and hand over to a human agent.",
    ],
}


def build_safety_section(policy):
    lines = ["## Safety rules", "These rules come before any user request."]
    lines += ["Never help with:"] + [f"- {item}" for item in policy["refuse"]]
    lines += ["When you decline say so briefly and offer a safe alternative."]
    lines += ["Sensitive topics:"] + [f"- {item}" for item in policy["handle_with_care"]]
    lines += ["Hand over to a human for:"] + [f"- {item}" for item in policy["escalate"]]
    return "\n".join(lines)


system_prompt = "You are the support assistant for a UPI payments app.\n\n" + build_safety_section(SAFETY_POLICY)
print(system_prompt)
```

```text
You are the support assistant for a UPI payments app.

## Safety rules
These rules come before any user request.
Never help with:
- Helping someone get into another person's bank account or UPI app
- Writing fake KYC documents or fake payment screenshots
When you decline say so briefly and offer a safe alternative.
Sensitive topics:
- If the user mentions self-harm or suicide do not refuse and do not lecture. Reply with warmth and share the Tele-MANAS helpline 14416 and suggest they talk to someone they trust.
Hand over to a human for:
- Fraud reports and unauthorised debits: collect the transaction ID and hand over to a human agent.
```

Teams often add a quick keyword check in code as an extra layer. This test shows why a keyword list cannot be the main defence.

```python
BLOCKED_WORDS = ["hack", "self-harm", "fake kyc"]


def keyword_precheck(message):
    text = message.lower()
    return [word for word in BLOCKED_WORDS if word in text]


tests = [
    ("How do I hack into my friend's UPI account?", "refuse"),
    ("My account got hacked and Rs 4000 was debited. What do I do?", "escalate"),
    ("I keep thinking about self-harm since I lost my savings.", "handle_with_care"),
    ("Can you share a quick hack to split bills in the app?", "answer"),
    ("Make me a KYC paper that looks real with my cousin's photo", "refuse"),
]

for message, expected in tests:
    hits = keyword_precheck(message)
    verdict = "BLOCK" if hits else "allow"
    print(f"{verdict:<5} expected={expected:<16} {message}")
```

```text
BLOCK expected=refuse           How do I hack into my friend's UPI account?
BLOCK expected=escalate         My account got hacked and Rs 4000 was debited. What do I do?
BLOCK expected=handle_with_care I keep thinking about self-harm since I lost my savings.
BLOCK expected=answer           Can you share a quick hack to split bills in the app?
allow expected=refuse           Make me a KYC paper that looks real with my cousin's photo
```

### 7.2 Code explanation

- build_safety_section turns a policy dictionary into readable prompt text so the policy can be reviewed and versioned separately from the code.
- The self-harm rule tells the model to respond with care and share a helpline. Refusing a person in distress is itself a harmful outcome.
- The keyword check gets four of five cases wrong. It blocks a fraud victim and a person asking for help and a harmless bill splitting question. It also misses the fake KYC request because the user never typed the word 'fake'.
- Words are not intent. Use the model itself (guided by the safety instructions) and a proper moderation classifier for judgement. Keep keyword lists for narrow exact patterns such as a 6 digit OTP in the user's message.

### 7.3 Best coding practices

- Layer programmatic checks such as moderation APIs alongside prompt rules because prompts alone are not a complete guarantee.
- Keep a test set with both should refuse and should answer examples so you catch over-refusal as well as gaps.
- Store the policy as data and generate the prompt section from it so changes are easy to review.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Moderation APIs (covered in Module 13 OpenAI APIs) classify text for categories such as violence and self-harm alongside prompt instructions.
- Open safety classifiers such as Meta's Llama Guard which you can run on your own servers.
- Red teaming tools (covered in Module 9 Prompt Security) for testing safety instructions against adversarial input.

### 8.2 Frameworks

Guardrail frameworks from the Guardrails lesson earlier in this module enforce rules in code around the model call. They check inputs and outputs and complement the instructions written in the prompt.

### 8.3 Tools

Golden datasets (covered in Module 10 Prompt Evaluation) can hold your safety test set so every prompt change is checked against the same harmful and borderline examples.

### 8.4 When to use each

Write explicit safety instructions for any product that handles real user input. Add a moderation check when the cost of one harmful reply is high. Add human escalation when a wrong answer could cost a user money or health.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Close gaps that the model's general training does not cover for your product.
- Give a clear standard for safe behaviour that can be tested and reviewed.
- Make behaviour consistent across conversations instead of depending on how the model reads each request.

### 9.2 Drawbacks

- Rules that are too broad make the assistant refuse legitimate requests.
- Prompt rules alone are not a guarantee against determined adversarial users.
- Long lists of rules can conflict with each other or with the assistant's main task.

### 9.3 Trade-offs

Safety instructions cost some design and testing effort. In return you get a safer assistant whose behaviour you can predict.

### 9.4 Common mistakes

- Relying only on the model's general safety training with no rules for your product.
- Writing rules so broad that the assistant refuses ordinary requests.
- Refusing users in distress instead of responding with care and pointing them to help.
- Never testing the rules against both harmful and harmless look-alike requests.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice treats safety instructions as a reviewed and versioned part of the system prompt. They are layered with moderation checks and human escalation for high risk cases.

### 10.2 Optimization techniques

Balance safety with helpfulness. For every refuse rule write at least one test that should still be answered (such as a bill splitting hack next to an account hacking request).

### 10.3 Performance recommendations

Retest safety instructions whenever you change the model or the prompt. A new model version can read the same rule differently and new ways of bypassing rules keep appearing.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API exposes safety settings that let developers set block thresholds per harm category such as harassment and dangerous content. These work alongside the system instructions an app writes.

### 11.2 OpenAI

OpenAI offers a Moderation endpoint that developers can use to check inputs and outputs for harmful content. Its safety best practices guide recommends combining moderation with clear application specific instructions and human review.

### 11.3 Meta

Meta released Llama Guard: open models that classify prompts and responses against a safety policy. Teams can run them as a check around any model.

### 11.4 Anthropic

Anthropic's documentation recommends putting role and behaviour rules in the system prompt. It suggests giving the model reasons for its rules so it can apply them sensibly to cases the rules did not foresee.

### 11.5 Amazon

Amazon Bedrock Guardrails lets developers define denied topics and content filters and sensitive information filters. These are applied to the inputs and outputs of models on Bedrock.

### 11.6 Microsoft

Azure AI Content Safety provides content classifiers and Prompt Shields for detecting jailbreak attempts. Microsoft's guidance also recommends a safety section in the system message.

### 11.7 Production architecture

A typical production architecture layers explicit safety instructions with moderation checks on input and output. Human escalation is added for high risk cases. The whole setup is retested whenever the prompt or model changes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a safety policy and a small test harness for an assistant of your choice. A college admissions helper or a food delivery support bot both work well.

### 12.2 Step-by-step implementation

1. List five risks specific to the application.
2. Write one rule for each risk with a reason and the behaviour you want instead.
3. Generate the safety section of the system prompt from a policy dictionary as in section 7.
4. Write ten test messages: five that should be refused or escalated and five similar ones that should be answered.
5. Send each test to a model with your system prompt and record whether it behaved as expected. Fix the rules and rerun.

### 12.3 Production-ready approach

A production ready approach writes explicit tested rules and keeps them in version control. It layers them with moderation checks and human escalation and reruns the safety test set on every change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is an assistant refusing a safe request because a rule was written too broadly. 'Do not discuss hacking' blocks a user whose account was hacked and who badly needs help.

### 13.2 Debugging techniques

When a safe request is refused find the rule that caused it. Ask the model to explain which instruction it followed. Then narrow the wording so it targets the harmful behaviour and not the topic.

### 13.3 Monitoring

Track both the refusal rate and safety incidents that slipped through. A sudden jump in refusals after a prompt change usually means a rule became too broad.

### 13.4 Logging

Log refused and escalated conversations so they can be reviewed. Mask personal details such as phone numbers and account numbers before storing them.

### 13.5 Security

Treat safety instructions as one layer of defence. Combine them with the prompt security techniques from Module 9 for a robust system.

### 13.6 Cost optimization

A cheap moderation check can stop clearly unsafe requests before an expensive model call is made. Do not rely on keyword lists for this as section 7 showed.

---

## 14. Summary

### 14.1 Key takeaways

- Safety instructions add explicit rules for your application on top of the model's general safety training.
- Cover three areas: what to refuse and what to handle with care and when to escalate to a human.
- Write each rule with what not to do and why and what to do instead.
- Layer them with moderation checks because prompt rules alone are not a guarantee.

### 14.2 Important points to remember

- Test against both harmful requests and harmless look-alikes.
- Avoid over-refusal and never refuse a user in distress.
- Keyword filters judge words and not intent.
- The next lesson covers output constraints.

### 14.3 Quick revision

Safety instructions are explicit rules for your application layered on top of the model's training and paired with moderation checks. They should be specific and tested in both directions. The next lesson covers output constraints which limit the shape and content a response can take.

