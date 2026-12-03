# Relevance Scoring (TF-IDF, BM25)

*Master High Level Design › Search Systems*

Source: https://algorithmxlr8.io/hld/relevance-scoring

A legal research portal in Prayagraj lets lawyers search a million court judgments. A lawyer preparing a case searches anticipatory bail dowry. The first version ranked results by how many times the query words appeared.

The top result was a 40,000 word judgment that used the word bail sixty times while discussing something else entirely. A short and perfectly relevant 2,000 word judgment about anticipatory bail in a dowry case sat on page four. Lawyers stopped trusting the search and went back to asking senior colleagues.

Counting words was not enough. The engine needed to understand which words mattered and how much each mention should count.

![A query for anticipatory bail dowry goes to the inverted index which finds judgments with these terms then each judgment is scored with BM25 and returned as a ranked list with the best match first](../images/relevance-scoring/overview.png)

*Search finds candidates and then ranks them by score*

This topic explains **relevance scoring**. You will learn the ideas behind TF-IDF and why BM25 replaced it as the default in modern search engines with full worked numbers. You will also learn field boosts and learning to rank and hybrid search with vectors and how to measure whether ranking is good.

---

## 1. What Is Relevance Scoring?

A search has two steps. First the engine finds every document that matches the query. Then it gives each one a **score** and sorts by score. Relevance scoring is that second step. It decides which of thousands of matches appear on the first page.

Users rarely look past the first few results. So scoring decides whether search feels smart or useless even when the right document was found.

> 💡 **Think of a Senior Lawyer's Advice**
> 
> A junior asks a senior lawyer for judgments on anticipatory bail in dowry cases. The senior does not pick the thickest files. A judgment that mentions dowry carefully matters more than one that says bail a hundred times in passing.
> 
> The senior also knows that the word dowry narrows things down far more than the common word bail. And a short focused judgment on exactly this point beats a huge one that touches it once.
> 
> **Relevance scoring turns that judgement into maths. Rare words count more and each extra mention counts less and focused documents win.**

---

## 2. Three Signals

Almost every text scoring formula combines three ideas.

| Signal | Idea | Example |
|---|---|---|
| Term frequency | A document that mentions a term more is more likely about it | dowry appearing 5 times beats once |
| Inverse document frequency | Rare terms tell you more than common ones | dowry is rarer than bail so it carries more weight |
| Document length | A mention in a short document means more than one in a huge document | A 2,000 word judgment beats a 40,000 word one with the same mentions |

---

## 3. TF-IDF

TF-IDF was the classic formula for decades. For each query term it multiplies term frequency by inverse document frequency and adds up the results.

- **TF** is how many times the term appears in the document.
- **IDF** is the logarithm of the total number of documents divided by the number that contain the term.
- **Score** is the sum of TF × IDF over all query terms.

Take the Prayagraj portal with 1 million judgments. Bail appears in 200,000 of them so its IDF is log of 5 which is about 0.70. Anticipatory appears in 50,000 so its IDF is log of 20 which is about 1.30. Dowry appears in 10,000 so its IDF is log of 100 which is 2.

| Judgment | anticipatory | bail | dowry | TF-IDF Score |
|---|---|---|---|---|
| A with 2,000 words | 2 mentions | 3 mentions | 2 mentions | 2 × 1.30 + 3 × 0.70 + 2 × 2 = 8.7 |
| B with 40,000 words | 1 mention | 60 mentions | 1 mention | 1 × 1.30 + 60 × 0.70 + 1 × 2 = 45.3 |

Plain TF-IDF ranks B far above A. The sixty mentions of the common word bail swamp everything. The length of B is ignored completely. This is exactly the bad result the lawyers saw.

### 3.1 What Went Wrong

- **TF grows without limit:** the sixtieth mention counts as much as the first.
- **No length adjustment:** long documents mention everything more often simply because they contain more words.
- **Easy to game:** stuffing a page with a keyword pushes it up.

Variants of TF-IDF use the logarithm of TF and normalise by document length. BM25 builds those fixes into one well tested formula.

---

## 4. BM25

BM25 comes from the probabilistic relevance work of Stephen Robertson and colleagues and became famous through the Okapi search system in the 1990s. It is the default scoring in Lucene and therefore in Elasticsearch and OpenSearch and Solr.

### 4.1 The Formula in Words

For each query term BM25 computes IDF × a term frequency part and adds them up. The term frequency part is tf × (k1 + 1) divided by tf + k1 × (1 − b + b × document length ÷ average length). Two settings control it.

| Setting | Default | What It Controls |
|---|---|---|
| k1 | 1.2 | How fast extra mentions stop adding score |
| b | 0.75 | How strongly long documents are penalised |

Lucene's BM25 uses an IDF of ln of 1 + (N − df + 0.5) ÷ (df + 0.5) where N is the number of documents and df is how many contain the term. It behaves like the classic IDF but never goes negative.

### 4.2 Saturation

The term frequency part can never exceed k1 + 1. With k1 at 1.2 the ceiling is 2.2. The first mention gives a lot and each later mention adds less and less.

![For a document of average length the BM25 term frequency part grows from 1.00 at one mention to 1.38 at two and 1.77 at five and 1.96 at ten and 2.08 at twenty and 2.16 at sixty approaching a ceiling of 2.2](../images/relevance-scoring/saturation.png)

*Each extra mention adds less to the BM25 score*

Sixty mentions score only about twice as much as one. Keyword stuffing stops paying off.

### 4.3 Length Normalisation

The part 1 − b + b × length ÷ average length is the length factor. For a document of average length it equals 1. For a document eight times the average length with b at 0.75 it becomes 1 − 0.75 + 0.75 × 8 which is 6.25. That big factor makes each mention in the long document count much less.

---

## 5. The Same Example With BM25

Use the same judgments with an average length of 5,000 words. The IDF values from Lucene's formula are about 3.00 for anticipatory and 1.61 for bail and 4.61 for dowry.

> 💡 **Dry Run**
> 
> - **Length factor for A:** 0.25 + 0.75 × 2,000 ÷ 5,000 = 0.55. Multiplied by k1 that is 0.66.
> - **A anticipatory:** 2 × 2.2 ÷ (2 + 0.66) = 1.65 and × 3.00 gives about 4.96.
> - **A bail:** 3 × 2.2 ÷ (3 + 0.66) = 1.80 and × 1.61 gives about 2.90.
> - **A dowry:** 1.65 × 4.61 gives about 7.62. A totals about 15.5.
> - **Length factor for B:** 0.25 + 0.75 × 40,000 ÷ 5,000 = 6.25. Multiplied by k1 that is 7.5.
> - **B anticipatory:** 1 × 2.2 ÷ (1 + 7.5) = 0.26 and × 3.00 gives about 0.78.
> - **B bail:** 60 × 2.2 ÷ (60 + 7.5) = 1.96 and × 1.61 gives about 3.15.
> - **B dowry:** 0.26 × 4.61 gives about 1.19. B totals about 5.1.

| Judgment | TF-IDF Score | BM25 Score | Rank Under BM25 |
|---|---|---|---|
| A short and focused | 8.7 | About 15.5 | 1 |
| B long with bail repeated | 45.3 | About 5.1 | 2 |

BM25 flips the order. Saturation stops sixty mentions of bail from dominating and length normalisation shrinks the credit for every mention in the very long judgment. Rare dowry carries the most weight as it should.

---

## 6. Explaining and Comparing Scores

When a result ranks strangely engineers need to see why. Elasticsearch has an explain option that breaks a score into its parts. It shows the IDF and the frequency part and the length factor for every matching term. Most ranking bugs become obvious within minutes of reading an explanation.

Scores are only meaningful within one query. A score of 15 for one query and 5 for another says nothing about which result is better overall. Never compare raw scores across different queries or use a fixed score as a quality cutoff.

### 6.1 IDF Changes Over Time

IDF depends on the whole collection. As new judgments arrive the number of documents containing each term changes and scores shift slightly. In Lucene deleted documents still count toward these statistics until their segments are merged. A big batch of deletions can therefore change rankings until merging catches up.

---

## 7. Tuning k1 and b

The defaults work well for most text. Some collections benefit from changes.

| Change | Effect | When It Helps |
|---|---|---|
| Raise k1 to around 2 | Repeated mentions keep adding score longer | Long technical documents where repetition signals focus |
| Lower k1 toward 0.5 | Presence matters more than count | Short fields such as titles |
| Lower b toward 0.3 | Weaker length penalty | Collections where long documents are genuinely richer |
| Set b to 0 | No length normalisation | Fields of nearly equal length such as product names |

Change these only with a test set of real queries and expected results. Small changes can shift rankings in ways that are hard to predict by intuition.

BM25 is not the only model. Lucene also offers divergence from randomness models and language models with Dirichlet smoothing among others. An extension called BM25F scores several fields together with a weight per field instead of scoring each field separately and adding. In practice BM25 with sensible field boosts is the right starting point for almost every system.

---

## 8. Beyond Text Matching

Text scores are only part of relevance. Real systems blend in other signals.

- **Field boosts:** a match in the case title counts three times more than a match in the body.
- **Phrase and proximity:** anticipatory bail as a phrase scores higher than the two words far apart.
- **Recency:** newer judgments or newer products get a gentle boost.
- **Authority and popularity:** judgments cited often by later courts or products that sell well rank higher.
- **Personalisation:** a lawyer who practises in Allahabad sees that court's judgments slightly higher.

Search engines combine these with function scores that multiply or add to the BM25 score. The weights need careful testing because a strong popularity boost can bury precise but less known results.

---

## 9. Learning to Rank

Hand tuned weights get hard to manage as signals grow. Learning to rank trains a machine learning model to order results.

1. BM25 retrieves the top few hundred candidates quickly.
2. For each candidate the system computes features such as BM25 per field and phrase matches and citation count and age.
3. A trained model such as a gradient boosted tree scores the candidates.
4. Results are reordered by the model score.

The model learns from judgments by experts or from clicks. Elasticsearch and OpenSearch both have learning to rank plugins. BM25 still matters because it decides which documents the model ever sees.

| Feature Group | Examples |
|---|---|
| Text match | BM25 on title and body and headnotes and exact phrase matches |
| Document quality | Number of later citations and court level |
| Freshness | Age of the judgment |
| User context | The lawyer's practice area and past saves |

Click data needs care. Users click the first result more just because it is first. Training on raw clicks teaches the model to repeat its old ranking. Teams correct for this position bias or collect expert ratings for training.

---

## 10. Hybrid Search With Vectors

BM25 matches words. It cannot tell that bail before arrest means the same as anticipatory bail. Vector search uses embeddings that place texts with similar meaning close together.

![A query for bail before arrest runs a BM25 keyword search and a meaning based vector search each returning 100 results which are merged with reciprocal rank fusion into the final ranking](../images/relevance-scoring/hybrid.png)

*Hybrid search combines keyword and meaning based results*

- **Keyword search** is precise for names and sections and exact legal terms.
- **Vector search** finds documents that use different words for the same idea.
- **Reciprocal rank fusion** merges the two lists. Each document scores the sum of 1 ÷ (60 + its rank) across lists so documents ranked well by both rise to the top.

Hybrid search usually beats either method alone. Many modern search engines and vector databases support it directly.

---

## 11. Measuring Relevance

Ranking changes must be measured or they become guesswork.

| Metric | What It Measures |
|---|---|
| Precision at 10 | Share of the top 10 results that are relevant |
| Recall | Share of all relevant documents that were found |
| NDCG | Whether the most relevant results appear at the very top with graded relevance |
| Mean reciprocal rank | How high the first relevant result appears on average |
| Click and save rates | How real users respond to results |

Build a judgment list of real queries with documents rated by experts. Run it after every change to the analyzer or scoring or boosts. Combine it with online A B tests on live traffic.

---

## 12. Scoring in a Distributed Index

Search engines split an index into shards. By default each shard computes IDF from its own documents. With small shards or uneven data the same term can get different IDF values on different shards so scores are not perfectly comparable.

With large and evenly spread data the difference is negligible. For small indexes or exact comparisons Elasticsearch offers a search type called dfs query then fetch. It gathers term statistics from all shards first. It costs an extra round trip.

---

## 13. Common Mistakes

Ranking problems often come from small oversights.

- **Ranking by raw match counts:** long and repetitive documents win.
- **Strong popularity boosts:** precise but less popular documents disappear.
- **Tuning by intuition:** fixing one query quietly breaks ten others.
- **No judgment list:** nobody can tell whether a change helped.
- **Ignoring field structure:** a title match counts the same as a passing mention in a footnote.
- **Vectors only:** exact names and section numbers stop matching reliably.

---

## 14. Questions Interviewers Ask

Relevance comes up in any design with a search box. These answers cover the usual follow ups.

- **What is TF-IDF?** Term frequency times inverse document frequency summed over query terms so frequent mentions of rare terms score high.
- **Why did BM25 replace it?** BM25 saturates term frequency and normalises for document length so stuffing and long documents do not dominate.
- **What do k1 and b do?** k1 controls how fast repeated mentions stop adding score. b controls how strongly length is penalised.
- **How do you add business signals?** Field boosts and function scores or a learning to rank model on top of BM25 candidates.
- **What is hybrid search?** Combining keyword and vector results such as with reciprocal rank fusion.
- **How do you know ranking improved?** Judgment lists with metrics such as NDCG plus online A B tests.

> **Golden Rule**
> 
> Let rare words count more and let each extra mention count less and let focused documents win. Then measure every ranking change against real queries.

---

## 15. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Scoring | Decides the order of matching documents |
| TF | More mentions suggest relevance |
| IDF | Rare terms carry more weight |
| TF-IDF weakness | Unbounded TF and no length adjustment |
| BM25 | Saturating TF plus length normalisation |
| k1 | Default 1.2 and ceiling of k1 + 1 |
| b | Default 0.75 for length penalty |
| Boosts | Fields and phrases and recency and popularity |
| Learning to rank | Model reorders BM25 candidates |
| Hybrid | Keyword plus vectors merged with rank fusion |
| Measure | NDCG and precision and A B tests |
