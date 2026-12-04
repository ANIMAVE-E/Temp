# Sentiment Analysis

*AI Engineer › Fine-Tuning › Fine-Tuning Different Tasks* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/sentiment-analysis

The previous lesson covered classification in general: a label head and cross entropy and baselines and per-class metrics. This lesson applies it to sentiment analysis. The model decides whether a text expresses a positive or negative or neutral opinion. The method is the same. The hard parts are specific to opinions: negation and sarcasm and mixed reviews and code-mixed text like Hinglish.

![A customer review or comment fine-tuned to detect emotional tone predicting positive negative or neutral sentiment](../images/sentiment-analysis/1785872507990-302898840.png)

*This is exactly what sentiment analysis does: it trains a model to detect whether a piece of text expresses positive negative or neutral emotional tone.*

---

## 1. Introduction

### 1.1 What is it?

Sentiment analysis fine-tuning trains a classifier to predict the polarity of a text. Usually that is positive or negative or neutral and sometimes it is a 1 to 5 scale. It uses the classification setup from the previous lesson. The work that makes it succeed is in the labels: deciding what neutral means and handling reviews that praise one thing and criticise another and making sure the training data looks like your users' language.

### 1.2 Why does it exist?

Companies get far more reviews and tweets and survey comments and support chats than anyone can read. Star ratings help but they are noisy. People give one star for a late delivery of a great product or five stars with a complaint in the text. A sentiment model reads the text itself so teams can track satisfaction and spot problems early and route angry customers for quick follow-up.

### 1.3 Why should you learn it?

Sentiment is often the first classifier a team ships and the one where off-the-shelf models disappoint most. Models trained on English movie reviews struggle with Indian e-commerce reviews full of Hinglish and short phrases like "paisa vasool". Fine-tuning on your own data is usually what closes that gap.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant manager in Kolkata reads the feedback cards at the end of each day. "Food was great but we waited 40 minutes" goes on the service pile. "Not bad at all" counts as praise. "Wonderful, cold biryani again" is clearly a complaint despite the word wonderful. A sentiment model has to learn the same reading skills. That needs training examples with negation and mixed opinions and sarcasm and not only plain good or bad sentences.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A consumer electronics brand sells on several marketplaces and gets 50,000 reviews a month in English and Hindi and Hinglish. A generic English sentiment API labels many Hinglish complaints as neutral. The brand fine-tunes a multilingual encoder on 8,000 of its own reviews labelled by the support team. Negative reviews now reach the service team within an hour and the share of complaints missed by the old model drops sharply.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson gave the general recipe for fine-tuning a classifier. Sentiment is the most common application of it. Its data problems such as noisy star labels and sarcasm and an unclear neutral class show why the labelling and evaluation steps matter as much as the model.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Polarity | Whether the opinion is positive or negative or neutral |
| Neutral | No clear opinion such as a factual statement or a mild okay. It must be defined clearly in labelling guidelines |
| Weak labels | Labels derived automatically such as from star ratings. They are cheap but noisy |
| Aspect-based sentiment | Sentiment toward a specific aspect such as battery positive and delivery negative in the same review |
| Sarcasm | Positive words used to express a negative opinion |
| Code-mixing | Mixing languages in one sentence such as Hinglish |

### 3.2 Fundamental principles

General classification can use any label set. Sentiment has a fixed label set but fuzzy boundaries. Three principles help. First write clear guidelines for neutral and for mixed texts before labelling. Mixed reviews either get their own label or are handled with aspect-based sentiment. Second star ratings are useful weak labels but must be checked because text and stars often disagree. Third training data must include the hard patterns such as negation and sarcasm and code-mixing in the same proportions they appear in production.

![General classification assigning any defined category compared with sentiment analysis specifically detecting emotional tone](../images/sentiment-analysis/1785872510005-831302771.png)

*This comparison is exactly how sentiment analysis specializes the general classification task covered in the previous lesson.*

### 3.3 Important components

- Labelled text: reviews or tweets or chats with polarity labels from people or from cleaned star ratings.
- Labelling guidelines: what counts as neutral and how to label mixed or sarcastic texts.
- A backbone: a multilingual encoder for Indian data or an English encoder for English-only data.
- Evaluation: macro F1 and per-class recall with special attention to negative recall since missed complaints cost most.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write labelling guidelines with examples for positive and negative and neutral and mixed.
> - Create labels by mapping star ratings and then review a sample by hand. Add human labels for hard cases.
> - Train a TF-IDF baseline and record its macro F1.
> - Fine-tune a classifier as in the previous lesson. Use LoRA for larger backbones.
> - Evaluate on a test set that includes negation and sarcasm and code-mixed examples. Set a confidence threshold for human review.

### 4.2 Internal processing

Internally nothing changes from the previous lesson. The text is tokenised and pooled into one vector. The classification head produces three logits and softmax turns them into probabilities. What fine-tuning changes is which signals the model pays attention to. A pretrained model already knows that "not bad" is milder than "bad". Fine-tuning on your reviews teaches it how your users phrase satisfaction and complaints and which product words matter.

![Text labeled with sentiment used to fine-tune with cross-entropy loss model learning patterns associated with each sentiment detecting new text accurately](../images/sentiment-analysis/1785872511494-295270660.png)

*This flow is exactly how sentiment analysis fine-tuning teaches a model to reliably judge emotional tone.*

### 4.3 Data flow

Bag-of-words baselines fail in predictable places. Negation flips meaning ("not good"). Sarcasm uses positive words for a negative point. Contrast puts the real opinion after but. Code-mixed phrases like "bekaar" or "paisa vasool" never appear in English-only training data. Transformers handle word order and context much better but they only learn these patterns if the training data contains them.

![Challenges specific to sentiment analysis including detecting sarcasm and subtle tone and handling mixed sentiment within one text](../images/sentiment-analysis/1785872513136-196339569.png)

*This is exactly why sentiment analysis training data needs to cover these genuinely tricky nuanced cases well.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Reviews and chats flow from marketplaces and apps into a preprocessing step that does language detection and light cleaning. The fine-tuned sentiment model labels each text with a confidence. Confident negatives trigger alerts or tickets. Low-confidence texts go to a review queue. Daily aggregates per product and aspect feed a dashboard.

![A base model plus sentiment-labeled data fine-tuned with a classification head for sentiment deployed for automatic review or feedback analysis](../images/sentiment-analysis/1785872514645-131272119.png)

*This end-to-end view is exactly how sentiment analysis fine-tuning fits into building a practical feedback analysis system.*

### 5.2 Component interaction

- The previous lesson on classification covers the model and training code reused here.
- The cross-entropy-loss lesson in Module 9 explains the training loss. The classification metrics lessons explain macro F1 and the confusion matrix.
- The next lesson covers intent classification where the question is what the user wants rather than how they feel.

### 5.3 Scalability considerations

Sentiment models are cheap to run at very high volume because each text needs one forward pass. Most reviews are short so a max length of 128 to 256 tokens covers nearly all of them. For long survey answers classify each sentence or each aspect separately.

### 5.4 Where it fits in production

Sentiment classifiers run in review analytics and social media monitoring and survey analysis and support quality checks. They usually feed dashboards and alerting rather than making final decisions on their own.

---

## 6. Examples

### 6.1 Beginner example

The beginner example creates weak labels from star ratings with pandas and then flags reviews where the text clearly contradicts the stars. These are exactly the rows a person should check before training.

```python
import pandas as pd

reviews = pd.DataFrame({
    "stars": [5, 4, 3, 2, 1, 5, 1],
    "text": [
        "Superb phone, great battery",
        "Good but the charger is slow",
        "Okay for the price",
        "Stopped charging after a week",
        "Worst purchase, waste of money",
        "Worst delivery ever, box was crushed",
        "Excellent product, gave 1 star by mistake",
    ],
})

def stars_to_label(stars):
    if stars >= 4:
        return "positive"
    if stars == 3:
        return "neutral"
    return "negative"

reviews["label"] = reviews["stars"].apply(stars_to_label)
print(reviews["label"].value_counts().to_dict())

strong_negative = ["worst", "waste", "broke", "pathetic"]
strong_positive = ["excellent", "superb", "amazing", "great"]
def suspicious(row):
    text = row["text"].lower()
    if row["label"] == "positive" and any(w in text for w in strong_negative):
        return True
    return row["label"] == "negative" and any(w in text for w in strong_positive)

print("check by hand:")
print(reviews[reviews.apply(suspicious, axis=1)][["stars", "text"]].to_string(index=False))
```

Output:

```text
{'positive': 3, 'negative': 3, 'neutral': 1}
check by hand:
 stars                                      text
     5      Worst delivery ever, box was crushed
     1 Excellent product, gave 1 star by mistake
```

### 6.2 Intermediate example

The intermediate example uses a small review dataset with Hinglish examples. Save it as reviews.py. It trains a TF-IDF baseline and tests it on negation and sarcasm. The baseline gets only half the test set right and reads the sarcastic review as positive because it sees the word great.

```python
TRAIN = [
    ("Battery easily lasts two days, very happy with it", "positive"),
    ("Delivered a day early and the packing was neat", "positive"),
    ("Camera quality is superb even at night", "positive"),
    ("Value for money, works exactly as described", "positive"),
    ("Sound is crisp and the bass is great", "positive"),
    ("Bahut badiya product, totally worth it", "positive"),
    ("Customer care solved my issue in five minutes", "positive"),
    ("Loved the fabric, fits perfectly", "positive"),
    ("Stopped working after one week, waste of money", "negative"),
    ("Screen cracked on arrival and no replacement yet", "negative"),
    ("Very slow, apps keep hanging all the time", "negative"),
    ("The charger heats up badly, feels unsafe", "negative"),
    ("Bekaar quality, colour faded after one wash", "negative"),
    ("Refund still pending after three weeks", "negative"),
    ("Worst purchase ever, do not buy", "negative"),
    ("Smells of plastic and the stitching is loose", "negative"),
    ("It is okay, does the job", "neutral"),
    ("Received the product today, will update after use", "neutral"),
    ("Average phone for the price", "neutral"),
    ("Same as the one I bought last year", "neutral"),
    ("Delivery was on the expected date", "neutral"),
    ("Theek thaak hai, nothing special", "neutral"),
    ("Size is as per the chart", "neutral"),
    ("Neither good nor bad, just normal", "neutral"),
]
TEST = [
    ("Fantastic display and smooth performance", "positive"),
    ("Paisa vasool, my parents love it", "positive"),
    ("Broke within a month, very disappointed", "negative"),
    ("Delivery was late and the box was torn", "negative"),
    ("Product is fine, nothing more to say", "neutral"),
    ("Got it yesterday, yet to try it", "neutral"),
]
LABELS = ["negative", "neutral", "positive"]
```

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

from reviews import TEST, TRAIN

baseline = make_pipeline(TfidfVectorizer(ngram_range=(1, 2)), LogisticRegression(max_iter=1000))
baseline.fit([t for t, _ in TRAIN], [l for _, l in TRAIN])
print("test accuracy:", round(baseline.score([t for t, _ in TEST], [l for _, l in TEST]), 2))

tricky = [
    "Not bad at all, I actually like it",
    "Great, it died the day after the warranty ended",
]
for text, label in zip(tricky, baseline.predict(tricky)):
    print(f"{label:8} <- {text}")
```

Output:

```text
test accuracy: 0.5
positive <- Not bad at all, I actually like it
positive <- Great, it died the day after the warranty ended
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A food delivery app scores every order review. Negative reviews with confidence above 0.85 automatically open a ticket for the restaurant partner team. Reviews between 0.5 and 0.85 go to a small human queue. Each month 500 newly labelled reviews are added to training. The model is retrained when macro F1 on a fresh sample drops.

---

## 7. Code Implementation

### 7.1 Complete implementation

The complete example fine-tunes GPT-2 with LoRA for three-class sentiment. It uses the reviews from reviews.py plus simple templated sentences such as "The battery is excellent" to give the tiny model more signal. Templated data is only a teaching shortcut. Real projects use thousands of real labelled reviews. The same code works with a multilingual encoder checkpoint.

```python
import itertools

import torch
from peft import LoraConfig, TaskType, get_peft_model
from transformers import AutoModelForSequenceClassification, AutoTokenizer

from reviews import LABELS, TEST, TRAIN

ASPECTS = ["battery", "camera", "screen", "delivery", "packaging", "sound"]
PHRASES = {
    "positive": ["is excellent", "is really good", "is worth every rupee"],
    "negative": ["is terrible", "is very poor", "is a total waste"],
    "neutral": ["is okay", "is average", "is as expected"],
}
templated = [(f"The {a} {p}", label) for label, ps in PHRASES.items() for a, p in itertools.product(ASPECTS, ps)]
train = TRAIN + templated

torch.manual_seed(0)
label2id = {label: i for i, label in enumerate(LABELS)}
id2label = {i: label for label, i in label2id.items()}

tok = AutoTokenizer.from_pretrained("gpt2")
tok.pad_token = tok.eos_token
model = AutoModelForSequenceClassification.from_pretrained(
    "gpt2", num_labels=len(LABELS), id2label=id2label, label2id=label2id
)
model.config.pad_token_id = tok.pad_token_id
lora = LoraConfig(task_type=TaskType.SEQ_CLS, r=8, lora_alpha=16, target_modules=["c_attn"], fan_in_fan_out=True)
model = get_peft_model(model, lora)

def predict(texts):
    model.eval()
    with torch.no_grad():
        enc = tok(texts, padding=True, return_tensors="pt")
        probs = model(**enc).logits.softmax(-1)
    return [(id2label[int(p.argmax())], round(float(p.max()), 2)) for p in probs]

def accuracy():
    preds = predict([t for t, _ in TEST])
    return sum(p == gold for (p, _), (_, gold) in zip(preds, TEST)) / len(TEST)

optimizer = torch.optim.AdamW([p for p in model.parameters() if p.requires_grad], lr=2e-3)
for epoch in range(6):
    model.train()
    order = torch.randperm(len(train)).tolist()
    for start in range(0, len(order), 8):
        rows = [train[i] for i in order[start:start + 8]]
        enc = tok([t for t, _ in rows], padding=True, return_tensors="pt")
        loss = model(**enc, labels=torch.tensor([label2id[l] for _, l in rows])).loss
        loss.backward()
        optimizer.step()
        optimizer.zero_grad()
    print(f"epoch {epoch + 1} last batch loss {loss.item():.2f} test accuracy {accuracy():.2f}")

for (text, gold), (label, confidence) in zip(TEST, predict([t for t, _ in TEST])):
    print(f"{label:8} {confidence:.2f} (true {gold}) <- {text}")

sarcasm = "Great, it died the day after the warranty ended"
print("sarcasm test:", predict([sarcasm])[0], "<-", sarcasm)
```

Output:

```text
epoch 1 last batch loss 1.11 test accuracy 0.33
epoch 2 last batch loss 0.82 test accuracy 0.67
epoch 3 last batch loss 0.43 test accuracy 0.83
epoch 4 last batch loss 0.23 test accuracy 1.00
epoch 5 last batch loss 0.00 test accuracy 1.00
epoch 6 last batch loss 0.00 test accuracy 1.00
positive 0.59 (true positive) <- Fantastic display and smooth performance
positive 0.98 (true positive) <- Paisa vasool, my parents love it
negative 0.90 (true negative) <- Broke within a month, very disappointed
negative 0.98 (true negative) <- Delivery was late and the box was torn
neutral  0.79 (true neutral) <- Product is fine, nothing more to say
neutral  0.70 (true neutral) <- Got it yesterday, yet to try it
sarcasm test: ('neutral', 0.36) <- Great, it died the day after the warranty ended
```

### 7.2 Code explanation

- The templated sentences add 54 easy examples across six aspects. The test reviews are real-style sentences the model never saw including Hinglish.
- predict returns the label and its probability. Probabilities let you send uncertain cases to a person.
- Test accuracy goes from 0.33 to 1.00 on six reviews. That only shows the training works. A proper test set needs hundreds of examples.
- The sarcastic review gets neutral with low confidence (0.36). A threshold of about 0.5 would send it to a human instead of trusting it. Fixing sarcasm properly needs sarcastic examples in training.

### 7.3 Best coding practices

- Check weak labels from star ratings before training.
- Include negation and sarcasm and contrast and code-mixed examples in both training and test data.
- Track recall on the negative class separately.
- Return probabilities and not just labels so downstream systems can apply thresholds.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Hugging Face Transformers and PEFT for fine-tuning. Checkpoints such as cardiffnlp/twitter-roberta-base-sentiment-latest are good starting points for English social media text.
- Datasets: IMDB and SST-2 for English. SemEval aspect-based sentiment tasks for aspects. SentiMix from SemEval-2020 for Hinglish. AI4Bharat's IndicSentiment for Indian languages.

### 8.2 Frameworks

The Transformers Trainer or a plain PyTorch loop as in section 7 is enough. SetFit is useful when you have only a few dozen labelled reviews per class.

### 8.3 Tools

Label Studio or Argilla for labelling with guidelines. Cleanlab for finding mislabelled reviews. A simple dashboard that shows sentiment per product and aspect over time is usually what stakeholders actually use.

### 8.4 When to use each

Use a ready sentiment checkpoint or a cloud API if your text looks like its training data such as English tweets. Fine-tune when your domain or language mix differs or when you need custom labels such as aspect-level sentiment.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns large volumes of unstructured feedback into numbers teams can track.
- Cheap and fast to run on every review or chat.
- Fine-tuning on your own data handles domain words and code-mixing that generic models miss.

### 9.2 Drawbacks

- Sarcasm and mixed opinions remain hard and need targeted training data.
- Star ratings are noisy labels.
- A single polarity label hides which aspect the customer liked or disliked.

### 9.3 Trade-offs

Three labels are easy to label and explain. Five-point scales or aspect-level labels carry more information but cost more to label and agree on. Choose the label set from what decisions the output will drive.

### 9.4 Common mistakes

- Training on star-derived labels without checking them.
- Leaving neutral undefined so annotators disagree.
- Testing only on clean English when production text is code-mixed.
- Reporting accuracy when most reviews are positive.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice uses written guidelines and double labelling of a sample to measure agreement. It reports macro F1 and negative recall and includes a test slice for hard cases.

### 10.2 Optimization techniques

Use class weights when positives dominate. Add hard examples found in production to training each cycle. Consider aspect-based sentiment when one label per review is not enough.

### 10.3 Performance recommendations

Measure performance per language and per source because tweets and reviews and chats differ. Re-check quality whenever a new product line or language is added.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud Natural Language API offers sentiment analysis that returns a score and a magnitude for documents and sentences. It is a common hosted baseline to compare a fine-tuned model against.

### 11.2 Stanford

Stanford released the Stanford Sentiment Treebank in 2013. Its binary version SST-2 became one of the standard sentiment benchmarks and is part of GLUE.

### 11.3 Cardiff NLP

Cardiff NLP publishes TweetEval and RoBERTa-based sentiment checkpoints trained on tweets. These are widely used as starting points for social media sentiment.

### 11.4 AI4Bharat

AI4Bharat includes IndicSentiment in its IndicXTREME benchmark. It is a sentiment dataset for Indian languages used to evaluate and fine-tune multilingual models.

### 11.5 Amazon

Amazon Comprehend offers built-in sentiment detection and targeted sentiment for entities. It also offers custom classification when you need your own labels.

### 11.6 Microsoft

Azure AI Language provides sentiment analysis with opinion mining. Opinion mining links sentiment to specific aspects mentioned in the text.

### 11.7 Production architecture

A typical pipeline is: ingestion from review and chat sources then language detection then the fine-tuned sentiment model then thresholds then alerts and dashboards. Human labels from the review queue feed the next training round.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a sentiment tracker for one product category such as earphones using at least 200 reviews in English and Hinglish.

### 12.2 Step-by-step implementation

1. Collect reviews and map star ratings to labels. Fix suspicious rows with the check from the beginner example.
2. Hold out 20 percent including sarcastic and code-mixed reviews.
3. Train the TF-IDF baseline and then the LoRA model from section 7 and compare macro F1 and negative recall.
4. Plot daily share of negative reviews and read the lowest confidence predictions.

### 12.3 Production-ready approach

A production version uses a multilingual encoder and human-reviewed labels and confidence thresholds. It adds per-language monitoring and a monthly retraining cycle with newly labelled hard cases.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model that predicts positive for almost everything because most reviews are positive. Another is a model that fails on Hinglish because the training data had none.

### 13.2 Debugging techniques

Slice errors by language and by length and by presence of negation words. Read the misclassified examples in each slice. Usually one slice is clearly underrepresented in training.

### 13.3 Monitoring

Track the predicted sentiment distribution per product per day. A sudden swing can be a real product issue or a data problem such as a new language. Always check which one it is.

### 13.4 Logging

Log the text id and prediction and confidence and model version. Keep human corrections so they can become training data.

### 13.5 Security

Reviews and chats can contain names and phone numbers. Mask them before storing training data. Do not use sentiment scores alone to make decisions about individual customers or employees.

### 13.6 Cost optimization

Run a small distilled or quantised encoder on CPU for the bulk of traffic. Batch requests and classify each review once.

---

## 14. Summary

### 14.1 Key takeaways

- Sentiment analysis is classification of opinion polarity using the same fine-tuning recipe as the previous lesson.
- Label quality matters most: clear neutral guidelines and checked star-based labels.
- Negation and sarcasm and mixed opinions and code-mixing must be in the training and test data.

### 14.2 Important points to remember

- Report macro F1 and negative recall.
- Use confidence thresholds to route uncertain cases to people.
- Consider aspect-based sentiment when one label per text is not enough.
- The next lesson covers intent classification.

### 14.3 Quick revision

Sentiment analysis fine-tunes a classifier to predict positive or negative or neutral opinion. Good guidelines and checked labels and hard examples like sarcasm and Hinglish make the difference. Probabilities with thresholds keep uncertain cases with humans. The next lesson covers intent classification.

