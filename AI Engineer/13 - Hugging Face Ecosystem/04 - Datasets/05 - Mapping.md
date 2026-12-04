# Mapping

*AI Engineer › Hugging Face Ecosystem › Datasets* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/mapping

The previous lesson covered dataset processing with rename and filter and shuffle and set_format and briefly used map for tokenization. This lesson covers map in depth: how the function receives rows or batches and how batched mode can change the number of rows and how caching and multiprocessing work.

![A custom transformation needed for every example in a dataset map applying that transformation consistently and efficiently resulting in every example transformed identically at genuine scale](../images/mapping/1785939252744-650082437.png)

*This is exactly what map does: taking a custom transformation and applying it consistently efficiently across every single example in a dataset.*

---

## 1. Introduction

### 1.1 What is it?

Dataset.map applies a Python function to every row of a Dataset or to every split of a DatasetDict. The function returns a dictionary. Keys that already exist replace those columns and new keys add columns. With batched=True the function receives a dictionary of lists holding up to batch_size rows (1,000 by default) and returns a dictionary of lists.

### 1.2 Why does it exist?

A plain Python loop over a dataset gives you a list of dictionaries that you must turn back into a dataset yourself. It is not cached and it calls the tokenizer one text at a time. map writes the result straight to an Arrow cache file and reuses it on the next run. In batched mode it hands the fast Rust tokenizer 1,000 texts at a time.

### 1.3 Why should you learn it?

Tokenizing a training set and creating labels and chunking long documents and building prompts for fine tuning are all done with map. You will use it in every training lesson that follows.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A factory assembly line applying the exact same precise step to every single item passing through guarantees consistent quality far more reliably than a person doing it by hand each time. map gives dataset transformation that same consistent reliable automated process.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team tokenized a large review dataset in a Python loop and saved the result to a pickle file. Every change to max_length meant rerunning the loop and the pickle was out of sync with the raw data twice. Moving the step to map with batched=True made it faster and the cache fingerprint now reruns it automatically only when the function or its settings change.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The previous lesson showed the column and row methods that need no custom code. map is the general tool for everything else: any transformation you can write as a Python function.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Map function | A function that takes a row (dict) or batch (dict of lists) and returns a dict of new or updated columns |
| batched=True | Pass batch_size rows (1,000 by default) per call as lists instead of one row |
| remove_columns | Columns to drop after mapping. Needed when a batched function returns a different number of rows |
| with_indices | Also pass the row index to the function |
| num_proc | Number of processes to run the function in parallel |
| fn_kwargs | Extra keyword arguments passed to the function |
| Cache fingerprint | A hash of the input dataset and function and arguments. If it matches an earlier run the cached result is loaded |

### 3.2 Fundamental principles

In normal mode one row goes in and one row comes out. In batched mode a batch of N rows goes in and any number of rows can come out as long as every returned column has the same length. That is how one long document becomes several chunks. When the row count changes you must drop the old columns with remove_columns because they no longer line up with the new rows.

![Writing a manual Python loop over a dataset being slow and easy to get wrong compared with the map method applying a function efficiently built specifically for this exact purpose](../images/mapping/1785939254647-381625982.png)

*This comparison shows exactly why map matters: purpose-built reliable efficient transformation instead of an easy-to-get-wrong manual loop.*

### 3.3 Important components

- The function itself which must return a dictionary.
- batched and batch_size which decide whether the function sees one row or a list of rows.
- remove_columns which drops input columns that are no longer needed.
- num_proc which splits the dataset into shards processed in parallel.
- The cache which stores the result in an Arrow file named by the fingerprint.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write the function and test it on ds[:3] which is already a batch as a dict of lists.
> - Call map with batched=True when the function can handle lists.
> - Pass remove_columns for columns you no longer need.
> - Print the result and one row then reuse the cached result on the next run.

### 4.2 Internal processing

map computes a fingerprint from the input dataset fingerprint and a hash of your function and its arguments. If a cache file with that fingerprint exists it is loaded straight away. Otherwise map iterates over the data in batches and calls your function and writes the returned columns to a new Arrow file. If the function cannot be hashed (for example it uses an object that cannot be pickled) map warns and uses a random fingerprint so caching stops working for that step.

![Defining a function describing how to transform one example calling dataset.map passing that function directly map applying the function across every example optionally in batches new dataset returned with every example transformed consistently](../images/mapping/1785939256415-121148449.png)

*This flow is exactly the practical process behind using map to transform a real dataset.*

### 4.3 Data flow

Rows flow from the memory mapped Arrow table into your function as Python objects and back out as new Arrow columns. With num_proc set to 4 the dataset is cut into 4 shards and each process maps its shard and writes its own cache file and the shards are then joined. The original dataset is never modified.

![Why use map instead of a manual Python loop including running dramatically faster especially with batched processing guaranteeing the exact same transformation applies to every example and integrating directly with caching avoiding repeated recomputation](../images/mapping/1785939258222-3843605.png)

*Recognizing these benefits together is exactly what a developer needs to see why map is the standard essential tool for dataset transformation.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a training project map usually appears two or three times. One map cleans or reformats text. One map tokenizes. A third may chunk long documents or build labels. Each is cached separately so changing the tokenizer setting reruns only the tokenization step.

![A dataset needing a custom transformation applied at scale map applying a defined function consistently across every example transformed dataset produced efficiently with results cached for reuse consistently transformed data ready for training or further processing](../images/mapping/1785939259849-740121559.png)

*This end-to-end view is exactly how map fits into a real large-scale dataset transformation pipeline.*

### 5.2 Component interaction

- The previous lesson covered dataset processing and introduced map for tokenization.
- The next lesson covers streaming datasets where map is applied lazily as rows are read.
- The batch tokenization lesson in the Tokenizers module explained why passing lists to the tokenizer is faster which is what batched=True does.

### 5.3 Scalability considerations

For millions of rows use batched=True and num_proc. Fast tokenizers already use several threads inside one call so num_proc gives the biggest gain for pure Python functions. Keep the cache on a disk with enough free space because each map writes a full new Arrow file.

### 5.4 Where it fits in production

Production pipelines run their map steps once and save the result with save_to_disk or push_to_hub. Training jobs then load the processed data and start immediately.

---

## 6. Examples

### 6.1 Beginner example

Add derived columns with a row level function. with_indices passes the row number as a second argument. The output is from a real run.

```python
from datasets import Dataset

orders = Dataset.from_dict({
    "text": ["Biryani arrived hot", "Driver could not find the address in Andheri", "Great"],
})

def add_stats(row, idx):
    return {"n_words": len(row["text"].split()), "row_id": f"ord-{idx}"}

orders = orders.map(add_stats, with_indices=True)
print(orders.column_names)
for row in orders:
    print(row)
```

```text
['text', 'n_words', 'row_id']
{'text': 'Biryani arrived hot', 'n_words': 3, 'row_id': 'ord-0'}
{'text': 'Driver could not find the address in Andheri', 'n_words': 8, 'row_id': 'ord-1'}
{'text': 'Great', 'n_words': 1, 'row_id': 'ord-2'}
```

### 6.2 Intermediate example

Compare row by row and batched tokenization on 8,530 reviews. load_from_cache_file=False forces both runs to compute. Your timings will differ by machine. Batched mode was almost 3x faster here and gives exactly the same IDs.

```python
import time
from datasets import load_dataset
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
train = load_dataset("cornell-movie-review-data/rotten_tomatoes", split="train")

def tokenize_one(row):
    return tokenizer(row["text"], truncation=True, max_length=64)

def tokenize_batch(batch):
    return tokenizer(batch["text"], truncation=True, max_length=64)

start = time.perf_counter()
one = train.map(tokenize_one, load_from_cache_file=False)
one_s = time.perf_counter() - start

start = time.perf_counter()
many = train.map(tokenize_batch, batched=True, load_from_cache_file=False)
many_s = time.perf_counter() - start

print(f"One row per call : {one_s:.2f} s")
print(f"1,000 rows per call: {many_s:.2f} s")
print("Same input_ids:", one["input_ids"] == many["input_ids"])
```

```text
One row per call : 0.57 s
1,000 rows per call: 0.20 s
Same input_ids: True
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team fine tuning a support chatbot keeps raw conversations in a Hub dataset. One map step turns each conversation into a prompt string with the tokenizer's chat template. A second batched map tokenizes the prompts with num_proc=8. Both steps are cached so experiments that only change training settings skip preprocessing entirely.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below splits long IMDB reviews into overlapping windows of 128 tokens. One review can become several rows so remove_columns is required. overflow_to_sample_mapping tells you which review each chunk came from so the label can be copied to every chunk. The output is from a real run.

```python
from datasets import load_dataset
from transformers import AutoTokenizer

tokenizer = AutoTokenizer.from_pretrained("google-bert/bert-base-uncased")
reviews = load_dataset("stanfordnlp/imdb", split="train[:200]")

def chunk(batch):
    enc = tokenizer(
        batch["text"],
        truncation=True,
        max_length=128,
        stride=32,
        return_overflowing_tokens=True,
    )
    source = enc.pop("overflow_to_sample_mapping")
    enc["label"] = [batch["label"][i] for i in source]
    return enc

chunks = reviews.map(chunk, batched=True, remove_columns=reviews.column_names)
print("Reviews:", reviews.num_rows, "-> chunks:", chunks.num_rows)
print(chunks.column_names)
print("Longest chunk:", max(len(ids) for ids in chunks["input_ids"]))
```

```text
Reviews: 200 -> chunks: 673
['label', 'input_ids', 'token_type_ids', 'attention_mask']
Longest chunk: 128
```

### 7.2 Code explanation

- return_overflowing_tokens=True makes the tokenizer return every 128 token window instead of only the first one. stride=32 makes neighbouring windows overlap by 32 tokens so no sentence is cut without context.
- overflow_to_sample_mapping lists the source review of each window and is used to copy labels.
- 200 reviews became 673 rows. Because the row count changed remove_columns=reviews.column_names drops text and the old label column which would no longer line up.
- The same pattern is used for question answering and for long document classification.

### 7.3 Best coding practices

- Test the function on ds[:3] before mapping the whole dataset.
- Use batched=True whenever the function can work on lists.
- Always pass remove_columns when the number of rows changes.
- Keep functions free of global state and random calls so the cache fingerprint is stable.
- Give long steps a desc so the progress bar says what is running.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Datasets provides map on Dataset and DatasetDict and IterableDataset.
- Transformers tokenizers are the most common thing called inside a map function.
- multiprocess is the library Datasets uses for num_proc.

### 8.2 Frameworks

The Trainer API expects a tokenized dataset. The usual pattern is a batched map for tokenization followed by a data collator that pads each training batch.

### 8.3 Tools

Set the desc argument for readable progress bars. Use ds.cache_files and ds.cleanup_cache_files() to see and clear the cache files map created.

### 8.4 When to use each

Use map for any custom transformation. Use filter for removing rows and rename_column or cast_column for simple column changes because they are clearer and cheaper. Use a batched map whenever a library call such as a tokenizer accepts lists.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Batched mode is much faster for tokenizers and NumPy style code.
- Results are cached and reused automatically.
- Batched mode can change the number of rows which makes chunking and data augmentation easy.

### 9.2 Drawbacks

- Each map writes a full new Arrow file which uses disk space.
- Functions that cannot be hashed disable caching for that step.
- num_proc adds process start up cost and can be slower on small datasets.

### 9.3 Trade-offs

map trades disk space for speed and reproducibility. The cache files cost space but make reruns instant.

### 9.4 Common mistakes

- Returning a different number of rows without remove_columns which raises an error about column lengths.
- Writing a batched function as if it receives a single string.
- Using a random number generator inside map without a seed so results differ between runs.
- Changing code that the function calls and not seeing the change because the cache was reused. Use load_from_cache_file=False while debugging.

---

## 10. Best Practices

### 10.1 Industry standards

Teams test map functions on a tiny slice and keep them small and pure. They save processed datasets so training jobs never repeat preprocessing.

### 10.2 Optimization techniques

Use batched=True and a sensible batch_size and add num_proc for slow Python functions. Avoid creating heavy objects such as tokenizers inside the function. Create them once outside.

### 10.3 Performance recommendations

Rely on the cache for repeated runs and clear it with cleanup_cache_files when disk space runs low.

---

## 11. Real Company Usage

### 11.1 Hugging Face course

The Hugging Face LLM course tokenizes every fine tuning dataset with a batched map and explains why batched mode is faster.

### 11.2 Transformers examples

The official run_glue.py and run_qa.py scripts use batched map for tokenization. The question answering script uses the same overflow and stride pattern shown in this lesson.

### 11.3 TRL

Hugging Face's TRL trainers apply chat templates and tokenization to datasets with map before training.

### 11.4 FineWeb

Hugging Face's datatrove library which processed FineWeb follows the same idea at larger scale with pipelines of filter and map style steps over sharded data.

### 11.5 Sentence Transformers

Sentence Transformers training examples prepare their datasets with Dataset.map before passing them to its trainer.

### 11.6 Language model pretraining

The run_clm.py example tokenizes text and then uses a second batched map to concatenate and cut it into fixed length blocks which changes the number of rows just like chunking here.

### 11.7 Production architecture

A typical pipeline runs a cleaning map then a tokenizing map then an optional chunking map. Each step is cached and the final dataset is saved and versioned for training.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a chunked and tokenized dataset ready for long document classification.

### 12.2 Step-by-step implementation

1. Load 500 IMDB reviews and count tokens per review with a batched map.
2. Chunk reviews longer than 128 tokens with stride 32 and copy labels using overflow_to_sample_mapping.
3. Compare row counts before and after and confirm remove_columns was needed.
4. Time the batched map with and without num_proc=4.
5. Run the script twice and confirm the second run loads from the cache.

### 12.3 Production-ready approach

A production ready approach keeps each map step small and tested and cached. It sets desc for clear logs and saves the final dataset for training jobs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is ArrowInvalid or a column length mismatch error after a batched map that returns more rows than it received. The fix is remove_columns for every original column that is not returned.

### 13.2 Debugging techniques

Run the function directly on ds[:3] and print what it returns. Check that every returned list has the same length. Set load_from_cache_file=False while debugging so a stale cache does not hide your fix.

### 13.3 Monitoring

Watch map throughput in the progress bar and the size of cache files. A sudden slowdown often means batched mode was dropped by mistake.

### 13.4 Logging

Log the arguments of each map step such as max_length and stride along with the dataset fingerprint.

### 13.5 Security

Do not call external APIs with sensitive data inside map without approval. Every row will be sent.

### 13.6 Cost optimization

Batched mode and cached results save CPU time. Saving the processed dataset saves it again for every later training job.

---

## 14. Summary

### 14.1 Key takeaways

- map applies a function to every row or batch and returns a new cached dataset.
- batched=True passes dicts of lists and is much faster for tokenizers.
- Batched functions can change the row count when paired with remove_columns.

### 14.2 Important points to remember

- Test the function on ds[:3] first.
- Keep functions pure so caching works.
- The next lesson covers streaming datasets.

### 14.3 Quick revision

map applies your function to every row or batch of a dataset and caches the result. Use batched=True for speed and remove_columns when the row count changes and num_proc for slow Python code. The next lesson covers streaming datasets.

