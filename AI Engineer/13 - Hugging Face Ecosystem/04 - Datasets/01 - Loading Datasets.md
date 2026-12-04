# Loading Datasets

*AI Engineer › Hugging Face Ecosystem › Datasets* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/loading-datasets

The previous lesson covered batch tokenization which closed the Tokenizers module. This lesson opens the Datasets module. It covers load_dataset which downloads a dataset from the Hub or reads your own files and returns it as a ready to use Dataset object in one line.

![A named dataset on the Hugging Face Hub load_dataset downloading and preparing it automatically directly resulting in ready-to-use dataset object in just one line of code](../images/loading-datasets/1785938845788-973934471.png)

*This is exactly what load_dataset does: turning a dataset's name into a fully downloaded parsed ready-to-use object in one simple call.*

---

## 1. Introduction

### 1.1 What is it?

load_dataset is the main function of the Hugging Face Datasets library. You give it a dataset name such as cornell-movie-review-data/rotten_tomatoes or a file format such as csv with your own files. It downloads the files and converts them to Apache Arrow format on disk and returns a DatasetDict of splits or a single Dataset if you ask for one split.

### 1.2 Why does it exist?

Every dataset used to come in its own format. One was a tar of text files and another was a TSV with odd quoting and a third was JSON lines. Each project wrote its own download and parsing code. load_dataset gives one call that works for Hub datasets and for local CSV JSON Parquet and text files and it caches the result so the second run is instant.

### 1.3 Why should you learn it?

Every fine tuning lesson later in this course starts with load_dataset. Knowing what it returns and how to pick a split or a configuration or a slice saves a lot of confusion when you reach the Trainer API.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Ordering a meal delivered fully prepared rather than buying raw ingredients and cooking everything from scratch yourself saves real time when you just need to eat. load_dataset gives a project that same ready-to-use fully prepared result.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team spent a full day writing custom parsing code for a specific dataset's unusual file format before realizing the exact same dataset was already available through load_dataset. Switching to the standard function replaced their entire custom parsing effort with a single line of code.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The Datasets lesson in the Hugging Face Fundamentals module showed what a dataset repository is. load_dataset is the function that actually turns such a repository or your own files into rows you can index filter and tokenize.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dataset name | The Hub repository ID such as stanfordnlp/imdb. Always include the owner part |
| DatasetDict | A dictionary of splits such as train and validation and test returned when no split is given |
| Dataset | One split. It behaves like a table you can index with ds[0] or ds["text"] |
| Configuration | A named subset of a dataset such as sst2 inside nyu-mll/glue. Passed as the second argument |
| Features | The schema of the columns. ClassLabel stores label names for integer labels |
| Cache | Downloaded files and Arrow tables kept under ~/.cache/huggingface so later loads are fast |
| Split slicing | Strings such as train[:1%] or test[:500] that load only part of a split |

### 3.2 Fundamental principles

Raw files are downloaded once and converted to Arrow tables on disk. A Dataset does not hold all rows in Python memory. It memory maps the Arrow file so even a dataset larger than RAM can be opened and indexed quickly.

![Manually downloading and parsing raw data files taking multiple error-prone steps compared with load_dataset handling downloading and parsing together in one function call](../images/loading-datasets/1785938847914-537956339.png)

*This comparison shows exactly what load_dataset saves: real tedious repetitive work most projects would otherwise need to redo.*

### 3.3 Important components

- The path which is a Hub repository ID or a builder name such as csv json parquet or text for local files.
- The optional configuration name for datasets that have several subsets.
- The split argument which picks one split or a slice of it.
- data_files which points a csv or json builder at your own files.
- The cache under ~/.cache/huggingface which stores downloaded files and Arrow tables.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Call load_dataset with a dataset's name from the Hub.
> - Files download automatically and cache locally for reuse.
> - Data parses automatically into a structured dataset object.
> - The dataset is ready to explore process or feed into a training loop.

### 4.2 Internal processing

load_dataset first resolves the name. For a Hub repository it lists the data files (usually Parquet or CSV or JSON) and reads the dataset card metadata to find configurations and splits. It downloads only the files needed for the requested configuration. A builder then converts them to Arrow and writes them to the cache. The next call with the same arguments finds the Arrow files and skips all of this. Since Datasets 4.0 Python loading scripts are no longer supported so Hub datasets must be plain data files.

![Calling load_dataset with a dataset's name from the Hub files downloading automatically and caching locally for reuse data parsing automatically into a structured dataset object dataset ready to explore process or feed into a training loop](../images/loading-datasets/1785938849719-362284800.png)

*This flow is exactly the practical process behind loading any real dataset from the Hub.*

### 4.3 Data flow

The data flows from Hub files to the download cache to Arrow tables to a Dataset object. Rows are read from the memory mapped Arrow file only when you access them. Selecting one split with split="train" returns a Dataset directly. Leaving split out returns a DatasetDict where each key is a split.

![Why load_dataset matters for real data work including removing the manual effort of downloading and parsing raw files caching downloaded data locally avoiding repeated downloads and working consistently across thousands of differently formatted datasets](../images/loading-datasets/1785938851499-983976028.png)

*Recognizing these benefits together is exactly what a developer needs to see why load_dataset is the standard essential first step for real data work.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a training project load_dataset sits at the very start. It reads a public benchmark or your team's private Hub dataset or local files. Later steps split and process and tokenize the result. Because results are cached the expensive download and conversion happen once per machine.

![A project needing real data quickly and reliably load_dataset downloading caching and parsing a named dataset automatically structured dataset object available immediately for exploration data ready to feed directly into a training or evaluation pipeline](../images/loading-datasets/1785938853855-226233079.png)

*This end-to-end view is exactly how load_dataset fits into a real project needing genuine ready-to-use data fast.*

### 5.2 Component interaction

- The previous lesson covered batch tokenization which you will apply to loaded datasets with map.
- The next lesson covers dataset splits including creating validation and test sets with train_test_split.
- Streaming datasets later in this module loads data lazily when a dataset is too large to download.

### 5.3 Scalability considerations

Datasets that fit on disk load well with load_dataset because Arrow memory mapping keeps RAM use low. For datasets of hundreds of gigabytes or more streaming is better because nothing is converted up front. You can also pass num_proc to speed up the conversion of large local files.

### 5.4 Where it fits in production

Production pipelines load a pinned version of a dataset. Pass revision with a commit hash so the data cannot change under you. Private team data is loaded the same way once you are logged in with a token.

---

## 6. Examples

### 6.1 Beginner example

Load a small sentiment dataset and inspect it. With no split argument you get a DatasetDict with all three splits. The features show that label is a ClassLabel with names neg and pos. The output is from a real run.

```python
from datasets import load_dataset

reviews = load_dataset("cornell-movie-review-data/rotten_tomatoes")
print(reviews)
print(reviews["train"][0])
print(reviews["train"].features)
```

```text
DatasetDict({
    train: Dataset({
        features: ['text', 'label'],
        num_rows: 8530
    })
    validation: Dataset({
        features: ['text', 'label'],
        num_rows: 1066
    })
    test: Dataset({
        features: ['text', 'label'],
        num_rows: 1066
    })
})
{'text': 'the rock is destined to be the 21st century\'s new " conan " and that he\'s going to make a splash even greater than arnold schwarzenegger , jean-claud van damme or steven segal .', 'label': 1}
{'text': Value('string'), 'label': ClassLabel(names=['neg', 'pos'])}
```

### 6.2 Intermediate example

Many benchmark collections have several configurations. GLUE has 12. List them with get_dataset_config_names and pass the one you want as the second argument. Here only the SST-2 validation split is loaded.

```python
from datasets import get_dataset_config_names, load_dataset

configs = get_dataset_config_names("nyu-mll/glue")
print(len(configs), configs[:5])

sst2 = load_dataset("nyu-mll/glue", "sst2", split="validation")
print(sst2)
print(sst2[0])
```

```text
12 ['ax', 'cola', 'mnli', 'mnli_matched', 'mnli_mismatched']
Dataset({
    features: ['sentence', 'label', 'idx'],
    num_rows: 872
})
{'sentence': "it 's a charming and often affecting journey . ", 'label': 1, 'idx': 0}
```

Your own files load the same way. Name the format and point data_files at the files. Each key in the data_files dictionary becomes a split.

```python
import csv
from datasets import load_dataset

rows = [
    ["text", "label"],
    ["Delivery reached Pune a day early", "positive"],
    ["Refund still pending after two weeks", "negative"],
    ["Packaging was neat and the size fit well", "positive"],
]
with open("tickets.csv", "w", newline="") as f:
    csv.writer(f).writerows(rows)

tickets = load_dataset("csv", data_files={"train": "tickets.csv"})
print(tickets)
print(tickets["train"][1])
```

```text
DatasetDict({
    train: Dataset({
        features: ['text', 'label'],
        num_rows: 3
    })
})
{'text': 'Refund still pending after two weeks', 'label': 'negative'}
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team building a Hindi support classifier keeps its labelled tickets as Parquet files in a private Hub dataset. Training jobs call load_dataset with the repository ID and a pinned revision. Every run on every machine sees exactly the same data and nobody copies files around by hand.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below loads the IMDB training split and inspects its schema. It converts an integer label back to its name and loads a 1% slice of the test split. The output is from a real run.

```python
from datasets import load_dataset

train = load_dataset("stanfordnlp/imdb", split="train")
print("Rows:", train.num_rows)
print("Columns:", train.column_names)
print("Features:", train.features)

label_feature = train.features["label"]
first = train[0]
print("First review:", first["text"][:80])
print("Label:", first["label"], "->", label_feature.int2str(first["label"]))

sample = load_dataset("stanfordnlp/imdb", split="test[:1%]")
print("1% of test:", sample.num_rows, "rows")
print("Cached in Arrow files:", len(train.cache_files) > 0)
```

```text
Rows: 25000
Columns: ['text', 'label']
Features: {'text': Value('string'), 'label': ClassLabel(names=['neg', 'pos'])}
First review: I rented I AM CURIOUS-YELLOW from my video store because of all the controversy 
Label: 0 -> neg
1% of test: 250 rows
Cached in Arrow files: True
```

### 7.2 Code explanation

- split="train" returns a single Dataset instead of a DatasetDict.
- features describes the columns. ClassLabel.int2str turns label 0 into neg.
- split="test[:1%]" loads only the first 1% of the test split which is handy for quick experiments.
- cache_files lists the Arrow files on disk. Running the script again reads them instead of downloading.

### 7.3 Best coding practices

- Always use the full repository ID such as stanfordnlp/imdb rather than an old short name.
- Print the dataset and one row and the features before writing any processing code.
- Use split slicing for quick experiments and the full split for real training.
- Pin revision for reproducible training runs.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Datasets provides load_dataset and the Dataset and DatasetDict classes.
- huggingface_hub handles downloads and login. hf auth login lets you load private datasets.
- PyArrow is the columnar format used for the on disk cache.

### 8.2 Frameworks

The Trainer API in the Training Models module accepts Dataset objects directly. After tokenizing with map you pass the train and validation splits as train_dataset and eval_dataset.

### 8.3 Tools

The dataset viewer on each Hub dataset page lets you browse rows and see splits and configurations before loading anything. The HF_HOME or HF_DATASETS_CACHE environment variables move the cache to a bigger disk.

### 8.4 When to use each

Use load_dataset with a repository ID for Hub data. Use load_dataset("csv" or "json" or "parquet" with data_files) for local files. Use Dataset.from_pandas or Dataset.from_dict when the data is already in memory. Use streaming=True when the dataset is too large to download.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One call loads Hub datasets and local CSV JSON Parquet and text files.
- Results are cached as Arrow files so later loads are fast.
- Memory mapping lets you work with datasets larger than RAM.

### 9.2 Drawbacks

- A large dataset still needs time and disk space to download and convert.
- Hub datasets vary in quality and licence so you must read the dataset card.
- Old tutorials that use loading scripts or trust_remote_code no longer work with Datasets 4.0 and later.

### 9.3 Trade-offs

load_dataset trades disk space for speed. Converting to Arrow once costs time and space but makes every later access fast. Streaming makes the opposite trade.

### 9.4 Common mistakes

- Forgetting the split argument and then calling ds[0] on a DatasetDict which raises a KeyError.
- Loading a huge dataset fully when a slice or streaming would do.
- Using an old short name or a script based dataset from an old tutorial.

---

## 10. Best Practices

### 10.1 Industry standards

Teams inspect every new dataset and read its card for licence and known issues before training. They pin the revision so experiments stay reproducible.

### 10.2 Optimization techniques

Load only what you need with a configuration and a split slice. Pass num_proc when converting large local files.

### 10.3 Performance recommendations

Keep the cache on a fast local disk. Avoid download_mode="force_redownload" unless the cache is corrupt.

---

## 11. Real Company Usage

### 11.1 Hugging Face

Hugging Face publishes FineWeb a web text dataset of about 15 trillion tokens as a Hub dataset that loads with load_dataset or streaming.

### 11.2 OpenAI

OpenAI publishes the GSM8K grade school maths benchmark on the Hub as openai/gsm8k so researchers load it with one call.

### 11.3 EleutherAI

EleutherAI's lm-evaluation-harness which many labs use to benchmark language models loads its benchmark data through the Datasets library.

### 11.4 Allen Institute for AI

AI2 hosts large training corpora such as allenai/c4 on the Hub. Most people stream or load a single subset rather than the full corpus.

### 11.5 Stanford

The Stanford IMDB review dataset used in this lesson is hosted as stanfordnlp/imdb and is a standard first dataset for sentiment classification.

### 11.6 Dataset viewer

The Hub converts most datasets to Parquet automatically. That conversion powers the dataset viewer and lets many datasets load quickly without any custom code.

### 11.7 Production architecture

A typical setup stores raw data in a private Hub dataset or object storage. Training jobs load a pinned revision then split and tokenize and cache the result before training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Load a public dataset and your own CSV file and compare their structure.

### 12.2 Step-by-step implementation

1. Load cornell-movie-review-data/rotten_tomatoes and print the DatasetDict.
2. Print the features and convert a few labels to names with int2str.
3. Load only train[:10%] and check the row count.
4. Write a small CSV of your own reviews and load it with load_dataset("csv", data_files=...).
5. Compare the features of both datasets and note that your CSV labels are strings not ClassLabel.

### 12.3 Production-ready approach

A production ready approach uses full repository IDs and pinned revisions. It reads the dataset card and inspects the schema before processing. It keeps the cache on a large fast disk.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is calling ds[0] on the DatasetDict returned without split. This raises KeyError: 0 because the keys are split names. Another is a RuntimeError about dataset scripts when following an old tutorial.

### 13.2 Debugging techniques

Print the returned object first. If you see DatasetDict pick a split with ds["train"]. If a configuration is required the error message lists the available ones. get_dataset_config_names and get_dataset_split_names show them up front.

### 13.3 Monitoring

Watch disk use under ~/.cache/huggingface. Old cached datasets can grow to many gigabytes and can be removed with hf cache tools or by deleting the folder.

### 13.4 Logging

Log the dataset ID and configuration and split and revision for every training run so results can be reproduced.

### 13.5 Security

Check the dataset licence before commercial use. Keep tokens out of code. Use hf auth login or the HF_TOKEN environment variable to load private data.

### 13.6 Cost optimization

Load slices while developing and share one cache folder across jobs on the same machine to avoid repeated downloads.

---

## 14. Summary

### 14.1 Key takeaways

- load_dataset reads Hub datasets and local files and returns Arrow backed Dataset objects.
- Without split you get a DatasetDict and with split you get a Dataset.
- Configurations and split slicing load only the part you need.

### 14.2 Important points to remember

- Use full repository IDs and pin revision for reproducible runs.
- Inspect features and a sample row before processing.
- The next lesson covers dataset splits and creating validation and test sets.

### 14.3 Quick revision

load_dataset downloads and caches a dataset as Arrow files and returns a DatasetDict or a single Dataset. Pick a configuration and a split or slice to load only what you need. The next lesson covers dataset splits and creating validation and test sets.

