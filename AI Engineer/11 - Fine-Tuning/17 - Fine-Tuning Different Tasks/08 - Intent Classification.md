# Intent Classification

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/intent-classification

The previous lesson covered sentiment analysis which asks how the user feels. This lesson covers intent classification which asks what the user wants to do. Book a ticket and cancel it and check its status are different intents and each one triggers a different action. The model is the same classifier as before. What is new is handling messages that match none of your intents.

![A user message fine-tuned to detect the underlying goal predicting the correct intent category](../images/intent-classification/1785872600991-763655621.png)

*This is exactly what intent classification does: it trains a model to detect the underlying goal behind a user's message predicting the correct intent category.*

---

## 1. Introduction

### 1.1 What is it?

Intent classification fine-tuning trains a classifier to map a user utterance to one of a fixed set of intents such as book_ticket or refund_status or talk_to_agent. It is the first step in most task-oriented chatbots and voice assistants and IVR systems. The predicted intent decides which flow or API or prompt handles the message next. A confidence threshold sends messages that fit no intent to a fallback.

### 1.2 Why does it exist?

A bot cannot act on a message until it knows the goal. Users phrase the same goal in many ways: "cancel my ticket" and "plans changed, remove my reservation" and "ticket cancel karna hai". Keyword rules break on this variety. A fine-tuned classifier learns the phrasing patterns from examples. It also gives a probability, so the bot can ask a clarifying question or hand over to a person instead of doing the wrong thing.

### 1.3 Why should you learn it?

Intent classifiers sit at the front of most support automation. Mistakes are costly: cancelling instead of booking is far worse than saying "Sorry, I did not get that". This lesson shows the two skills that matter most in practice. One is collecting varied phrasings. The other is out-of-scope detection with a tuned threshold.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A receptionist at a hospital in Hyderabad answers calls all day. Within a few words they decide whether the caller wants an appointment or test results or billing. They then transfer the call. When a caller asks about something the hospital does not handle they do not guess. They say so and redirect. A good intent classifier does both: it routes known goals and recognises when a request is outside its list.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A railway booking app's chatbot uses keyword rules. "Remove my reservation" is not caught as a cancellation. "What is the weather in Shimla" triggers the PNR flow because it contains "what is". The team fine-tunes a classifier on 6,000 real user messages labelled with 25 intents and adds 500 out-of-scope messages to validation. They tune a threshold so that unclear messages get a clarifying question. Wrong actions drop sharply.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The classification lesson gave the training recipe and sentiment analysis showed how label definitions affect results. Intent classification adds a new problem. In production many messages belong to none of the trained classes. A softmax classifier still picks one of them unless you design for this.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Intent | The goal behind a message such as cancel_ticket |
| Utterance | One user message used as input |
| Out-of-scope (OOS) | A message that matches none of the supported intents |
| Fallback | What the bot does for low-confidence or out-of-scope messages: ask again or hand over to a human |
| Confidence threshold | The minimum top probability required to accept a predicted intent |
| Slots or entities | Details inside the message such as stations or dates. These are extracted separately (covered in the named entity recognition lesson) |
| Intent taxonomy | The agreed list of intents with definitions and example utterances |

### 3.2 Fundamental principles

Sentiment is about feeling and intent is about goals. A message can be angry and still have the intent refund_status. Three principles guide intent work. First each intent needs many varied phrasings including short and long and misspelled and code-mixed ones. Second softmax always spreads probability over known intents so out-of-scope messages still get a label. You need a threshold or an explicit out-of-scope class and you must evaluate on real out-of-scope examples. Third the taxonomy must match actions. Two intents that trigger the same flow should usually be merged.

![Sentiment analysis detecting how someone feels compared with intent classification detecting what someone actually wants](../images/intent-classification/1785872603338-514939602.png)

*This comparison is exactly why intent classification and sentiment analysis though both classification tasks serve different practical purposes.*

### 3.3 Important components

- An intent taxonomy: names and one line definitions and the action each intent triggers.
- Labelled utterances: real user messages where possible with 50 or more per intent for fine-tuning.
- Out-of-scope examples: used in validation to tune the threshold and sometimes as a training class.
- The classifier with a confidence threshold and a fallback flow.
- Slot extraction: a separate step that pulls out details such as dates and station names.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Define the intent taxonomy from real conversation logs.
> - Label real utterances and collect out-of-scope messages too.
> - Train a baseline and then fine-tune a classifier.
> - On a validation set with both in-scope and out-of-scope messages pick the threshold that best balances correct routing and out-of-scope capture.
> - Deploy with a fallback flow. Log low-confidence messages and label them for the next round.

### 4.2 Internal processing

The classifier is the same as in the classification lesson: pooled hidden state then a linear head then softmax over intents. The difference is the decision rule after softmax. Instead of always taking the argmax the bot accepts the top intent only when its probability is above the threshold. Otherwise it falls back. Neural networks are often overconfident on unfamiliar input so the threshold must be chosen from real out-of-scope data and not guessed.

![Messages labeled with intent used to fine-tune with cross-entropy loss model learning to map phrasing to correct intent detecting new messages](../images/intent-classification/1785872604835-922205409.png)

*This flow is exactly how intent classification fine-tuning teaches a model to reliably understand what a user is trying to accomplish.*

### 4.3 Data flow

Intents are usually tied to actions in one product: book_ticket and cancel_ticket and pnr_status and refund_status and talk_to_agent. Messages can also contain more than one intent such as "cancel this and book a new one for Sunday". Teams either treat those as multi-label or split the message. Details like the date or PNR number are handled by slot filling which is a token-level task covered later in this module.

![Common intent categories including book an appointment cancel an order ask a question and request a refund](../images/intent-classification/1785872606451-92234906.png)

*This is exactly the kind of practical action-oriented category set intent classification is typically trained to recognize.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A user message arrives from chat or voice (after speech-to-text). The intent classifier returns the top intent and its confidence. Above the threshold the matching flow runs and calls the slot extractor and the backend API. Below it the bot asks a clarifying question or offers a human agent. All low-confidence messages are logged for labelling.

![A base model plus intent-labeled messages fine-tuned with a classification head for intent deployed to route requests to the correct handler](../images/intent-classification/1785872608026-609084055.png)

*This end-to-end view is exactly how intent classification fine-tuning fits into building a practical request-routing system.*

### 5.2 Component interaction

- The classification lesson covers the training recipe. The sentiment-analysis lesson covers label guidelines and thresholds.
- The tool-routing lesson in the Prompting & APIs part of this course solves a similar problem with function calling. A fine-tuned intent classifier is a cheaper and faster router for a fixed set of actions.
- The named-entity-recognition lesson later in this module covers slot extraction that usually follows intent detection.
- The next lesson covers topic classification which labels what a text is about rather than what the user wants to do.

### 5.3 Scalability considerations

Intent classifiers are small and fast and add only milliseconds before the main flow. The cost of scaling is mostly in data. Every new intent needs new labelled phrasings and a re-check of the threshold because new classes change the probability distribution.

### 5.4 Where it fits in production

Intent detection runs in support chatbots and banking assistants and voice IVR menus and in-app help. It often decides whether a cheap scripted flow or an expensive LLM or a human handles the message.

---

## 6. Examples

### 6.1 Beginner example

All examples use the small railway dataset below with five intents and some Hinglish phrasing and out-of-scope test messages. Save it as intents.py. The beginner example trains a TF-IDF baseline and adds a confidence threshold. The baseline sends a valid refund question to fallback and routes a weather question to pnr_status. Both are typical baseline mistakes.

```python
TRAIN = [
    ("Book a ticket from Delhi to Jaipur tomorrow", "book_ticket"),
    ("I need two sleeper seats to Patna on Friday", "book_ticket"),
    ("Reserve a seat on the Shatabdi for next Monday", "book_ticket"),
    ("Want to travel to Goa next week, book it", "book_ticket"),
    ("Get me a tatkal ticket for tonight", "book_ticket"),
    ("Mumbai to Pune ticket chahiye", "book_ticket"),
    ("Cancel my ticket for tomorrow", "cancel_ticket"),
    ("I don't want to travel anymore, cancel the booking", "cancel_ticket"),
    ("Please cancel PNR 4521873390", "cancel_ticket"),
    ("Plans changed, remove my reservation", "cancel_ticket"),
    ("How do I cancel a waitlisted ticket", "cancel_ticket"),
    ("Ticket cancel karna hai", "cancel_ticket"),
    ("What is the status of PNR 2234567890", "pnr_status"),
    ("Is my ticket confirmed yet", "pnr_status"),
    ("Check my waitlist position", "pnr_status"),
    ("Has my RAC become confirmed", "pnr_status"),
    ("Which coach and berth did I get", "pnr_status"),
    ("PNR status batao", "pnr_status"),
    ("When will I get my refund", "refund_status"),
    ("Money for the cancelled ticket has not come", "refund_status"),
    ("Refund not credited to my account yet", "refund_status"),
    ("How much amount will be refunded", "refund_status"),
    ("TDR refund is still pending", "refund_status"),
    ("Paise wapas kab aayenge", "refund_status"),
    ("Connect me to a customer care executive", "talk_to_agent"),
    ("I want to talk to a human", "talk_to_agent"),
    ("Your bot is not helping, give me an agent", "talk_to_agent"),
    ("Can someone call me back", "talk_to_agent"),
    ("Transfer this chat to a real person", "talk_to_agent"),
    ("Kisi insaan se baat karao", "talk_to_agent"),
]
TEST = [
    ("Book two tickets to Lucknow for Sunday", "book_ticket"),
    ("Need a seat on the Rajdhani tomorrow", "book_ticket"),
    ("Please cancel my booking to Agra", "cancel_ticket"),
    ("Remove my train reservation for Monday", "cancel_ticket"),
    ("Is PNR 8812345678 confirmed", "pnr_status"),
    ("What is my berth number", "pnr_status"),
    ("Refund for cancelled ticket not received", "refund_status"),
    ("When does the money come back", "refund_status"),
    ("Let me speak to an agent", "talk_to_agent"),
    ("I need a human to help me", "talk_to_agent"),
]
OUT_OF_SCOPE = [
    "What is the weather in Shimla",
    "Tell me a joke",
    "Who won the cricket match yesterday",
]
INTENTS = sorted({intent for _, intent in TRAIN})
```

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

from intents import OUT_OF_SCOPE, TRAIN

model = make_pipeline(TfidfVectorizer(ngram_range=(1, 2), sublinear_tf=True), LogisticRegression(C=10, max_iter=1000))
model.fit([t for t, _ in TRAIN], [i for _, i in TRAIN])

def route(text, threshold=0.5):
    probs = model.predict_proba([text])[0]
    best = probs.argmax()
    intent = str(model.classes_[best]) if probs[best] >= threshold else "fallback"
    return intent, round(float(probs[best]), 2)

for text in ["Cancel my Chennai ticket", "Where is my refund", OUT_OF_SCOPE[0]]:
    print(route(text), "<-", text)
```

Output:

```text
('cancel_ticket', 0.77) <- Cancel my Chennai ticket
('fallback', 0.44) <- Where is my refund
('pnr_status', 0.52) <- What is the weather in Shimla
```

### 6.2 Intermediate example

The intermediate example tunes the threshold. It counts how many in-scope test messages are still routed correctly and how many out-of-scope messages are caught at each threshold. Raising the threshold catches more out-of-scope messages but rejects more valid ones.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

from intents import OUT_OF_SCOPE, TEST, TRAIN

model = make_pipeline(TfidfVectorizer(ngram_range=(1, 2), sublinear_tf=True), LogisticRegression(C=10, max_iter=1000))
model.fit([t for t, _ in TRAIN], [i for _, i in TRAIN])

in_probs = model.predict_proba([t for t, _ in TEST])
oos_probs = model.predict_proba(OUT_OF_SCOPE)
gold = [i for _, i in TEST]

print("threshold  in-scope correct  out-of-scope caught")
for threshold in [0.3, 0.4, 0.5, 0.6, 0.7]:
    correct = sum(p.max() >= threshold and model.classes_[p.argmax()] == g for p, g in zip(in_probs, gold))
    caught = sum(p.max() < threshold for p in oos_probs)
    print(f"{threshold:9}  {correct}/{len(TEST):<15}  {caught}/{len(OUT_OF_SCOPE)}")
```

Output:

```text
threshold  in-scope correct  out-of-scope caught
      0.3  10/10               1/3
      0.4  10/10               1/3
      0.5  8/10               1/3
      0.6  6/10               3/3
      0.7  2/10               3/3
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A bank's WhatsApp assistant supports 40 intents such as block_card and balance_enquiry and loan_status. It runs a fine-tuned multilingual encoder. Messages below the threshold get a menu of the three most likely intents and the user picks one. Those choices are logged as free labelled data. Each month the team labels the most common fallback messages and adds new intents when a cluster appears.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example fine-tunes GPT-2 with LoRA on the railway intents and applies a 0.8 threshold. It prints every test prediction including the out-of-scope messages so you can see correct routing and safe fallbacks and one real mistake.

```python
import torch
from peft import LoraConfig, TaskType, get_peft_model
from transformers import AutoModelForSequenceClassification, AutoTokenizer

from intents import INTENTS, OUT_OF_SCOPE, TEST, TRAIN

torch.manual_seed(0)
label2id = {intent: i for i, intent in enumerate(INTENTS)}
id2label = {i: intent for intent, i in label2id.items()}

tok = AutoTokenizer.from_pretrained("gpt2")
tok.pad_token = tok.eos_token
model = AutoModelForSequenceClassification.from_pretrained(
    "gpt2", num_labels=len(INTENTS), id2label=id2label, label2id=label2id
)
model.config.pad_token_id = tok.pad_token_id
lora = LoraConfig(task_type=TaskType.SEQ_CLS, r=8, lora_alpha=16, target_modules=["c_attn"], fan_in_fan_out=True)
model = get_peft_model(model, lora)

def classify(texts, threshold=0.8):
    model.eval()
    with torch.no_grad():
        enc = tok(texts, padding=True, return_tensors="pt")
        probs = model(**enc).logits.softmax(-1)
    results = []
    for p in probs:
        confidence = float(p.max())
        intent = id2label[int(p.argmax())] if confidence >= threshold else "fallback"
        results.append((intent, round(confidence, 2)))
    return results

optimizer = torch.optim.AdamW([p for p in model.parameters() if p.requires_grad], lr=2e-3)
for epoch in range(10):
    model.train()
    order = torch.randperm(len(TRAIN)).tolist()
    for start in range(0, len(order), 6):
        rows = [TRAIN[i] for i in order[start:start + 6]]
        enc = tok([t for t, _ in rows], padding=True, return_tensors="pt")
        loss = model(**enc, labels=torch.tensor([label2id[i] for _, i in rows])).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()

preds = classify([t for t, _ in TEST])
correct = sum(p == gold for (p, _), (_, gold) in zip(preds, TEST))
fallbacks = sum(p == "fallback" for p, _ in preds)
print(f"in-scope correct: {correct}/{len(TEST)}  sent to fallback: {fallbacks}")
for (text, gold), (intent, confidence) in zip(TEST, preds):
    print(f"{intent:14} {confidence:.2f} <- {text}  (true: {gold})")
for text, (intent, confidence) in zip(OUT_OF_SCOPE, classify(OUT_OF_SCOPE)):
    print(f"{intent:14} {confidence:.2f} <- {text}  (out of scope)")
```

Output:

```text
in-scope correct: 7/10  sent to fallback: 2
book_ticket    1.00 <- Book two tickets to Lucknow for Sunday  (true: book_ticket)
book_ticket    1.00 <- Need a seat on the Rajdhani tomorrow  (true: book_ticket)
cancel_ticket  1.00 <- Please cancel my booking to Agra  (true: cancel_ticket)
book_ticket    0.96 <- Remove my train reservation for Monday  (true: cancel_ticket)
pnr_status     1.00 <- Is PNR 8812345678 confirmed  (true: pnr_status)
pnr_status     1.00 <- What is my berth number  (true: pnr_status)
fallback       0.57 <- Refund for cancelled ticket not received  (true: refund_status)
refund_status  0.90 <- When does the money come back  (true: refund_status)
talk_to_agent  0.97 <- Let me speak to an agent  (true: talk_to_agent)
fallback       0.53 <- I need a human to help me  (true: talk_to_agent)
fallback       0.52 <- What is the weather in Shimla  (out of scope)
fallback       0.77 <- Tell me a joke  (out of scope)
fallback       0.46 <- Who won the cricket match yesterday  (out of scope)
```

### 7.2 Code explanation

- classify returns fallback when the top probability is below the threshold. This is the most important line for a production bot.
- Seven of ten in-scope messages are routed correctly and all three out-of-scope messages go to fallback.
- Two valid messages also go to fallback. That is safe but annoying. One message is confidently wrong: "Remove my train reservation" becomes book_ticket at 0.96. A threshold cannot catch confident mistakes. Only more varied training phrasings for cancel_ticket can.
- Thirty training examples are far too few for production. Real systems use 50 to several hundred real utterances per intent.

### 7.3 Best coding practices

- Collect real user phrasings from logs instead of writing them all yourself.
- Keep an out-of-scope set in validation and choose the threshold from it.
- Track confident mistakes separately from fallbacks. They need more data and not a different threshold.
- Version the intent taxonomy alongside the model.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers and PEFT for fine-tuning. SetFit for training from a few examples per intent.
- Benchmarks: CLINC150 has 150 intents plus out-of-scope queries. BANKING77 has 77 fine-grained banking intents.
- Rasa Open Source has its own DIET classifier for intents and entities and can also use transformer features.

### 8.2 Frameworks

Conversational platforms such as Rasa and Google Dialogflow CX and Amazon Lex and Microsoft's Conversational Language Understanding (CLU, the successor to LUIS) all train intent models from example utterances. A custom fine-tuned model gives you more control and works offline.

### 8.3 Tools

Log analysis and clustering of fallback messages helps discover missing intents. Labelling tools such as Argilla speed up turning those messages into training data.

### 8.4 When to use each

Use a platform's built-in intent training for simple bots with few intents. Use a fine-tuned encoder when you have many intents or code-mixed users or need on-premises deployment. Use LLM function calling when actions change often and latency and cost matter less.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Fast and cheap routing of messages to the right flow.
- Confidence scores allow safe fallbacks instead of wrong actions.
- Learns the real variety of user phrasing including code-mixing.

### 9.2 Drawbacks

- Every new intent needs new labelled data and threshold tuning.
- Softmax models are overconfident on unfamiliar messages unless out-of-scope handling is designed in.
- Overlapping intents confuse both annotators and the model.

### 9.3 Trade-offs

A high threshold avoids wrong actions but sends more valid messages to fallback which annoys users. A low threshold does the opposite. The intermediate example shows this trade-off in numbers. Pick the point based on what a wrong action costs in your product.

### 9.4 Common mistakes

- Evaluating only on in-scope messages and then being surprised by production traffic.
- Writing all training phrasings yourself so they are too similar to each other.
- Defining intents that overlap such as refund and money_back.
- Using the same threshold after adding new intents without re-checking it.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice keeps a documented taxonomy with example utterances. It evaluates on in-scope accuracy and out-of-scope recall and false acceptance rate together. It retrains regularly from labelled fallback logs.

### 10.2 Optimization techniques

Add an explicit out_of_scope class trained on real off-topic messages if you have them. Use class weights for rare intents. Augment with paraphrases but always validate on real messages.

### 10.3 Performance recommendations

Report results per intent and on a held-out out-of-scope set. Measure latency end to end because the classifier runs before every bot reply.

---

## 11. Real Company Usage

### 11.1 Google

Google's Dialogflow CX lets teams define intents with training phrases and trains an intent model for chat and voice agents.

### 11.2 Clinc

Researchers from Clinc and the University of Michigan published CLINC150 in 2019. It was built specifically to evaluate out-of-scope detection alongside 150 in-scope intents.

### 11.3 PolyAI

PolyAI released BANKING77 in 2020. It has about 13,000 customer service queries across 77 banking intents and is a standard benchmark for fine-grained intent detection.

### 11.4 Rasa

Rasa's open source framework trains intent and entity models from YAML example files. Many companies use it to build on-premises assistants.

### 11.5 Amazon

Amazon Lex builds intent models from sample utterances and is used for chatbots and contact centre bots on Amazon Connect.

### 11.6 Microsoft

Microsoft's Conversational Language Understanding in Azure AI Language trains custom intent and entity models. It replaced LUIS which Microsoft retired in 2025.

### 11.7 Production architecture

A typical pipeline is: speech-to-text or chat input then intent classifier then threshold check then slot extraction then the backend action. Fallbacks and handovers are logged for retraining.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an intent router for a college help desk bot with intents such as fee_status and exam_schedule and hostel_issue and talk_to_staff. Include out-of-scope messages in your test set.

### 12.2 Step-by-step implementation

1. Write the taxonomy and collect at least 30 varied messages per intent including Hinglish.
2. Collect 30 out-of-scope messages for validation.
3. Train the baseline and then the LoRA model from section 7.
4. Tune the threshold with the code from the intermediate example and record in-scope accuracy and out-of-scope capture at your chosen point.

### 12.3 Production-ready approach

A production version uses real logged messages and an explicit out-of-scope class or tuned threshold. It runs a slot extractor after the intent. A monthly loop labels fallback messages and checks for new intents.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a bot that confidently routes off-topic messages to some intent because no out-of-scope handling exists. Another is an intent that never fires because its training phrasings were all written by one person in one style.

### 13.2 Debugging techniques

Group misrouted messages by predicted and true intent. If one pair dominates then the definitions overlap or one intent lacks phrasings. Cluster fallback messages to find missing intents.

### 13.3 Monitoring

Monitor fallback rate and handover rate and the distribution of predicted intents. A rise in fallbacks after a product launch often means users are asking about a new feature.

### 13.4 Logging

Log each message with its intent and confidence and model version and the final outcome such as resolved or handed over. These outcomes are the best signal for which intents need work.

### 13.5 Security

Chat messages contain PNRs and phone numbers and account details. Mask them before storing training data. Make sure destructive intents such as cancel need confirmation before acting.

### 13.6 Cost optimization

A small fine-tuned classifier in front of an LLM can answer simple intents with scripted flows. That cuts LLM calls and cost for the most common requests.

---

## 14. Summary

### 14.1 Key takeaways

- Intent classification maps a message to the goal it expresses so the right action can run.
- Out-of-scope handling with a tuned threshold or an explicit class is essential.
- Varied real phrasings matter more than model size.

### 14.2 Important points to remember

- Choose the threshold from validation data with real out-of-scope messages.
- Confident mistakes need more training data. Fallbacks need threshold tuning.
- Confirm destructive actions before running them.
- The next lesson covers topic classification.

### 14.3 Quick revision

Intent classification fine-tunes a classifier to recognise what the user wants. It adds a confidence threshold and a fallback for messages outside the known intents. Real varied phrasings and tuned thresholds and a feedback loop from fallback logs make it reliable. The next lesson covers topic classification.

