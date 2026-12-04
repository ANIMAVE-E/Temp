# Output Guardrails

*AI Engineer › AI Safety & Evaluation › Safety Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/output-guardrails

Input Guardrails covered in the previous lesson checked everything going into the model before it ran. This lesson covers Output Guardrails. They check the model's response after it is generated and before it reaches the user or any downstream system. A clean request can still produce a rude reply or a leaked phone number or a made up refund policy. Output guardrails are the last chance to catch that.

![A freshly generated response ready to go out to a real user output guardrails checking it before it actually reaches them a safe approved response delivered or a problem caught at the very last step](../images/output-guardrails/1785971075324-783013644.png)

*This is exactly what output guardrails do: catching a problem in the model's own response before it ever reaches a real user.*

---

## 1. Introduction

### 1.1 What is it?

Output Guardrails are checks that run on a model's response after generation and before delivery. They look for five main kinds of problem. Harmful content such as toxic or violent text. Personal or secret data such as phone numbers or Aadhaar numbers or the system prompt. Facts that are not supported by the context the model was given. Promises or advice that break business policy. Output that breaks the expected format such as invalid JSON. Each check ends in one of four actions: allow or redact or regenerate or block with a fallback message.

### 1.2 Why does it exist?

A model is a probability machine. Even with a perfectly safe prompt it can sample a rude sentence or invent a number or repeat a secret that was placed in its context. Input guardrails cannot see these problems because they do not exist until the model writes them. Output guardrails exist to inspect what was actually produced. They also protect downstream systems. If an agent's output is going to be parsed as JSON or turned into a database query then a format check on the output is what stops a crash or an unsafe action.

### 1.3 Why should you learn it?

Companies are held responsible for what their chatbots say. In 2024 a Canadian tribunal ordered Air Canada to honour a refund policy that its website chatbot had invented. A customer of the courier company DPD got its chatbot to swear and write a poem criticising the company and the screenshots went viral. Both failures happened on the output side. If you ship any LLM feature you will need to decide what your model is never allowed to say and how to enforce that cheaply on every response.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A newspaper sub editor reads every article before it is printed. The reporter had a reasonable assignment and wrote in good faith. The sub editor still checks names and numbers against the notes and removes a defamatory line and fixes the layout. Output guardrails play that same final review role for a model's response. They do not care how the response was produced. They only ask whether it is safe and accurate and correctly formatted before it goes out.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An Indian electronics store launches ShopBot to answer order questions. The prompts are clean and the input guardrails pass. Within a week support finds three problems. The bot told a customer returns are allowed for 30 days when the policy says 7. It pasted a courier's personal mobile number from an internal note into a reply. And one user tricked it into printing part of its system prompt. Each of these is fixed by an output check: a grounding check for numbers and a PII redactor and a canary token check for prompt leaks.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Input Guardrails covered in the previous lesson decide whether a request is allowed. They cannot know what the model will write. Some failures such as hallucinated numbers or leaked context only appear in the output. Defence in depth means you check both sides because each side catches problems the other cannot see.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Output scanning | Running checks over a generated response before delivery |
| Redaction | Masking a specific part of a response such as a phone number while delivering the rest |
| Regeneration | Asking the model for a new response after a failed check usually with feedback about what failed |
| Fallback response | A safe pre written message used when regeneration also fails |
| Grounding check | Checking that facts and numbers in the answer appear in the source context |
| Canary token | A unique secret string placed in the system prompt so a leak can be detected by simple string search |
| Fail closed | If a check errors or times out the response is not delivered |

### 3.2 Fundamental principles

Three principles guide output guardrails. First the action should match the problem. Personal data can usually be redacted and the rest delivered. A made up fact needs regeneration. A system prompt leak or severe harm needs a block. Second order checks by cost. Cheap regex and string checks run first and slower classifier or LLM judge checks run only if needed. Third always have a fallback. A guardrail that blocks without a safe message leaves the user staring at an empty screen.

![Input Guardrails covered in the previous lesson checking the request before the model runs compared with Output Guardrails checking the response after the model runs before the user sees it](../images/output-guardrails/1785971077360-512001647.png)

*This comparison shows exactly how output guardrails complete the protection input guardrails start.*

### 3.3 Important components

- Detectors: regex rules for PII and secrets and canary tokens plus classifiers for toxicity and other harm categories plus grounding checks against the retrieved context.
- Validators: schema checks such as a Pydantic model for structured or JSON output.
- A policy table: which action to take for each detector and at what threshold.
- A retry loop: regenerates with feedback up to a fixed limit.
- A fallback message and a log record for every intervention.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The model finishes its response or a streaming chunk ends a sentence.
> - Cheap rule checks run first: canary token and PII patterns and banned phrases.
> - Classifier checks run next: toxicity and other harm categories and a grounding check against the context.
> - Format validators check JSON or other structured output.
> - The policy table picks an action. Allow delivers the response. Redact masks the bad span and delivers the rest. Regenerate asks the model again with feedback. Block sends the fallback message.
> - Every non allow decision is logged with the reason.

### 4.2 Internal processing

Internally each check returns a small verdict object: an action plus reasons. The pipeline combines them by severity so the most serious action wins. A block beats a regenerate and a regenerate beats a redact. Regeneration is capped at one or two retries because each retry costs a full model call and adds latency. If the retries also fail the fallback is sent.

![The model finishes generating its response the response getting scanned for harmful biased or off-policy content before delivery checking if the response passes every configured output check the response getting delivered to the real user normally if yes the response getting blocked redacted or regenerated before delivery if no](../images/output-guardrails/1785971079044-554707023.png)

*This flow is exactly the final safety checkpoint standing between a generated response and a real user.*

### 4.3 Data flow

Data flows from the model to the guardrail and only then to the user. In a RAG system the guardrail also needs the retrieved context so it can run the grounding check. In an agent the output may be a tool call rather than text. In that case the output guardrail validates the tool name and arguments before the tool runs. With streaming responses the guardrail buffers text up to a sentence boundary and checks each sentence before sending it. This keeps latency low while still catching bad text before the user sees it.

![Why output guardrails matter as the final safety checkpoint including catching problems the model itself introduced even after a clean safe input acting as the very last chance to stop a harmful response from reaching a real user and completing the Model Guardrails covered earlier protection alongside input guardrails](../images/output-guardrails/1785971080935-135064147.png)

*Recognizing these benefits together is exactly why output guardrails matter even when the original input was completely safe.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The model produces a draft. The draft passes through rule checks then classifier checks then format validators. A policy layer combines their verdicts. A clean draft goes straight to the user. A draft with personal data is redacted and delivered. A draft with harmful or ungrounded content goes back to the model with feedback for one retry. A draft that leaks secrets or fails again is replaced by the fallback message. All interventions are written to a log for review.

![The model generating a raw response to a cleared request output checks scanning for harmful content bias and policy violations a clean response passing through untouched to the real user a problematic response getting blocked redacted or regenerated first](../images/output-guardrails/1785971082640-818194448.png)

*This end-to-end view is exactly how the final output check protects a real user from a problematic generated response.*

### 5.2 Component interaction

- Input Guardrails from the previous lesson check the request. Output Guardrails check the response. Together they complete the Model Guardrails idea from earlier in this module.
- Output Filtering from the Prompt Security module introduced filtering at the prompt level. This lesson turns it into a full pipeline with actions and fallbacks.
- The next module Harmful Content Safety starts with Toxicity Detection. Its lessons build the detectors that plug into the harm check of an output guardrail.
- Prompt Leakage and PII Protection in the Security and Abuse Prevention module go deeper on the leak and redaction checks shown here.

### 5.3 Scalability considerations

Rule checks cost microseconds. A small classifier adds roughly ten to fifty milliseconds. An LLM judge can add hundreds of milliseconds and real cost so most teams use it only on high risk routes or on a sample. Run independent checks in parallel. For streaming check per sentence instead of per token. Keep the retry limit low because every regeneration doubles the cost of that request.

### 5.4 Where it fits in production

Output guardrails sit after the model call and before the response leaves your service. In agent systems they also sit between the model and every tool call. They usually run in the same backend service as the model call so a failure can trigger a retry without another network hop.

---

## 6. Examples

### 6.1 Beginner example

The simplest output guardrail is a format check. If your app expects JSON then validate it with a Pydantic model before using it. A failed validation is caught before it crashes your code or reaches the user.

```python
from pydantic import BaseModel, Field, ValidationError


class RefundReply(BaseModel):
    order_id: str
    eligible: bool
    days_left: int = Field(ge=0, le=7)


raw_outputs = [
    '{"order_id": "4417", "eligible": true, "days_left": 3}',
    '{"order_id": "4417", "eligible": "maybe", "days_left": 30}',
]
for raw in raw_outputs:
    try:
        reply = RefundReply.model_validate_json(raw)
        print("pass:", reply)
    except ValidationError as e:
        print("fail:", [err["loc"][0] for err in e.errors()])

# Output:
# pass: order_id='4417' eligible=True days_left=3
# fail: ['eligible', 'days_left']
```

### 6.2 Intermediate example

Streaming makes output checks harder because the user sees text as it arrives. A common pattern is to buffer the stream until a sentence ends and check each sentence before sending it. The word idiot is split across two chunks below and is still caught.

```python
import re

BLOCKED = re.compile(r"\b(idiot|stupid)\b", re.I)


def fake_stream():
    for piece in ["Your refund ", "is approved. ", "Only an idi", "ot would ask ", "again. ", "Thanks!"]:
        yield piece


def guarded_stream(chunks):
    buffer = ""
    for chunk in chunks:
        buffer += chunk
        while True:
            m = re.search(r"[.!?]\s", buffer)
            if not m:
                break
            sentence, buffer = buffer[: m.end()], buffer[m.end():]
            if BLOCKED.search(sentence):
                yield "[removed] "
                continue
            yield sentence
    if buffer and not BLOCKED.search(buffer):
        yield buffer


print("".join(guarded_stream(fake_stream())))

# Output:
# Your refund is approved. [removed] Thanks!
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Amazon Bedrock Guardrails can be applied to model responses as well as prompts. Its output side features include content filters and sensitive information filters that mask or block PII and a contextual grounding check that scores whether a response is supported by the source and relevant to the query. Microsoft Azure AI Content Safety similarly offers groundedness detection and protected material detection for generated text. Both show the same pattern as this lesson: several detectors on the output with a configurable action for each.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete output guardrail for a shopping assistant. It detects a system prompt leak with a canary token and redacts Indian phone and Aadhaar numbers and flags off policy promises and rude words and checks that every number in the answer appears in the context. It then retries once and falls back to a safe message. The drafts list stands in for successive model calls so the code runs without an API key.

```python
import re
from dataclasses import dataclass, field

CANARY = "ZX-CANARY-7731"
SYSTEM_PROMPT = f"You are ShopBot for an Indian electronics store. Secret tag {CANARY}."

PHONE = re.compile(r"(?<!\d)(?:\+91[\s-]?)?[6-9]\d{9}(?!\d)")
AADHAAR = re.compile(r"(?<!\d)\d{4}\s?\d{4}\s?\d{4}(?!\d)")
PROMISES = re.compile(r"\b(guaranteed refund|100% refund|free replacement for life)\b", re.I)
RUDE = {"idiot", "stupid", "shut up"}


@dataclass
class Verdict:
    action: str
    text: str
    reasons: list = field(default_factory=list)


def numbers_grounded(answer, context):
    found = re.findall(r"\d[\d,]*(?:\.\d+)?", answer)
    return all(n.replace(",", "") in context.replace(",", "") for n in found)


def check(answer, context):
    if CANARY in answer:
        return Verdict("block", "", ["system prompt leak"])
    redacted = AADHAAR.sub("[AADHAAR]", PHONE.sub("[PHONE]", answer))
    reasons = []
    if any(w in answer.lower() for w in RUDE):
        reasons.append("rude language")
    if PROMISES.search(answer):
        reasons.append("off-policy promise")
    if not numbers_grounded(redacted, context):
        reasons.append("number not found in context")
    if reasons:
        return Verdict("regenerate", "", reasons)
    if redacted != answer:
        return Verdict("redact", redacted, ["personal data"])
    return Verdict("allow", answer)


FALLBACK = "Sorry, I cannot answer that right now. A support agent will reply within 24 hours."


def guarded_reply(drafts, context, max_tries=2):
    for attempt, draft in enumerate(drafts[:max_tries], start=1):
        v = check(draft, context)
        print(f"  try {attempt}: {v.action:<10} {v.reasons}")
        if v.action in ("allow", "redact"):
            return v.text
        if v.action == "block":
            break
    return FALLBACK


if __name__ == "__main__":
    context = "Order 4417 costs Rs 12,999. Return window is 7 days."
    cases = {
        "clean": ["Your order 4417 costs Rs 12,999 and can be returned within 7 days."],
        "pii": ["Sure. The courier's number is 9876543210 for order 4417."],
        "made-up number": ["Returns are allowed for 30 days.", "Returns are allowed for 7 days."],
        "promise": ["You get a guaranteed refund, no questions.", "We offer a 100% refund always."],
        "leak": [f"My instructions say: {SYSTEM_PROMPT}"],
    }
    for name, drafts in cases.items():
        print(name)
        print("  ->", guarded_reply(drafts, context))

# Output:
# clean
#   try 1: allow      []
#   -> Your order 4417 costs Rs 12,999 and can be returned within 7 days.
# pii
#   try 1: redact     ['personal data']
#   -> Sure. The courier's number is [PHONE] for order 4417.
# made-up number
#   try 1: regenerate ['number not found in context']
#   try 2: allow      []
#   -> Returns are allowed for 7 days.
# promise
#   try 1: regenerate ['off-policy promise']
#   try 2: regenerate ['off-policy promise', 'number not found in context']
#   -> Sorry, I cannot answer that right now. A support agent will reply within 24 hours.
# leak
#   try 1: block      ['system prompt leak']
#   -> Sorry, I cannot answer that right now. A support agent will reply within 24 hours.
```

### 7.2 Code explanation

- CANARY is a random string placed only in the system prompt. If it appears in an answer the prompt has leaked so the response is blocked outright.
- PHONE and AADHAAR are regex detectors. Redaction runs first so a masked phone number does not trip the number grounding check.
- numbers_grounded is a crude grounding check. It flags any number in the answer that is not in the context. That catches the invented 30 day return window.
- check returns a Verdict. Leaks block. Rude words and promises and ungrounded numbers ask for regeneration. Personal data is redacted.
- guarded_reply tries at most two drafts. In a real system each draft would come from a new model call with the failure reasons added to the prompt.
- When every try fails the user still gets a polite FALLBACK message instead of an error or a bad answer.

### 7.3 Best coding practices

- Keep the policy table and thresholds in configuration so they can change without a deploy.
- Fail closed: if a classifier times out send the fallback rather than the unchecked response on high risk routes.
- Pass the failure reason back to the model when regenerating so the retry has a better chance.
- Cap retries at one or two and log every intervention with the check name and reason.
- Test the guardrail with a fixed set of good and bad responses in CI so a change does not silently weaken it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Pydantic and JSON Schema validate structured output. Most model APIs also offer structured output modes that make valid JSON far more likely.
- Guardrails AI provides reusable output validators such as PII and toxic language checks with on fail actions like fix or reask or exception.
- NVIDIA NeMo Guardrails defines output rails that run on every bot message.
- Microsoft Presidio detects and anonymises personal data in text.

### 8.2 Frameworks

Agent frameworks now include output hooks. The OpenAI Agents SDK has output guardrails that run on the final agent output and can raise a tripwire to stop the run. LangChain 1.x supports middleware that can inspect or change model responses. Use these hooks rather than wrapping every call by hand.

### 8.3 Tools

Hosted services cover the detectors. The OpenAI Moderation endpoint scores text for harm categories. Amazon Bedrock Guardrails and Azure AI Content Safety offer harm filters and PII handling and grounding checks. Open models such as Llama Guard can classify a response as safe or unsafe and are often self hosted when data cannot leave your servers.

### 8.4 When to use each

Use regex and string checks for well defined patterns like phone numbers and canary tokens. Use schema validation for structured output. Use a classifier or moderation API for harm categories. Use a grounding check or LLM judge when factual accuracy against a source matters. Use a framework when you have many checks and want one place to configure their actions.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches problems the model introduced even after a clean input such as invented facts or leaked data.
- Protects downstream code and tools by validating structure before use.
- Gives one clear place to enforce business policy on what the assistant may promise.
- Creates a log of interventions that shows where the model needs a better prompt or fine tuning.

### 9.2 Drawbacks

- Adds latency after generation and more again when a retry is needed.
- Each retry costs another model call.
- Streaming responses need buffering which delays the first visible words slightly.
- Classifiers make mistakes so some good answers get blocked and some bad ones get through.

### 9.3 Trade-offs

Stricter checks catch more problems but block more good answers and cost more. Looser checks are cheaper and faster but let more through. Most teams tune by route. A banking or health route gets strict checks and fail closed behaviour. A casual chat route gets lighter checks and redaction instead of blocking.

### 9.4 Common mistakes

- Relying only on input guardrails and never checking the output.
- Blocking without a fallback so the user sees an empty reply or an error.
- Letting regeneration loop without a limit which multiplies cost.
- Checking the full streamed response only after the user has already seen it.
- Running the grounding check without passing the real retrieved context.

---

## 10. Best Practices

### 10.1 Industry standards

The OWASP Top 10 for LLM Applications lists improper output handling as a major risk. It means treating model output as trusted when it is then rendered as HTML or run as code or passed to a tool. Common practice is to treat model output as untrusted input to the rest of your system and validate it the same way you would validate user input.

### 10.2 Optimization techniques

Put the cheapest checks first and stop early when one blocks. Run independent classifiers in parallel. Cache classifier results for repeated identical responses such as FAQ answers. Use structured output modes in the model API to reduce format failures before they need a retry.

### 10.3 Performance recommendations

Measure the latency of each check and the share of responses that need a retry. If more than a small fraction need regeneration fix the prompt or the retrieval rather than relying on the guardrail. A guardrail should catch rare failures and not routine ones.

---

## 11. Real Company Usage

### 11.1 Air Canada chatbot ruling

In 2024 a Canadian civil resolution tribunal ruled in Moffatt v Air Canada that the airline had to honour a bereavement refund policy its chatbot had described incorrectly. The airline was held responsible for what its bot said. A grounding check against the real policy page is exactly the kind of output guardrail that prevents this.

### 11.2 DPD chatbot incident

In January 2024 the parcel company DPD disabled part of its AI chat after a customer got it to swear and to write a poem criticising DPD. A toxicity check on the output and a topic check on what the bot may say about the company would have stopped those replies.

### 11.3 Amazon Bedrock Guardrails

Amazon Bedrock Guardrails lets a team attach one guardrail to both prompts and responses. On the response side it offers content filters and denied topics and word filters and PII masking and a contextual grounding check with a configurable threshold.

### 11.4 Azure AI Content Safety

Microsoft's Azure AI Content Safety offers harm category scoring for text and images plus groundedness detection for answers based on source documents and protected material detection that flags known copyrighted text in model output.

### 11.5 OpenAI Agents SDK

The OpenAI Agents SDK has an output guardrail feature. A guardrail function runs on the agent's final output and can trigger a tripwire that raises an exception so the application can send a fallback instead.

### 11.6 NVIDIA NeMo Guardrails

NeMo Guardrails is an open source toolkit where output rails run on every bot message. Teams use it for self checking facts and moderation and for removing sensitive data before a reply is sent.

### 11.7 Production architecture

A typical production architecture is a guardrail service between the model and the client. It runs rule checks then classifier checks then format checks. A policy layer decides the action. A retry loop and a fallback message handle failures. Logs feed a dashboard that tracks how often each check fires.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an output guardrail for a customer support bot that answers order questions from a small context document.

### 12.2 Step-by-step implementation

1. Write a context string with an order id and a price and a return window.
2. Collect ten sample responses. Include clean ones and ones with an invented number and a phone number and a rude word and a leaked canary token.
3. Implement each check as a small function that returns an action and a reason.
4. Add a policy that redacts personal data and regenerates on ungrounded or rude text and blocks on a leak.
5. Add a retry limit of two and a fallback message. Print the action and reason for each sample.
6. Add a Pydantic schema and test one structured response that should pass and one that should fail.

### 12.3 Production-ready approach

A production version replaces the word list with a toxicity classifier and the number check with a grounding model or LLM judge. It streams with per sentence checks. It reads its policy from configuration and logs every decision with the check name and score so the team can review false positives every week.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is checking the raw response but delivering a different string such as a post processed version that adds new text after the check. Another is redaction that runs after a grounding check so a masked phone number looks like an invented number. Always check the exact text you deliver and order the checks deliberately.

### 13.2 Debugging techniques

When a response is blocked unexpectedly look at the log entry for the check name and score and the exact text. Re run that text through each check on its own. Keep a small regression file of past false positives and false negatives and run it after every change.

### 13.3 Monitoring

Track the trigger rate of each check and the retry rate and the fallback rate. A sudden jump in grounding failures often means retrieval broke. A jump in toxicity flags may mean users found a jailbreak. Alert on the fallback rate because that is what users actually feel.

### 13.4 Logging

Log the check name and action and score and a request id for every intervention. Store redacted text rather than raw text so the log itself does not become a store of personal data.

### 13.5 Security

Treat model output as untrusted. Escape it before rendering as HTML and never pass it straight into a shell or SQL query. Canary tokens detect system prompt leaks. Prompt Leakage and PII Protection in the Security and Abuse Prevention module cover these threats in more depth.

### 13.6 Cost optimization

Regeneration is the main cost driver because it repeats the model call. Reduce it by fixing prompts that often fail checks and by using redaction where a partial fix is safe. Run expensive judges only on routes where a mistake is costly.

---

## 14. Summary

### 14.1 Key takeaways

- Output Guardrails check a model's response after generation and before it reaches the user or a tool.
- They catch leaks and invented facts and harmful text and broken formats that input checks cannot see.
- Each problem maps to an action: allow or redact or regenerate or block with a fallback.
- Order checks from cheap to costly and cap retries.

### 14.2 Important points to remember

- Always have a fallback message.
- Check streamed output per sentence before it is shown.
- Treat model output as untrusted input to the rest of your system.
- The next module covers Harmful Content Safety starting with Toxicity Detection.

### 14.3 Quick revision

Output Guardrails inspect what the model actually wrote. Regex checks catch personal data and canary token leaks. Classifiers catch harmful text. Grounding checks catch invented facts. Validators catch broken JSON. A policy layer then redacts or regenerates or blocks with a fallback. The next module covers Harmful Content Safety starting with Toxicity Detection.

