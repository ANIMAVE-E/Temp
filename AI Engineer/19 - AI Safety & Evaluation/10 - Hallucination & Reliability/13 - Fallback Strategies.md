# Fallback Strategies

*AI Engineer › AI Safety & Evaluation › Hallucination & Reliability* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/fallback-strategies

The previous lesson on Uncertainty Estimation produced a number that says how unsure the model is about one request. A number alone helps nobody. This lesson covers Fallback Strategies which decide what the system actually does when that number is high or when the model call fails outright. The goal is simple. A user should get an honest and useful reply every time and never a confident wrong guess or a blank error screen.

![A genuine knowledge gap gets detected needing a real response anyway fallback strategies deciding what honest useful response to give instead a graceful honest answer instead of a confident but wrong guess](../images/fallback-strategies/1785973290864-502395423.png)

*This is exactly what fallback strategies provide: a graceful honest response once a genuine knowledge gap has been detected.*

---

## 1. Introduction

### 1.1 What is it?

A fallback strategy is a planned alternative path that a system takes when the normal path cannot be trusted. LLM systems need two kinds. Reliability fallbacks handle failures such as timeouts and rate limits and provider outages by retrying or switching to a backup model or serving a cached reply. Knowledge fallbacks handle low confidence by retrieving more context or asking a clarifying question or honestly saying I do not know or handing over to a human.

### 1.2 Why does it exist?

Detection without action changes nothing. Many teams add confidence scores and uncertainty checks and then still send the model's draft to the user because nobody defined what should happen instead. Model APIs also fail in ordinary ways. A 429 rate limit or a 30 second timeout during a sale day is normal. Fallback strategies exist so that both kinds of trouble lead to a planned response.

### 1.3 Why should you learn it?

Fallback design decides how your product behaves on its worst requests. That is where trust is won or lost and where legal risk lives. In the well known Air Canada case of 2024 a tribunal held the airline responsible for wrong bereavement fare advice its chatbot gave. A fallback to the official policy page or a human agent would have avoided it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Ask a good railway enquiry clerk about a train's platform and he tells you at once. Ask about a refund rule he is not sure of and he does not guess. He looks it up in the rule book. If the book does not cover it he sends you to the station master. If the computer system is down he hands you a printed timetable. Each of these is a fallback and each one is better than a confident wrong answer.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fintech support bot in Bengaluru had an uncertainty check that worked well in testing. Yet customers still received made up refund timelines. The logs showed why. The check computed a score and wrote it to the log but the code path always returned the draft anyway. During a festival sale the primary model provider also returned rate limit errors and users saw a raw error page. The fix was a layered fallback chain. Errors went to retries and then a backup model. High uncertainty went to retrieval and then to a human ticket for money related questions.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Confidence Scoring and Calibration and Uncertainty Estimation earlier in this module produce signals. Fallback Strategies close the loop by mapping those signals and any runtime errors to a concrete reply. Without this step the rest of the module has no effect on what users see.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Fallback strategy | A planned alternative path used when the normal answer cannot be trusted or cannot be produced |
| Retry with backoff | Trying the same call again after waiting longer each time. Used for rate limits and brief network errors |
| Model fallback | Sending the request to a backup model or provider when the primary one fails |
| Retrieval fallback | Searching a trusted knowledge base when the model alone is unsure |
| Clarifying question | Asking the user for missing details instead of guessing |
| Abstention | Honestly saying the system does not know and pointing to a reliable source |
| Escalation | Handing the case to a human agent usually with a ticket and the conversation so far |
| Graceful degradation | Serving a simpler but safe experience such as a cached or static reply during an outage |

### 3.2 Fundamental principles

Three principles guide fallback design. First match the fallback to the cause. A timeout needs a retry and an unclear question needs a clarifying question. Second match it to the stakes. A wrong movie fact is harmless but a wrong refund timeline costs money and trust. Third order fallbacks from cheapest to most expensive. Retry before switching provider and retrieve before calling a human.

![Uncertainty Estimation covered in the previous lesson detecting a genuine knowledge gap compared with Fallback Strategies deciding what to actually do once that gap is detected](../images/fallback-strategies/1785973293030-938830337.png)

*This comparison shows exactly how fallback strategies complete the chain started by uncertainty detection.*

### 3.3 Important components

- Error handlers for timeouts and rate limits and server errors with retry limits and backoff.
- A backup model or provider and a static or cached reply as the last resort.
- A retrieval step over trusted documents for uncertain answers.
- A decision point that reads the uncertainty score and the topic risk and chooses clarify or abstain or escalate.
- A human handoff path with ticket creation and a promised response time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The system calls the primary model. If the call errors it retries with exponential backoff and then switches to a backup model or a static reply.
> - The uncertainty score from the previous lesson is read for the draft answer.
> - Low uncertainty means the draft is sent as is.
> - High uncertainty triggers retrieval from a trusted knowledge base. If a passage is found the answer is rebuilt from it.
> - If nothing is found the system picks by stakes and clarity. Money or health questions go to a human. Short vague questions get a clarifying question. Everything else gets an honest admission with a pointer to an official source.

### 4.2 Internal processing

Internally a fallback chain is an ordered list of handlers. Each handler either returns a reply or passes the request on. Reliability handlers wrap the model call itself. Knowledge handlers run after the draft exists. Keeping these as separate layers makes it easy to test each one and to see in logs exactly which layer produced the final reply.

![A genuine knowledge gap gets detected during generation the system selecting a fallback strategy instead of forcing a confident guess checking which fallback approach best fits this specific situation honestly telling the user the model does not know for admit uncertainty routing to a human a search tool or a safer narrower answer for escalate or redirect](../images/fallback-strategies/1785973294642-893030236.png)

*This flow is exactly the practical process behind turning a detected knowledge gap into a genuinely useful response.*

### 4.3 Data flow

The request carries more than the question as it flows through the chain. It carries the uncertainty score and a topic risk label from a simple classifier or keyword rules and the user's channel. Each handler adds a route field such as answer or retrieve or escalate. That route is logged and sent to dashboards. A sudden rise in escalations or backup model use is often the first sign of a model regression or a provider outage.

![Why fallback strategies matter as the final step in this module including turning a detected uncertainty signal into an actual useful response preventing a confident-sounding but wrong guess from ever reaching a real user and completing the chain started by Confidence Scoring and Uncertainty Estimation covered earlier](../images/fallback-strategies/1785973296559-448072124.png)

*Recognizing these benefits together is exactly why fallback strategies complete this module's chain from detecting uncertainty to acting on it well.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Picture three layers. The outer layer wraps every model call with timeouts and retries and a backup provider. The middle layer is the uncertainty router that reads the scores from the previous lesson. The inner layer holds the fallback actions which are retrieval and clarify and abstain and escalate. A shared logger records which layer produced each reply.

![Confidence and uncertainty signals feeding into a fallback decision point the system selecting among several available fallback strategies honest admission human escalation or tool-based redirection getting applied as needed a genuinely helpful honest response reaching the real user every time](../images/fallback-strategies/1785973298132-904247575.png)

*This end-to-end view is exactly how fallback strategies turn detected uncertainty into a consistently honest useful response.*

### 5.2 Component interaction

- This lesson completes Module 10 Hallucination & Reliability. It consumes Confidence Scoring and Calibration and Uncertainty Estimation from the earlier lessons.
- Grounded Generation and Fact-checking from this module are natural retrieval fallbacks.
- Incident Response and Human Feedback in Module 12 handle what happens after a case is escalated.
- The next module Bias & Fairness starts with Bias Detection.

### 5.3 Scalability considerations

Most fallbacks are cheap. A static reply costs nothing and retrieval is one search call. Retries can make an outage worse if every client retries at once so add jitter and a retry limit. Human escalation is the expensive path so it should be reserved for high-stakes topics and its queue size must be planned for peak days.

### 5.4 Where it fits in production

Reliability fallbacks live in the model client or an LLM gateway. Knowledge fallbacks live in the application right after generation and before output guardrails. Escalation connects to the support ticketing system the company already uses.

---

## 6. Examples

### 6.1 Beginner example

The simplest knowledge fallback is a threshold. Above it the draft goes out. Below it the user gets an honest message that points to an official source. Note that the fallback message is specific. It tells the user where to check instead of saying something went wrong.

```python
def reply(answer, confidence, threshold=0.7):
    if confidence >= threshold:
        return answer
    return ("I am not fully sure about this. Please check the latest charges on the bank website "
            "or call customer care at the number printed on your card.")


print(reply("NEFT transfers are free for savings accounts when done online.", 0.92))
print(reply("The forex markup on this card is 1.5 percent.", 0.41))
```

```text
NEFT transfers are free for savings accounts when done online.
I am not fully sure about this. Please check the latest charges on the bank website or call customer care at the number printed on your card.
```

### 6.2 Intermediate example

Reliability fallbacks are built into LangChain. Any runnable has a with_fallbacks method that tries each backup in order when the listed exceptions are raised. Here the primary model times out so the backup model answers. If the backup also failed the static reply would be used.

```python
from langchain_core.runnables import RunnableLambda


class ProviderTimeout(Exception):
    pass


def primary_model(question: str) -> str:
    raise ProviderTimeout("primary provider took more than 10 seconds")


def backup_model(question: str) -> str:
    return f"[backup model] Short answer to: {question}"


def static_reply(question: str) -> str:
    return "Our assistant is busy right now. Your question has been saved and we will reply by SMS."


chain = RunnableLambda(primary_model).with_fallbacks(
    [RunnableLambda(backup_model), RunnableLambda(static_reply)],
    exceptions_to_handle=(ProviderTimeout, ConnectionError),
)

print(chain.invoke("How do I update my KYC?"))
```

```text
[backup model] Short answer to: How do I update my KYC?
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> After Google's AI Overviews suggested adding glue to pizza in May 2024 the company said it added triggering restrictions so the feature does not appear for queries where it was not proving helpful. Not showing an AI answer at all is a valid fallback. Many Indian bank and telecom bots follow a similar pattern. They answer common questions directly and hand anything about disputed transactions to a human agent.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below builds a complete layered fallback chain. A flaky primary model raises rate limit errors and is retried with exponential backoff before the backup model is used. Draft answers with high uncertainty go to knowledge base retrieval and then to escalation or clarification or honest admission depending on the question.

```python
import time
from dataclasses import dataclass


class RateLimited(Exception):
    pass


@dataclass
class Draft:
    text: str
    uncertainty: float


KB = {
    "upi daily limit": "The NPCI UPI limit for most person to person payments is 1 lakh rupees per day. Your bank may set a lower limit.",
}

HIGH_STAKES_WORDS = ("refund", "fraud", "chargeback", "legal", "medical")


class FlakyPrimary:
    def __init__(self, failures):
        self.failures = failures

    def __call__(self, question):
        if self.failures > 0:
            self.failures -= 1
            raise RateLimited("429 from primary provider")
        if "upi" in question.lower():
            return Draft("UPI limits depend on your bank.", uncertainty=1.8)
        if "refund" in question.lower():
            return Draft("Refunds always reach you in 2 days.", uncertainty=2.2)
        if "plan" in question.lower():
            return Draft("I am not sure which plan you mean.", uncertainty=1.6)
        return Draft("You can change your registered email from Settings then Profile.", uncertainty=0.3)


def backup_model(question):
    return Draft("You can change your registered email from Settings then Profile.", uncertainty=0.5)


def call_with_retry(model, question, retries=2, base_delay=0.01):
    for attempt in range(retries + 1):
        try:
            return model(question), "primary"
        except RateLimited:
            if attempt == retries:
                break
            time.sleep(base_delay * 2 ** attempt)
    return backup_model(question), "backup"


def search_kb(question):
    q = question.lower()
    for key, passage in KB.items():
        if all(word in q for word in key.split()):
            return passage
    return None


def answer(question, model, max_uncertainty=1.0):
    draft, source = call_with_retry(model, question)
    if draft.uncertainty <= max_uncertainty:
        return f"answer ({source})", draft.text
    passage = search_kb(question)
    if passage:
        return "retrieve then answer", passage
    if any(word in question.lower() for word in HIGH_STAKES_WORDS):
        return "escalate to human", "I have passed this to our support team. Ticket created and you will hear back within 24 hours."
    if len(question.split()) < 6:
        return "ask to clarify", "Could you tell me which plan or product you mean?"
    return "honest admission", "I do not know this reliably. Please check the official page or ask our support team."


cases = [
    ("How do I change my registered email?", FlakyPrimary(failures=3)),
    ("What is my UPI daily limit?", FlakyPrimary(failures=0)),
    ("When will my refund for order 4471 arrive?", FlakyPrimary(failures=0)),
    ("Upgrade my plan?", FlakyPrimary(failures=0)),
    ("Which plan includes the international roaming pack this month?", FlakyPrimary(failures=0)),
]

for question, model in cases:
    route, text = answer(question, model)
    print(f"Q: {question}\n  route: {route}\n  reply: {text}")
```

```text
Q: How do I change my registered email?
  route: answer (backup)
  reply: You can change your registered email from Settings then Profile.
Q: What is my UPI daily limit?
  route: retrieve then answer
  reply: The NPCI UPI limit for most person to person payments is 1 lakh rupees per day. Your bank may set a lower limit.
Q: When will my refund for order 4471 arrive?
  route: escalate to human
  reply: I have passed this to our support team. Ticket created and you will hear back within 24 hours.
Q: Upgrade my plan?
  route: ask to clarify
  reply: Could you tell me which plan or product you mean?
Q: Which plan includes the international roaming pack this month?
  route: honest admission
  reply: I do not know this reliably. Please check the official page or ask our support team.
```

### 7.2 Code explanation

- call_with_retry retries a rate limited call with delays that double each time and then switches to the backup model. The first case shows this because the primary fails three times.
- answer reads the draft's uncertainty score which in a real system comes from the method in the previous lesson.
- search_kb is a stand-in for retrieval over trusted documents. The UPI question is answered from the knowledge base instead of the vague draft.
- HIGH_STAKES_WORDS is a simple risk rule. The refund question is escalated rather than answered with a made up timeline.
- Short vague questions get a clarifying question and everything else gets an honest admission with a pointer to an official source.

### 7.3 Best coding practices

- Catch specific exceptions such as rate limits and timeouts. Catching every exception hides real bugs.
- Set a total time budget for retries so the user is not kept waiting for a minute.
- Write fallback messages that tell the user what to do next.
- Return the route with the reply so it can be logged and tested.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LangChain gives every runnable a with_fallbacks method for ordered backups on chosen exceptions.
- The OpenAI Python SDK retries some errors automatically and lets you set max_retries and timeout on the client.
- Tenacity is a general Python retry library with exponential backoff and jitter and stop conditions.
- LiteLLM Router and gateways such as OpenRouter can fall back across models and providers with one configuration.

### 8.2 Frameworks

NVIDIA NeMo Guardrails and similar frameworks let you define dialogue rails that route certain topics to fixed responses or human handoff. They are useful when fallback rules are many and need to be reviewed by non engineers.

### 8.3 Tools

On the infrastructure side cloud services offer capacity fallbacks. Amazon Bedrock cross-region inference can route requests to another region when one is busy. A ticketing tool such as Freshdesk or Zendesk usually receives escalations through its API.

### 8.4 When to use each

Use retries and model fallbacks for errors and outages. Use retrieval when the model is unsure but a trusted source exists. Use a clarifying question when the request itself is ambiguous. Use abstention when no source exists and the topic is low risk. Use human escalation when money or health or legal outcomes are involved.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Users get an honest and useful reply even when the model is unsure or down.
- Wrong answers on high-stakes topics are replaced by escalation.
- Outages degrade the product gracefully instead of breaking it.
- Route logs show exactly where the model struggles.

### 9.2 Drawbacks

- Too many fallbacks make the assistant feel unhelpful and users stop using it.
- Backup models may give lower quality or differently formatted answers.
- Human escalation costs money and needs staffing for peak days.
- Badly tuned retries can amplify an outage.

### 9.3 Trade-offs

The main trade-off is helpfulness against safety. A low uncertainty threshold answers more questions but lets more wrong answers through. A high threshold is safer but abstains too often. Tune the threshold separately per topic risk level and watch both the wrong answer rate and the abstention rate.

### 9.4 Common mistakes

- Computing an uncertainty score and never acting on it.
- Using one generic error message for every situation.
- Retrying on errors that will never succeed such as an invalid request.
- Escalating to humans without passing the conversation so the user has to repeat everything.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a layered chain. Retries with backoff and jitter come first and then a backup model and finally a static reply for reliability. For knowledge it is retrieval first and then clarify or abstain or escalate by risk. Every reply records which route produced it.

### 10.2 Optimization techniques

Improve fallback messages using real user feedback and support tickets. Replace generic admissions with links to the exact policy page. Add frequently escalated questions to the knowledge base so they stop needing a human.

### 10.3 Performance recommendations

Keep a strict end-to-end time budget such as 15 seconds. Use a faster backup model so a fallback does not double latency. Stream a short holding message if a fallback will take longer.

---

## 11. Real Company Usage

### 11.1 Air Canada chatbot case

In Moffatt v Air Canada in 2024 a Canadian tribunal ordered the airline to compensate a passenger who relied on wrong bereavement fare advice from its website chatbot. It is a widely cited lesson that a policy question with no reliable answer should fall back to the official policy or a human.

### 11.2 Google AI Overviews

In May 2024 Google explained that after odd AI Overview answers it added triggering restrictions and limited satire and user generated content for some queries. Choosing not to show an AI answer is itself a fallback.

### 11.3 LangChain fallbacks

LangChain documents with_fallbacks as the standard way to switch to another model or chain when a call fails. It is commonly used to fall back from one provider to another during rate limits.

### 11.4 OpenAI rate limit guidance

OpenAI's rate limit documentation recommends retrying with random exponential backoff. Its Python SDK retries certain errors by default and lets you configure the number of retries.

### 11.5 LiteLLM and LLM gateways

LiteLLM Router and hosted gateways such as OpenRouter let teams list fallback models so a request automatically moves to another model or provider when the first one errors.

### 11.6 Amazon Bedrock cross-region inference

Amazon Bedrock offers cross-region inference profiles that route requests to other AWS regions to handle traffic bursts. It is a managed form of capacity fallback.

### 11.7 Production architecture

A typical production setup has an LLM gateway that owns retries and backup providers. Behind it the application runs the uncertainty router and the fallback actions. Escalations create tickets in the support tool with the full conversation. Dashboards show the share of replies by route so that spikes are visible within minutes.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a layered fallback chain for a mobile recharge and bill payment assistant. It must survive provider errors and never invent refund or cashback rules.

### 12.2 Step-by-step implementation

1. Write a fake primary model that fails randomly 20 percent of the time with a rate limit error and a backup model that always works.
2. Add retries with exponential backoff and a total time budget of five seconds.
3. Create a small knowledge base of ten official rules about recharges and refunds.
4. Route uncertain answers to retrieval and then to escalation for refund topics or abstention for others.
5. Run 100 test questions and report the share of replies per route and any wrong answers that slipped through.

### 12.3 Production-ready approach

A production-ready version moves retries and provider fallback into a gateway and adds per-topic thresholds. It also connects escalation to a real ticketing API and adds dashboards and alerts on the route mix.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a fallback that never runs. The uncertainty score is computed but the code returns the draft anyway. Another is catching every exception in the fallback wrapper which hides programming errors and serves static replies for bugs.

### 13.2 Debugging techniques

When a wrong answer reaches a user trace its route in the logs. Check whether the uncertainty score was high and whether the router read it. Also check whether retrieval returned an irrelevant passage that the model then trusted. Unit test each fallback layer with forced errors and forced high scores.

### 13.3 Monitoring

Monitor the share of replies by route and the backup model usage and the escalation queue length. Alert when backup usage jumps because it usually means the primary provider is degraded.

### 13.4 Logging

Log the route and the uncertainty score and the retry count and the provider used for every reply. Log the reason for each escalation so the knowledge base can be improved.

### 13.5 Security and abuse

Attackers can try to force fallbacks to reach a human agent or to trigger expensive retries. Rate limit per user and never let fallback text echo unvalidated user input. Backup providers must meet the same data privacy terms as the primary provider before user data is sent to them.

### 13.6 Cost optimization

Order fallbacks from cheapest to most expensive. Retries and static replies are almost free and retrieval is cheap. Human escalation is costly so keep it for high-stakes topics and keep shrinking it by adding answers to the knowledge base.

---

## 14. Summary

### 14.1 Key takeaways

- Fallback Strategies decide what the system does when the model is unsure or fails.
- Reliability fallbacks are retries and backup models and static replies.
- Knowledge fallbacks are retrieval and clarify and abstain and escalate.
- Pick the fallback by cause and by stakes and order them from cheap to expensive.

### 14.2 Important points to remember

- Make sure every uncertainty signal actually changes the code path.
- Write specific fallback messages that tell the user what to do next.
- Log the route of every reply and watch it on a dashboard.
- The next module covers Bias & Fairness starting with Bias Detection.

### 14.3 Quick revision

Fallback Strategies turn uncertainty scores and runtime errors into planned replies. Retries and backup models keep the product running and retrieval and clarifying questions and honest admissions and human escalation keep it honest. This completes Module 10. The next module covers Bias & Fairness starting with Bias Detection.

