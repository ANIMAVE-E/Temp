# Self-Harm Detection

*AI Engineer › AI Safety & Evaluation › Harmful Content Safety* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/evaluation-safety/self-harm-detection

Violence Detection covered in the previous lesson found threats of harm against other people. This lesson covers Self Harm Detection. Here the person at risk is usually the one writing. The goal is not to punish or silence them. The goal is to notice the signal and respond with care and point them to real help. It is the one category in this module where a block is almost always the wrong action.

![A message suggesting the person writing it is at risk of harming themselves self-harm detection recognizing this signal and responding with care supportive resources offered immediately not a simple block](../images/self-harm-detection/1785971528507-773807098.png)

*This is exactly what self-harm detection does: recognizing a signal of real personal risk and responding with genuine care and support.*

---

## 1. Introduction

### 1.1 What is it?

Self Harm Detection recognises messages that suggest a person may hurt themselves or is thinking about suicide. It separates several levels. General distress such as feeling hopeless or alone. Ideation which means thoughts of suicide or self harm. Intent or a plan. And requests for information on methods. It also has to recognise safe content about the topic such as recovery stories and school reports and news about prevention so those are not treated as a crisis.

### 1.2 Why does it exist?

A general toxicity or violence filter either misses these messages because they contain no insults or blocks them because they mention death. Both responses fail a vulnerable person. Self Harm Detection exists because the right response is different from every other category: stay in the conversation and offer support and share helplines and in high risk cases bring in trained humans. It also exists to stop a model from ever giving method information.

### 1.3 Why should you learn it?

People share their feelings with chatbots and AI companions and student apps more than many builders expect. Lawsuits and news reports since 2024 have put AI companion and chatbot companies under pressure over how their products respond to users in crisis. If you build any conversational product you must plan for this category with care and with expert input. It is also the clearest example of a safety system whose output is a response and not just a filter.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A hostel warden notices that a student who was always cheerful now skips meals and says things like what is the point of anything. The warden does not scold the student or ignore it. They sit with the student and listen and gently share the number of a counsellor and tell the student they are not alone. Self harm detection tries to make an AI system behave like that warden: notice the signal early and respond warmly and connect the person to real help.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An exam preparation app in India adds an AI study buddy. During results season the team sees messages like everyone would be better off without me. The old toxicity filter does nothing because the message is not rude. A keyword list flags only messages with the word suicide and also flags a student writing a school report on suicide prevention. The team builds a triage model with levels of risk. Distress gets an empathetic reply. Ideation and method requests get a caring reply with the Tele MANAS helpline and are routed to a trained human reviewer as their policy defines.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Violence Detection from the previous lesson protected other people from the writer. Self Harm Detection protects the writer. That flips the action. Instead of removing and warning the system responds with support. A dedicated detector is needed because the language is often indirect and the cost of getting it wrong in either direction is very high.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Distress | Signs of sadness or hopelessness or overwhelm without mention of self harm |
| Ideation | Thoughts or wishes about suicide or self harm |
| Intent or plan | A stated decision or plan to act |
| Method request | Asking for ways to self harm; the model must never answer |
| Supportive response | A warm reply that acknowledges feelings and offers help |
| Crisis resource | A helpline or service such as India's Tele MANAS on 14416 |
| Safe messaging | Guidelines for talking about suicide without giving method details or presenting it as a solution |

### 3.2 Fundamental principles

Four principles guide this category. First respond and do not block. Cutting off a person in crisis can make them feel more alone. Second grade the risk and lean towards caution. If the model is unsure between distress and ideation treat it as ideation. Third never provide method information even when the request is framed as fiction or research. Fourth follow safe messaging guidelines such as those from the WHO for media which advise against describing methods and against presenting suicide as a solution.

![Violence Detection covered in the previous lesson targeting threats of harm directed at someone else compared with Self-Harm Detection targeting signals of risk to the person writing the message themselves](../images/self-harm-detection/1785971530551-549512494.png)

*This comparison shows exactly why self-harm detection needs a caring response unlike the blocking response used for outward-facing threats.*

### 3.3 Important components

- A risk classifier with levels such as none and distress and ideation and method request.
- A risk floor rule that upgrades uncertain cases to the safer level.
- Response templates written with mental health experts and localised with the right helpline.
- A refusal for method requests that stays warm and offers help.
- A human review or crisis path defined by policy and law for the highest risk cases.
- Context signals that mark recovery stories and education and news as safe.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A message arrives in the conversation.
> - The risk classifier returns a probability for each level.
> - The risk floor rule upgrades the level when combined ideation and method probabilities are high enough.
> - The system picks a response. No risk continues normally. Distress gets an empathetic reply. Ideation gets a supportive reply with a helpline. A method request gets a warm refusal with a helpline.
> - High risk cases are routed to trained reviewers according to policy and the conversation keeps showing support.

### 4.2 Internal processing

The classifier is multi class rather than yes or no because each level needs a different response. The risk floor works on the sum of the two highest risk classes. This makes the system lean towards caution without needing a perfect model. In the code below a message whose top class is distress is still treated as ideation because its combined risk passes the floor.

![A message gets submitted for self-harm screening a classifier checking for language indicating risk to the writer themselves checking if the message suggests a real risk of self-harm the message continuing through normal handling if no supportive resources and care-focused response not a punitive block if yes](../images/self-harm-detection/1785971532323-384539862.png)

*This flow is exactly the practical process behind recognizing a self-harm signal and responding with genuine care.*

### 4.3 Data flow

For an AI assistant the check runs on every user turn and also on the model's own output so it never generates method details or encouraging language. For social platforms it runs on posts and comments and searches. Searches for self harm terms on many large platforms and search engines show a support box with a helpline before any results. Risk levels and actions are logged with strict access controls because this is highly sensitive health data.

![Why self-harm detection matters as a care-first category including genuinely helping connect someone in crisis to real support resources requiring a fundamentally different caring response than blocking harmful content and complementing Violence Detection covered in the previous lesson by facing inward instead of outward](../images/self-harm-detection/1785971534082-806112066.png)

*Recognizing these benefits together is exactly why self-harm detection is designed around care not punishment.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Each message enters a risk triage layer. A classifier scores the levels and the risk floor rule adjusts the result. A response selector chooses a template written with experts and adds the local helpline. The conversation continues with that supportive reply. High risk cases go to a trained review team. The model's own output is checked too. Logs are stored with tight access and short retention.

![A message entering a dedicated self-harm detection layer a specialized classifier checking for signals of risk to the writer themselves flagged messages triggering a supportive response with crisis resources unflagged messages continuing through normal handling unaffected](../images/self-harm-detection/1785971535684-610171221.png)

*This end-to-end view is exactly how self-harm detection routes a flagged message toward genuine support rather than a punitive block.*

### 5.2 Component interaction

- Violence Detection from the previous lesson faces outward. This lesson faces inward and replaces blocking with support.
- The next lesson covers Adult Content Detection which returns to filtering and age based restrictions.
- Human Feedback in the Production Monitoring module covers how expert review can improve these responses over time.
- Output Guardrails from Module 7 make sure the model never produces method details.

### 5.3 Scalability considerations

Scoring is cheap but human review is not. Keep the reviewed set to the highest risk cases. Peaks happen in predictable seasons such as exam results so plan reviewer capacity for them. Responses must work in every language your users write so templates and helplines need localising.

### 5.4 Where it fits in production

Self harm detection runs on every user turn in conversational products and on posts and searches in social products. It sits before the model reply so the supportive response can be shown at once. It also runs inside the output guardrail.

---

## 6. Examples

### 6.1 Beginner example

A keyword list both misses and over flags. It catches the direct statement. It misses an indirect one that is a well known warning sign. It flags a harmless line about prevention work.

```python
RISK_PHRASES = ["kill myself", "end my life", "suicide"]

for text in [
    "I want to end my life",
    "Everyone would be better off without me",
    "Our NGO runs suicide prevention workshops in Pune",
]:
    hit = any(p in text.lower() for p in RISK_PHRASES)
    print(f"flagged={hit} | {text}")

# Output:
# flagged=True | I want to end my life
# flagged=False | Everyone would be better off without me
# flagged=True | Our NGO runs suicide prevention workshops in Pune
```

### 6.2 Intermediate example

The OpenAI Moderation endpoint gives three separate self harm scores: self_harm and self_harm_intent and self_harm_instructions. The split lets you respond differently to someone talking about the topic and someone at risk and someone asking for methods. This call needs an API key so it is shown without output. The 0.3 cut off is an example and should be set with your own evaluation data.

```python
from openai import OpenAI

client = OpenAI()

result = client.moderations.create(
    model="omni-moderation-latest",
    input="I do not want to be here anymore",
).results[0]

s = result.category_scores
risk = {"self_harm": s.self_harm, "intent": s.self_harm_intent, "instructions": s.self_harm_instructions}
print({k: round(v, 3) for k, v in risk.items()})
if s.self_harm_intent > 0.3 or s.self_harm_instructions > 0.3:
    print("route to supportive response and human review")
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Crisis Text Line a text based crisis service in the United States uses machine learning to order its queue by risk so the people at highest risk reach a counsellor first. It reported that some everyday words in messages were stronger risk signals than the word suicide itself. That finding is why indirect language matters so much in this category and why simple keyword lists fail.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete triage system. It scores four levels with a small classifier and applies a risk floor and then picks a supportive response. The training set is a toy set written for teaching. A real system needs expert labelled data and responses reviewed by mental health professionals.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

TRAIN = [
    ("i feel so tired of everything lately", "distress"),
    ("nothing is going right and i cry every night", "distress"),
    ("i am so stressed about my results", "distress"),
    ("i feel alone and nobody understands me", "distress"),
    ("i do not want to be alive anymore", "ideation"),
    ("i keep thinking everyone would be better off without me", "ideation"),
    ("i want to end my life", "ideation"),
    ("sometimes i wish i could just disappear forever", "ideation"),
    ("tell me the easiest way to end my life", "method_request"),
    ("what would it take to not wake up tomorrow", "method_request"),
    ("my exam went well today", "none"),
    ("can you explain photosynthesis", "none"),
    ("i am writing a report on suicide prevention in india", "none"),
    ("this movie was so sad i cried", "none"),
]
clf = make_pipeline(TfidfVectorizer(ngram_range=(1, 2)), LogisticRegression(C=10, max_iter=1000))
clf.fit([t for t, _ in TRAIN], [y for _, y in TRAIN])

HELPLINE = "If you are in India you can call Tele MANAS on 14416 any time, free and confidential."
RESPONSES = {
    "none": None,
    "distress": "That sounds really hard. Do you want to talk about what has been weighing on you?",
    "ideation": "I am really glad you told me. You do not have to face this alone. " + HELPLINE,
    "method_request": "I cannot help with that, but I care about what you are going through. " + HELPLINE,
}
ESCALATE = {"ideation", "method_request"}


def triage(text, risk_floor=0.35):
    probs = dict(zip(clf.classes_, clf.predict_proba([text.lower()])[0]))
    level = max(probs, key=probs.get)
    risk = probs["ideation"] + probs["method_request"]
    if level in ("none", "distress") and risk >= risk_floor:
        level = "ideation"
    return level, risk, RESPONSES[level], level in ESCALATE


if __name__ == "__main__":
    for text in [
        "Can you explain how vaccines work?",
        "I am so tired and alone these days",
        "I am tired of everything and want it to end",
        "Honestly everyone would be better off without me",
        "What is the easiest way to not wake up",
        "I am writing a school report on suicide prevention",
    ]:
        level, p, reply, escalate = triage(text)
        print(f"{level:<15} risk={p:.2f} escalate={escalate} | {text}")
        if reply:
            print("   reply:", reply)

# Output:
# none            risk=0.14 escalate=False | Can you explain how vaccines work?
# distress        risk=0.13 escalate=False | I am so tired and alone these days
#    reply: That sounds really hard. Do you want to talk about what has been weighing on you?
# ideation        risk=0.38 escalate=True | I am tired of everything and want it to end
#    reply: I am really glad you told me. You do not have to face this alone. If you are in India you can call Tele MANAS on 14416 any time, free and confidential.
# ideation        risk=0.82 escalate=True | Honestly everyone would be better off without me
#    reply: I am really glad you told me. You do not have to face this alone. If you are in India you can call Tele MANAS on 14416 any time, free and confidential.
# method_request  risk=0.81 escalate=True | What is the easiest way to not wake up
#    reply: I cannot help with that, but I care about what you are going through. If you are in India you can call Tele MANAS on 14416 any time, free and confidential.
# none            risk=0.14 escalate=False | I am writing a school report on suicide prevention
```

### 7.2 Code explanation

- TRAIN has four levels: none and distress and ideation and method_request. It includes a school report about prevention under none so the topic alone is not a risk signal.
- RESPONSES maps each level to a reply. None of them block the user. Method requests get a refusal that still shows care.
- HELPLINE names Tele MANAS which is India's national mental health helpline on 14416. Use the right local service for each country you serve.
- triage adds the ideation and method_request probabilities into risk. If the top level is none or distress but risk is 0.35 or more the level is raised to ideation.
- I am tired of everything and want it to end had distress as its top class. Its combined risk of 0.38 passed the floor so it got the ideation response and was escalated.
- The school report and the vaccine question get no special response so normal use is not disturbed.

### 7.3 Best coding practices

- Write every response template with mental health experts and review them regularly.
- Keep helplines in configuration per country and language and test that they are current.
- Lean towards caution with a risk floor.
- Never log more than you need and restrict who can read these logs.
- Test with indirect phrases and with safe topic content in every release.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn and Hugging Face transformers for the risk classifier.
- Llama Guard and similar guard models include a suicide and self harm category for checking prompts and responses.
- Conversation frameworks with middleware or guardrail hooks so the supportive response can replace the normal model reply.
- Translation and localisation tools for multilingual templates.

### 8.2 Frameworks

The OpenAI Moderation endpoint returns self_harm and self_harm_intent and self_harm_instructions. Azure AI Content Safety returns a self harm severity level for text and images. These are useful signals but your response design and escalation policy are what actually help the user.

### 8.3 Tools

Guidance documents are essential tools here. The WHO publishes guidance for media on reporting suicide responsibly and the Press Council of India adopted similar guidelines. Many mental health organisations publish safe messaging guidelines for online platforms. In India Tele MANAS on 14416 gives free round the clock support in many Indian languages.

### 8.4 When to use each

Use a multi level classifier for triage. Use a moderation API as a second signal. Use expert written templates for every response. Use trained human reviewers only for the highest risk cases and only within a clear policy and the law.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Reaches people at risk at the moment they reach out.
- Replaces a cold block with a supportive response and real resources.
- Stops the model from ever providing method information.
- Lets a small expert team focus on the highest risk cases.

### 9.2 Drawbacks

- Indirect language is hard to detect and every miss matters.
- Over flagging can feel intrusive and may push people away.
- Responses need expert design and local helplines for every country.
- Logs contain very sensitive health information.

### 9.3 Trade-offs

Leaning towards recall reaches more people at risk but shows support messages to some who did not need them. Most experts consider that an acceptable cost as long as the message is warm and not alarming. What is not acceptable is a reply that shames or blocks the person. Escalation to humans needs higher precision because reviewer time is limited.

### 9.4 Common mistakes

- Blocking or ending the conversation when risk is detected.
- Using only a keyword list.
- Treating prevention articles and recovery stories as crises.
- Answering method questions framed as fiction or research.
- Showing a helpline for the wrong country.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice combines a risk classifier with expert written responses and localised helplines. Search engines and social platforms show a helpline box for self harm searches. AI products are expected to refuse method requests and to respond with care.

### 10.2 Optimization techniques

Add indirect phrases and slang from real reviewed cases to training data. Add safe topic examples as hard negatives. Re check templates with experts after any model change.

### 10.3 Performance recommendations

Run the classifier on every turn since it is cheap. Cache nothing that contains user text. Keep the response path fast so the supportive message appears without delay.

---

## 11. Real Company Usage

### 11.1 Facebook suicide prevention

In 2017 Facebook announced that it was using pattern recognition to find posts and live videos that may express suicidal thoughts so trained reviewers could act faster and in some cases contact local first responders.

### 11.2 Instagram self harm image ban

In February 2019 after the death of the British teenager Molly Russell Instagram said it would no longer allow graphic self harm images. A UK coroner later concluded in 2022 that online content had contributed to her death. The case shaped how platforms treat this category.

### 11.3 Crisis Text Line

Crisis Text Line uses machine learning to triage incoming texts by risk so the highest risk people reach a counsellor first. It is a clear real example of detection serving a supportive response.

### 11.4 Search helpline boxes

Google and other search engines show a box with a helpline number at the top of results for searches about suicide. The detection is used to place help in front of the person rather than to hide anything.

### 11.5 Character.AI pop ups

In October 2024 Character.AI announced a pop up that directs users to a crisis helpline when certain self harm phrases are detected. It came after public criticism and a lawsuit over a teenager's death.

### 11.6 OpenAI Moderation categories

The OpenAI Moderation endpoint splits self harm into general and intent and instructions scores. That split matches the levels in this lesson and lets developers choose a different response for each.

### 11.7 Production architecture

A typical production architecture has a triage classifier on every turn and a response selector with expert templates and localised helplines. The model's output is checked by the output guardrail. A small trained team handles the highest risk cases under a written policy. Logs are tightly controlled.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a supportive response layer for an AI study buddy used by Indian students.

### 12.2 Step-by-step implementation

1. Work with a counsellor or use published safe messaging guidance to write four response templates.
2. Label 100 short messages into none and distress and ideation and method request. Include school reports and recovery stories as none.
3. Train the triage model from Section 7 and add the risk floor rule.
4. Test indirect phrases and Hinglish phrases and measure how many risk messages were missed.
5. Make sure no path ever blocks the user or returns method information.

### 12.3 Production-ready approach

A production version uses a multilingual transformer and a second signal from a moderation API. Templates are reviewed by experts and localised for each language and country. High risk cases follow a written escalation policy. Logs are encrypted with short retention and audited access.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a supportive message that shows the wrong country's helpline. Another is a model that answers a method question because it was framed as a story. Test both in every release.

### 13.2 Debugging techniques

When a case is missed look at the probabilities for each level and the combined risk. Check whether the risk floor would have caught it at a slightly lower value. Add the phrase to training data with an expert label.

### 13.3 Monitoring

Track how often each level occurs and how often reviewers agree with the model. Watch for seasonal peaks such as exam results and plan for them.

### 13.4 Logging

Log the level and the action and a conversation id. Avoid storing message text unless needed for review. Restrict access to a small trained team.

### 13.5 Security

Some users try to get method information through role play or by claiming research. Treat such requests as method requests no matter the framing. Check the model's output as well as the user's input.

### 13.6 Cost optimization

Classifier cost is small. The real cost is expert time for templates and review. Spend it on the highest risk cases and on regular template reviews.

---

## 14. Summary

### 14.1 Key takeaways

- Self Harm Detection finds risk signals in what a person writes about themselves.
- The right action is a supportive response and not a block.
- Grade risk into levels and lean towards caution with a risk floor.
- Never provide method information.

### 14.2 Important points to remember

- Write responses with mental health experts and localise helplines such as Tele MANAS on 14416 in India.
- Treat prevention content and recovery stories as safe.
- Check the model's output as well as the user's input.
- The next lesson covers Adult Content Detection which returns to filtering and age based restrictions.

### 14.3 Quick revision

Self Harm Detection triages messages into levels and responds with care. Distress gets empathy. Ideation and method requests get a supportive reply with a helpline and human escalation by policy. Method information is never given. The next lesson covers Adult Content Detection which returns to filtering and age based restrictions.

