# LIME

*AI Engineer › Machine Learning Fundamentals › Explainable AI (XAI)* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/lime

The previous lesson covered SHAP which splits a prediction fairly between features using game theory. LIME takes a more direct route. It studies how the model behaves in a small area around one input and fits a simple model that copies that local behaviour.

![A complex model explained by a simple interpretable model fit locally around one specific prediction](../images/lime/1785842522879-684540598.png)

*This is exactly what LIME does: it builds a simple explanation that is accurate specifically around the prediction being explained.*

---

## 1. Introduction

### 1.1 What is it?

LIME (Local Interpretable Model-agnostic Explanations) explains one prediction of any black box model. It creates many slightly changed copies of the input and asks the model to predict each one. It then fits a simple weighted linear model to those answers. Copies close to the original input get more weight. The weights of that simple model are the explanation. It was introduced by Ribeiro and Singh and Guestrin in 2016 in the paper Why Should I Trust You?

### 1.2 Why does it exist?

A complex model such as a random forest or a neural network can have a very curved decision surface that no simple formula describes globally. But if you zoom in close enough to one point almost any smooth surface looks flat. LIME exploits this. It does not try to explain the whole model. It only explains the neighbourhood of the prediction you care about.

### 1.3 Why should you learn it?

LIME works with any model that can return predictions including tabular and text and image models. It needs no access to weights or gradients. Its explanations read like simple rules such as worst texture <= 20.98 pushed the prediction towards benign. Knowing how it works also teaches you its traps. Its explanations can change from run to run and its local model can fit badly. So you must check both.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> The Earth is round but the patch of ground around your house looks flat. A map of your colony drawn on flat paper is accurate enough for walking to the market even though it would fail for flying to London. LIME draws that kind of flat local map of a model's curved decision surface around one prediction.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team wants a quick easy-to-understand explanation for why a specific customer received a particular recommendation without needing deep technical expertise in the underlying model. LIME provides exactly this kind of accessible explanation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without LIME teams needing quick approximate explanations across many models would either rely on slower more complex methods or have no explanation at all.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Local approximation | Studying a model's behaviour only in a small neighbourhood around one prediction |
| Surrogate model | The simple model (a weighted ridge regression by default) fitted to imitate that local behaviour |
| Perturbation | Creating many changed copies of the input to probe how the model reacts nearby |
| Proximity kernel | A weighting function that gives nearby copies more weight. kernel_width controls how local the explanation is |
| Discretisation | The lime library turns each continuous feature into quartile bins by default so explanations read as ranges like 0.07 < x <= 0.10 |
| Fidelity | How well the surrogate matches the black box near the point. explanation.score reports it as R² |

### 3.2 Fundamental principles

LIME solves a small optimisation problem. Find a simple model g that matches the black box f on samples near x. Each sample is weighted by its closeness to x. Keep g simple by limiting how many features it uses. Every choice here affects the answer. That covers how samples are drawn and how closeness is measured and how many features are allowed. That is both LIME's flexibility and its main weakness.

![Creating many slightly varied versions of one input fitting a simple model just around that local area and using the simple model to explain the prediction](../images/lime/1785753893146-633847808.png)

*This perturb-and-approximate process is the entire mechanism behind how LIME generates its explanations.*

### 3.3 Important components

- The sampler that creates perturbed copies. For tabular data it samples from the training data statistics. For text it removes words. For images it hides superpixels.
- The proximity kernel which weights each sample by its distance from the original input.
- The surrogate model: a ridge regression by default limited to num_features features.
- The explanation: the surrogate's weights plus its fidelity score.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a specific prediction to explain.
> - Generate many perturbed copies of that input (5000 by default in the lime library).
> - Get the black box model's prediction for each copy.
> - Weight each copy by how close it is to the original input.
> - Fit a simple weighted linear model on the copies and read its weights as the explanation.
> - Check the fit quality before trusting the result.

### 4.2 Internal processing

For tabular data LimeTabularExplainer stores the mean and standard deviation and quartiles of each training feature. By default it discretises every continuous feature into quartile bins. Perturbed samples are drawn bin by bin from the training distribution and each one is turned into a binary vector that says whether it fell in the same bin as the original row. Distances are measured on those vectors and passed through an exponential kernel whose default width is 0.75 × √(number of features). A ridge regression is then fitted with those weights to the black box's predicted probability for the class being explained.

### 4.3 Data flow

One input becomes thousands of perturbed rows. They flow through the black box to get predictions and through the kernel to get weights. Both flow into the surrogate fit. Out come a short list of feature rules with weights plus the surrogate's local prediction and its R² score.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A complex model can be hard to explain directly but a simple local model approximates just its nearby behavior around one specific prediction making that narrow slice easy to read and trust.

![A complex model being hard to explain directly a simple local model being easy to read and trust and the simple local model approximating just the nearby behavior](../images/lime/1785753894901-515891098.png)

*This local simplification is exactly what makes LIME both fast and genuinely useful for quick explanations.*

### 5.2 Component interaction

- SHAP from the previous lesson gives additive explanations with guarantees. LIME gives a local linear view with no guarantees but very few assumptions.
- Like permutation importance it only needs the model's predict function so it works on any model.
- Partial dependence plots in the next lesson change view from one row to the whole dataset and show how one feature shifts predictions on average.

### 5.3 Scalability considerations

Each explanation calls the model once per perturbed sample (5000 by default). That is cheap for a random forest but expensive for a large neural network or a model behind a paid API. LIME is usually faster than model agnostic Kernel SHAP but much slower than exact TreeExplainer for tree models.

### 5.4 Where it fits in production

LIME is mostly used for debugging and review: checking why a model got a particular case wrong or showing a domain expert what drives one decision. For explanations that customers or regulators will see its instability is a real risk. So teams usually prefer methods with stronger guarantees.

---

## 6. Examples

### 6.1 Beginner example

Here is the core LIME idea written from scratch without the library. The black box is sin(x1) + x2². Near the point x1 = 0.5 and x2 = 1.0 a weighted linear fit should recover the true local slopes which are cos(0.5) and 2.

```python
import numpy as np
from sklearn.linear_model import Ridge

def black_box(X):
    return np.sin(X[:, 0]) + X[:, 1] ** 2

x0 = np.array([0.5, 1.0])
rng = np.random.default_rng(0)

neighbours = x0 + rng.normal(0, 0.3, size=(2000, 2))
preds = black_box(neighbours)

distances = np.linalg.norm(neighbours - x0, axis=1)
kernel_width = 0.3
weights = np.exp(-(distances ** 2) / kernel_width ** 2)

surrogate = Ridge(alpha=1e-3).fit(neighbours, preds, sample_weight=weights)

print("LIME style local slopes:", surrogate.coef_.round(3))
print("True gradient at x0:    ", np.array([np.cos(0.5), 2 * 1.0]).round(3))
```

```text
LIME style local slopes: [0.865 1.999]
True gradient at x0:     [0.878 2.   ]
```

The weighted surrogate recovers the local slopes almost exactly. That is all LIME is at heart: perturb and weight by closeness and fit a line. Make kernel_width much larger and the surrogate starts averaging over the curved part of sin. Then the slope for x1 drifts away from the true value.

### 6.2 Intermediate example

Check how stable LIME is. The same row is explained with three random seeds using 300 samples and then 5000 samples.

```python
import pandas as pd
from lime.lime_tabular import LimeTabularExplainer
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split

data = load_breast_cancer(as_frame=True)
X, y = data.data, data.target
X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=0)
model = RandomForestClassifier(n_estimators=300, random_state=0).fit(X_train, y_train)


def predict_fn(rows):
    return model.predict_proba(pd.DataFrame(rows, columns=X.columns))

row = X_test.iloc[0].to_numpy()

for num_samples in [300, 5000]:
    print(f"num_samples={num_samples}")
    for seed in [1, 2, 3]:
        explainer = LimeTabularExplainer(
            X_train.to_numpy(), feature_names=list(X.columns), mode="classification", random_state=seed
        )
        exp = explainer.explain_instance(row, predict_fn, num_features=3, num_samples=num_samples)
        print(f"  seed {seed}: " + " | ".join(f"{rule} ({w:+.2f})" for rule, w in exp.as_list()))
```

```text
num_samples=300
  seed 1: mean concavity <= 0.03 (+0.06) | area error <= 17.67 (+0.05) | 0.15 < worst compactness <= 0.21 (+0.05)
  seed 2: 0.07 < worst concave points <= 0.10 (+0.08) | worst texture <= 20.98 (+0.07) | area error <= 17.67 (+0.05)
  seed 3: mean concave points <= 0.02 (+0.08) | worst texture <= 20.98 (+0.04) | 0.12 < worst concavity <= 0.23 (+0.04)
num_samples=5000
  seed 1: 0.07 < worst concave points <= 0.10 (+0.06) | mean concave points <= 0.02 (+0.05) | worst texture <= 20.98 (+0.04)
  seed 2: 0.07 < worst concave points <= 0.10 (+0.07) | mean concave points <= 0.02 (+0.06) | worst texture <= 20.98 (+0.04)
  seed 3: 0.07 < worst concave points <= 0.10 (+0.06) | mean concave points <= 0.02 (+0.05) | area error <= 17.67 (+0.03)
```

With 300 samples each seed picks a different top feature. With 5000 samples the top two rules agree across seeds. Always fix random_state for reproducible reports and use enough samples. Then rerun with a couple of seeds before trusting an explanation.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The LIME paper's best known demonstration was a classifier trained to tell wolves from huskies. LIME showed that the model was really looking at snow in the background and not at the animals. That kind of debugging is where LIME shines: a quick look at a few predictions reveals that a model learned a shortcut that accuracy alone did not reveal.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that explains one prediction of a random forest on scikit-learn's breast cancer data. The predict_fn wrapper passes column names back to the model so scikit-learn does not warn. The output below is what it prints with lime 0.2.0.1.

```python
import pandas as pd
from lime.lime_tabular import LimeTabularExplainer
from sklearn.datasets import load_breast_cancer
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split

data = load_breast_cancer(as_frame=True)
X, y = data.data, data.target
X_train, X_test, y_train, y_test = train_test_split(X, y, stratify=y, random_state=0)

model = RandomForestClassifier(n_estimators=300, random_state=0).fit(X_train, y_train)


def predict_fn(rows):
    return model.predict_proba(pd.DataFrame(rows, columns=X.columns))


explainer = LimeTabularExplainer(
    X_train.to_numpy(),
    feature_names=list(X.columns),
    class_names=list(data.target_names),
    mode="classification",
    random_state=0,
)

row = X_test.iloc[0].to_numpy()
explanation = explainer.explain_instance(row, predict_fn, num_features=5, num_samples=5000)

print(f"Model P(benign): {model.predict_proba(X_test.iloc[[0]])[0, 1]:.3f}")
print(f"Surrogate P(benign): {explanation.local_pred[0]:.3f}")
print(f"Surrogate R2 on neighbours: {explanation.score:.3f}")
for rule, weight in explanation.as_list():
    print(f"{weight:+.3f}  {rule}")
```

```text
Model P(benign): 0.960
Surrogate P(benign): 0.769
Surrogate R2 on neighbours: 0.104
+0.069  0.07 < worst concave points <= 0.10
+0.058  mean concave points <= 0.02
+0.044  worst texture <= 20.98
+0.036  0.12 < worst concavity <= 0.23
+0.031  area error <= 17.67
```

### 7.2 Code explanation

- LimeTabularExplainer is built once from the training data. It stores feature statistics and quartile bins for sampling.
- explain_instance draws 5000 perturbed rows around the test row and calls predict_fn on them. It explains class 1 (benign) by default.
- as_list() returns rules with weights. A positive weight pushes towards benign. Each rule is a quartile range because continuous features are discretised.
- local_pred is the surrogate's own prediction (0.769) while the forest says 0.960. score is only 0.104 so the linear surrogate explains little of the forest's behaviour around this row. Treat these rules as a rough hint rather than a faithful account.

### 7.3 Best coding practices

- Set random_state so that explanations can be reproduced.
- Use enough num_samples (thousands) and compare a few seeds for important cases.
- Check explanation.score and local_pred against the real prediction before trusting the explanation.
- Pass a predict function that returns probabilities and accepts the array LIME sends. Wrap it to restore column names when the model needs them.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- lime: the original Python library with LimeTabularExplainer and LimeTextExplainer and LimeImageExplainer.
- InterpretML (Microsoft): includes a LIME wrapper next to its own glass box models.
- Captum (PyTorch): has a Lime attribution class for neural network inputs.
- OmniXAI and similar toolkits: bundle LIME with SHAP and other explainers behind one API.

### 8.2 Frameworks

Text and image models use the same idea with different perturbations. LimeTextExplainer removes words from a sentence. LimeImageExplainer splits an image into superpixels and greys some of them out.

### 8.3 Tools

The lime library can render an explanation as an HTML table with bar charts via explanation.show_in_notebook() or save_to_file(). This is handy for sharing a single case with a domain expert.

### 8.4 When to use each

Use LIME for quick debugging of individual predictions on any model and especially for text and images. Use TreeExplainer SHAP for tree models because it is exact and faster. Use SHAP when explanations must add up exactly to the prediction or must be consistent across runs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Works with any model that returns predictions.
- Supports tabular and text and image data with the same idea.
- Explanations read as simple rules.
- Easy to understand and implement from scratch.

### 9.2 Drawbacks

- Explanations change with the random seed and the number of samples.
- The kernel width and discretisation choices change the answer and there is no single correct setting.
- The surrogate can fit poorly so the explanation may not reflect the model.
- Researchers have shown that a model can be built to look innocent to LIME while still relying on a sensitive feature (Slack and others 2020).

### 9.3 Trade-offs

A narrow kernel gives a faithful but noisy view of a tiny area. A wide kernel gives a stable but less faithful view of a larger area. More samples reduce noise but cost more model calls.

### 9.4 Common mistakes

- Trusting a single LIME run without fixing the seed or checking stability.
- Ignoring the fidelity score when it is low.
- Reading the weights as global feature importance. They only describe one neighbourhood.
- Using LIME as the sole explanation for regulated decisions.

---

## 10. Best Practices

### 10.1 Industry standards

Use LIME for exploration and debugging. Fix the seed and report the fidelity score. Confirm important findings with a second method such as SHAP.

### 10.2 Optimization techniques

Raise num_samples until the top features stop changing between seeds. Tune kernel_width and compare results. If explanations swing a lot the model is probably very non linear around that point.

### 10.3 Performance recommendations

Cache the explainer object because building it computes feature statistics. Batch the model calls inside predict_fn so that thousands of perturbed rows are scored in one call.

---

## 11. Real Company Usage

### 11.1 The original paper

Ribeiro and Singh and Guestrin introduced LIME at KDD 2016 in Why Should I Trust You? Explaining the Predictions of Any Classifier. Their experiments included the husky versus wolf classifier and text classifiers that relied on email headers rather than content.

### 11.2 Anchors

The same authors later proposed Anchors (AAAI 2018). Anchors give if then rules with a stated precision and fix some of LIME's unclear coverage. Anchors are available in the Alibi library.

### 11.3 Fooling LIME and SHAP

Slack and colleagues (AIES 2020) built classifiers that used race in their decisions but hid it from LIME and SHAP by behaving differently on perturbed samples. Their work is a widely cited warning against relying on perturbation explanations alone.

### 11.4 Production architecture

Teams commonly use LIME in internal review notebooks and debugging tools. Customer facing explanations usually come from more stable methods.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Use LIME to explain a few predictions from a classifier. Measure how stable the explanations are and compare them with SHAP.

### 12.2 Step-by-step implementation

1. Load a classification dataset and train a random forest.
2. Generate LIME explanations for three test rows including one the model got wrong.
3. Rerun each explanation with three seeds and two values of num_samples and record how the top features change.
4. Generate SHAP explanations for the same rows with TreeExplainer.
5. Compare the two methods and note where and why they disagree.

### 12.3 Production-ready approach

A production-ready approach fixes the seed and sample count. It logs the fidelity score with every explanation and escalates to SHAP or a human review when fidelity is low.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is passing model.predict instead of model.predict_proba for a classifier. LIME then fits the surrogate on hard 0 and 1 labels and the weights become unreliable. Another is a predict function that expects a DataFrame but receives the numpy array LIME passes.

### 13.2 Debugging techniques

If explanations change a lot between runs then raise num_samples and check score. If score stays low then try a smaller kernel_width or discretize_continuous=False. The model may simply be too non linear around that point for a linear explanation.

### 13.3 Monitoring

When LIME is used in a review tool track the average fidelity score. A drop after retraining means the new model is harder to explain locally.

### 13.4 Logging

Log the seed and num_samples and kernel_width and score with each saved explanation so it can be reproduced.

### 13.5 Security

Perturbation explainers can be gamed by a model that detects off distribution samples. Do not rely on LIME alone to audit a model for fairness.

### 13.6 Cost optimization

Each explanation costs thousands of model calls. For expensive models explain only the cases you need to review and lower num_samples only after checking stability.

---

## 14. Summary

### 14.1 Key takeaways

- LIME explains one prediction by fitting a weighted linear model to perturbed copies of the input.
- It works with any model and with tabular and text and image data.
- Its answers depend on the seed and sample count and kernel width.
- Always check the fidelity score before trusting an explanation.

### 14.2 Important points to remember

- Fix random_state and use thousands of samples.
- Use predict_proba for classifiers.
- Confirm important findings with SHAP or another method.

### 14.3 Quick revision

LIME explains an individual prediction by fitting a simple weighted surrogate to the model's behaviour on perturbed copies of the input. It is flexible and model agnostic but can be unstable. The next lesson covers partial dependence plots which show how one feature affects predictions across the whole dataset rather than at a single point.

