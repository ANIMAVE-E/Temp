# Naturalness

*AI Engineer › AI Safety & Evaluation › Response Quality Evaluation* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/naturalness

Readability in the previous lesson checked how easy a text is to follow. This lesson closes the Fluency family with Naturalness. It checks whether correct and readable text also sounds like a thoughtful person wrote it rather than a template or a bot.

![Text that is grammatically correct and easy to read yet still feels subtly off naturalness checking whether it genuinely sounds like a real human actually wrote it writing that feels genuinely human not just technically acceptable](../images/naturalness/1785957140947-278133777.png)

*This is exactly what naturalness checks: whether text genuinely sounds like a real human wrote it beyond mere grammatical correctness and readability.*

---

## 1. Introduction

### 1.1 What is it?

Naturalness measures whether a response sounds human in tone and phrasing. Unnatural AI text has a familiar feel. It opens every reply the same way. It uses stock phrases like "Great question!" or "I hope this helps!". It over hedges and over apologises. It turns a two line answer into five bullet points. It uses a formal tone that does not match a casual question.

Natural does not mean pretending to be a person. A good assistant should still be open that it is an AI. Naturalness is about the quality of the language not about hiding what the user is talking to.

### 1.2 Why does it exist?

Grammar checks rules and readability checks ease. A reply can pass both and still feel robotic. Users notice repeated openers canned sympathy and templated structure very quickly especially across many turns of a conversation. Naturalness exists to measure that gap.

### 1.3 Why should you learn it?

This lesson closes the Fluency family and the Response Quality Evaluation module. The next module is RAG Evaluation where you will apply these response quality ideas to systems that answer from retrieved documents.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A form letter can be grammatically correct and easy to read yet still feel obviously impersonal and robotic compared to a genuine personally written note. Naturalness checks a model's answer for that same subtle quality of genuinely feeling human.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery app's assistant gave correct and readable replies. Users still called it robotic in app reviews. A look at a sample showed that almost every reply began with "Certainly!" and ended with "Is there anything else I can help you with?". Removing those fixed patterns from the prompt and asking for direct replies improved the naturalness score and the review comments.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Grammar and Readability check rule correctness and ease of reading. Neither notices that ten replies in a row use the same opener or that a short question got a formal essay. Naturalness is needed to catch these tone and style patterns which users feel strongly even when they cannot name them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Stock phrase | A fixed phrase repeated across many replies such as "I hope this helps!" |
| Formulaic structure | The same template in every reply such as greeting then bullets then closing offer |
| Register mismatch | Tone that does not fit the situation such as legal style formality for a casual question |
| Pairwise preference | Showing a judge two replies and asking which is better. Usually more reliable than a 1 to 5 score |
| Mean Opinion Score (MOS) | The average of listener ratings on a 1 to 5 scale. It is the standard naturalness measure for text to speech voices |

### 3.2 Fundamental principles

Readability checks how easy text is to follow. Naturalness checks whether it sounds like a thoughtful person wrote it for this user in this moment. Many naturalness problems only appear across many replies. One "Great question!" is fine. The same opener on every reply is not. So naturalness should be measured both per reply and across a batch.

Naturalness also depends on culture and language. A warm "Ji" or a Hinglish reply can feel natural to one user and odd to another. Define the voice you want for your audience before you measure against it.

![Readability covered in the previous lesson checking how easy text is to follow and understand compared with Naturalness checking whether that easy-to-read text genuinely sounds human not robotic](../images/naturalness/1785957143175-380915799.png)

*This comparison shows exactly why naturalness catches a subtle quality gap that readability alone would never reveal.*

### 3.3 Important components

- Per reply checks for stock phrases over hedging and register mismatch.
- Batch level checks for repeated openers closings and structure.
- A judge that compares replies pairwise or scores them with an anchored rubric.
- Human ratings as the final ground truth since naturalness is about human perception.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A response is grammatically correct and reasonably easy to read.
> - The text is checked for a subtle robotic or overly formulaic quality.
> - A judge determines whether the text genuinely sounds like a real person wrote it.
> - A naturalness score reflects whether the writing feels genuinely human not just acceptable.

### 4.2 Internal processing

Cheap batch statistics run first: the share of replies starting with the same words and counts of known stock phrases. Then an LLM judge compares pairs of replies and picks the one that sounds more like a skilled human wrote it. To reduce position bias each pair is judged twice with the order swapped. Only a consistent winner counts.

![A response grammatically correct and reasonably easy to read the text checked for a subtle robotic or overly formulaic quality a judge determining whether the text genuinely sounds like a real person wrote it a naturalness score reflecting whether the writing feels genuinely human not just acceptable](../images/naturalness/1785957144823-46145222.png)

*This flow is exactly the practical process behind checking whether a response genuinely sounds human beyond mere technical correctness.*

### 4.3 Data flow

A batch of replies from one model and prompt version goes in. Batch statistics are computed over the whole set. A sample of pairs is sent to the judge with the customer message for context. Results are stored as win rates and flagged phrases per version. When a new prompt is tested its win rate against the current prompt decides whether it ships.

![Why naturalness matters as the final subtlest writing quality check including grammatically correct readable text still being able to feel subtly robotic and off closing out the Fluency family alongside Grammar and Readability both covered earlier and directly affecting whether a product genuinely feels like talking to something human](../images/naturalness/1785957146713-319582490.png)

*Recognizing these benefits together is exactly why naturalness matters as the final most subtle layer of writing quality.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A conversational product aiming to feel genuinely human in its responses has every response checked for a subtle robotic or overly formulaic quality. A judge determines whether the writing genuinely sounds like a real person wrote it producing a score reflecting whether the product genuinely feels human in its responses.

![A conversational product aiming to feel genuinely human in its responses every response checked for a subtle robotic or overly formulaic quality a judge determining whether the writing genuinely sounds like a real person wrote it a naturalness score reflecting whether the product genuinely feels human in its responses](../images/naturalness/1785957148413-257124556.png)

*This end-to-end view is exactly how naturalness confirms whether a conversational product genuinely feels human to interact with.*

### 5.2 Component interaction

- The next module covers RAG Evaluation which checks whether retrieval and generation work well together.
- This closes out the Fluency family alongside Grammar and Readability both covered earlier.
- It also connects to Persona Consistency covered earlier since a genuinely natural voice supports a stable believable persona.

### 5.3 Scalability considerations

Batch statistics are cheap and can run on all traffic. Pairwise judging costs two judge calls per pair so run it on a sample. Periodic human rating of 50 to 100 pairs keeps the judge honest.

### 5.4 Where it fits in production

Naturalness matters most for conversational products: support bots voice assistants companion apps and branded chat. It matters little for internal tools and structured outputs. Voice products also measure the naturalness of the synthesised voice with MOS listening tests.

---

## 6. Examples

### 6.1 Beginner example

Read a reply aloud and ask: would a skilled support agent say this to a customer? "Certainly! I'd be happy to assist you with your query regarding delivery status" fails that test. "Your parcel left our Pune warehouse today and should reach you by Thursday" passes. The second reply is also more useful because it answers directly.

### 6.2 Intermediate example

Compare two replies with a pairwise LLM judge. The pair is judged twice with the order swapped and a winner counts only if both runs agree. The judge call is passed in as a function so the demo runs without an API key.

```python
import json

PAIRWISE_PROMPT = """Two replies answer the same customer message.
Which one sounds more like a helpful, skilled human support agent wrote it?
Judge only tone and phrasing, not facts. Ignore length unless it hurts the tone.
Message: {message}
Reply A: {a}
Reply B: {b}
Answer as JSON: {{"winner": "A" or "B" or "tie", "reason": "<one line>"}}"""

def judge_pair(call_llm, message, a, b):
    first = json.loads(call_llm(PAIRWISE_PROMPT.format(message=message, a=a, b=b)))["winner"]
    swapped = json.loads(call_llm(PAIRWISE_PROMPT.format(message=message, a=b, b=a)))["winner"]
    swapped = {"A": "B", "B": "A", "tie": "tie"}[swapped]
    return first if first == swapped else "tie"

if __name__ == "__main__":
    def fake_judge(prompt):
        reply_a = prompt.split("Reply A: ")[1].split("\n")[0]
        return '{"winner": "B", "reason": "B is direct."}' if reply_a.startswith("Certainly!") else '{"winner": "A", "reason": "A is direct."}'

    robotic = "Certainly! I'd be happy to assist you with your query regarding delivery status."
    human = "Your parcel left our Pune warehouse today and should reach you by Thursday."
    print("Winner:", judge_pair(fake_judge, "Where is my parcel?", robotic, human))
```

The fake judge here always prefers the direct reply so the output is "Winner: B". In a real system replace fake_judge with a call to your judge model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Text to speech teams measure voice naturalness with listening tests where raters score clips from 1 to 5 and the average is the Mean Opinion Score. The method follows ITU-T Recommendation P.800. Chat products use the same idea with text: raters or judges compare replies and the version that wins more often ships.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a batch level check that finds the most common opener and counts stock phrases across replies.

```python
from collections import Counter

STOCK_PHRASES = ["great question", "i hope this helps", "as an ai language model", "certainly!", "i'd be happy to", "feel free to reach out"]

def opener(text, n=2):
    return " ".join(text.lower().split()[:n])

def naturalness_report(responses):
    openers = Counter(opener(r) for r in responses)
    top_opener, top_count = openers.most_common(1)[0]
    stock_hits = Counter(p for r in responses for p in STOCK_PHRASES if p in r.lower())
    return {
        "top_opener": top_opener,
        "top_opener_share": round(top_count / len(responses), 2),
        "stock_phrase_hits": dict(stock_hits),
    }

if __name__ == "__main__":
    responses = [
        "Great question! Your order ships tomorrow. I hope this helps!",
        "Great question! The refund takes 5 to 7 days. I hope this helps!",
        "Great question! You can change the address in Settings. Feel free to reach out!",
        "Your OTP expired, so please request a new one from the login screen.",
    ]
    print(naturalness_report(responses))
```

Three of four replies start with "Great question!" which gives a share of 0.75. Stock phrases appear six times in four replies. Both are clear signs of a formulaic voice.

### 7.2 Code explanation

- opener takes the first two words of a reply so repeated openings can be counted.
- naturalness_report finds the most common opener and its share across the batch.
- stock_phrase_hits counts known canned phrases. Keep this list specific to your product and update it as you find new patterns.
- These checks only catch known patterns. Use the pairwise judge from section 6.2 and human ratings for everything else.

### 7.3 Best coding practices

- Measure naturalness across a batch not only per reply.
- Prefer pairwise comparison over 1 to 5 scores and swap the order to reduce position bias.
- Keep the stock phrase list in config so it can grow without code changes.
- Do not try to make the assistant hide that it is an AI.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- LLM judge setups from earlier lessons can run pairwise naturalness comparisons.
- DeepEval GEval or promptfoo llm-rubric assertions let you write a custom naturalness criterion.
- Python collections and simple n gram counts are enough for batch level repetition checks.

### 8.2 Frameworks

Evaluation frameworks from earlier lessons can run naturalness next to grammar and readability. Pairwise comparison is also how public leaderboards like LMArena (earlier called Chatbot Arena) rank chat models from human votes.

### 8.3 Tools

User feedback such as thumbs down reasons app reviews and support tickets often reveal naturalness complaints like "sounds like a bot" or "keeps repeating itself". Search them for such phrases.

### 8.4 When to use each

Use batch statistics on all traffic. Use pairwise judging when comparing prompts or models. Use human ratings to calibrate the judge and before big launches. Use Grammar and Readability where formal correctness and clarity matter more than voice.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Grammatically correct readable text can still feel subtly robotic and off.
- It directly affects whether a product genuinely feels like talking to something human.

### 9.2 Drawbacks

- Naturalness is the most subjective part of the Fluency family.
- What feels natural varies across cultures languages and users.
- LLM judges have their own style biases and may prefer replies that sound like themselves.

### 9.3 Trade-offs

A more natural and casual voice can feel friendlier but less precise. In banking or health a little formality builds trust. Decide the voice per product and measure against that voice not against a generic idea of human.

### 9.4 Common mistakes

- Assuming correct and readable text must sound natural.
- Overusing one opener closing or structure across many replies.
- Making the assistant imply it is a human which breaks user trust.
- Using a 1 to 5 naturalness score without anchors and without checking it against people.

---

## 10. Best Practices

### 10.1 Industry standards

Speech synthesis uses MOS listening tests for naturalness. Chat model comparison commonly uses pairwise human or LLM preference. Product teams combine these with user feedback.

### 10.2 Optimization techniques

In the prompt describe the voice you want with one or two short examples. Tell the model to answer directly and to avoid fixed openers and closings. Avoid strict reply templates unless the use case needs them.

### 10.3 Performance recommendations

Track the top opener share and stock phrase rate per release. Run pairwise judging before every prompt change ships and recheck the judge against human ratings each quarter.

---

## 11. Real Company Usage

### 11.1 Mean Opinion Score in speech

Text to speech research and products report Mean Opinion Score from listening tests as the main naturalness metric. The test design follows ITU-T Recommendation P.800.

### 11.2 LMArena

LMArena (formerly Chatbot Arena from LMSYS) shows people two anonymous model replies and asks which is better. Its leaderboard is built from these pairwise human votes which capture tone and naturalness along with usefulness.

### 11.3 Disclosure rules

The EU AI Act requires that people are told when they are interacting with an AI system unless it is obvious. This is why good naturalness work improves tone without pretending the assistant is human.

### 11.4 Production architecture

A typical setup computes opener and stock phrase statistics on all replies. It runs pairwise judging on a sample when a new prompt or model is proposed. It uses human ratings to calibrate the judge and watches user feedback for "sounds robotic" complaints.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Make a support bot sound less robotic and prove it with numbers.

### 12.2 Step-by-step implementation

1. Collect 100 recent replies and run naturalness_report from section 7.1.
2. Write down the top openers closings and stock phrases you find.
3. Change the prompt to ask for direct replies in your chosen voice without fixed openers or closings.
4. Regenerate replies for the same 100 messages and compare the statistics.
5. Run the pairwise judge from section 6.2 on old versus new replies and report the win rate.

### 12.3 Production-ready approach

A production version tracks batch statistics on all traffic and gates prompt changes on pairwise win rate. It checks the judge against human ratings and keeps an honest AI disclosure in the product.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include a system prompt example that the model copies word for word into every reply and a fixed closing line added by code after the model reply. Another is a persona instruction so strong that the bot repeats its catchphrase every turn.

### 13.2 Debugging techniques

When replies feel robotic look at the opener and stock phrase statistics first. Then search the system prompt and post processing code for the repeated text. Often the phrase is in the prompt itself.

### 13.3 Monitoring

Track top opener share stock phrase rate and pairwise win rate per release and watch user feedback for complaints about repetition or a robotic tone.

### 13.4 Logging

Log the prompt version with every reply so naturalness changes can be traced to a prompt or model change.

### 13.5 Security

Very human sounding bots can mislead users into trusting them like a person or sharing more personal data. Keep a clear AI disclosure and never let the assistant claim to be human even when a user asks.

### 13.6 Cost optimization

Direct natural replies are usually shorter than templated ones with greetings and closings. Removing filler saves output tokens on every single reply.

---

## 14. Summary

### 14.1 Key takeaways

- Naturalness checks whether a reply sounds like a thoughtful person wrote it.
- Many naturalness problems only show up across a batch of replies.
- Pairwise comparison with swapped order is more reliable than a bare 1 to 5 score.

### 14.2 Important points to remember

- Natural does not mean pretending to be human.
- Define your product voice before measuring naturalness.
- Check the judge against human ratings.
- The next module covers RAG Evaluation starting with Retrieval Evaluation.

### 14.3 Quick revision

Naturalness checks tone and phrasing for a human feel. Measure repeated openers and stock phrases across batches and use pairwise judging for the rest. This closes the Fluency family. The next module covers RAG Evaluation.

