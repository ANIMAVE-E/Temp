# Recommendations

Difficulty: **Hard** · Plan: algorithmxlr8+ · By Himanshu Singour

> Build personalized recommendation engines using collaborative filtering and vector similarity.

Source: https://algorithmxlr8.io/system-design/interview-pattern/recommendations

## 1. What are Recommendation Systems?

**A recommendation system picks the small set of items most relevant to a specific user**, out of a catalog too large for anyone to browse: products, videos, songs, posts.

![A recommendation system takes a huge catalog and user signals like clicks and ratings, and narrows them down to a personalized Top-N list for each user](images/recommendations/1785236109098-365479301.png)

> **One line definition:** narrow millions of items down to a personalized top-N using collaborative filtering, content-based matching, or both, precomputed offline and served fast online.

#### 1.1 Where recommendations show up

- Product recommendations: Amazon customers who bought this also bought
- Content feeds: YouTube up next, Netflix because you watched
- Search ranking: which results to show first for a query
- Social: people you may know, accounts to follow
- Ads: which advertisement is most likely to be relevant and clicked

At its core, a recommendation system is a ranking problem: given a user and a large catalog of items, produce an ordered short list of items that user is most likely to engage with, computed cheaply enough to run on every page load.

---

## 2. Approach 1: Collaborative Filtering

**"People similar to you also liked this."** No knowledge of what the items actually are, only patterns in who liked what.

![Collaborative filtering uses the user-item rating matrix to find similar users or similar items, then recommends items the user has not seen yet](images/recommendations/1785236114602-637943177.png)

- **User-based:** find users with similar taste to you, recommend what they liked that you have not seen.
- **Item-based:** find items that tend to be liked by the same people (Amazon "customers who bought this also bought").
- **Strength:** works purely from behavior, no need to understand content at all.
- **Weakness:** needs a lot of interaction data first, and struggles with brand new items nobody has rated yet.

#### 2.1 The matrix factorization technique

The classic algorithm behind collaborative filtering at scale is **matrix factorization**: represent the giant, mostly-empty users-by-items ratings matrix as the product of two much smaller matrices, a user-factor matrix and an item-factor matrix. Multiplying a user row by an item column predicts that user rating for that item, even if they never actually rated it. This is the technique that famously won the Netflix Prize competition.

```python
# conceptual matrix factorization
# ratings ≈ user_factors @ item_factors.T
user_factors = np.random.rand(n_users, k)   # k = latent dimensions, e.g. 50
item_factors = np.random.rand(n_items, k)

# training minimizes error only on KNOWN ratings, then the product
# fills in a prediction for every unknown (user, item) pair
```

#### 2.2 The sparsity problem

Real ratings matrices are extremely sparse, a typical user may have rated or interacted with a tiny fraction of a percent of the total catalog. This sparsity is exactly what matrix factorization is designed to handle gracefully, since it learns dense low-dimensional representations that generalize across the sparse observed data, rather than requiring every cell to be filled in.

- **User-based:** find users with similar taste to you, recommend what they liked that you have not seen.
- **Item-based:** find items similar to ones you already liked, based on how other users rated them together.
- **Matrix factorization:** learn compact hidden taste vectors for users and items directly from the ratings matrix.

---

## 3. Approach 2: Content-Based Filtering

**"You liked sci-fi action movies, here is another sci-fi action movie."** Uses the actual attributes of items, not other users behavior.

![Content-based filtering builds a user profile from the features of items they engaged with, then recommends items whose features are closest to that profile](images/recommendations/1785236116490-931355603.png)

- Represent each item as a set of features: genre, actors, tags, price range, category.
- Build a user profile as a weighted average of the features of items they engaged with.
- Recommend items whose features are closest to the user profile.
- **Strength:** works from day one for a new item, since it needs no other users at all.
- **Weakness:** tends to recommend more of the same, weaker at surprising, delightful discovery.

#### 3.1 Embeddings: the modern version of features

Modern recommendation systems have largely replaced hand-crafted features (genre, tags, price range) with **learned embeddings**: a neural network converts each item (and each user) into a vector of numbers, trained so that similar items naturally end up with similar vectors. Finding recommendations becomes a nearest-neighbor search in this vector space, the same core idea as content-based filtering, but with the features learned automatically from data rather than manually defined.

A useful mental model: content-based filtering answers more of this, collaborative filtering answers people like you liked this. The best systems blend both because they capture genuinely different signals, one from the item itself, one from the crowd behavior around it.

Content-based filtering only needs data about the items themselves (genre, tags, description) and one user history, so it works from day one for a brand-new catalog, but it tends to over-recommend more of the same thing rather than surfacing genuinely novel discoveries.

---

## 4. The Cold Start Problem

Both approaches share one Achilles heel: **a brand new user or a brand new item has no history** to work from.

![Cold start splits into a new-user path, shown trending items or an onboarding quiz, and a new-item path, boosted into feeds temporarily to gather exploration signal, both eventually handed to the normal model](images/recommendations/1785236118152-835145068.png)

- **New user:** show trending or popular items until enough behavior accumulates, or ask a quick onboarding question ("pick 3 topics you like").
- **New item:** boost it into a percentage of feeds temporarily to gather initial signal (exploration), then let the models take over once data exists.

#### 4.1 Cold start for items, in more detail

A new item cold start is often solved with a temporary exploration boost: the system deliberately over-represents brand new items in a small percentage of recommendation slots for their first few days, specifically to gather enough click and rating data to let the normal models take over. Without this deliberate boost, a new item with zero engagement history would never surface highly enough to get its first engagements, a chicken-and-egg problem the boost exists to break.

> **Two different cold starts**
> 
> A new user has no history to base recommendations on. A new item has no interaction data yet to know who would like it. Each needs a different fallback: popularity-based defaults for new users, content-based similarity for new items.

A short onboarding flow (asking a new user to pick a few favorite genres or items) is a cheap, deliberate way to shortcut the cold-start problem, trading a small upfront friction for meaningfully better first-session recommendations.

---

## 5. The Real Architecture: Offline Heavy, Online Fast

The math behind good recommendations (matrix factorization, deep learning models) is **too slow to run per request.** Real systems split the work into two very different phases.

![An offline batch trainer precomputes candidate lists nightly, while the online service fetches those candidates at request time and applies a lightweight re-rank before responding in milliseconds](images/recommendations/1785236121617-23508339.png)

- **Offline (batch, nightly or hourly):** a big data job processes billions of past interactions, trains the model, and precomputes candidate lists per user.
- **Online (request time, milliseconds):** fetch the precomputed candidates for this user, apply a lightweight re-rank using very recent signals (what did they click 30 seconds ago), and return the list instantly.

#### 5.1 Retraining frequency

How often the offline model retrains is itself a design decision. Daily retraining is common and sufficient for most catalogs, since user taste does not shift dramatically hour to hour. News and rapidly trending content are the exception, some systems retrain trending-related models every few minutes, layered as a separate fast-moving signal on top of the slower-changing daily personalization model.

The split exists because a high-quality model (deep matrix factorization, a neural ranking model) is too slow to run from scratch on every single request. Doing the expensive computation offline in batch, then serving a cheap lookup online, is what makes real-time recommendations possible at all.

---

## 6. The Recommendation Pipeline

Production systems rarely output final recommendations in one step. **They funnel millions of items down through stages**, each cheaper than the last.

![A recommendation request flows from candidate generation, which narrows millions of items to a few hundred, through a ranking model that scores them, to business rules that filter and finalize the list](images/recommendations/1785236124143-543560189.png)

1. **Candidate generation:** cheaply narrow millions of items down to a few hundred plausible ones (using collaborative filtering, content matching, or simple rules).
2. **Ranking:** a more expensive, accurate model scores and sorts just those few hundred candidates.
3. **Business rules and filtering:** remove items the user already owns, enforce diversity (not 10 versions of the same product), inject sponsored placements.
4. **Final list:** the top 10 to 20 items actually shown.

> **Why not rank everything?**
> 
> Running the expensive, accurate ranking model against millions of items per request would be far too slow. Candidate generation is a cheap filter specifically so the expensive model only ever looks at a few hundred plausible options.

#### 6.1 Diversity in the final ranking

A purely accuracy-optimized ranker can produce a technically "correct" but frustrating result: ten nearly identical horror movies, because the model correctly detected you like horror. **The business rules stage explicitly re-ranks for diversity**, ensuring the final list mixes genres or categories even when raw relevance scores would cluster everything together.

#### 6.2 Real-time re-ranking

The lightweight online re-rank mentioned earlier goes further than just recency: many systems adjust recommendations **within the same session** based on what you just clicked seconds ago. Click on a running shoe, and the remaining recommendations shift toward athletic wear immediately, without waiting for the next nightly batch retrain.

#### 6.3 Multiple candidate sources

Production candidate generation rarely relies on just one method. A typical system pulls candidates from **several sources simultaneously**: collaborative filtering neighbors, content-based similar items, currently trending items, and sometimes simple business rules (promote sponsored items). All these candidate lists are unioned together before the more expensive ranking stage scores and sorts them.

#### 6.4 The latency budget

Because recommendations must return within a strict time budget (often under 100 to 200 milliseconds for a good user experience), each pipeline stage is engineered against its own slice of that budget. If ranking is taking too long, the fix is usually not to make the model faster in isolation, but to reduce the candidate count going into it, directly trading off breadth of consideration for speed.

#### 6.1 Candidate generation, then ranking

Real systems split the pipeline into two stages: a cheap, high-recall candidate generation step narrows millions of items down to a few hundred plausible ones, then a more expensive, precise ranking model orders just those few hundred for the final list shown to the user.

---

## 7. Feedback Loops: Getting Smarter Over Time

![User clicks and impressions are logged as training signal, feeding the next offline training run and updating the model, a loop that narrows into a bias bubble without reserved exploration slots](images/recommendations/1785236126139-980632956.png)

- Every impression, click, and ignore is logged as a training signal.
- The next offline training run learns from this new behavior, improving future recommendations.
- **Watch for feedback loop bias:** if you only show items the model already favors, you never learn whether unrated items would have been liked, so most systems reserve some slots for exploration.

#### 7.1 A/B testing recommendation changes

A new recommendation model is never simply switched on for everyone. **It is A/B tested**: a percentage of users see the new algorithm while the rest continue seeing the old one, and engagement metrics (click-through rate, time spent, conversion) are compared statistically before a full rollout decision is made. This connects directly to the gradual rollout technique from the Handling Traffic Spikes pattern, applied here specifically to validate recommendation quality rather than just system stability.

#### 7.2 The exploration vs exploitation tradeoff

This tension has a formal name in machine learning: the **exploration-exploitation tradeoff**. Exploiting means showing the items the model is most confident you will like, which maximizes short-term engagement. Exploring means occasionally showing uncertain or brand-new items specifically to gather feedback, which improves the model for everyone over time but risks a slightly worse experience for this one user, right now.

- A common practical split: 90% of recommendation slots exploit the current model best guesses.
- The remaining ~10% explore: new items, items with little data, or items the model is uncertain about.
- This ratio is itself tunable and is often adjusted per user (new users get more exploration since there is more to learn) and per item lifecycle stage.

Left unchecked, a feedback loop can narrow a user into an ever-shrinking bubble: recommending only what past clicks suggest, which generates more clicks confirming the same narrow taste, and so on. Deliberately injecting some exploration (occasionally showing something outside the established pattern) counteracts this.

---

## 8. Choosing Your Approach

![Choosing an approach depends on the data available: rich interaction history favors collaborative filtering, rich item attributes favor content-based filtering, and most production systems use a hybrid of both](images/recommendations/1785236128069-546569941.png)

- **Rich user interaction data, established catalog:** collaborative filtering as the backbone.
- **Item attributes are rich and structured** (news articles, products with detailed specs): content-based filtering helps, especially for cold start.
- **Most production systems (Netflix, Amazon, YouTube):** hybrid, combining both plus popularity fallbacks and business rules.

#### 8.1 Combining scores in a hybrid system

```python
# simplified hybrid scoring
final_score = (
    0.7 * collaborative_filtering_score(user, item) +
    0.3 * content_based_score(user, item)
)
# weights are themselves tuned via A/B testing over time
```

The weighting between approaches (0.7 and 0.3 above) is not arbitrary, it is a tuned hyperparameter, adjusted based on which signal proves more predictive for a given product, and often A/B tested directly against alternate weightings.

Most production systems do not pick one approach exclusively. A hybrid combining collaborative filtering signal, content-based similarity, and simple popularity as a fallback tends to outperform any single technique used alone, especially across the full spectrum of new and established users.

---

## 9. How to Answer This in an Interview

1. Name the two core approaches: collaborative filtering (behavior based) and content-based (attribute based).
2. Address cold start explicitly: popularity fallback for new users, exploration boost for new items.
3. Describe the offline/online split: heavy model training in batch, fast precomputed serving at request time.
4. Walk the pipeline: candidate generation narrows the field, ranking scores it, business rules finalize it.
5. Mention the feedback loop and the need for some exploration to avoid bias.

#### Common follow-up: "How would you recommend to a user with zero history, on their very first session?"

1. Fall back to globally popular or trending items, since there is no personalization signal yet.
2. If available, use any signup information (selected interests, referral source) as weak content-based signal.
3. Treat early interactions in this very first session as strong signal for immediate re-ranking, since there is no history to draw on otherwise, the first few clicks matter disproportionately.

Recommendation systems are ultimately about making the best use of limited attention: a user will only look at a handful of items, so every design decision, from candidate generation to diversity rules, exists to make those few slots count as much as possible.

- Precompute what you can offline, since heavy models cannot run within a request budget
- Always reserve some exploration slots or the system stagnates on stale confidence
- A/B test any model change before full rollout, intuition about model quality is often wrong

Structuring the answer around the two-stage pipeline (candidate generation, then ranking) rather than just naming algorithms tends to land well, it shows you understand the latency constraint driving the architecture, not just the modeling technique.

## 10. Key Takeaways

- Recommendations narrow millions of items to a personalized few, fast.
- Collaborative filtering: similar users, similar tastes. Needs behavior data.
- Content-based filtering: similar item attributes. Works from item features alone.
- Cold start (new users, new items) is handled with popularity fallbacks and exploration.
- Heavy model computation happens offline in batch; serving is fast because results are precomputed.
- A pipeline of candidate generation, ranking, and business rules produces the final list.
- Feedback loops improve models over time, but need deliberate exploration to avoid bias.

- Collaborative filtering needs behavior data but works without understanding content
- Content-based filtering needs no other users, solving cold start for new items
- Modern systems use learned embeddings rather than hand-crafted features for both approaches
- Exploration slots are essential, without them the system never learns about new or uncertain items
- Latency budgets force a funnel: cheap candidate generation, then expensive ranking on a small set only

This pattern connects to Deduplicating Data and Handling Hot Keys in practice: a viral item can suddenly dominate collaborative filtering signal for everyone, and the same item can become a hot key in whatever store serves its precomputed recommendation scores.
