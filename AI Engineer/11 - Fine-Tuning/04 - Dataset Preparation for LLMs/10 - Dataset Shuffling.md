# Dataset Shuffling

*AI Engineer › Fine-Tuning › Dataset Preparation for LLMs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/dataset-shuffling

The previous lesson covered sequence packing which fills each training sequence with several short examples so less compute is wasted on padding. This final lesson of the module covers dataset shuffling. It decides the order in which training examples reach the model and it quietly affects how well a fine-tuned model learns.

![A dataset in its original collected order having that order randomized before training presented in a shuffled sequence](../images/dataset-shuffling/1785861151361-651556426.png)

*This is exactly what dataset shuffling does: it randomizes the order examples are presented in rather than training on them in their original collected order.*

---

## 1. Introduction

### 1.1 What is it?

Dataset shuffling is the practice of putting training examples in a random order before or during training instead of using the order in which they were collected or stored.

In LLM fine-tuning this happens at two levels. First the whole dataset is shuffled once before it is split into train validation and test sets. Then the training set is shuffled again at the start of every epoch so each pass over the data forms different mini-batches.

### 1.2 Why does it exist?

Real datasets are almost never stored in a random order. A JSONL file built by a support team may hold all refund tickets first and all delivery tickets after them. Scraped data is often sorted by date or by source. Synthetic data usually arrives task by task.

Training uses mini-batch gradient descent. Each step updates the weights using only a small batch of examples and the update is only a fair estimate of the full dataset gradient if that batch is a random sample. Sorted data breaks this. The model spends hundreds of steps seeing only one kind of example and the last group it sees has the strongest effect on the final weights.

### 1.3 Why should you learn it?

Shuffling costs almost nothing and protects against a failure that is hard to spot later. A model trained on sorted data can show a smooth loss curve and still behave badly because it drifted towards whatever came last. Knowing where to shuffle and where not to shuffle is also basic hygiene for honest evaluation.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A student studying flashcards in the exact same fixed order every time might accidentally memorize the sequence rather than the actual content. Shuffling the flashcards forces genuine learning of the content itself exactly what dataset shuffling does for a model.

### 2.2 Business problem

> 💡 **Business problem**
> 
> If a dataset happens to be collected with all positive examples first and all negative examples later an unshuffled model might learn this order rather than genuine distinguishing patterns shuffling prevents this by removing that order entirely.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Every earlier lesson in this module dealt with what goes inside each example: instructions and answers. Conversations. Chat templates. Tokens and packed sequences. Shuffling deals with a separate question that is easy to overlook. It decides the order in which those finished examples are shown to the model and how they are divided between training and evaluation.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Collection order | The order in which examples were gathered or written to disk such as sorted by date or by task |
| Shuffled order | A random permutation of the examples used for training |
| Seed | A number that fixes the random generator so the same shuffle can be reproduced later |
| Epoch | One full pass over the training set. Good pipelines reshuffle at the start of every epoch |
| Shuffle buffer | A fixed size pool used to shuffle streamed data that is too large to load into memory |
| Group aware split | A split that keeps all rows from one conversation or document on the same side so nothing leaks into the test set |
| Spurious pattern | Something the model learns from the data order or layout rather than from the real signal |

### 3.2 Fundamental principles

Three principles sit behind shuffling. First every mini-batch should look like a small random sample of the whole dataset so each gradient step pushes the weights in a fair direction. Second no single task or source should dominate the final steps of training because recent updates overwrite earlier ones. Third the shuffle must be reproducible so that two runs with the same seed see exactly the same order.

There is one important exception. If the real use case predicts the future from the past then the test set must come from a later time period than the training set. In that case you split by time first and only shuffle inside the training set.

![Unshuffled data risking spurious order patterns compared with shuffled data letting a model learn genuine patterns only](../images/dataset-shuffling/1785861153479-163045979.png)

*This comparison is exactly why shuffling matters: it removes a subtle but real risk of a model learning the wrong kind of pattern.*

### 3.3 Important components

- The seed which fixes the random order so a run can be repeated exactly.
- The sampler which decides the order of examples in each epoch. In PyTorch this is RandomSampler when shuffle=True.
- The shuffle buffer which gives approximate shuffling for streamed datasets that do not fit in memory.
- The split step which should shuffle examples or groups before dividing data into train validation and test sets.
- The epoch loop which should produce a fresh order every epoch instead of replaying the first one.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Deduplicate the dataset so near copies cannot land on both sides of a split.
> - Shuffle whole groups such as conversations or source documents with a fixed seed and split them into train validation and test sets.
> - Tokenize and pack the training set if you use packing. Shuffle before packing so each packed sequence mixes different tasks.
> - During training let the data loader draw a new random order every epoch from the same base seed.
> - Keep validation and test sets in a fixed order. Shuffling them adds nothing and makes runs harder to compare.

### 4.2 Internal processing

In memory shuffling is simply a random permutation of row indices. Libraries usually do not move the data itself. Hugging Face Datasets for example stores an indices mapping on top of the Arrow table and reads rows through it. For streamed data a buffer of N rows is filled and each output row is picked at random from the buffer and replaced by the next incoming row. A bigger buffer gives a better shuffle but uses more memory.

![A dataset in collection order randomly reordered no longer reflecting collection producing a shuffled dataset ready for training](../images/dataset-shuffling/1785861155228-606946716.png)

*This flow is exactly the standard dataset shuffling pattern removing collection order as a potential confound before training.*

### 4.3 Data flow

Without shuffling the data flows into training in collection order. With a dataset sorted by task the model first fits task A and then spends the rest of training on task B. Its weights move away from what it learned on A. This is the same catastrophic forgetting problem you will meet later in the course but caused purely by order. Shuffling interleaves the tasks so every batch keeps reminding the model of all of them.

![Without shuffling a model potentially learning from collection order itself a pattern that does not actually generalize](../images/dataset-shuffling/1785861156994-463459822.png)

*This is exactly the risk shuffling protects against: a model appearing to learn something useful that actually reflects nothing more than accidental data ordering.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The original dataset order goes through a shuffling process producing a randomized order fed into training.

![The original dataset order going through a shuffling process producing a randomized order fed into training](../images/dataset-shuffling/1785861158691-631991183.png)

*This end-to-end view is exactly how dataset shuffling fits within the broader dataset preparation for LLMs covered throughout this module closing it out.*

### 5.2 Component interaction

- The next module covers supervised fine-tuning starting with what SFT actually is. Shuffling is a default setting in every SFT trainer you will use there.
- This connects to the train validation test split lesson in Machine Learning Fundamentals. Shuffle before splitting unless the data is a time series.
- It also connects to stochastic gradient descent and mini-batch gradient descent covered earlier in the course since shuffling decides which examples share a batch.
- It connects to sequence packing from the previous lesson. Shuffle examples before packing them so each packed sequence holds a mix.

### 5.3 Scalability considerations

A list of a million short examples can be shuffled in memory in well under a second. Problems start when the dataset is hundreds of gigabytes and must be streamed. The usual answer is two level shuffling. The data is stored in many shard files and the shard order is shuffled. Rows inside the open shards are then mixed through a shuffle buffer. In distributed training each GPU must also get a different slice of the shuffled order. PyTorch DistributedSampler does this but you must call sampler.set_epoch(epoch) every epoch or every epoch replays the same order.

### 5.4 Where it fits in production

In production shuffling is rarely a separate script. It is a setting in the data loader or trainer. The pipeline records the seed in the run config and the dataset version alongside it so the exact order of every example can be rebuilt when someone needs to debug a bad checkpoint.

---

## 6. Examples

### 6.1 Beginner example

Shuffle a small labelled dataset with Hugging Face Datasets and split it. Both calls take a seed so the result is the same on every run.

```python
from datasets import Dataset

rows = {"text": [f"ticket {i}" for i in range(10)], "label": [0] * 5 + [1] * 5}
ds = Dataset.from_dict(rows)

shuffled = ds.shuffle(seed=42)
print(list(shuffled["label"]))

splits = shuffled.train_test_split(test_size=0.2, seed=42)
print(len(splits["train"]), len(splits["test"]))

# Output:
# [1, 1, 0, 1, 0, 0, 0, 1, 0, 1]
# 8 2
```

### 6.2 Intermediate example

Stream a dataset that is too large for memory and reshuffle it every epoch. The shuffle buffer gives approximate shuffling and set_epoch changes the order for each pass.

```python
from datasets import Dataset

ds = Dataset.from_dict({"id": list(range(12))}).to_iterable_dataset(num_shards=3)
stream = ds.shuffle(seed=42, buffer_size=4)

for epoch in range(2):
    stream.set_epoch(epoch)
    print(f"Epoch {epoch}:", [row["id"] for row in stream])

# Output:
# Epoch 0: [9, 0, 1, 5, 4, 6, 2, 11, 7, 3, 10, 8]
# Epoch 1: [9, 0, 1, 5, 4, 8, 6, 2, 10, 3, 7, 11]
```

Notice that the first few rows are identical in both epochs while the rest differ. A buffer of 4 rows can only mix rows that are close together. Real pipelines use buffers of thousands of rows and many shards so the mixing is much stronger.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine-tunes a support assistant on 80,000 chats exported month by month. They deduplicate the chats and then split by chat ID with a fixed seed so no conversation appears in both train and test. They pack the training set after shuffling it. The trainer uses its default random sampler with a logged data seed so every epoch sees a new order. The test set stays fixed so scores from different runs can be compared fairly.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below shows three things on a tiny sorted dataset. A seeded shuffle that breaks up long runs of one label. A PyTorch DataLoader that gives a new batch order every epoch. A group aware split that keeps every turn of a chat on one side.

```python
import random
from collections import Counter

import torch
from torch.utils.data import DataLoader
from sklearn.model_selection import GroupShuffleSplit


def shuffle_dataset(dataset, seed=42):
    shuffled = list(dataset)
    random.Random(seed).shuffle(shuffled)
    return shuffled


def label_runs(labels):
    runs = 1
    for a, b in zip(labels, labels[1:]):
        if a != b:
            runs += 1
    return runs


if __name__ == "__main__":
    dataset = [{"id": i, "label": "refund" if i < 6 else "delivery", "chat": i // 2} for i in range(12)]

    print("Collected order:", [d["label"][0] for d in dataset], "runs =", label_runs([d["label"] for d in dataset]))
    shuffled = shuffle_dataset(dataset, seed=42)
    print("Shuffled order: ", [d["label"][0] for d in shuffled], "runs =", label_runs([d["label"] for d in shuffled]))
    print("Same seed, same order:", shuffle_dataset(dataset, 42) == shuffled)

    ids = torch.arange(12)
    g = torch.Generator().manual_seed(7)
    loader = DataLoader(ids, batch_size=4, shuffle=True, generator=g)
    for epoch in range(2):
        print(f"Epoch {epoch} batches:", [batch.tolist() for batch in loader])

    groups = [d["chat"] for d in dataset]
    splitter = GroupShuffleSplit(n_splits=1, test_size=0.25, random_state=0)
    train_idx, test_idx = next(splitter.split(dataset, groups=groups))
    train_chats = {groups[i] for i in train_idx}
    test_chats = {groups[i] for i in test_idx}
    print("Test chats:", sorted(test_chats), "overlap with train:", train_chats & test_chats)
    print("Train label mix:", dict(Counter(dataset[i]["label"] for i in train_idx)))

# Output:
# Collected order: ['r', 'r', 'r', 'r', 'r', 'r', 'd', 'd', 'd', 'd', 'd', 'd'] runs = 2
# Shuffled order:  ['d', 'r', 'r', 'd', 'd', 'd', 'd', 'r', 'r', 'r', 'r', 'd'] runs = 5
# Same seed, same order: True
# Epoch 0 batches: [[1, 10, 5, 9], [11, 6, 0, 8], [2, 7, 3, 4]]
# Epoch 1 batches: [[11, 3, 2, 8], [7, 10, 6, 5], [9, 1, 4, 0]]
# Test chats: [2, 5] overlap with train: set()
# Train label mix: {'refund': 4, 'delivery': 4}
```

### 7.2 Code explanation

- shuffle_dataset copies the list and shuffles it with its own random.Random(seed) instance so the global random state is not touched.
- label_runs counts blocks of the same label. Collected order has 2 long runs while the shuffled order has 5 shorter ones which is what we want for mixed batches.
- DataLoader with shuffle=True uses RandomSampler which draws a fresh permutation each epoch. Passing a seeded generator makes the whole sequence of epochs reproducible.
- GroupShuffleSplit shuffles chat IDs instead of rows. The overlap is an empty set so no chat leaks from train into test.

### 7.3 Best coding practices

- Use a fixed seed and log it with every training run.
- Shuffle before splitting but split by group such as chat ID or document when rows are related.
- Shuffle before packing so packed sequences mix tasks and sources.
- Reshuffle every epoch. With DistributedSampler call set_epoch(epoch) at the start of each epoch.
- Do not shuffle when the evaluation must predict the future. Split by time first.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch DataLoader with shuffle=True or an explicit RandomSampler. DistributedSampler for multi GPU training.
- Hugging Face Datasets: Dataset.shuffle(seed=...) for in memory data and IterableDataset.shuffle(seed=..., buffer_size=...) for streamed data.
- scikit-learn GroupShuffleSplit and train_test_split(shuffle=True) for splitting.
- TensorFlow tf.data Dataset.shuffle(buffer_size) which reshuffles each iteration by default.

### 8.2 Frameworks

Hugging Face Transformers Trainer shuffles the training set by default. The training sampler is controlled by train_sampling_strategy whose default is "random". Setting it to "sequential" turns shuffling off and "group_by_length" groups similar lengths to reduce padding. data_seed fixes the data order separately from the model initialisation seed. TRL SFTTrainer builds on Trainer so it inherits the same behaviour.

```python
from transformers import TrainingArguments

args = TrainingArguments(
    output_dir="sft-out",
    seed=42,
    data_seed=42,
    train_sampling_strategy="random",
)
print(args.seed, args.data_seed, args.train_sampling_strategy)

# Output:
# 42 42 random
```

### 8.3 Tools

MosaicML Streaming and WebDataset are built for shuffling very large sharded datasets stored in cloud buckets. They shuffle shard order and mix rows inside a buffer so training never needs the full dataset on local disk.

### 8.4 When to use each

For a dataset that fits in memory use Dataset.shuffle or the default random sampler in your trainer. For streamed data use a shuffle buffer and shuffle the shard order too. Use group aware splitting whenever several rows come from one conversation or one source document. Use a time based split when the model will be judged on future data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Each mini-batch becomes a fair sample of the whole dataset so gradient updates are less biased.
- It stops the model from drifting towards whichever task or source happened to come last.
- Shuffled splits give train validation and test sets with a similar mix of tasks.
- It is cheap and every major training library supports it out of the box.

### 9.2 Drawbacks

- Streamed shuffling with a buffer is only approximate and needs memory for the buffer.
- Without a logged seed a run cannot be reproduced exactly.
- Row level shuffling before a split can leak related rows such as turns of one chat into both train and test.
- Shuffling is wrong for time based evaluation where the test data must come after the training data.

### 9.3 Trade-offs

Bigger shuffle buffers mix better but use more memory and take longer to fill before training starts. Group aware splits prevent leakage but can give an uneven label mix when groups differ in size. Turning shuffling off is only worth it for deliberate ordering such as curriculum learning which you will meet later in this course.

### 9.4 Common mistakes

- Training on a file sorted by task or date with shuffle turned off.
- Shuffling rows and then splitting when several rows share one conversation so the test score is inflated by leakage.
- Using DistributedSampler without set_epoch so every epoch repeats the same order.
- Packing before shuffling so each packed sequence holds examples from only one task.
- Shuffling time series data before splitting and then reporting an unrealistically good score.

---

## 10. Best Practices

### 10.1 Industry standards

The accepted practice is to shuffle the training set every epoch with a logged seed. Evaluation sets stay in a fixed order. Related rows are split by group and time ordered data is split by time.

### 10.2 Optimization techniques

Reshuffle at the start of every epoch. If you also group by length to save padding make sure the grouping still uses a random order of groups so tasks stay mixed.

### 10.3 Performance recommendations

For large data shuffle shards and use a shuffle buffer of a few thousand rows. Call flatten_indices() after shuffling an in memory Hugging Face dataset if you plan to read it many times since reading through an indices mapping is slower than reading contiguous rows.

---

## 11. Real Company Usage

### 11.1 Google (tf.data)

Google's tf.data API exposes Dataset.shuffle(buffer_size) as a core input pipeline step and reshuffles every iteration by default. Its documentation explains the buffer trade off between memory and shuffle quality.

### 11.2 Hugging Face

Hugging Face Datasets provides seeded shuffle for in memory data and buffer based shuffle with shard shuffling for streamed data. The Transformers Trainer uses a random sampler for training by default.

### 11.3 Meta (PyTorch)

PyTorch was created at Meta. Its DataLoader shuffle option and DistributedSampler with set_epoch are the standard way most open source LLM fine-tuning code shuffles data.

### 11.4 Databricks (MosaicML)

The MosaicML Streaming library from Databricks offers several shuffle algorithms for sharded datasets in cloud storage so large training runs get good mixing without downloading all data first.

### 11.5 Amazon

Amazon SageMaker training jobs support a ShuffleConfig with a seed for S3 input data that is sharded across instances so each epoch sees a different shard order.

### 11.6 scikit-learn

scikit-learn provides train_test_split with shuffling plus GroupShuffleSplit and TimeSeriesSplit. These are the common tools for splitting data correctly before fine-tuning.

### 11.7 Production architecture

A typical production pipeline deduplicates data then shuffles groups with a fixed seed before splitting. It shuffles again before packing and lets the trainer reshuffle every epoch. The seed and dataset version are stored with the run so any checkpoint can be traced back to the exact data order.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small shuffling and splitting tool for a JSONL fine-tuning dataset of support chats where each row has a chat_id and a task field.

### 12.2 Step-by-step implementation

1. Load the JSONL file and count rows per task to confirm the file is sorted.
2. Write a seeded shuffle and test that the same seed gives the same order and a different seed gives a different order.
3. Split by chat_id with GroupShuffleSplit and assert that no chat_id appears in both train and test.
4. Print the task mix of each split and compare it with the full dataset.
5. Wrap the training set in a DataLoader with shuffle=True and a seeded generator and print the first batch of two epochs.
6. Convert the file to a streamed dataset and try buffer sizes of 10 and 1000 to see how the mixing changes.

### 12.3 Production-ready approach

A production ready version logs the seed and dataset version. It splits by group or by time as the use case demands. It shuffles before packing and lets the trainer reshuffle every epoch. For very large data it streams shards with a shuffle buffer.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is splitting at row level when rows are related. Turns of one conversation or chunks of one document land in both train and test and the test score looks far better than real use. Another common bug is DistributedSampler without set_epoch.

### 13.2 Debugging techniques

Print the task or source of the first few hundred training examples and check that they are mixed. If the loss curve drops suddenly at a point and then rises it can mean the data changed character mid epoch because it was not shuffled. If test scores are suspiciously high check for overlap of chat IDs or near duplicate rows between splits.

### 13.3 Monitoring

Track the seed the dataset version and the sampler setting for every run. Plot the per task loss during training. In a well shuffled run all tasks improve together instead of one after another.

### 13.4 Logging

Log the shuffle seed the buffer size for streamed data and the split method used. Save the list of IDs in each split so the split can be rebuilt exactly.

### 13.5 Security

Shuffling and splitting must respect data boundaries. Rows that are restricted to one customer or one region should not be mixed into a shared training set just because they sit in the same file. Apply access filters before shuffling.

### 13.6 Cost optimization

Shuffling itself is cheap. The real cost is a wasted training run caused by sorted data or a leaky split. Catching these with a few checks before training is far cheaper than retraining a model.

---

## 14. Summary

### 14.1 Key takeaways

- Dataset shuffling puts examples in a random order so each mini-batch is a fair sample of the data.
- Shuffle before splitting and split by group when rows are related. Split by time for time ordered data.
- Reshuffle every epoch and shuffle before packing.
- Use a fixed logged seed so the exact order can be reproduced.

### 14.2 Important points to remember

- Trainers usually shuffle by default but check the setting.
- Use a shuffle buffer and shard shuffling for streamed data.
- Call set_epoch when using DistributedSampler.
- The next module covers supervised fine-tuning starting with what SFT actually is.

### 14.3 Quick revision

Dataset shuffling randomises the order of training examples with a reproducible seed. It keeps batches mixed. It stops the model drifting towards the last task it saw and it gives fair splits when done by group. This closes out dataset preparation for LLMs and the next module covers supervised fine-tuning starting with what SFT actually is.

