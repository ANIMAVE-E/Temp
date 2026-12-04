# Text Features

*AI Engineer › Machine Learning Fundamentals › Feature Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/text-features

The previous lesson turned dates into features. This lesson does the same for free text such as reviews and support tickets and product titles. Text is unstructured so it needs more work before a model can use it.

![Raw text turned into word count text length and keyword presence features](../images/text-features/1785841530792-19558388.png)

*This is exactly what text features are: numeric signals extracted out of raw unstructured text.*

---

## 1. Introduction

### 1.1 What is it?

Text features are numeric columns built from a text field. They range from simple statistics such as word count and number of exclamation marks to keyword flags to full word frequency vectors such as bag of words and TF-IDF. Later in the course you will also meet embeddings which are dense vectors produced by neural networks.

### 1.2 Why does it exist?

Classic ML algorithms such as logistic regression and random forests only accept numbers. A sentence like late delivery and cold food is a string. Text features translate the string into numbers while keeping as much of its meaning as possible.

### 1.3 Why should you learn it?

Many business datasets carry a text column next to the numeric ones. Customer complaints and product descriptions and chat logs and job titles are common examples. Turning that text into good features often lifts a model far more than tuning its hyperparameters.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A food delivery app gets thousands of reviews a day. A short review written in capital letters with three exclamation marks is very likely angry. Words like cold and late and refund point to a delivery problem. Even before any advanced NLP these simple signals help sort reviews into happy and unhappy.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A support team wants to auto route urgent tickets. They already have numeric data such as order value and customer tenure. Adding text features from the ticket body such as a flag for the word refund and TF-IDF weights for words like broken and charged twice lets the model spot urgency that the numbers alone miss.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without text features the most descriptive column in a dataset is thrown away. With careless text features the model can match the wrong words or learn vocabulary from the test set. This lesson shows how to build them correctly.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Token | A unit of text after splitting such as a word |
| Vocabulary | The set of tokens a vectorizer learned from the training text |
| Bag of words | A vector that counts how often each vocabulary word appears in a document. Word order is ignored |
| TF-IDF | Term frequency times inverse document frequency. Words common in one document but rare across documents get higher weight |
| N-gram | A sequence of n tokens. Bigrams such as not good capture short phrases |
| Stop words | Very common words such as the and is that are often removed |
| Sparse matrix | A matrix that stores only non zero values which saves memory for word vectors |

### 3.2 Fundamental principles

Text features come in three levels. Statistics about the text such as length and punctuation capture style. Keyword flags capture domain knowledge you already have. Word frequency vectors let the model discover useful words on its own. In most projects you combine levels and add them to the existing numeric features.

![Simple counts keyword presence and word frequency vectors as common types of text features](../images/text-features/1785741473229-770399637.png)

*These three approaches range from very simple to more advanced covering most common text feature engineering needs.*

### 3.3 Important components

- Text statistics such as character count and word count and exclamation count and share of capital letters.
- Keyword flags built with regular expressions using word boundaries.
- Bag of words or TF-IDF vectors from scikit-learn vectorizers.
- Dense embeddings from pretrained models which come later in the NLP and deep learning parts of the course.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Fill missing text with an empty string so every row has a value.
> - Normalise the text such as lowercasing and removing extra spaces.
> - Compute text statistics with pandas string methods.
> - Add keyword flags with word boundary regex for terms the business cares about.
> - Fit a CountVectorizer or TfidfVectorizer on the training text only.
> - Transform validation and test text with the fitted vectorizer.
> - Combine the text features with the other numeric features for the model.

### 4.2 Internal processing

![Raw review text cleaned and split into words counted or vectorized and turned into numeric features a model can use](../images/text-features/1785741474829-163376789.png)

*This is the general pipeline behind almost every text feature engineering approach.*

### 4.3 Data flow

Raw text is cleaned and split into tokens. The vectorizer builds a vocabulary from the training documents. Each document then becomes a row in a sparse matrix where each column is one vocabulary word and each value is a count or a TF-IDF weight. Words that never appeared in training are simply ignored at prediction time.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Text features work on a single text value at a time. The next lesson on aggregation features is different because it summarises groups of rows such as all orders by the same customer.

![This lesson covering features from individual text values with the next lesson covering features built by summarizing groups of rows](../images/text-features/1785741476339-585110840.png)

*Text features work on a single value at a time. The final lesson of this module shifts to summarizing across many rows together.*

### 5.2 Component interaction

- Text features are a specific case of the feature extraction techniques covered earlier in this module.
- Fitting the vectorizer only on training data follows the same data leakage rule from Module 2.
- Text statistics such as char_count are on very different scales so they often need the scaling from Module 5. TF-IDF rows are already normalised to length 1 by default.
- Deeper language understanding with embeddings and transformers comes in the later NLP and LLM parts of the course.

### 5.3 Scalability considerations

A bag of words for a large corpus can have hundreds of thousands of columns. Sparse matrices keep this manageable because each document uses only a few words. Use max_features or min_df to drop rare words. For streaming data or huge vocabularies HashingVectorizer avoids storing a vocabulary at all.

### 5.4 Where it fits in production

In production the fitted vectorizer is saved with the model usually inside a scikit-learn Pipeline. New text goes through the same cleaning and the same vocabulary. Refitting the vectorizer on new text would change the column meanings and break the model.

---

## 6. Examples

### 6.1 Beginner example

Compute simple text statistics with pandas string methods. These already separate the calm reviews from the angry ones.

```python
import pandas as pd

reviews = pd.DataFrame({
    "review": [
        "This product is amazing and works great",
        "Terrible, broken on arrival, want a refund!!",
        "Good value for the price",
        "WORST DELIVERY EVER. Still waiting after 10 days",
    ]
})

text = reviews["review"]
reviews["char_count"] = text.str.len()
reviews["word_count"] = text.str.split().str.len()
reviews["exclamations"] = text.str.count("!")
reviews["upper_ratio"] = (text.str.count(r"[A-Z]") / text.str.len()).round(2)
reviews["has_digit"] = text.str.contains(r"\d").astype(int)
print(reviews.drop(columns="review").to_string(index=False))
```

```text
 char_count  word_count  exclamations  upper_ratio  has_digit
         39           7             0         0.03          0
         44           7             2         0.02          0
         24           5             0         0.04          0
         48           8             0         0.38          1
```

### 6.2 Intermediate example

Keyword flags need care. A plain substring search for art also matches restart. A regular expression with \b word boundaries matches only the whole word. A pattern like refund\w* catches refund and refunded and refunds.

```python
import pandas as pd

tickets = pd.Series([
    "Please refund my order",
    "Refunded already, thanks",
    "I want to restart the app",
    "Art supplies arrived broken",
])

print("Plain substring 'art':", tickets.str.contains("art", case=False).astype(int).tolist())
print("Whole word 'art':     ", tickets.str.contains(r"\bart\b", case=False).astype(int).tolist())
print("Refund word family:   ", tickets.str.contains(r"\brefund\w*", case=False).astype(int).tolist())
```

```text
Plain substring 'art': [0, 0, 1, 1]
Whole word 'art':      [0, 0, 0, 1]
Refund word family:    [1, 1, 0, 0]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Spam filtering is the classic text feature application. Paul Graham's 2002 essay A Plan for Spam popularised Bayesian filtering where the frequency of each word in spam and normal mail is learned from data. Open source filters such as SpamAssassin combine such learned word statistics with hand written rules similar to the keyword flags in this lesson.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that builds TF-IDF features from restaurant reviews. The vectorizer is fitted on the training text and then applied to new text.

```python
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer

train_text = [
    "delivery was late and food was cold",
    "great food and quick delivery",
    "late delivery again very bad service",
    "quick service and great taste",
]
test_text = ["food was cold and delivery late", "amazing biryani"]

vectorizer = TfidfVectorizer(lowercase=True, stop_words="english", ngram_range=(1, 2), min_df=2)
X_train = vectorizer.fit_transform(train_text)
X_test = vectorizer.transform(test_text)

print("Vocabulary:", vectorizer.get_feature_names_out().tolist())
print("Train shape:", X_train.shape, "| Test shape:", X_test.shape)
print("Stored as:", type(X_train).__name__)
print()
train_df = pd.DataFrame(X_train.toarray(), columns=vectorizer.get_feature_names_out()).round(2)
print(train_df.to_string())
print()
print("Test row 2 non zero values:", X_test[1].nnz)
```

```text
Vocabulary: ['delivery', 'food', 'great', 'late', 'quick', 'service']
Train shape: (4, 6) | Test shape: (2, 6)
Stored as: csr_matrix

   delivery  food  great  late  quick  service
0      0.50  0.61   0.00  0.61   0.00     0.00
1      0.42  0.52   0.52  0.00   0.52     0.00
2      0.50  0.00   0.00  0.61   0.00     0.61
3      0.00  0.00   0.58  0.00   0.58     0.58

Test row 2 non zero values: 0
```

### 7.2 Code explanation

- TfidfVectorizer lowercases and splits the text then removes English stop words such as was and and.
- ngram_range set to (1, 2) asks for single words and two word phrases. min_df set to 2 keeps only terms that appear in at least two training documents. No two word phrase appeared twice here so only single words survived.
- fit_transform learns the vocabulary from the training text and returns the weights. transform reuses that vocabulary for the test text so both matrices have the same 6 columns.
- The result is a sparse csr_matrix. toarray is used here only to print a tiny example. Never call it on a large dataset.
- In row 0 the words food and late get 0.61 while delivery gets 0.50. Delivery appears in three of the four reviews so its inverse document frequency is lower.
- The second test review amazing biryani has no words from the vocabulary so its row is all zeros. Watch for many such rows in production since they mean the vocabulary is out of date.

### 7.3 Best coding practices

- Fit vectorizers on training data only and keep them inside a Pipeline.
- Use word boundaries in keyword regex to avoid partial matches.
- Fill missing text with an empty string and add a flag if missing text itself carries meaning.
- Keep data sparse and limit vocabulary with min_df or max_features.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- pandas string methods for length and counts and regex keyword flags.
- scikit-learn CountVectorizer and TfidfVectorizer and HashingVectorizer.
- NLTK and spaCy for tokenisation and lemmatisation and part of speech tags.
- sentence-transformers for dense embeddings once you reach the NLP lessons.

### 8.2 Frameworks

scikit-learn ColumnTransformer lets you apply a TfidfVectorizer to the text column and scaling to the numeric columns in one pipeline. This keeps training and prediction identical and avoids leakage.

### 8.3 Tools

Indian user text is often Hinglish such as delivery bahut late thi. Standard English stop word lists and lemmatisers handle it poorly. Character n-grams with analyzer set to char_wb in TfidfVectorizer are more robust to mixed language and spelling variations.

### 8.4 When to use each

| Situation | Good choice |
|---|---|
| Quick baseline | Text statistics plus a few keyword flags |
| Topic or sentiment with enough data | TF-IDF with unigrams and bigrams |
| Huge or streaming vocabulary | HashingVectorizer |
| Spelling noise or mixed language | Character n-grams |
| Meaning and context matter | Embeddings covered later in the course |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Unlocks valuable information hidden inside raw text data.
- Even simple text features can carry meaningful predictive signal.

### 9.2 Drawbacks

- Word frequency vectors can produce a very large number of columns.
- Simple text features can miss more subtle meaning captured only by deeper language understanding.

### 9.3 Trade-offs

Simple statistics and keyword flags are fast and easy to explain. TF-IDF captures far more but adds thousands of columns that are harder to interpret. Embeddings capture meaning best but need a pretrained model and more compute. Start simple and move up only when validation results justify it.

### 9.4 Common mistakes

- Fitting the vectorizer on all data including the test set which leaks test vocabulary into training.
- Keyword search without word boundaries so art matches start and restart.
- Converting a large sparse matrix to a dense array and running out of memory.
- Removing stop words like not in sentiment tasks which turns not good into good.

---

## 10. Best Practices

### 10.1 Industry standards

Wrap text processing in a scikit-learn Pipeline with the model so the same steps run at training and prediction time. Save the whole pipeline rather than the model alone.

### 10.2 Optimization techniques

Tune min_df and max_features and ngram_range with cross validation instead of guessing. These often matter more than the choice of classifier.

### 10.3 Performance recommendations

Keep matrices sparse and use linear models such as logistic regression which work very well with sparse TF-IDF features and train quickly.

---

## 11. Real Company Usage

### 11.1 Spam filtering

Bayesian spam filters popularised by Paul Graham's 2002 essay learn how often each word appears in spam and normal mail. This is bag of words feature engineering applied at the scale of email.

### 11.2 SpamAssassin

Apache SpamAssassin is an open source filter that scores mail using many hand written text rules plus a Bayesian word classifier. Its rules are essentially keyword and pattern features.

### 11.3 scikit-learn

The scikit-learn documentation includes a worked example that classifies the 20 Newsgroups text dataset using TF-IDF features and linear models. It is a standard baseline that many tutorials still start from.

### 11.4 Kaggle text competitions

In Kaggle competitions such as Jigsaw Toxic Comment Classification TF-IDF with word and character n-grams plus logistic regression was a common strong baseline before transformer models took over.

### 11.5 Product search

Classic search engines such as Apache Lucene and Elasticsearch rank documents with term weighting schemes from the TF-IDF family such as BM25. The same word weighting idea powers many site search features in e-commerce.

### 11.6 Embeddings

Modern systems increasingly use sentence embeddings from models such as those in the sentence-transformers library. They are the next step after TF-IDF and appear in the NLP and RAG parts of this course.

### 11.7 Production architecture

A typical production text pipeline cleans text and computes statistics and applies a saved vectorizer and then feeds the combined features to the model. The vectorizer vocabulary is versioned along with the model.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a ticket urgency classifier from a public dataset of reviews or support messages using text statistics keyword flags and TF-IDF.

### 12.2 Step-by-step implementation

1. Load a dataset with a text column and a label such as an Amazon or Yelp reviews dataset.
2. Split into train and test before any text processing.
3. Add char_count and word_count and exclamation count features.
4. Add two or three keyword flags with word boundary regex.
5. Fit a TfidfVectorizer on the training text and transform the test text.
6. Train logistic regression and compare accuracy with and without TF-IDF.

### 12.3 Production-ready approach

A production-ready approach builds a ColumnTransformer with TfidfVectorizer for text and a scaler for numeric statistics followed by the model. The whole pipeline is saved with joblib and loaded by the prediction service.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is calling fit_transform on the test data. This builds a new vocabulary with different columns so the model receives nonsense or a shape error. Use transform on anything that is not training data.

### 13.2 Debugging techniques

If text features behave unexpectedly print get_feature_names_out to see the vocabulary. Check that missing text was filled and that the same lowercasing runs in training and production. Count how many new documents produce all zero rows.

### 13.3 Monitoring

Monitor the share of words in incoming text that are not in the vocabulary. A rising share means users are writing about new products or using new slang and the vectorizer needs refitting with the model.

### 13.4 Logging

Log a sample of raw text with its feature values when predictions look odd. Mask personal details before logging.

### 13.5 Security

Free text often contains phone numbers and email addresses and sometimes Aadhaar or card numbers. Mask or remove them before storing features and never let them become vocabulary words in a saved vectorizer.

### 13.6 Cost optimization

Limit vocabulary size and keep matrices sparse. HashingVectorizer uses fixed memory no matter how many distinct words arrive.

---

## 14. Summary

### 14.1 Key takeaways

- Text features turn raw text into numbers through statistics and keyword flags and word frequency vectors.
- TF-IDF weights words that are frequent in a document but rare across documents.
- Vectorizers must be fitted on training text only.

### 14.2 Important points to remember

- Clean text the same way in training and production.
- Use word boundaries for keyword flags.
- Keep word vectors sparse and limit the vocabulary.

### 14.3 Quick revision

Text features range from simple counts to keyword flags to TF-IDF vectors. Fit vectorizers on training text and reuse them everywhere else. The next lesson covers aggregation features which close this module by summarising groups of rows.

