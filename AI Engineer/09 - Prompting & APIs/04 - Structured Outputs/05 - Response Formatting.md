# Response Formatting

*AI Engineer › Prompting & APIs › Structured Outputs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/response-formatting

The previous lesson covered schema-based outputs enforcing a strict data structure. This lesson covers response formatting more broadly: general control over how a response is presented whether that means structure length or tone tailored to whoever or whatever will actually consume it.

![The same underlying content formatted differently for different audiences resulting in the right format for each specific use case](../images/response-formatting/1785881312984-621221860.png)

*This is exactly what response formatting is about: taking the same underlying content and shaping its presentation for whoever will actually use it.*

---

## 1. Introduction

### 1.1 What is it?

Response formatting means deliberately controlling how a response is presented covering structure length and tone tailored to the specific consumer of that response.

### 1.2 Why does it exist?

Response formatting exists because the same underlying content is often needed in different shapes for different purposes like a brief summary for a dashboard versus full detail for a report.

### 1.3 Why should you learn it?

This lesson ties together the earlier structured output formats JSON XML and markdown into one broader mindset: match the format to the real downstream use. A reply that is correct but too long for a push notification or too casual for a bank customer is still a failed reply. Getting this right early saves a lot of prompt rewriting later.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A news story gets written differently for a headline a social media post and a full article even though the underlying facts are the same. Response formatting has a model tailor its output the same way for different needs.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's single AI-generated report format did not work well for both executive summaries and detailed technical review. Formatting responses differently for each audience solved the mismatch.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> JSON XML and markdown generation all covered earlier in this module are specific format choices. Response formatting is the broader skill of choosing and combining the right format dimensions for a given need.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Response formatting | Deliberately shaping a response's structure length and tone for its use |
| Consumer | Whoever or whatever will actually use a given response human or system |
| Format dimension | One aspect of presentation like structure length or tone |
| Surface | The place a response is shown such as a notification a dashboard card an email or an API field |
| Format template | A reusable instruction block that describes the format for one consumer |

### 3.2 Fundamental principles

One fixed format gives the same presentation regardless of audience. Response formatting instead tailors the presentation for each specific need.

![One fixed format giving the same presentation regardless of audience compared with response formatting tailoring presentation for each specific need](../images/response-formatting/1785881314999-169400794.png)

*This comparison shows exactly why a single fixed response format often fails to serve every actual use case well.*

### 3.3 Important components

- Structure like JSON markdown or plain text covered earlier in this module.
- Length matching a brief summary or full detail to the actual need.
- Tone matching formal casual or technical language to the audience.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify who or what will consume the response.
> - Choose the right format for that consumer.
> - State the format requirement explicitly in the prompt.
> - The response arrives already shaped for its actual use.

### 4.2 Internal processing

A model has no idea where its text will be shown. It guesses a format from the prompt. That is why explicit instructions win over hope. Models also copy the style of the prompt itself: a prompt full of markdown headings tends to get markdown back while a plain prose prompt tends to get prose. Concrete limits work better than vague ones so write at most 15 words rather than keep it short. Finally the max token setting is not a length control. It simply cuts the reply off mid sentence so use it only as a safety cap.

![Identifying who will consume the response choosing the right format stating the format requirement explicitly response arriving already shaped for its actual use](../images/response-formatting/1785881316567-705153704.png)

*This flow is exactly the deliberate consumer-first thinking behind effective response formatting.*

### 4.3 Data flow

Content first flows through one generation step. The application then attaches or applies the format for the target consumer: either as an instruction in the prompt or as a rendering step in code. The formatted output goes to its surface and a light check confirms it fits such as a word count for a notification or a JSON parse for an API. Each format varies along three dimensions: structure like JSON markdown or plain text length like a brief summary versus full detail and tone like formal casual or technical.

![Dimensions of response formatting including structure like JSON markdown or plain text length like brief summary versus full detail and tone like formal casual or technical](../images/response-formatting/1785881318301-340325687.png)

*Considering these dimensions together is exactly what lets you tailor a response precisely to how it will actually be used.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application serving multiple different consumers tailors its format requirement per request type. The model generates output matching each specific need and each consumer receives content in its ideal format.

![An application serving multiple different consumers format requirement tailored per request type model generating output matching each specific need each consumer receiving content in its ideal format](../images/response-formatting/1785881320005-157701.png)

*This end-to-end view is exactly how response formatting scales across an application serving genuinely different audiences or systems.*

### 5.2 Component interaction

- The next lesson covers function calling structured output that triggers a specific action.
- This connects directly to JSON generation XML generation and markdown generation all covered earlier in this module as the specific structural choices this broader skill draws on.
- It also builds on output format from Module 1 of this category taking that basic idea into audience aware formatting.

### 5.3 Scalability considerations

A well-designed set of format templates one per consumer type scales cleanly across an application serving many different audiences or systems.

### 5.4 Where it fits in production

Production applications with multiple output surfaces like a dashboard an API and a chat interface typically maintain distinct response formatting for each.

---

## 6. Examples

### 6.1 Beginner example

Requesting a one-sentence summary for a notification versus a full paragraph for a detailed report from the same underlying content.

```python
LENGTH_RULES = {
    "notification": "Reply in one sentence of at most 15 words. No markdown.",
    "report": "Reply in one paragraph of 80 to 120 words. Plain prose.",
}

def build_prompt(content, surface):
    return f"Summarise the update below.\n{LENGTH_RULES[surface]}\n\nUpdate:\n{content}"

def word_count_ok(reply, surface):
    limit = 15 if surface == "notification" else 120
    return len(reply.split()) <= limit

update = "The Pune warehouse moved to a new inventory system on Monday and dispatch times dropped from 2 days to 1 day."
print(build_prompt(update, "notification"))
print(word_count_ok("Pune warehouse now dispatches orders in 1 day instead of 2.", "notification"))
print(word_count_ok("The Pune warehouse completed a big migration this week and as a result customers across Maharashtra are now getting their parcels a full day earlier than before.", "notification"))

```

Output:

```text
Summarise the update below.
Reply in one sentence of at most 15 words. No markdown.

Update:
The Pune warehouse moved to a new inventory system on Monday and dispatch times dropped from 2 days to 1 day.
True
False
```

The prompt states a concrete limit and the code then checks the reply. A reply that breaks the rule can be retried or trimmed before it reaches the phone.

### 6.2 Intermediate example

Requesting a formal technical tone for an internal engineering document versus a casual friendly tone for a customer-facing message.

```python
TONES = {
    "engineering": "Use a formal technical tone. Mention component names and exact numbers.",
    "customer": "Use a warm friendly tone. Avoid jargon and internal names. Keep it under 50 words.",
}

def tone_prompt(incident, audience):
    return (
        "Write an update about this incident.\n"
        f"Audience: {audience}\n"
        f"Style: {TONES[audience]}\n\n"
        f"Incident notes:\n{incident}"
    )

notes = "payments-service p99 latency rose to 4.2 s from 10:05 to 10:40 IST due to a slow DB index; fixed by rebuilding the index"
for audience in TONES:
    print(tone_prompt(notes, audience))
    print("-" * 20)

```

Running this prints both prompts. The incident facts stay the same and only the audience and style lines change so engineers get exact numbers while customers get a short friendly message.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A reporting platform generates the same underlying analysis as a brief JSON summary for its dashboard API and as a detailed markdown report for email delivery both from one shared analysis step.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of formatting the same content differently for different consumers.

```python
def build_formatted_prompt(content_summary, consumer):
    formats = {
        "dashboard": "Respond with a single, brief sentence, no more than 15 words.",
        "report": "Respond with a detailed markdown report, including headings and bullet points.",
        "api": 'Respond only with JSON containing a "summary" field.',
    }
    format_instruction = formats.get(consumer, "Respond in plain text.")
    return f"Summarize this content: {content_summary}\n\n{format_instruction}"

if __name__ == "__main__":
    content = "Q1 revenue grew 12 percent, driven by strong cloud division performance."

    for consumer in ["dashboard", "report", "api"]:
        prompt = build_formatted_prompt(content, consumer)
        print(f"--- {consumer} ---")
        print(prompt)
        print()
```

### 7.2 Code explanation

- build_formatted_prompt selects a different format instruction depending on the intended consumer of the response.
- The same underlying content summary gets reused across all three formatted prompt variants.
- An unknown consumer falls back to plain text so the function never crashes on a new surface.
- Running this file prints the three prompts one after another. Only the last line of each prompt changes which is the whole point.

### 7.3 Render several formats from one result

Calling the model three times for three formats costs three times as much. A cheaper pattern is to ask the model once for a structured result and then render each format in plain code.

```python
import json

analysis = {
    "metric": "Q1 revenue",
    "change_percent": 12,
    "driver": "strong cloud division performance",
    "risks": ["higher cloud costs", "currency movement"],
}

def for_dashboard(a):
    return f"{a['metric']} up {a['change_percent']}% on {a['driver']}."

def for_api(a):
    return json.dumps({"summary": for_dashboard(a), "change_percent": a["change_percent"]})

def for_report(a):
    risks = "\n".join(f"- {r}" for r in a["risks"])
    return (
        f"## {a['metric']}\n\n"
        f"{a['metric']} grew {a['change_percent']} percent, driven by {a['driver']}.\n\n"
        f"### Risks\n{risks}"
    )

print(for_dashboard(analysis))
print(for_api(analysis))
print(for_report(analysis))

```

Output:

```text
Q1 revenue up 12% on strong cloud division performance.
{"summary": "Q1 revenue up 12% on strong cloud division performance.", "change_percent": 12}
## Q1 revenue

Q1 revenue grew 12 percent, driven by strong cloud division performance.

### Risks
- higher cloud costs
- currency movement
```

### 7.4 Controlling length through the API

Some providers also expose format controls as API settings. With GPT-5 family models in the OpenAI Responses API text.verbosity asks for shorter or longer answers. This needs an API key so run it on your own machine.

```python
from openai import OpenAI

client = OpenAI()

response = client.responses.create(
    model="gpt-5-mini",
    instructions="You write release notes for a mobile banking app used across India.",
    input="Summarise: UPI payments now retry automatically once if the bank server times out.",
    text={"verbosity": "low"},
)

print(response.output_text)

```

### 7.5 Best coding practices

- Centralize format definitions per consumer type rather than duplicating format instructions across the codebase.
- Test each format variant against real examples of how that consumer actually uses the content.
- Use concrete limits such as a word count instead of words like brief and check them in code after the reply arrives.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Prompt templates from template-based prompting in Module 2 of this category are well suited to keeping one format variant per consumer.
- Output parsing utilities covered later in this category for validating each format variant matches its expected shape.

### 8.2 Frameworks

LangChain covered in the Frameworks and Tools module later in this category offers prompt templates and output parsers that make it easy to keep several format variants in one application.

### 8.3 Tools

Evaluation and A/B testing approaches from the Prompt Evaluation module later in this category help compare which format variant works best for a given consumer.

### 8.4 When to use each

Use dedicated formatting per consumer whenever an application serves genuinely different audiences or systems from the same underlying content.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Tailored formatting makes content genuinely well-suited to how it will actually be used.
- It avoids the need to force one generic format to serve every different consumer poorly.

### 9.2 Drawbacks

- Maintaining multiple format variants adds more prompt templates to manage and test.
- Generating multiple formats for the same content if done separately can add extra cost.

### 9.3 Trade-offs

Response formatting trades some added template management complexity for content genuinely well-suited to each of its different uses.

### 9.4 Common mistakes

- Using one generic format for every consumer producing content poorly suited to at least some of them.
- Not testing each format variant against how its specific consumer actually uses the content.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice maintains distinct format templates for each meaningfully different consumer of AI-generated content within an application.

### 10.2 Optimization techniques

Where possible generate one structured result and render the shorter or differently formatted versions from it in code rather than calling the model again for each format. Section 7.3 shows this pattern.

### 10.3 Performance recommendations

Test format variants specifically with the people or systems that will actually consume them rather than assuming a format works well in isolation.

---

## 11. Real Company Usage

### 11.1 Google

Gmail's Help me write feature in Google Workspace lets users refine a Gemini drafted email with options such as Formalize Elaborate and Shorten. That is the same content reformatted for tone and length.

### 11.2 OpenAI

OpenAI's Responses API lets developers pick a text format (plain text a JSON object or a strict JSON schema) and newer GPT-5 family models accept a verbosity setting of low medium or high to control answer length.

### 11.3 Anthropic

Anthropic's prompting guidance for Claude notes that the style of the prompt shapes the style of the answer so removing markdown from a prompt reduces markdown in the response. It also recommends saying what format you want rather than what to avoid.

### 11.4 Indian product teams

Many Indian fintech and ecommerce apps send the same event in different shapes: a short SMS or push message an in app card and a detailed email statement. When an LLM writes these texts each surface gets its own format template.

### 11.5 Amazon

Amazon Bedrock exposes many model families through one Converse API so teams keep their format instructions in their own prompt templates instead of relying on one model's defaults.

### 11.6 Microsoft

Microsoft 365 Copilot presents generated content differently across surfaces such as chat answers in Teams and full drafts in Word which is consumer aware formatting at product scale.

### 11.7 Production architecture

A typical production architecture maintains a distinct tested prompt template for each meaningfully different consumer of its AI-generated content.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool that generates three different formatted versions of the same content summary tailored to different consumers.

### 12.2 Step-by-step implementation

1. Pick a piece of content to summarize.
2. Define format requirements for three different consumers like a dashboard a report and an API.
3. Build a formatted prompt for each consumer.
4. Compare the three resulting formatted prompts.

### 12.3 Production-ready approach

A production-ready approach maintains a centralized set of tested format templates per consumer reusing shared content generation where possible to control cost.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a format template drifting out of sync with what a specific consumer actually needs after that consumer's requirements change. Another is using a low max token limit to get short answers which cuts replies off mid sentence instead of making them shorter.

### 13.2 Debugging techniques

When a specific consumer reports formatting issues review whether its dedicated template still matches its current actual requirements.

### 13.3 Monitoring

Monitor formatting-related issues separately per consumer since a problem specific to one format should not be confused with a broader issue.

### 13.4 Logging

Log which format template and consumer type were used for each response making formatting issues easy to trace back to their source.

### 13.5 Security

Ensure sensitive detail included in a full-format response is appropriately excluded from a more public-facing brief format variant.

### 13.6 Cost optimization

Where feasible derive shorter format variants from one detailed generation rather than generating each format from scratch separately.

---

## 14. Summary

### 14.1 Key takeaways

- Response formatting deliberately shapes structure length and tone to match how content will actually be used.
- It ties together JSON XML and markdown formatting into a broader consumer-aware mindset.
- A dedicated format template per consumer produces content genuinely well-suited to each different use.

### 14.2 Important points to remember

- Always identify the actual consumer before choosing a response format.
- Maintain distinct tested templates per meaningfully different consumer.
- The next lesson covers function calling structured output that triggers a specific action.

### 14.3 Quick revision

Response formatting deliberately shapes a response's structure length and tone to match its actual consumer tying together the structured formats covered earlier in this module. The next lesson covers function calling structured output that triggers a specific action.

