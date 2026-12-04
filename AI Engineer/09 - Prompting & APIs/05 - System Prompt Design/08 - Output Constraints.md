# Output Constraints

*AI Engineer › Prompting & APIs › System Prompt Design* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/output-constraints

The previous lesson covered safety instructions. This lesson covers output constraints. It takes constraint based prompting from the Prompting Fundamentals module and applies it at the system level. Every response then follows the same limits without you repeating them in each request.

![Unbounded assistant output given explicit output constraints applied at the system level resulting in every response staying within defined limits](../images/output-constraints/1785882356600-840830731.png)

*This is exactly what system-level output constraints achieve: making sure every single response automatically stays within defined consistent limits.*

---

## 1. Introduction

### 1.1 What is it?

Output constraints at the system level are limits on a reply's length or format or tone or content. They are written once in the system prompt and apply to every reply in the app. Examples are "keep replies under 80 words" and "plain text only". Another is "never promise a delivery date".

There are two kinds of limit. Soft limits are written in the prompt and the model tries to follow them. Hard limits are enforced by the API or your code. One example is the max_completion_tokens parameter. It stops generation at a set number of tokens. Another is a validator that rejects a reply that breaks a rule. Good systems use both.

### 1.2 Why does it exist?

Many rules apply to every reply in an app. A chat bubble on a phone screen needs short replies. A WhatsApp bot cannot render markdown tables. A finance assistant must never promise returns. Restating these rules in every prompt is repetitive. Sooner or later someone forgets one. Writing them once at the system level keeps every reply consistent.

### 1.3 Why should you learn it?

Output constraints are where prompting meets the rest of your product. The frontend and the legal team and the cost budget all depend on replies having a predictable shape and size. Knowing how to state limits in the prompt and enforce them in code is a core production skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A company's standard style guide sets consistent rules like maximum email length or required disclaimers applied automatically to every piece of communication rather than being re-explained every single time. System-level output constraints work the same way for an assistant.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery app's support bot sometimes replied with long markdown tables that broke the in-app chat bubble. It also told users their refund was "guaranteed today". The team had length and format rules in some feature prompts but not others. They moved the rules into one system level list and added a validator in code. Broken bubbles and risky promises stopped.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Constraint based prompting from module 2 sets limits for one request. This lesson applies the same idea once for the whole app. It then backs the limits with code so that one ignored instruction does not reach the user.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| System-level constraint | A limit stated once in the system prompt that applies to every reply |
| Baseline limit | A default limit that applies unless a request explicitly asks for something else |
| Soft limit | A limit the model is asked to follow in the prompt |
| Hard limit | A limit enforced by the API or code such as max_completion_tokens or a validator |
| finish_reason | A field in the API response. The value length means the reply was cut off by the token limit |
| Validator | Code that checks a reply against each constraint before it is shown |

### 3.2 Fundamental principles

Put universal rules in the system prompt and task specific rules in the request. A rule such as "plain text only" belongs at the system level. A rule such as "give exactly three title ideas" belongs in that one request.

State limits in units the model handles well. Models count tokens and not words. So word and character limits are approximate. "Under 80 words" or "two to three sentences" works better than "exactly 57 words". When an exact limit matters enforce it in code.

![Per-request constraints stated freshly for every individual prompt compared with system-level output constraints applied consistently to every response](../images/output-constraints/1785882358633-666052501.png)

*This comparison shows exactly why moving common constraints to the system level produces far more reliable consistent behavior.*

### 3.3 Important components

- A short bulleted list of output rules in the system prompt.
- A hard token limit on the API call as a safety net for cost and runaway replies.
- A validator in code for the rules that really matter.
- A fallback when validation fails such as a retry or a trimmed reply.
- Room for a request to add stricter limits on top of the baseline.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - List the rules every reply must follow such as length and format and banned claims and a closing line.
> - Write them as a short bulleted list in the system prompt.
> - Set max_completion_tokens on the API call a little above the longest reply you expect.
> - Write a validator for the rules that matter most.
> - If a reply fails retry once or apply a safe fix before showing it.
> - Track how often each rule fails.

### 4.2 Internal processing

The model reads the output rules with every request and tries to satisfy them while writing. It writes one token at a time and cannot see the final length in advance. That is why soft length limits are approximate. The max_completion_tokens limit works differently. The API simply stops generating when the limit is reached. You can then see finish_reason set to length. A reply cut off this way may end mid sentence. So set the hard limit as a safety net and not as the normal way to keep replies short.

![Deciding what every response must respect writing constraints once into system instructions every response inheriting them application never having to restate basic limits](../images/output-constraints/1785882360426-949482507.png)

*This flow is exactly how output constraints once set at the system level keep working consistently without repeated per-request effort.*

### 4.3 Data flow

Common system level constraints fall into three groups. Length rules cap words or sentences. Format rules require plain text or a JSON shape or a closing line. Content rules ban promises or prices or claims the business cannot stand behind.

![Common system-level output constraints including maximum response length required formatting or structure rules and prohibited content or claims](../images/output-constraints/1785882362319-629253861.png)

*Considering these together is exactly what makes a set of system-level constraints thorough and reliably enforced.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application with consistent output requirements sets its constraints once in the system instructions. Every response automatically respects those limits and the application never needs to repeat constraints in every user prompt.

![An application with consistent output requirements output constraints set once in system instructions every response automatically respecting those limits no need to repeat constraints per request](../images/output-constraints/1785882364038-667758342.png)

*This end-to-end view is exactly how output constraints applied once at the system level produce reliable behavior across an entire application.*

### 5.2 Component interaction

- It builds on constraint based prompting from the Prompting Fundamentals module. That was the per request version of this idea.
- Format rules connect to the Structured Outputs module. When the output must be JSON use a schema and validation rather than prose rules.
- Banned content rules overlap with the safety instructions from the previous lesson and the guardrails lesson earlier in this module.
- The next lesson covers prompt versioning. It tracks changes to prompts like these over time.

### 5.3 Scalability considerations

System level rules add a few dozen tokens to every request but cost nothing extra to apply. Length rules also save money at scale because output tokens usually cost more than input tokens. Code validators run in microseconds.

### 5.4 Where it fits in production

Production applications commonly set baseline output constraints like a maximum length or required disclaimers once as part of their core system instructions.

---

## 6. Examples

### 6.1 Beginner example

A single system level length rule.

```python
system_prompt = (
    "You are a helpful assistant.\n"
    "Keep every reply under 150 words unless the user asks for more detail."
)
print(system_prompt)

```

Output:

```text
You are a helpful assistant.
Keep every reply under 150 words unless the user asks for more detail.
```

### 6.2 Intermediate example

Add a hard token limit on the API call and check whether the reply was cut off. This needs an API key. So it is shown without output.

```python
from openai import OpenAI

client = OpenAI()
response = client.chat.completions.create(
    model="gpt-4.1-mini",
    messages=[
        {"role": "system", "content": "Keep every reply under 80 words."},
        {"role": "user", "content": "Where is my order?"},
    ],
    max_completion_tokens=200,
)
choice = response.choices[0]
if choice.finish_reason == "length":
    print("Reply was cut off by the token limit")
print(choice.message.content)

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Chat bots on WhatsApp Business are a common case for strict output rules. WhatsApp supports only simple text formatting such as bold and italics. So teams add system rules for short replies with no tables and no markdown headings. A validator strips anything that slipped through.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete runnable example. Each constraint has a prompt rule and a matching code check. The same list builds the system prompt and validates replies. So the two can never drift apart.

```python
import re

CONSTRAINTS = [
    {
        "rule": "Keep every reply under 80 words unless the user asks for more detail.",
        "check": lambda reply: len(reply.split()) <= 80,
        "name": "max 80 words",
    },
    {
        "rule": "Never promise a refund or a delivery date.",
        "check": lambda reply: not re.search(r"\b(guarantee|promise|definitely)\b", reply, re.I),
        "name": "no promises",
    },
    {
        "rule": "Use plain text only. No markdown headings or tables.",
        "check": lambda reply: not re.search(r"^#|\|.*\|", reply, re.M),
        "name": "plain text",
    },
    {
        "rule": "End every reply with: Anything else I can help with?",
        "check": lambda reply: reply.rstrip().endswith("Anything else I can help with?"),
        "name": "closing line",
    },
]


def build_system_prompt(base):
    rules = "\n".join(f"- {c['rule']}" for c in CONSTRAINTS)
    return f"{base}\n\nOutput rules for every reply:\n{rules}"


def validate(reply):
    return [c["name"] for c in CONSTRAINTS if not c["check"](reply)]


print(build_system_prompt("You are the support assistant for a food delivery app."))
print()
replies = [
    "Your order is with the rider and should reach you soon. Anything else I can help with?",
    "# Refund\nI promise you will get the money today.",
]
for reply in replies:
    print(validate(reply))

```

Output:

```text
You are the support assistant for a food delivery app.

Output rules for every reply:
- Keep every reply under 80 words unless the user asks for more detail.
- Never promise a refund or a delivery date.
- Use plain text only. No markdown headings or tables.
- End every reply with: Anything else I can help with?

[]
['no promises', 'plain text', 'closing line']
```

### 7.2 Code explanation

- CONSTRAINTS keeps each rule's text and its check side by side.
- build_system_prompt turns the rule texts into a bulleted list in the system prompt.
- validate returns the names of the constraints a reply breaks. An empty list means the reply passed.
- The second sample reply breaks three rules. It has a markdown heading and it uses the word promise and it has no closing line.
- The word check is simple and ignores the "unless the user asks" exception. In a real app you would pass a flag when the user asked for detail.

### 7.3 Best coding practices

- Keep only universal rules at the system level and put task specific ones in the request.
- Define each rule once with its text and its check so prompt and code stay in sync.
- Always set a hard token limit and check finish_reason.
- Use JSON schemas from the Structured Outputs module instead of prose rules when code will parse the reply.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic and JSON Schema for format constraints when the reply must be structured. You used them in the Structured Outputs module.
- Guardrails AI validators for length and banned words and other common checks.
- The provider SDKs themselves. They expose max_completion_tokens and finish_reason.

### 8.2 Frameworks

The guardrail pattern from earlier in this module is the natural place to run output validators. Frameworks such as NeMo Guardrails and the OpenAI Agents SDK output guardrails can host them.

### 8.3 Tools

Evaluation tools such as promptfoo can run a test set and assert that every reply meets length and format rules. The Prompt Evaluation lesson at the end of this module covers this.

### 8.4 When to use each

Set output constraints at the system level for any limit that genuinely applies to every response. Use per-request constraints for limits specific to a particular task.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Consistent limits across the whole app without repeating them in every prompt.
- Less risk that a forgotten rule produces an off brand or broken reply.
- Shorter replies directly reduce output token cost.

### 9.2 Drawbacks

- Broad system rules can clash with valid requests that need a longer or richer reply.
- Models still break soft rules sometimes. So code checks are needed.
- Too many rules in one list make each one less likely to be followed.

### 9.3 Trade-offs

System-level output constraints trade a small amount of flexibility for meaningfully more consistent low-effort enforcement across every response.

### 9.4 Common mistakes

- Repeating universal rules in every request instead of the system prompt.
- Relying on the prompt alone for rules that must never break.
- Using max_completion_tokens as the main length control. This gives replies that stop mid sentence.
- Asking for exact word counts. Models models cannot reliably hit.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice moves universally applicable limits into system instructions reserving per-request prompts for constraints specific to that individual task.

### 10.2 Optimization techniques

Review system-level constraints periodically since requirements can shift as an application evolves.

### 10.3 Performance recommendations

Validate critical constraints like length or required disclaimers programmatically as a backstop against rare model deviation.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini API offers a maxOutputTokens setting as a hard limit and system instructions for soft output rules.

### 11.2 OpenAI

OpenAI's API offers max_completion_tokens as a hard cap and reports finish_reason length when a reply is cut off. Its prompting guides recommend stating format requirements clearly in the instructions.

### 11.3 Meta

Llama models served through common inference servers support a maximum new tokens setting alongside system prompt rules.

### 11.4 Anthropic

Anthropic's Messages API requires a max_tokens value on every call. It returns a stop_reason of max_tokens when the limit is hit.

### 11.5 Amazon

Amazon Bedrock's Converse API takes an inference configuration with a maxTokens limit for the models it hosts.

### 11.6 Microsoft

Azure OpenAI exposes the same max token parameters and finish reasons as the OpenAI API. Microsoft's system message guidance recommends defining output format and length.

### 11.7 Production architecture

A typical production architecture sets universal output constraints once in system instructions paired with programmatic validation as a backstop.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a system prompt generator with a constraint list. Validate a set of sample replies against it in code.

### 12.2 Step-by-step implementation

1. Write four universal output rules for a chat app.
2. Pair each rule with a check function.
3. Generate the system prompt from the rule list.
4. Validate ten sample replies and print which rules each one breaks.
5. Add a token limit to a real API call and handle finish_reason length.

### 12.3 Production-ready approach

A production-ready approach sets universal constraints once at the system level validates critical ones programmatically and reviews them periodically.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a response occasionally exceeding a stated system-level length constraint breaking downstream display logic.

### 13.2 Debugging techniques

When a rule is broken often first check whether two rules conflict. Then check whether the list has grown too long. Move rarely needed rules out of the system prompt. Add a code check with a retry or a safe fix for the rest.

### 13.3 Monitoring

Monitor the rate of constraint violations over time since a rising rate can signal a system instruction or model change worth investigating.

### 13.4 Logging

Log both the stated constraints and the actual response making compliance issues easy to audit after the fact.

### 13.5 Security

Treat prohibited content constraints as closely tied to safety instructions covered in the previous lesson both reinforcing each other.

### 13.6 Cost optimization

Output tokens are usually priced higher than input tokens. A system level length rule plus a hard token cap is one of the simplest cost controls you have.

---

## 14. Summary

### 14.1 Key takeaways

- System level output constraints apply consistent limits to every reply.
- Soft limits live in the prompt and hard limits live in the API call and your code.
- Validate the rules that matter and track how often they fail.

### 14.2 Important points to remember

- Keep universal rules in the system prompt and task rules in the request.
- Set max_completion_tokens and check finish_reason.
- Models count tokens and not words. So word limits are approximate.
- The next lesson covers prompt versioning. It tracks changes to a prompt over time.

### 14.3 Quick revision

Output constraints are app wide limits on length and format and content. State them once in the system prompt. Back them with a token limit and code checks. The next lesson covers prompt versioning.

