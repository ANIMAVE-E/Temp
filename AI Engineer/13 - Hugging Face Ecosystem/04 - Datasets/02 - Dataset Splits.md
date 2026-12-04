# Dataset Splits

*AI Engineer › Hugging Face Ecosystem › Datasets* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/dataset-splits

The previous lesson covered load_dataset. This lesson covers dataset splits: the named parts such as train and validation and test that a loaded dataset is divided into. It also shows what to do when a dataset is missing a split you need.

![A full dataset downloaded through load_dataset covered earlier dataset splits organizing it into train validation and test portions resulting in each portion used for exactly the purpose it was intended for](../images/dataset-splits/1785938941252-648994690.png)

*This is exactly what dataset splits provide: a dataset already organized into the exact portions a proper training and evaluation process needs.*

---

## 1. Introduction

### 1.1 What is it?

A split is a named part of a dataset. load_dataset returns a DatasetDict whose keys are split names. The usual names are train for learning and validation for tuning and test for the final score. Not every dataset has all three and some have extra splits. IMDB for example has train and test and unsupervised (unlabelled reviews).

### 1.2 Why does it exist?

If the same example appears in both training and evaluation data the score you report is too high and does not reflect real use. Fixed named splits keep the parts separate and let everyone who reports a result on a benchmark use exactly the same test examples.

### 1.3 Why should you learn it?

Every training run you write from now on needs a train split and an evaluation split. Many datasets do not ship a validation split so you must know how to create one correctly with a seed and stratification and how to check for leakage.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A cooking competition's practice rounds semifinals and finals are clearly separate stages never mixed together ensuring a fair final result. Dataset splits give a training process that same clean well-defined separation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team manually split a raw dataset themselves but used a slightly different split than the one a published benchmark result was based on making their results impossible to fairly compare. Using the dataset's official pre-organized splits instead made their results directly honestly comparable to that same benchmark.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson loaded a whole DatasetDict. The validation loop and testing loop from the PyTorch category each need their own data. Splits are how you hand each loop the right part and nothing more.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Train split | The examples the model learns from |
| Validation split | Examples used to compare settings and pick a checkpoint during training |
| Test split | Examples used once at the end for the final honest score |
| train_test_split | A Dataset method that cuts one split into two new parts with a given size and seed |
| stratify_by_column | Keeps the label proportions the same in both parts. The column must be a ClassLabel |
| Split slicing | Strings such as train[:10%] or train[:5%]+test[:5%] passed as split to load part of the data |
| Leakage | The same or nearly the same example appearing in training and evaluation data |

### 3.2 Fundamental principles

The train test validation split lesson in the Machine Learning category showed how to split raw arrays with scikit-learn. Hugging Face datasets often arrive already split. When they do use the official splits so your numbers are comparable with published results. When a split is missing carve it out of train and never out of test.

![Manually splitting raw data yourself covered in the train validation test split lesson being extra work compared with Hugging Face dataset splits being already organized and ready to use directly](../images/dataset-splits/1785938943426-481717782.png)

*This comparison shows exactly what pre-organized splits save: real careful setup work that a well-maintained dataset has already done correctly.*

### 3.3 Important components

- The DatasetDict that maps split names to Dataset objects.
- train_test_split which creates new parts from one split reproducibly with a seed.
- Split slicing strings which load only a piece of one or more splits.
- get_dataset_split_names which lists the splits on the Hub before you download anything.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check which splits exist with get_dataset_split_names or the dataset viewer.
> - Load the dataset and keep the official test split aside.
> - If there is no validation split cut one from train with train_test_split and a fixed seed.
> - Train on train and tune on validation and score test once at the end.

### 4.2 Internal processing

Splits are stored as separate Arrow files on disk so picking one split reads only that file. train_test_split does not copy the data. It shuffles row indices with the given seed and returns two Datasets that point at different index ranges of the same Arrow table. The same seed gives the same split every time.

![Loading a dataset known to have multiple named splits accessing each split by name like train validation or test using train for learning validation for tuning test for final evaluation every portion used correctly avoiding any cross-contamination](../images/dataset-splits/1785938945041-902938035.png)

*This flow is exactly the practical process behind correctly using a dataset's pre-organized splits.*

### 4.3 Data flow

Data flows one way. Train feeds the training loop. Validation feeds evaluation after each epoch and drives choices such as learning rate and which checkpoint to keep. Test is touched only after all choices are frozen. If test results ever influence a decision test has become a second validation set and the final score is no longer honest.

![Why pre-organized splits matter for honest evaluation including removing the risk of manually splitting data inconsistently matching exactly what a published benchmark's results were measured on and keeping train validation and test cleanly separated by design](../images/dataset-splits/1785938946670-106799069.png)

*Recognizing these benefits together is exactly what a developer needs to see why using a dataset's official splits matters for genuinely honest comparable results.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A fine tuning project loads the dataset and builds a three way DatasetDict once. The tokenized version of that DatasetDict is saved or cached so every experiment uses identical splits. Trainer receives train as train_dataset and validation as eval_dataset. A separate script scores test once for the final report.

![A training project needing honest correctly separated data dataset's pre-organized splits accessed by name directly from the Hub train validation and test each used for their intended purpose model performance measured honestly without any accidental data leakage](../images/dataset-splits/1785938948282-914365540.png)

*This end-to-end view is exactly how dataset splits fit into a real honest training and evaluation process.*

### 5.2 Component interaction

- The previous lesson covered load_dataset which returns these splits.
- The next lesson covers dataset processing such as filter and select and sort and shuffle.
- The Trainer API lesson later passes the train and validation splits as train_dataset and eval_dataset.

### 5.3 Scalability considerations

Selecting a split or slicing it is cheap because it reads only the needed Arrow files and rows. train_test_split on millions of rows is also fast because it only shuffles indices. Call flatten_indices afterwards if later processing becomes slow on a heavily shuffled dataset.

### 5.4 Where it fits in production

Production pipelines save the exact split they trained on or rebuild it from a fixed seed and dataset revision. That way a later model can be compared against the earlier one on exactly the same validation and test data.

---

## 6. Examples

### 6.1 Beginner example

List the splits and their sizes. rotten_tomatoes has all three splits while IMDB has no validation split and an extra unsupervised split. The output is from a real run.

```python
from datasets import get_dataset_split_names, load_dataset

print(get_dataset_split_names("cornell-movie-review-data/rotten_tomatoes"))
print(get_dataset_split_names("stanfordnlp/imdb"))

reviews = load_dataset("cornell-movie-review-data/rotten_tomatoes")
for name, split in reviews.items():
    print(name, split.num_rows)
```

```text
['train', 'validation', 'test']
['train', 'test', 'unsupervised']
train 8530
validation 1066
test 1066
```

### 6.2 Intermediate example

Benchmark test splits sometimes hide their labels. In GLUE every SST-2 test label is -1 because the real labels are kept by the benchmark organisers. You cannot score a model on such a split locally so you report validation scores instead.

```python
from datasets import load_dataset

test = load_dataset("nyu-mll/glue", "sst2", split="test")
print(test.num_rows, sorted(set(test["label"])))
```

```text
1821 [-1]
```

Split slicing loads only part of the data and can combine splits with +. This is handy for a quick experiment on a laptop.

```python
from datasets import load_dataset

small = load_dataset("stanfordnlp/imdb", split="train[:5%]+test[:5%]")
print(small.num_rows)

again = load_dataset("stanfordnlp/imdb")["train"].train_test_split(test_size=0.1, seed=42)
twice = load_dataset("stanfordnlp/imdb")["train"].train_test_split(test_size=0.1, seed=42)
print(again["test"][0]["text"] == twice["test"][0]["text"])
```

```text
2500
True
```

The second line shows that train_test_split with the same seed gives exactly the same split on every run.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine tuning a review classifier on IMDB cuts 10% of train into a validation split with seed 42 and stratification. They tune only on validation. They score the official test split once and report that number. Because the seed and dataset revision are logged anyone can rebuild the same splits later.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below builds a proper train and validation and test DatasetDict from IMDB. It keeps label balance with stratification and then checks for leakage by comparing review texts across splits. The output is from a real run.

```python
from datasets import DatasetDict, load_dataset

imdb = load_dataset("stanfordnlp/imdb")
print(list(imdb.keys()))

parts = imdb["train"].train_test_split(test_size=0.1, seed=42, stratify_by_column="label")
splits = DatasetDict({
    "train": parts["train"],
    "validation": parts["test"],
    "test": imdb["test"],
})

for name, split in splits.items():
    labels = split["label"]
    print(f"{name:<10} rows={split.num_rows:>6} positive share={sum(labels) / len(labels):.2f}")

train_texts = set(splits["train"]["text"])
val_texts = set(splits["validation"]["text"])
test_texts = set(splits["test"]["text"])
print("train/validation overlap:", len(train_texts & val_texts))
print("train/test overlap:", len(train_texts & test_texts))
```

```text
['train', 'test', 'unsupervised']
train      rows= 22500 positive share=0.50
validation rows=  2500 positive share=0.50
test       rows= 25000 positive share=0.50
train/validation overlap: 22
train/test overlap: 113
```

### 7.2 Code explanation

- train_test_split(test_size=0.1) cuts 10% of train into a part called test which is renamed validation in the new DatasetDict.
- stratify_by_column="label" keeps the positive share at 0.50 in both parts. It works because label is a ClassLabel feature.
- The official test split is kept untouched for the final score.
- The overlap check is a real finding. IMDB contains some duplicate reviews so even the official split shares 113 texts between train and test. Deduplicate before splitting when this matters.

### 7.3 Best coding practices

- Use the official test split when it exists and never cut validation out of it.
- Always pass seed to train_test_split and log it.
- Stratify classification splits by label.
- Check for exact duplicates across splits before trusting a score.
- Split by user or by document when rows from the same source must not appear on both sides.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Datasets provides DatasetDict and train_test_split and split slicing.
- scikit-learn provides GroupKFold and GroupShuffleSplit when you need to split by a group column such as user ID.

### 8.2 Frameworks

The Trainer API in the Training Models module takes train_dataset and eval_dataset. It never looks at your test split so keeping test separate is up to you.

### 8.3 Tools

The dataset viewer on each Hub dataset page shows the available splits and their row counts before you download anything.

### 8.4 When to use each

Use the official splits when they exist. Use train_test_split on train when validation is missing. Use a group based split when examples are linked such as several reviews by the same customer.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Official splits make your scores comparable with published results.
- Seeded train_test_split creates reproducible splits in one line.
- Split slicing lets you experiment on a small sample without changing code later.

### 9.2 Drawbacks

- Some datasets have no validation split and some hide test labels.
- Official splits can still contain duplicates as the IMDB check shows.
- A random split leaks information when rows from the same user or document land on both sides.

### 9.3 Trade-offs

Using official splits trades flexibility for comparability. Making your own splits fits your data better but makes your numbers harder to compare with others.

### 9.4 Common mistakes

- Cutting a validation split out of test so test is no longer untouched.
- Calling train_test_split without a seed so every run uses a different split.
- Tuning on test results and then reporting test as the final score.
- Ignoring duplicate texts across splits.

---

## 10. Best Practices

### 10.1 Industry standards

Teams keep test frozen and log the seed and dataset revision used to build every split. They report validation scores during development and test scores only for the final model.

### 10.2 Optimization techniques

Use split slicing for fast experiments. Build the final splits once and cache or save them with save_to_disk or push_to_hub.

### 10.3 Performance recommendations

Keep test data untouched until the final evaluation. The testing loop lesson in the PyTorch category explains why.

---

## 11. Real Company Usage

### 11.1 GLUE benchmark

GLUE hides test labels and scores submissions on its own server. That keeps the test split honest across hundreds of published models.

### 11.2 Stanford

The IMDB dataset from Stanford ships with a fixed 25,000 review train split and 25,000 review test split so papers report results on the same test reviews.

### 11.3 Hugging Face

Hugging Face course examples use train_test_split with a seed to create validation splits for datasets that lack one.

### 11.4 Kaggle

Kaggle competitions use a public and a private leaderboard. The private part of the test data stays hidden until the end so teams cannot overfit to it.

### 11.5 OpenAI

The openai/gsm8k dataset on the Hub ships with separate train and test splits so maths reasoning results are reported on the same test questions.

### 11.6 Contamination checks

Model reports from major labs often include contamination checks that look for benchmark test questions inside training data. This is the same leakage problem at web scale.

### 11.7 Production architecture

A typical pipeline builds splits once from a pinned dataset revision and a fixed seed. It deduplicates across splits and saves the result. Training and evaluation jobs then load that saved DatasetDict.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a clean train and validation and test DatasetDict for a dataset that has no validation split.

### 12.2 Step-by-step implementation

1. Load stanfordnlp/imdb and list its splits.
2. Create a stratified 10% validation split from train with seed 42.
3. Print the row count and positive share of each split.
4. Count duplicate texts across splits and remove them from train.
5. Save the result with save_to_disk and reload it with load_from_disk.

### 12.3 Production-ready approach

A production ready approach keeps test frozen and builds validation from train with a fixed seed and stratification. It checks for duplicates and logs the dataset revision and seed for every run.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is creating the validation split with a different random seed on every run so scores jump around and cannot be compared. Another is reporting a score on a test split whose labels are all -1.

### 13.2 Debugging techniques

If a score looks too good check for leakage. Compare texts or IDs across splits with sets as in the code above and look for near duplicates such as the same review with different spacing.

### 13.3 Monitoring

Track the size and label balance of each split for every run. A sudden change usually means the dataset revision or the seed changed.

### 13.4 Logging

Log the dataset ID and revision and split names and seed and test_size for every training run.

### 13.5 Security

Apply the same access controls to every split. A hidden test set loses its value if it leaks into a public repository or a training corpus.

### 13.6 Cost optimization

Use small slices while developing and train on the full splits only once the code works.

---

## 14. Summary

### 14.1 Key takeaways

- load_dataset returns a DatasetDict whose keys are split names.
- Use official splits when they exist and create a missing validation split from train with a seed.
- Stratify by label and check for duplicate texts across splits.

### 14.2 Important points to remember

- Never tune on test and never cut validation from test.
- Some benchmarks hide test labels as -1.
- The next lesson covers dataset processing with filter and select and sort and shuffle.

### 14.3 Quick revision

Splits are the named parts of a DatasetDict. Keep the official test split frozen and cut validation from train with train_test_split and a seed and stratification. Check for duplicates across splits. The next lesson covers dataset processing with filter and select and sort and shuffle.

