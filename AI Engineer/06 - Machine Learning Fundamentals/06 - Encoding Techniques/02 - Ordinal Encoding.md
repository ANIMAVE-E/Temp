# Ordinal Encoding

*AI Engineer › Machine Learning Fundamentals › Encoding Techniques* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/ordinal-encoding

The previous lesson covered label encoding which can imply a false order between unrelated categories. This lesson covers ordinal encoding which is meant for categories that really do have an order.

![Ordered categories like low medium and high mapped to integers in rank order](../images/ordinal-encoding/1785841646482-815324760.png)

*This is exactly what ordinal encoding does: it assigns integers that reflect a genuine order among categories.*

---

## 1. Introduction

### 1.1 What is it?

Ordinal encoding assigns numbers to categories so that the numbers follow a real order. Small medium and large become 0 1 and 2 because small is less than medium and medium is less than large. You decide that order yourself instead of letting the tool sort the labels.

### 1.2 Why does it exist?

Some categories have a natural ranking. Shirt sizes education levels and customer ratings are examples. Ordinal encoding keeps that ranking in the numbers so a model can learn that higher means more.

### 1.3 Why should you learn it?

Using ordinal encoding correctly gives a model one compact column that carries real order information. Using it wrongly brings back the false order problem from the previous lesson. Knowing when an order is real is the skill this lesson builds.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Clothing sizes like small medium and large have a genuine real-world order. Ordinal encoding captures that order directly unlike a color that has no such natural ranking.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A customer satisfaction survey uses ratings like poor fair good and excellent. Ordinal encoding with an explicit order makes excellent the highest value. A plain alphabetical encoding would put excellent first and poor third which scrambles the meaning.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without an explicit order an encoder sorts labels alphabetically. For sizes that gives large medium small as 0 1 2 which reverses the real ranking and puts medium in the middle only by luck. Ordinal encoding exists so the order comes from meaning and not from spelling.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Ordinal category | A category with a natural order like small medium large |
| Ordinal encoding | Assigning numbers to categories so the numbers follow that order |
| OrdinalEncoder | The scikit-learn class that performs ordinal encoding on one or more feature columns |
| categories parameter | The explicit list of categories in the order you want for each column |
| Equal spacing assumption | The hidden assumption that the gap between 0 and 1 means the same as the gap between 1 and 2 |

### 3.2 Fundamental principles

The key difference from label encoding is intent. Ordinal encoding is chosen because the order matters and is written down explicitly. The numbers still imply equal gaps between neighbours so a linear model treats poor to fair as the same step as good to excellent.

![Small assigned 0 medium assigned 1 and large assigned 2 in that specific meaningful order](../images/ordinal-encoding/1785742360632-724765719.png)

*This deliberate ordering is exactly what separates ordinal encoding from a simple arbitrary label encoding.*

### 3.3 Important components

- The explicit category order defined ahead of time from real-world meaning.
- The OrdinalEncoder class and its categories parameter that fixes that order.
- An unknown value rule for categories that appear only after training.
- A check with the business or domain team that the order is real before using this technique.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Confirm the categorical feature has a natural order.
> - Define that exact order explicitly like small medium then large.
> - Apply an OrdinalEncoder using that specific defined order.
> - Save the fitted encoder for consistent reuse on new data.

### 4.2 Internal processing

![A category having a real meaningful order leading to ordinal encoding and a category having no real order leading to one-hot encoding instead](../images/ordinal-encoding/1785742362066-172265640.png)

*This simple check is exactly how to decide between ordinal encoding and the one-hot encoding covered in the next lesson.*

### 4.3 Data flow

Raw ordered categories are replaced with numbers that follow their real-world ranking. The result is one numeric column per feature that a model can compare with greater than and less than.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers encoding ordered categories. The next lesson covers safely encoding unordered categories called one-hot encoding.

![This lesson covering encoding ordered categories with the next lesson covering encoding unordered categories safely](../images/ordinal-encoding/1785742363432-749852439.png)

*Having covered the ordered case the next lesson tackles the much more common unordered case.*

### 5.2 Component interaction

- Ordinal encoding is the careful version of the label encoding idea from the previous lesson with the order chosen on purpose.
- Using it on an unordered category instead of the one-hot encoding covered next can quietly hurt linear models.
- The fitted encoder must be saved and reused in the same way as the scalers covered in Module 5.

### 5.3 Scalability considerations

Ordinal encoding is very cheap. It adds no new columns and needs only a dictionary lookup per value so it scales to any dataset size.

### 5.4 Where it fits in production

Production systems save the fitted encoder with its category order and apply it to every new record. They also decide what code an unexpected value like "average" should get.

---

## 6. Examples

### 6.1 Beginner example

Encoding clothing sizes. The code compares the default alphabetical order with an explicit order.

```python
import pandas as pd
from sklearn.preprocessing import OrdinalEncoder

sizes = pd.DataFrame({"size": ["medium", "small", "large"]})

auto_encoder = OrdinalEncoder()
print("Auto order:", auto_encoder.fit(sizes).categories_[0].tolist())
print("Auto codes:", auto_encoder.transform(sizes).ravel().tolist())

explicit_encoder = OrdinalEncoder(categories=[["small", "medium", "large"]])
print("Explicit codes:", explicit_encoder.fit_transform(sizes).ravel().tolist())
```

Output:

```text
Auto order: ['large', 'medium', 'small']
Auto codes: [1.0, 2.0, 0.0]
Explicit codes: [1.0, 0.0, 2.0]
```

With the default categories="auto" scikit-learn sorts the labels so large is 0 and small is 2. That reverses the real order. Passing the list explicitly gives small 0 medium 1 and large 2.

### 6.2 Intermediate example

Encoding survey ratings with an explicit order and a safe value for unknown ratings. The same ordering is also shown with a pandas ordered Categorical.

```python
import pandas as pd
from sklearn.preprocessing import OrdinalEncoder

rating_order = ["poor", "fair", "good", "excellent"]
train = pd.DataFrame({"rating": ["good", "poor", "excellent", "fair", "good"]})
new_data = pd.DataFrame({"rating": ["excellent", "average"]})

encoder = OrdinalEncoder(
    categories=[rating_order],
    handle_unknown="use_encoded_value",
    unknown_value=-1,
)
encoder.fit(train)
print(encoder.transform(new_data).ravel().tolist())

ratings = pd.Categorical(train["rating"], categories=rating_order, ordered=True)
print(ratings.codes.tolist())
print(ratings.min(), "<", ratings.max())
```

Output:

```text
[3.0, -1.0]
[2, 0, 3, 1, 2]
poor < excellent
```

The unseen rating average gets -1 instead of crashing the pipeline. The pandas version stores the order inside the column so comparisons like min and max respect it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Credit risk models often encode a risk grade like low medium and high or a bureau rating band as ordered numbers. Here the order matters for the model and an explicit mapping makes the encoding easy to audit.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example applying ordinal encoding with an explicitly defined order.

```python
import pandas as pd
from sklearn.preprocessing import OrdinalEncoder

data = pd.DataFrame({
    "size": ["medium", "small", "large", "medium", "small"]
})

encoder = OrdinalEncoder(categories=[["small", "medium", "large"]])
data["size_encoded"] = encoder.fit_transform(data[["size"]])

print(data)
print("Order used:", encoder.categories_[0].tolist())
```

Output:

```text
     size  size_encoded
0  medium           1.0
1   small           0.0
2   large           2.0
3  medium           1.0
4   small           0.0
Order used: ['small', 'medium', 'large']
```

### 7.2 Code explanation

- The categories parameter takes one list per column and fixes the order small medium then large.
- OrdinalEncoder expects 2D input so the column is passed as data[["size"]] with double brackets.
- The output is float by default. Pass dtype=int if you need integer codes.
- categories_ shows the order that was actually used which is worth logging.

### 7.3 Best coding practices

- Always pass the category order explicitly instead of relying on the alphabetical default.
- Set handle_unknown="use_encoded_value" with an unknown_value such as -1 when new categories can appear.
- Only use ordinal encoding when a category has a real order.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn OrdinalEncoder which supports an explicit order and unknown value handling.
- pandas Categorical with ordered=True whose codes follow the declared order.
- A plain Python dictionary with Series.map for very small and fixed orders.

### 8.2 Frameworks

Because OrdinalEncoder works on 2D feature data it fits inside a ColumnTransformer. Here size is ordinal encoded and colour is one-hot encoded in the same Pipeline.

```python
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.linear_model import LinearRegression
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, OrdinalEncoder

data = pd.DataFrame({
    "size": ["small", "medium", "large", "medium", "large", "small"],
    "color": ["red", "blue", "red", "green", "blue", "green"],
    "price": [300, 450, 620, 470, 600, 310],
})

preprocess = ColumnTransformer([
    ("size", OrdinalEncoder(categories=[["small", "medium", "large"]]), ["size"]),
    ("color", OneHotEncoder(handle_unknown="ignore"), ["color"]),
])
model = Pipeline([("prep", preprocess), ("reg", LinearRegression())])
model.fit(data[["size", "color"]], data["price"])

new_item = pd.DataFrame({"size": ["large"], "color": ["red"]})
print(round(float(model.predict(new_item)[0]), 1))
print(model.named_steps["prep"].get_feature_names_out().tolist())
```

Output:

```text
618.3
['size__size', 'color__color_blue', 'color__color_green', 'color__color_red']
```

### 8.3 Tools

Gradient boosting libraries such as LightGBM and scikit-learn's HistGradientBoosting models can also take ordered codes directly as numeric features. They split on thresholds so they only use the order and do not rely on equal spacing.

### 8.4 When to use each

Use ordinal encoding only when a category has a real order. The next lesson covers One-Hot Encoding for categories with no natural order.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Captures a real ranking between categories in a single number.
- Compact because it adds only one column regardless of how many categories exist.
- Works well with tree models which only need the order and not the spacing.

### 9.2 Drawbacks

- Assumes the numeric gaps between categories are equal which is not always true.
- Misused on an unordered category it brings the same false order risk as label encoding.
- The default alphabetical order is usually wrong so the order must be maintained by hand.

### 9.3 Trade-offs

Ordinal encoding is compact and captures order well. It trades away safety if applied to a category without a real order and it forces equal spacing on linear models.

### 9.4 Common mistakes

- Applying ordinal encoding to a category that has no real order such as city.
- Leaving categories="auto" so the encoder sorts labels alphabetically.
- Forgetting the unknown value setting so a new category crashes prediction.

---

## 10. Best Practices

### 10.1 Industry standards

Always define the category order explicitly and keep it in code or configuration under version control.

### 10.2 Optimization techniques

Check with a domain expert whether a category has a natural order before using ordinal encoding. Bands like income ranges are ordered but job titles usually are not.

### 10.3 Performance recommendations

If a linear model needs uneven gaps you can map categories to meaningful numbers such as the midpoint of each income band. When there is doubt about the order prefer one-hot encoding.

---

## 11. Real Company Usage

### 11.1 UCI Adult census dataset

The well known UCI Adult dataset stores education both as text and as education-num. That second column is an ordinal encoding of education level from preschool up to doctorate.

### 11.2 Credit ratings

Rating agencies publish ordered scales such as AAA AA A and BBB. Risk models that use these ratings as inputs encode them as ordered numbers because a lower grade really means higher risk.

### 11.3 Survey research

Likert scale answers like strongly disagree to strongly agree are ordinal data. Survey analysis tools commonly store them as ordered codes such as 1 to 5.

### 11.4 scikit-learn

scikit-learn's OrdinalEncoder documents the categories parameter for a custom order and the handle_unknown and unknown_value options used in this lesson.

### 11.5 pandas

pandas supports ordered categoricals through Categorical and CategoricalDtype with ordered=True. Comparisons sorting and codes then follow the declared order.

### 11.6 Gradient boosting libraries

LightGBM XGBoost and scikit-learn's HistGradientBoosting models can treat ordinal codes as numeric splits which is often the simplest correct choice for ordered categories.

### 11.7 Production architecture

Production pipelines keep the category order in versioned code or configuration and save the fitted encoder with the model so the same order is used at serving time.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply ordinal encoding to an ordered column in a real dataset and check that the codes follow the intended ranking.

### 12.2 Step-by-step implementation

1. Load a dataset with an ordered categorical column such as a rating or an education level.
2. Write the correct order as an explicit list.
3. Apply OrdinalEncoder with that order and an unknown value of -1.
4. Group the target by the encoded value and confirm the trend makes sense.

### 12.3 Production-ready approach

A production-ready approach keeps the category order in one place documents why it was chosen and adds a unit test that fails if a new category appears without being placed in the order.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is letting the encoder infer the order. The default sorts labels alphabetically so high low medium becomes 0 1 2 instead of low medium high.

### 13.2 Debugging techniques

If a model behaves oddly with an ordinal feature print encoder.categories_ and check that the order matches its real meaning.

### 13.3 Monitoring

Monitor how often the unknown value appears in production. A rise usually means the upstream form or system added a new option.

### 13.4 Logging

Log the category order used by each model version for easier debugging later.

### 13.5 Security

Ordinal encoding has no special security risk of its own. The main risk is quiet bias: an order chosen without care can rank groups of people in a way that the business never intended so review orders for features about people.

### 13.6 Cost optimization

Ordinal encoding is very cheap and adds negligible cost to a production pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Ordinal encoding keeps a real category order in the numbers.
- It should only be used when a category has a natural ranking.
- Always pass the order explicitly because the default is alphabetical.

### 14.2 Important points to remember

- Confirm a real order exists before using ordinal encoding.
- Handle unknown categories with an explicit unknown value.
- Prefer one-hot encoding when there is any doubt about order.

### 14.3 Quick revision

Ordinal encoding assigns numbers to categories so they follow a real-world order. Define that order yourself and handle unknown values. The next lesson covers One-Hot Encoding for categories with no natural order.

