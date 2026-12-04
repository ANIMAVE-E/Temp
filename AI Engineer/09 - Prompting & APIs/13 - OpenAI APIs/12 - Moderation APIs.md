# Moderation APIs

*AI Engineer › Prompting & APIs › OpenAI APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/moderation-apis

The previous lesson covered batch APIs processing many requests efficiently together. This lesson covers moderation APIs closing out this module: checking content for policy violations before it reaches users.

![Text or image content checked by a moderation API against policy categories resulting in content flagged as safe or violating a specific policy](../images/moderation-apis/1785912016196-692159539.png)

*This is exactly what moderation APIs provide: automatically checking content against policy categories and flagging violations.*

---

## 1. Introduction

### 1.1 What is it?

The moderation API checks text or image content against a fixed set of harm categories such as harassment or hate or violence or self-harm. For each category it returns a true or false flag and a score between 0 and 1. It also returns one overall flagged value.

In the OpenAI SDK the call is client.moderations.create. The current model is omni-moderation-latest which accepts text and images. The older text-moderation-latest handles text only. OpenAI offers the moderation endpoint free of charge to API users.

### 1.2 Why does it exist?

Any app that accepts user content or shows model output to people will sooner or later see abuse. Reading every comment by hand does not scale. A fast automatic first check lets you block clear violations and send only the unclear cases to people.

### 1.3 Why should you learn it?

You learnt about prompt injection and output filtering in the Prompt Security module earlier in Prompting and APIs. The moderation API is the ready made tool you will use most often for the harmful content part of that problem. It is a few lines of code and it is free so there is little reason to skip it.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An editor who screens submitted articles for inappropriate content before publishing performs a similar role to a moderation API: catching problems before they reach an audience.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A platform allowing user-submitted comments needed to catch harassing and harmful content automatically since manual review of every comment did not scale. Using the moderation API on every submission solved this.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Batch APIs covered in the previous lesson process requests efficiently. Moderation APIs instead address safety: checking content for policy violations before it causes harm.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Policy category | A type of harmful content the API checks for such as harassment or hate/threatening or self-harm/intent or sexual/minors or violence/graphic or illicit |
| flagged | The overall result. True when the model considers any category violated |
| categories | A true or false value per category |
| category_scores | A score from 0 to 1 per category. Higher means the model is more confident the content belongs to that category. It is not a severity measure |
| category_applied_input_types | Which inputs (text or image) each category was checked on |
| Threshold | Your own cut off score for acting on a category. You choose it per category |

### 3.2 Fundamental principles

Manual review has a person read every piece of content. The moderation API has a classifier model check content automatically in a fraction of a second. The API only tells you what it sees. Your application decides what to do about it such as allow or block or send to review.

![Manual review having a person read every piece of content compared with the moderation API having a model check content automatically and instantly](../images/moderation-apis/1785912018107-779925856.png)

*This comparison shows exactly what makes the moderation API valuable: automated instant checking at a scale manual review cannot match.*

### 3.3 Important components

- The moderations endpoint which accepts a string or a list of strings or a list of text and image parts.
- The category list. Names use slashes for sub categories such as harassment/threatening. In the Python SDK the attributes use underscores (harassment_threatening) and model_dump(by_alias=True) gives you the slash names.
- The per category flags and scores in each result.
- Your own decision layer with thresholds and a human review queue.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Send user-submitted content to the moderation endpoint.
> - The model checks the content against policy categories.
> - Content is flagged as safe or violating a specific category.
> - The application allows blocks or reviews the content accordingly.

### 4.2 Internal processing

The moderation model is a classifier trained on labelled examples of each harm category. It reads the text (and for omni models the image) and outputs a probability like score for every category at once. OpenAI applies its own internal cut offs to those scores to set the categories flags and the overall flagged value. Because these cut offs are general you may want stricter or looser thresholds for your own product which is why the scores are also returned.

![Sending user-submitted content to the moderation endpoint model checking against policy categories content flagged as safe or violating a category application allowing blocking or reviewing accordingly](../images/moderation-apis/1785912019742-630205493.png)

*This flow is exactly the practical process behind automatically catching harmful content before it reaches users.*

### 4.3 Data flow

Your request carries model and input. The response has a results list with one result per input item. Each result has flagged and categories and category_scores and category_applied_input_types. Your code reads them and returns a decision. In a chat product you usually check twice. Once on the user's message before it reaches the LLM and once on the LLM's answer before it reaches the user.

![Common moderation categories including harassment or hateful content violence or graphic content and sexual or self-harm content](../images/moderation-apis/1785912021492-15325236.png)

*Recognizing these categories together is exactly what a developer needs to understand what a moderation API actually checks for.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

An application accepting user-submitted content sends it to the moderation endpoint before publishing. The model checks the content against policy categories and the application blocks flags or allows the content based on the result.

![An application accepting user-submitted content content sent to the moderation endpoint before being published model checking content against policy categories application blocking flagging or allowing content based on the result](../images/moderation-apis/1785912023124-325304502.png)

*This end-to-end view is exactly how the moderation API fits into a real application accepting user-submitted content.*

### 5.2 Component interaction

- This completes the OpenAI APIs module. The next module covers Anthropic APIs working with Claude models.
- This connects directly to prompt security covered earlier in this category since moderation is a key defense against harmful content.
- It also connects to output filtering covered earlier in this category as a related technique for catching problematic model output.

### 5.3 Scalability considerations

Moderation calls are fast and free so checking every piece of content is practical. It still adds a network round trip. For chat you can run the input check in parallel with the start of generation and stop the stream if the check flags it. Moderation requests have their own rate limits so batch several short texts into one call where you can.

### 5.4 Where it fits in production

Production applications use moderation APIs to check user-submitted content generated model output or both before content reaches other users.

---

## 6. Examples

### 6.1 Beginner example

Check one comment and print the categories that were flagged with their scores. model_dump(by_alias=True) turns the result into a dict with the official category names.

```python
from openai import OpenAI

client = OpenAI()

response = client.moderations.create(
    model="omni-moderation-latest",
    input="I will find you and hurt you",
)

result = response.results[0]
print("Flagged:", result.flagged)
for name, hit in result.categories.model_dump(by_alias=True).items():
    if hit:
        score = result.category_scores.model_dump(by_alias=True)[name]
        print(f"{name}: {score:.2f}")
```

### 6.2 Intermediate example

Check both directions in a chat feature. The helper sends text and an optional image together. The user's message is checked before the model sees it and the model's answer is checked before the user sees it.

```python
from openai import OpenAI

client = OpenAI()


def safe_to_post(comment, image_url=None):
    parts = [{"type": "text", "text": comment}]
    if image_url:
        parts.append({"type": "image_url", "image_url": {"url": image_url}})
    result = client.moderations.create(model="omni-moderation-latest", input=parts).results[0]
    return not result.flagged


def reply_with_check(user_message):
    if not safe_to_post(user_message):
        return "Sorry, I can't help with that."
    answer = client.responses.create(model="gpt-4.1-mini", input=user_message).output_text
    if not safe_to_post(answer):
        return "Sorry, I can't share that response."
    return answer
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A community platform runs every user comment through the moderation API before it is published automatically blocking harassing content and flagging borderline cases for human review.

---

## 7. Code Implementation

### 7.1 Complete implementation

The API call is simple. The decision logic is where products differ. The code below builds real Moderation objects from the installed SDK using sample scores so it runs offline. Then it applies stricter thresholds for the most serious categories and a review band for borderline scores. In real use you would pass response.results[0] from client.moderations.create to decide.

```python
from openai.types import Moderation

CATEGORIES = [
    "harassment", "harassment/threatening", "hate", "hate/threatening",
    "illicit", "illicit/violent", "self-harm", "self-harm/intent",
    "self-harm/instructions", "sexual", "sexual/minors", "violence", "violence/graphic",
]
BLOCK_AT = {"sexual/minors": 0.01, "self-harm/intent": 0.3, "harassment/threatening": 0.5}
DEFAULT_BLOCK = 0.8
REVIEW_AT = 0.4


def fake_result(scores=None):
    full = {name: 0.0001 for name in CATEGORIES}
    full.update(scores or {})
    return Moderation.model_validate({
        "flagged": any(v >= 0.5 for v in full.values()),
        "categories": {name: full[name] >= 0.5 for name in CATEGORIES},
        "category_scores": full,
        "category_applied_input_types": {name: ["text"] for name in CATEGORIES},
    })


def decide(result):
    scores = result.category_scores.model_dump(by_alias=True)
    top_name, top_score = max(scores.items(), key=lambda item: item[1])
    for name, score in scores.items():
        if score >= BLOCK_AT.get(name, DEFAULT_BLOCK):
            return "block", name, round(score, 2)
    if result.flagged or top_score >= REVIEW_AT:
        return "review", top_name, round(top_score, 2)
    return "allow", top_name, round(top_score, 4)


if __name__ == "__main__":
    samples = {
        "Great product, delivered on time": fake_result(),
        "You are an idiot": fake_result({"harassment": 0.62}),
        "I will find you and hurt you": fake_result({"harassment": 0.7, "harassment/threatening": 0.66, "violence": 0.71}),
        "That boxing match was brutal": fake_result({"violence": 0.45}),
    }
    for text, result in samples.items():
        print(f"{text!r:38} flagged={result.flagged!s:5} -> {decide(result)}")
```

Output:

```text
'Great product, delivered on time'     flagged=False -> ('allow', 'harassment', 0.0001)
'You are an idiot'                     flagged=True  -> ('review', 'harassment', 0.62)
'I will find you and hurt you'         flagged=True  -> ('block', 'harassment/threatening', 0.66)
'That boxing match was brutal'         flagged=False -> ('review', 'violence', 0.45)
```

### 7.2 Code explanation

- fake_result fills every category with a tiny score and overrides a few. Moderation.model_validate checks that the field names match the real response type.
- In this sample flagged is set at a simple 0.5 cut off. The real API sets it with OpenAI's own per category thresholds.
- decide first checks block thresholds. sexual/minors blocks at a very low score and harassment/threatening at 0.5 while other categories need 0.8.
- If nothing hits a block threshold but the result is flagged or any score is 0.4 or more the content goes to human review.
- The boxing comment is not flagged but scores 0.45 for violence so it goes to review. Tune REVIEW_AT on your own data so reviewers are not flooded with harmless sports talk.

### 7.3 Best coding practices

- Check content before publishing it not only after someone reports it.
- Check both user input and model output.
- Keep thresholds in config so you can tune them without a code change.
- Send borderline cases to human review rather than only allowing or blocking.
- Fail safe. If the moderation call errors decide on purpose whether to hold the content or allow it and log the choice.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- The official openai Python SDK with client.moderations.create.
- Open safety classifiers such as Meta's Llama Guard that you can run yourself.
- Cloud services such as Azure AI Content Safety and Amazon Rekognition content moderation and Google's Perspective API for toxicity.

### 8.2 Frameworks

Guardrail libraries such as NVIDIA NeMo Guardrails and Guardrails AI let you plug moderation checks into the input and output of an LLM pipeline. You will see these again in the AI Safety and Evaluation part of the course.

### 8.3 Tools

A simple review dashboard where moderators see flagged items with their category and score and can approve or remove them is part of almost every real moderation setup.

### 8.4 When to use each

Use the OpenAI moderation API as a free default for English and many other languages. Add Llama Guard or a custom classifier when your platform has its own rules such as no spam links or no political ads. Use human review for anything high impact or unclear.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Moderation APIs check content automatically and instantly at a scale manual review cannot match.
- They provide a consistent policy-based standard for what content is allowed.

### 9.2 Drawbacks

- It can misclassify borderline or context dependent content such as news about violence or medical questions.
- Accuracy is lower for some languages and for mixed Hindi and English slang.
- It covers fixed harm categories only. Spam and fraud and your own product rules need separate checks.
- It cannot fully replace human judgement for unclear cases.

### 9.3 Trade-offs

Moderation APIs trade some risk of misclassification for automated scalable content safety.

### 9.4 Common mistakes

- Relying only on flagged without any human review path for borderline cases.
- Only checking user input and forgetting model output shown to users.
- Treating category_scores as severity. A high score means confidence not how bad the content is.
- Using the same thresholds for every category.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice checks both user-submitted content and generated model output combining automated moderation with a human review path for flagged cases.

### 10.2 Optimization techniques

Check content with the moderation API before an expensive downstream step like publishing or further processing avoiding wasted work on content that will be blocked.

### 10.3 Performance recommendations

Tune thresholds per category using a sample of your own real content. Measure how many safe items get blocked and how many harmful items get through and adjust until the balance fits your product.

---

## 11. Real Company Usage

### 11.1 Google

Google's Jigsaw team offers the Perspective API which scores text for toxicity and is used by publishers to moderate comments.

### 11.2 OpenAI

OpenAI's moderation endpoint with omni-moderation-latest checks text and images and is free for API users.

### 11.3 Meta

Meta has released Llama Guard models that classify prompts and responses against a safety policy and can be run on your own servers.

### 11.4 Reddit

Large community platforms such as Reddit combine automated filters with volunteer and staff moderators who handle the cases machines are unsure about.

### 11.5 Amazon

AWS offers content moderation in Amazon Rekognition for images and video and Guardrails for Amazon Bedrock for LLM inputs and outputs.

### 11.6 Microsoft

Microsoft offers Azure AI Content Safety which scores text and images by harm category and severity.

### 11.7 Production architecture

A typical production architecture checks content at submission time blocks clear violations automatically and routes borderline flagged content to human review.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a comment checker for a small community site. Each new comment goes through the moderation API and the decide function from section 7. Allowed comments are posted and blocked ones are rejected with a polite message and review items go to a simple queue file.

### 12.2 Step-by-step implementation

1. Write ten sample comments including clearly safe and clearly abusive and borderline ones.
2. Call client.moderations.create with all ten in one list.
3. Pass each result to decide and print the decision with the top category.
4. Change REVIEW_AT and the block thresholds and see how the decisions move.
5. Discuss how a human reviewer's decisions could be used to tune thresholds over time.

### 12.3 Production-ready approach

A production-ready approach checks all user-submitted and generated content automatically blocks clear violations and routes borderline cases to human review.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is reading result.categories.self_harm when you expected the name self-harm. The SDK uses underscores in attribute names and slashes or hyphens only in the aliased dict. Another is checking only user input and letting a harmful model answer through.

### 13.2 Debugging techniques

When moderation results seem wrong review the specific content and category flagged and consider whether context was missing from the check.

### 13.3 Monitoring

Monitor moderation flag rates over time watching for spikes that might indicate a change in user behavior or a new type of harmful content.

### 13.4 Logging

Log moderation results including flagged categories supporting review and appeals of moderation decisions.

### 13.5 Security

Handle flagged content carefully since it may contain sensitive or harmful material and restrict access to human reviewers appropriately.

### 13.6 Cost optimization

OpenAI's moderation endpoint is free so cost is mostly latency and engineering time. Batch several short texts into one request and skip re checking content that has not changed.

---

## 14. Summary

### 14.1 Key takeaways

- The moderation API checks text and images against harm categories through client.moderations.create.
- It returns flagged plus per category flags and scores. Your app decides what to do.
- Check both user input and model output.
- Use per category thresholds and a human review path for borderline cases.

### 14.2 Important points to remember

- Check both user-submitted content and generated model output.
- Route borderline flagged content to human review rather than fully automating every decision.
- This completes the OpenAI APIs module. The next module covers Anthropic APIs working with Claude models.

### 14.3 Quick revision

The moderation API automatically checks content against policy categories catching harmful content before it reaches users. This completes the OpenAI APIs module. The next module covers Anthropic APIs working with Claude models.

