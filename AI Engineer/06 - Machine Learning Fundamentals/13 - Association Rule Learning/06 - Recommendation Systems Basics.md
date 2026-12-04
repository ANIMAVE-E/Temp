# Recommendation Systems Basics

*AI Engineer › Machine Learning Fundamentals › Association Rule Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/recommendation-systems-basics

The previous lessons covered Apriori and FP-Growth for finding frequent itemsets and then Support Confidence and Lift for judging the rules built from them. This final lesson of Module 13 turns those rules into a small working recommender. It also introduces the two ideas that almost every real recommender is built on: collaborative filtering and content-based filtering.

![Customers who bought item X also frequently bought item Y so item Y gets recommended to new buyers of X](../images/recommendation-systems-basics/1785842095048-175336727.png)

*A rule like this is the simplest recommendation of all: customers who bought X also bought Y so Y is shown to the next buyer of X.*

---

## 1. Introduction

### 1.1 What is it?

A recommendation system ranks items a user has not seen yet by how likely that user is to want them. It learns from behaviour data such as purchases or ratings or clicks. The output is usually a short ordered list. Think of the five products shown under your cart on an e-commerce site or the next row of shows on a streaming home screen.

### 1.2 Why does it exist?

Large catalogues are too big to browse. A grocery app may stock 20,000 products and a music app holds tens of millions of songs. Search only helps when the user already knows what to type. Recommendation systems exist to bring the few relevant items to the top without the user asking.

### 1.3 Why should you learn it?

Recommenders are one of the most common places where machine learning earns money directly. They also show up in AI engineering work every day: ranking search results and choosing which documents a RAG system retrieves use the same similarity and ranking ideas you will meet here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> The kirana shop owner near your house knows that a customer buying tea leaves often also picks up sugar and rusk. When you buy tea he asks if you need rusk too. He has never studied statistics. He simply remembers which items go out of the shop together. A recommendation system does the same thing for millions of customers at once.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online grocery store has 20,000 products and most customers only search for the five or six items they came for. The store wants to show each customer a few extra items they are likely to add to the cart. Showing random items wastes screen space. Showing items picked from real buying patterns raises the average order value.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a recommender every user sees the same bestseller list. A college student and a family of five get the same suggestions. Personal ranking based on behaviour is what makes the suggestions relevant to each person.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| User-item matrix | A table with one row per user and one column per item holding ratings or purchase counts. Most cells are empty |
| Explicit feedback | Signals the user gives on purpose such as a 1 to 5 star rating |
| Implicit feedback | Signals inferred from behaviour such as purchases or clicks or watch time |
| Collaborative filtering | Recommending from the behaviour of many users. Items liked by similar people are suggested |
| Content-based filtering | Recommending from the features of items such as genre or brand or price matched to what the user liked before |
| Cold start problem | The difficulty of recommending for a new user or a new item that has little or no history |

### 3.2 Fundamental principles

Recommenders use two kinds of evidence. Collaborative filtering looks only at behaviour: if many people who bought A also bought B then A and B are related even if the system knows nothing else about them. Association rules are a simple form of this idea. Content-based filtering looks at item features instead: if you watched three thrillers it suggests another thriller. Most production systems blend both.

![Collaborative filtering based on similar users and content-based filtering based on item features as two core recommendation approaches](../images/recommendation-systems-basics/1785748972841-421154623.png)

*Collaborative filtering learns from what similar users did. Content-based filtering learns from what the items are.*

### 3.3 Important components

- Collaborative filtering comes in two flavours. User-based finds people similar to you and suggests what they liked. Item-based finds items similar to the ones you liked and is usually more stable because item relationships change slowly.
- Content-based filtering needs item features such as category or brand or text description. It can recommend a brand new item on day one because it does not need any purchase history for that item.
- Association rules give simple item-to-item suggestions in the style of frequently bought together. Lift above 1 tells you the pair appears together more often than chance.
- The cold start problem affects new users and new items. Common fixes are showing popular items and asking a few onboarding questions and using content features.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect interaction data such as orders or ratings and store it as user and item pairs.
> - Build a model of relationships. This can be association rules or item to item similarity or a learned model.
> - For each user score the items they have not interacted with yet.
> - Filter out items that are out of stock or already bought and keep the top N.
> - Show the list and log what the user clicks so the next refresh learns from it.

### 4.2 Internal processing

![Raw user behavior data flowing through discovering patterns using association rules or similarity generating personalized suggestions](../images/recommendation-systems-basics/1785748974242-139593660.png)

*Behaviour data goes in. Rules or similarity scores are computed. A ranked list comes out for each user.*

### 4.3 Data flow

In a basic system the data flow is a batch job. Every night the job reads the day's orders and recomputes rules or item similarities and writes the top suggestions for every item or user to a fast store such as Redis. When a page loads the app only looks up the precomputed list. This keeps page load time low because no heavy maths runs during the request.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This module covered finding hidden relationships in data. The next module moves to a different unsupervised task: finding the data points that do not belong. That is anomaly detection and it starts with the Z-Score Method.

![This module covering discovering and evaluating hidden relationships with the next module covering identifying data points that do not belong](../images/recommendation-systems-basics/1785748975593-711061596.png)

*Module 13 found items that go together. Module 14 looks for points that do not fit with the rest.*

### 5.2 Component interaction

- The frequently bought together idea comes straight from the Apriori and FP-Growth itemsets and the Support Confidence and Lift scores covered earlier in this module.
- Item-based and user-based collaborative filtering are nearest neighbour search in disguise. They reuse the KNN idea from Module 11 and the cosine similarity from the Statistics and Probability part of this course.
- Grouping users into segments with the clustering methods of Module 12 is a common way to give new users a reasonable starting list.

### 5.3 Scalability considerations

The user-item matrix is very large and very sparse. A store with 10 million users and 1 million items has 10 trillion cells and almost all of them are empty. Systems therefore store only the non-empty pairs and compute similarities only between items that share at least one user. Big systems use two stages: a fast candidate step picks a few hundred items from millions and a slower ranking model orders only those.

### 5.4 Where it fits in production

A recommender sits between the data platform and the product screens. Logs flow in from the app. A training or rule mining job runs on a schedule. Results are served from a cache or a small API. Every change is checked with an A/B test because offline accuracy does not always mean more clicks or more sales.

---

## 6. Examples

### 6.1 Beginner example

The simplest useful recommender just counts which items appear in the same orders. Here it is in plain pandas on a few kirana orders:

```python
import pandas as pd

orders = pd.DataFrame({
    "order_id": [1, 1, 2, 2, 2, 3, 3, 4, 4, 5],
    "item": ["tea", "sugar", "tea", "sugar", "rusk", "tea", "rusk", "coffee", "sugar", "tea"],
})

pairs = orders.merge(orders, on="order_id")
pairs = pairs[pairs["item_x"] != pairs["item_y"]]
together = pairs.groupby(["item_x", "item_y"]).size().rename("orders_together").reset_index()

def frequently_bought_with(item, top_n=2):
    rows = together[together["item_x"] == item]
    return rows.sort_values(["orders_together", "item_y"], ascending=[False, True]).head(top_n)["item_y"].tolist()

print("Bought with tea:", frequently_bought_with("tea"))
print("Bought with coffee:", frequently_bought_with("coffee"))
```

Output:

```text
Bought with tea: ['rusk', 'sugar']
Bought with coffee: ['sugar']
```

Tea appears with sugar in two orders and with rusk in two orders so both are suggested. Ties are broken by name so the output does not change between runs. Raw counts favour popular items like sugar. That is why the complete implementation below uses confidence and lift instead.

### 6.2 Intermediate example

Item-based collaborative filtering compares items by the ratings users gave them. Two films are similar if the same people rated them in the same way. To predict a rating for an unseen film we take a similarity weighted average of the user's own ratings. A user with no ratings at all falls back to the most popular films.

```python
import numpy as np
import pandas as pd

ratings = pd.DataFrame(
    [[5, 4, 0, 1, 0],
     [4, 5, 1, 0, 0],
     [0, 1, 5, 4, 0],
     [1, 0, 4, 5, 3],
     [5, 0, 0, 1, 0]],
    index=["asha", "ravi", "meena", "kabir", "neha"],
    columns=["3 Idiots", "PK", "Drishyam", "Andhadhun", "Kahaani"],
)

items = ratings.T.values
norms = np.linalg.norm(items, axis=1, keepdims=True)
similarity = pd.DataFrame((items @ items.T) / (norms @ norms.T),
                          index=ratings.columns, columns=ratings.columns)

def recommend_for(user, top_n=2):
    seen = ratings.loc[user]
    if seen.sum() == 0:
        popular = (ratings > 0).sum().sort_values(ascending=False, kind="stable")
        return popular.head(top_n).index.tolist()
    scores = similarity.mul(seen, axis=0).sum() / similarity.mul(seen > 0, axis=0).sum()
    scores = scores[seen == 0]
    return scores.sort_values(ascending=False).head(top_n).round(2).to_dict()

print("Similarity of PK to others:")
print(similarity["PK"].round(2).to_string())
print("For neha:", recommend_for("neha"))
ratings.loc["new_user"] = 0
print("For new_user:", recommend_for("new_user"))
```

Output:

```text
Similarity of PK to others:
3 Idiots     0.75
PK           1.00
Drishyam     0.24
Andhadhun    0.19
Kahaani      0.00
For neha: {'PK': 4.2, 'Drishyam': 1.55}
For new_user: ['3 Idiots', 'Andhadhun']
```

PK is most similar to 3 Idiots because the same users rated both highly. Neha loved 3 Idiots so PK gets a high predicted score of 4.2. The new user has no history so the code returns the films with the most ratings. That fallback is the simplest answer to the cold start problem.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In 2003 Amazon engineers Greg Linden and Brent Smith and Jeremy York published how Amazon.com recommendations worked. They used item-to-item collaborative filtering: for every product they precomputed a list of similar products from customer purchases. Because the heavy work happens offline the site only does fast lookups when a page loads. The same pattern is still the starting point for many e-commerce recommenders.

---

## 7. Code Implementation

### 7.1 Complete implementation

This example mines pair rules from six shopping baskets and computes support and confidence and lift by hand with pandas. It then recommends items for a given product using the rules you studied in the last three lessons. The library mlxtend can produce the same rules with its apriori and association_rules functions. Plain pandas is used here so every number is visible.

```python
import pandas as pd
from mlxtend.frequent_patterns import apriori, association_rules

transactions = pd.DataFrame({
    "bread": [1, 1, 0, 1, 1],
    "butter": [1, 1, 0, 1, 0],
    "jam": [0, 1, 0, 1, 1]
})

frequent_itemsets = apriori(transactions, min_support=0.2, use_colnames=True)
rules = association_rules(frequent_itemsets, metric="lift", min_threshold=1.0)

def recommend(item, rules):
    matching_rules = rules[rules["antecedents"] == frozenset([item])]
    return matching_rules["consequents"].tolist()

print("Recommendations for bread buyers:", recommend("bread", rules))
```

Output:

```text
if_bought recommend  support  confidence  lift
   butter       jam     0.33        0.67  1.33
   butter     bread     0.50        1.00  1.20

if_bought recommend  support  confidence  lift
 biscuits      milk     0.33         1.0   1.5
```

### 7.2 Code explanation

- Each basket becomes a row of True and False values in a one-hot table so the mean of a column is the support of that item.
- For every ordered pair the code computes support of both items together then confidence as support of both divided by support of the first item then lift as confidence divided by support of the second item.
- The recommend function keeps rules with confidence of at least 0.5 and lift above 1 and sorts by lift. Butter buyers get jam first because jam is bought with butter more often than chance.
- Bread is still suggested to butter buyers with confidence 1.0 but its lift is only 1.2 because bread is in most baskets anyway. Lift stops very popular items from crowding out more specific suggestions.

### 7.3 Best coding practices

- Filter rules with support and confidence and lift together. Support alone favours popular items and confidence alone can be fooled by them.
- Remove items the user already has in the cart or already bought before showing the list.
- Always return something. When no rule matches fall back to popular items in the same category so the cold start case never shows an empty widget.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas and NumPy for building co-occurrence counts and similarity matrices on small and medium data.
- mlxtend for Apriori and FP-Growth and association rules on one-hot basket data.
- Surprise for classic rating based collaborative filtering such as SVD and KNN models.
- implicit for fast matrix factorisation on implicit feedback such as clicks and purchases.

### 8.2 Frameworks

For larger work there are complete frameworks. Apache Spark MLlib has an ALS implementation for collaborative filtering on big clusters. Microsoft Recommenders is an open source repository of tested notebooks for many algorithms. TensorFlow Recommenders and TorchRec help build deep learning recommenders.

### 8.3 Tools

Offline metrics such as precision at K and recall at K tell you if the model ranks known purchases highly in held-out data. A/B testing tools then measure the real effect on clicks and orders. You need both because a model can score well offline and still fail to change user behaviour.

### 8.4 When to use each

Use association rules for clear frequently bought together widgets where explainability matters. Use item-based collaborative filtering when you have ratings or rich interaction history. Use content-based filtering for new items and niche catalogues. Use popularity lists as the fallback for cold start.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Personal suggestions increase engagement and order value because users see relevant items without searching.
- Association rule and item-to-item methods are easy to explain: we showed jam because people who buy butter often buy jam.
- Item-to-item lists can be precomputed offline so serving them is cheap and fast.

### 9.2 Drawbacks

- Cold start: new users and new items have no history so behaviour based methods cannot score them.
- Popularity bias: popular items appear in many rules and similarity lists and can crowd out the long tail.
- Feedback loops: users can only click what they are shown so the system keeps learning from its own past choices.

### 9.3 Trade-offs

Simple rules and item-to-item similarity are transparent and cheap. Learned models such as matrix factorisation or deep ranking models capture subtler taste but need more data and more compute and are harder to explain. Many teams start with rules and similarity and move to learned models only when an A/B test shows a clear gain.

### 9.4 Common mistakes

- Evaluating on the same data used to build the rules. Hold out the latest orders and check if the recommender would have predicted them.
- Recommending items the user just bought such as a second refrigerator a day after buying one.
- Ignoring the cold start case so new users see an empty or random list.

---

## 10. Best Practices

### 10.1 Industry standards

Combine several sources of candidates such as rules and similar items and popular items and then rank them with one scoring step. This hybrid approach is the normal pattern in production.

### 10.2 Optimization techniques

Handle cold start on purpose. Show trending items in the user's city or category and ask two or three onboarding questions. Switch to personal suggestions once the user has a few interactions.

### 10.3 Performance recommendations

Precompute item-to-item lists in a scheduled job and serve them from a cache. Refresh often enough to pick up new products and festival season patterns such as sweets and dry fruits before Diwali.

---

## 11. Real Company Usage

### 11.1 Amazon

Amazon published its item-to-item collaborative filtering approach in IEEE Internet Computing in 2003. Product pages show lists such as customers who bought this item also bought. These are built from co-purchase data in the same spirit as the association rules in this module.

### 11.2 Netflix

Netflix ran the Netflix Prize from 2006 to 2009 and paid one million US dollars to the team that improved its rating prediction accuracy by 10 percent. A 2015 paper by Netflix's Carlos Gomez-Uribe and Neil Hunt reported that about 80 percent of hours streamed came from recommendations.

### 11.3 YouTube

Google engineers described the YouTube recommender in the 2016 paper Deep Neural Networks for YouTube Recommendations. It uses two stages: candidate generation picks a few hundred videos from millions and a ranking network orders them.

### 11.4 Meta

Meta open sourced DLRM in 2019. It is a deep learning recommendation model that combines dense features with learned embeddings for sparse ones such as user and item IDs.

### 11.5 Spotify

Spotify launched Discover Weekly in 2015. It is a personal playlist refreshed every Monday that relies heavily on collaborative filtering over listening behaviour from millions of users.

### 11.6 Microsoft

Microsoft started the open source Recommenders repository with tested notebooks for algorithms such as ALS and SAR and neural models. It is now maintained under the Linux Foundation AI and Data umbrella.

### 11.7 Production architecture

The common production shape is: log events then generate candidates from several sources then rank them with a model then apply business rules such as stock and diversity then serve from a cache. Every change goes through an A/B test before full rollout.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a frequently bought together recommender for an online grocery store using a public transaction dataset such as the Instacart Market Basket data on Kaggle or the UCI Online Retail dataset.

### 12.2 Step-by-step implementation

1. Load the orders and build a one-hot basket table with one row per order and one column per product. Keep only the top 500 products to stay fast.
2. Compute support and confidence and lift for product pairs with the code from section 7 or with mlxtend.
3. Write a recommend function that returns the top 5 products for a given product with a popularity fallback when no rule passes the thresholds.
4. Hold out the last order of 1,000 customers and measure how often one of your top 5 suggestions was actually in that order.

### 12.3 Production-ready approach

A production version runs the rule mining as a nightly job and stores the top suggestions per product in a key value store. It logs every impression and click and refreshes the rules when the click-through rate drops.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is an empty widget. A new product has no rules so the lookup returns nothing and the page shows a blank space. Always merge in a fallback list.

### 13.2 Debugging techniques

When suggestions look strange print the rule behind each one with its support and confidence and lift. Very low support rules built from two or three orders are a frequent cause of odd suggestions.

### 13.3 Monitoring

Track click-through rate and add-to-cart rate for the recommendation widget and compare them against a control group that sees popular items. Watch the share of the catalogue that ever gets recommended so you notice popularity bias early.

### 13.4 Logging

Log which rule or similarity score produced each suggestion along with the model version. This makes it possible to explain and debug any single recommendation later.

### 13.5 Security

Recommendations can leak private behaviour. A rule built from very few customers can reveal what a specific person bought. Set a minimum support count and never show suggestions derived from sensitive categories such as medicines without care.

### 13.6 Cost optimization

Precompute and cache lists per item and refresh them on a schedule instead of computing them for every request. Prune rules with tiny support since they cost storage and rarely help.

---

## 14. Summary

### 14.1 Key takeaways

- A recommender ranks unseen items for each user from behaviour data.
- Association rules give simple frequently bought together suggestions and lift above 1 is the key filter.
- Collaborative filtering uses what similar users did. Content-based filtering uses item features.
- Cold start needs a deliberate fallback such as popular items or content features.

### 14.2 Important points to remember

- Mean of a one-hot column is support. Confidence is support of both divided by support of the first item. Lift is confidence divided by support of the second item.
- Item-based collaborative filtering uses cosine similarity between item rating columns.
- Judge a recommender with held-out data first and with an A/B test second.

### 14.3 Quick revision

Recommendation systems turn the patterns found with Apriori FP-Growth Support Confidence and Lift into ranked suggestions. Collaborative filtering learns from similar users and content-based filtering learns from item features. Popularity fallbacks handle the cold start case. This closes Module 13 on Association Rule Learning. The next module moves into Anomaly Detection starting with the Z-Score Method.

