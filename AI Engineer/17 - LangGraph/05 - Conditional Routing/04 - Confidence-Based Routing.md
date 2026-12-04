# Confidence-Based Routing

*AI Engineer › LangGraph › Conditional Routing* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/confidence-based-routing

Multi-branch routing covered choosing among distinct categories. Confidence-based routing is a related but different pattern. It routes based on how certain a model or classifier was about its own answer and not just on what the answer was.

This matters specifically for AI-driven graphs where a model can be very confident about one answer and much less confident about another. Treating both cases identically ignores useful information the model itself already provided.

![A confidence score above or below a threshold auto-proceeding or asking for review](../images/confidence-based-routing/1786065104243-819415781.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A document classification graph auto-filed documents when the classifier's confidence exceeded ninety percent but flagged anything below that threshold for a person to review manually. This caught genuinely ambiguous documents automatically without needing a person to review every single one.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Treating every model output as equally trustworthy ignores real information about how confident the model actually was. The result is either too much manual review or low-confidence errors that nobody checks.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Confidence-based routing uses a model's own certainty to decide whether to proceed automatically or ask for further review balancing automation with accuracy.

---

## 2. Core Concepts

### 2.1 A confidence score as a routing signal

A numeric confidence value from a model's own output or a separate classifier becomes the field a router function checks to decide the next step.

### 2.2 Setting a meaningful threshold

Choosing where to draw the line between high and low confidence requires real judgment balancing how often automation gets it wrong against how much manual review is acceptable.

### 2.3 Three confidence bands instead of two

Beyond a simple high or low split many real systems use three bands high confidence auto-proceeds medium confidence flags for review and low confidence rejects or asks again.

### 2.4 Calibration decides whether a score can be trusted

A score is calibrated when it matches reality. Out of all predictions scored 0.9 about 90 percent should turn out correct. Many models are overconfident and give 0.95 to answers that are right only 70 percent of the time. Before you trust a threshold you should check calibration on labelled data. In scikit-learn CalibratedClassifierCV can recalibrate a classifier and a reliability plot (sklearn.calibration.CalibrationDisplay) shows how far the scores drift from reality.

Scores that an LLM writes in its text such as "confidence: 0.9" are the weakest source. They are not probabilities and they often cluster at high values whatever the real accuracy is. Prefer a classifier probability or token log probabilities when you need a number to route on.

| Confidence Level | Typical Action |
|---|---|
| High | Proceed automatically |
| Medium | Flag for human review |
| Low | Reject or ask the model to retry |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow building confidence-based routing**
> 
> - Capture a confidence score alongside the model's actual output.
> - Choose thresholds separating high medium and low confidence based on real testing.
> - Write a router function comparing the score against these thresholds.
> - Route each band to its appropriate handling node automatic review or retry.

![Three confidence bands high auto-proceeding medium flagged for review low rejected or retried](../images/confidence-based-routing/1786065106271-732214577.png)

---

## 4. Architecture & System Design

### 4.1 Where the confidence score comes from

A confidence score can come directly from the model's own probability or from a separate classifier evaluating the model's output afterward. In a LangGraph graph the usual shape is a classify node that writes both the label and the confidence into state. The router then reads only state["confidence"]. Keeping scoring and routing in separate steps lets you swap the scoring model later without touching the router.

![A confidence score coming from the model's own confidence or a separate classifier](../images/confidence-based-routing/1786065107908-68307219.png)

---

## 5. Examples

### 5.1 A simple example

A two-band confidence router checking a score against a single threshold.

```python
def route_two_band(state: dict, threshold: float = 0.8) -> str:
    return "automatic" if state["confidence"] >= threshold else "review"

for score in [0.95, 0.8, 0.42]:
    print(score, "->", route_two_band({"confidence": score}))

# 0.95 -> automatic
# 0.8 -> automatic
# 0.42 -> review
```

Note the >= sign. A score exactly on the threshold goes to the automatic path. Decide this boundary on purpose and test it because off-by-one style bugs at the threshold are common.

### 5.2 A slightly bigger example

A three-band confidence router where the score comes from a real scikit-learn classifier. predict_proba returns one probability per class and the highest one becomes the confidence.

```python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

texts = [
    "win a free prize now", "claim your free reward today", "cheap loans click here",
    "you won a lottery claim now", "meeting moved to 3 pm", "please review the attached report",
    "lunch at the canteen today", "project deadline is friday",
]
labels = ["spam", "spam", "spam", "spam", "ham", "ham", "ham", "ham"]

model = make_pipeline(TfidfVectorizer(), LogisticRegression())
model.fit(texts, labels)

def classify(text: str) -> dict:
    probs = model.predict_proba([text])[0]
    best = probs.argmax()
    return {"label": str(model.classes_[best]), "confidence": round(float(probs[best]), 2)}

def route(confidence: float) -> str:
    if confidence >= 0.62:
        return "automatic"
    if confidence >= 0.55:
        return "review"
    return "retry"

for msg in ["claim your free prize now", "report review meeting friday", "free meeting"]:
    result = classify(msg)
    print(msg, "->", result, "->", route(result["confidence"]))

```

```text
claim your free prize now -> {'label': 'spam', 'confidence': 0.64} -> automatic
report review meeting friday -> {'label': 'ham', 'confidence': 0.6} -> review
free meeting -> {'label': 'spam', 'confidence': 0.51} -> retry
```

With only eight training sentences every score is low. That is exactly why the thresholds here are 0.62 and 0.55 and not 0.9. Thresholds always depend on the model and the data so pick them from a labelled validation set and never copy numbers from another project.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A medical intake assistant used confidence-based routing on its symptom classification step. High-confidence classifications proceeded directly to a scheduling node while low-confidence classifications routed to a node prompting for clarifying questions before proceeding avoiding a wrong classification going unchecked.

---

## 6. Code Implementation

A three-band confidence router deciding between automatic review and retry paths.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    classification: str
    confidence: float
    outcome: str

def route_by_confidence(state: State) -> str:
    score = state["confidence"]
    if score >= 0.9:
        return "automatic"
    if score >= 0.6:
        return "review"
    return "retry"

def handle_automatic(state: State) -> dict:
    return {"outcome": f"Auto-processed as {state['classification']}"}

def handle_review(state: State) -> dict:
    return {"outcome": f"Flagged for review, possible {state['classification']}"}

def handle_retry(state: State) -> dict:
    return {"outcome": "Confidence too low, requesting clarification"}

builder = StateGraph(State)
builder.add_node("handle_automatic", handle_automatic)
builder.add_node("handle_review", handle_review)
builder.add_node("handle_retry", handle_retry)
builder.add_conditional_edges(START, route_by_confidence, {
    "automatic": "handle_automatic",
    "review": "handle_review",
    "retry": "handle_retry",
})
for node in ["handle_automatic", "handle_review", "handle_retry"]:
    builder.add_edge(node, END)

graph = builder.compile()
result = graph.invoke({"classification": "invoice", "confidence": 0.55, "outcome": ""})
print(result["outcome"])
```

With a confidence of 0.55 the score is below both thresholds so the script prints Confidence too low, requesting clarification. Change it to 0.75 to see the review path and 0.92 to see the automatic path.

---

## 7. Libraries & Ecosystem

- Token log probabilities where the provider exposes them. The OpenAI Chat Completions API returns them with logprobs=True. Not every provider offers them.
- scikit-learn classifiers with predict_proba plus CalibratedClassifierCV to correct overconfident scores.
- A separate classifier or judge model scoring confidence independently of the main generation step.
- LangGraph StateGraph consuming confidence bands through the standard multi-branch routing mechanism.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Reduces unnecessary manual review for genuinely high-confidence likely-correct outputs.
- Catches genuinely uncertain cases before they cause a downstream error.
- Uses information the model already produces rather than ignoring it.

### 8.2 Limitations

- A model's reported confidence is not always well-calibrated sometimes confidently wrong.
- Choosing the right thresholds needs real testing against actual data not just a guess.

### 8.3 Alternatives to consider

For a decision needing to select which specific tool to use rather than gauge confidence in an answer the Tool Selection Routing topic next in this module is the more direct fit.

---

## 9. Best Practices

- Validate confidence thresholds against real historical data not just intuition.
- Monitor how often each confidence band is triggered in production adjusting thresholds as needed over time.
- Treat a model's raw confidence with some skepticism. Consider calibration or a separate verification step for high-stakes decisions.

---

## 10. Real Company Usage

Document processing classification and content moderation systems commonly use confidence-based routing to balance automation against accuracy.

Teams tune confidence thresholds actively over time treating them as a knob to adjust as they gather more data on real-world accuracy.

Confidence-based routing is a common bridge between a fully automated system and one requiring full manual review letting teams scale automation gradually as trust in the model grows.

---

## 11. Hands-on Project

Here is a working graph routing a spam classification result by confidence with three distinct outcomes.

```python
from typing import TypedDict
from langgraph.graph import StateGraph, START, END

class State(TypedDict):
    is_spam: bool
    confidence: float
    action: str

def route_by_confidence(state: State) -> str:
    if state["confidence"] >= 0.95:
        return "automatic"
    if state["confidence"] >= 0.7:
        return "review"
    return "uncertain"

def auto_action(state: State) -> dict:
    label = "spam" if state["is_spam"] else "not spam"
    return {"action": f"Auto-labeled as {label}"}

def review_action(state: State) -> dict:
    return {"action": "Sent to moderation queue for review"}

def uncertain_action(state: State) -> dict:
    return {"action": "Confidence too low, requesting re-classification"}

builder = StateGraph(State)
builder.add_node("auto_action", auto_action)
builder.add_node("review_action", review_action)
builder.add_node("uncertain_action", uncertain_action)
builder.add_conditional_edges(START, route_by_confidence, {
    "automatic": "auto_action",
    "review": "review_action",
    "uncertain": "uncertain_action",
})
for node in ["auto_action", "review_action", "uncertain_action"]:
    builder.add_edge(node, END)

graph = builder.compile()
result = graph.invoke({"is_spam": True, "confidence": 0.97, "action": ""})
print(result["action"])
```

Run this script and it prints Auto-labeled as spam. A confidence of 0.97 triggered the automatic path out of three possible confidence bands. This avoided manual review for a clearly certain classification.

---

## 12. Production Tips & Debugging

- Log every confidence score alongside the actual outcome building data to validate whether your thresholds are well-calibrated.
- Periodically review cases that were auto-processed at high confidence but turned out wrong adjusting thresholds if a pattern emerges.
- Treat threshold values as configuration not hardcoded constants making them easy to tune without a code change.

> **Common mistake**
> 
> Trusting a model's raw confidence score without ever validating it against real outcomes. Many models are poorly calibrated and can be confidently wrong on certain types of input.

---

## 13. Summary

Confidence-based routing uses a numeric certainty score to decide between automatic processing human review or rejection.

- Choose thresholds based on real data not guesswork and monitor them over time.
- A model's confidence is a useful signal but is not always perfectly calibrated.
- The next topic Tool Selection Routing covers routing decisions specifically about which tool to call.

