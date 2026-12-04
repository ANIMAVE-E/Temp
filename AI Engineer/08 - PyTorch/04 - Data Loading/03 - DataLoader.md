# DataLoader

*AI Engineer › PyTorch › Data Loading* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/dataloader

The previous lesson covered building a custom dataset. This lesson covers DataLoader PyTorch's tool for wrapping any dataset whether TensorDataset or a custom one into efficient shuffled batched groups ready for a training loop.

![A dataset returning one example at a time DataLoader wrapping it to serve shuffled batched groups resulting in training loop fed efficient batches every step](../images/dataloader/1785934313731-584167334.png)

*This is exactly what DataLoader does: taking a dataset that returns one example at a time and serving it up as efficient shuffled batches instead.*

---

## 1. Introduction

### 1.1 What is it?

DataLoader wraps any PyTorch dataset and turns it into an iterable of batches. It picks the order of indices (shuffled or not). It calls the dataset once per index and stacks the results into batch tensors. It can also run that loading work in parallel worker processes so the model does not wait for data.

### 1.2 Why does it exist?

DataLoader exists because manually shuffling and batching a dataset by hand every epoch is repetitive error-prone and misses the parallel loading speedups DataLoader handles automatically.

### 1.3 Why should you learn it?

This builds directly on TensorDataset and custom dataset both covered earlier in this module turning either one into the actual batches a training loop needs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant kitchen that groups and preps orders in efficient batches rather than handling every single dish one at a time from scratch serves customers far faster. DataLoader gives model training that same efficient batched serving.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An early training script manually looped through a dataset one example at a time without shuffling or batching making training both extremely slow and prone to the model learning the data's original order by mistake. Switching to DataLoader fixed both issues immediately speeding up training and improving results.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> TensorDataset and a custom dataset both covered earlier define how to access one example at a time. DataLoader is what turns that into the actual shuffled batched stream of data a real training loop needs to run efficiently.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Batch size | How many examples are grouped together into one batch |
| Shuffle | Drawing a fresh random order of indices at the start of every epoch |
| Sampler | The object that decides the order of indices. shuffle=True simply uses a RandomSampler |
| Collate function | The function that combines a list of single examples into one batch. The default one stacks tensors |
| num_workers | How many extra processes load data in parallel. 0 means everything runs in the main process |
| drop_last | Whether to throw away the final smaller batch when the dataset size is not divisible by the batch size |

### 3.2 Fundamental principles

DataLoader splits the job into three small parts. A sampler produces indices. The DataLoader groups those indices into lists of batch_size. For each list it calls dataset[i] for every index and passes the results to the collate function which stacks them into tensors. With 10 examples and a batch size of 4 you get three batches of sizes 4 and 4 and 2 unless drop_last=True removes the last one.

![Manually looping and batching a dataset by hand being slow and repetitive compared with DataLoader batching shuffling and even parallelizing loading automatically](../images/dataloader/1785934316618-132611985.png)

*This comparison shows exactly why DataLoader matters: replacing repetitive error-prone manual work with a fast automatic well-tested process.*

### 3.3 Important components

- Batch size controlling how many examples are grouped into each training batch.
- Shuffle randomizing example order every epoch to improve training quality.
- Parallel workers loading data using multiple processes to keep training from waiting on data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Wrap a dataset in a DataLoader with a chosen batch size.
> - DataLoader shuffles example order each epoch.
> - It groups examples into fixed-size batches automatically.
> - The training loop iterates over ready-made batches each step.

### 4.2 Internal processing

When you write for x, y in loader Python calls iter(loader). With num_workers=0 the main process fetches each batch itself when asked. With num_workers greater than 0 PyTorch starts that many worker processes. Each worker gets a copy of the dataset and whole batches are handed out to the workers in turn. The workers load batches ahead of time (prefetch_factor batches each which is 2 by default) and send them back through a queue so the next batch is usually ready when the training step finishes.

![Wrapping a dataset in a DataLoader with a chosen batch size DataLoader shuffling example order each epoch grouping examples into fixed-size batches automatically training loop iterates over ready-made batches each step](../images/dataloader/1785934320168-868591835.png)

*This flow is exactly the practical process behind using DataLoader to serve batches during training.*

### 4.3 Data flow

Reasons to use DataLoader instead of manually batching data include automatically shuffling data each epoch for better training grouping examples into batches without manual index math and loading data in parallel speeding up the overall training pipeline.

![Why use DataLoader instead of manually batching data including automatically shuffling data each epoch for better training grouping examples into batches without manual index math and loading data in parallel speeding up the overall training pipeline](../images/dataloader/1785934323133-806482934.png)

*Recognizing these benefits together is exactly what a developer needs to see why DataLoader is used in essentially every PyTorch training script.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A dataset needing to feed a training loop efficiently has a DataLoader wrap it with batch size and shuffle settings. Worker processes load and batch examples in parallel letting the training loop receive a steady stream of ready batches every step.

![A dataset needing to feed a training loop efficiently DataLoader wrapping the dataset with batch size and shuffle settings worker processes loading and batching examples in parallel training loop receives a steady stream of ready batches every step](../images/dataloader/1785934325207-962914097.png)

*This end-to-end view is exactly how DataLoader fits into a real efficient training pipeline.*

### 5.2 Component interaction

- The next lesson covers batch processing understanding exactly how a batch moves through a model.
- This builds directly on TensorDataset and custom dataset both covered earlier in this module.
- It also connects to the training loop covered in the Training Pipeline module that iterates directly over a DataLoader every epoch.

### 5.3 Scalability considerations

More workers help only while data loading is the bottleneck. A common starting point is a few workers per GPU and then measuring. Too many workers compete for CPU cores and RAM since each holds its own dataset copy. On macOS and Windows workers are started with spawn so your script must keep its training code under if __name__ == "__main__" or it will fail.

### 5.4 Where it fits in production

Every production training pipeline uses a DataLoader tuned with an appropriate batch size and worker count for its specific hardware and dataset.

---

## 6. Examples

### 6.1 Beginner example

This example shows the default order with shuffle=False and what drop_last does to the last partial batch.

```python
import torch
from torch.utils.data import TensorDataset, DataLoader

dataset = TensorDataset(torch.arange(10.0).unsqueeze(1), torch.arange(10))

plain = DataLoader(dataset, batch_size=4, shuffle=False)
print("shuffle=False:", [y.tolist() for _, y in plain])

dropped = DataLoader(dataset, batch_size=4, shuffle=False, drop_last=True)
print("drop_last=True:", [y.tolist() for _, y in dropped])

x_batch, y_batch = next(iter(plain))
print("First batch shapes:", tuple(x_batch.shape), tuple(y_batch.shape))
```

Running it prints:

```text
shuffle=False: [[0, 1, 2, 3], [4, 5, 6, 7], [8, 9]]
drop_last=True: [[0, 1, 2, 3], [4, 5, 6, 7]]
First batch shapes: (4, 1) (4,)
```

### 6.2 Intermediate example

Here a custom dataset reports which worker process loaded each example. With two workers and shuffle=False batches go to workers 0 and 1 in turn. persistent_workers=True keeps the workers alive between epochs and pin_memory speeds up copying to a GPU so it is enabled only when CUDA is available.

```python
import torch
from torch.utils.data import DataLoader, Dataset, get_worker_info

class SquaresDataset(Dataset):
    def __len__(self):
        return 8

    def __getitem__(self, index):
        info = get_worker_info()
        worker_id = info.id if info is not None else -1
        return torch.tensor([float(index * index)]), worker_id

if __name__ == "__main__":
    loader = DataLoader(
        SquaresDataset(),
        batch_size=2,
        shuffle=False,
        num_workers=2,
        persistent_workers=True,
        pin_memory=torch.cuda.is_available(),
    )
    for values, workers in loader:
        print("values", values.squeeze(1).tolist(), "loaded by worker", workers.tolist())
```

Running it prints:

```text
values [0.0, 1.0] loaded by worker [0, 0]
values [4.0, 9.0] loaded by worker [1, 1]
values [16.0, 25.0] loaded by worker [0, 0]
values [36.0, 49.0] loaded by worker [1, 1]
```

The training loop still receives the batches in the correct order even though two processes loaded them.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A large-scale training pipeline uses a DataLoader with several parallel workers to keep a GPU continuously fed with data ensuring the expensive GPU never sits idle waiting for the next batch to load.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example. Passing a seeded torch.Generator makes the shuffle repeatable which is useful for debugging. Notice that each epoch still gets a different order.

```python
import torch
from torch.utils.data import TensorDataset, DataLoader

def build_dataloader(features, labels, batch_size, seed):
    dataset = TensorDataset(features, labels)
    generator = torch.Generator().manual_seed(seed)
    return DataLoader(dataset, batch_size=batch_size, shuffle=True, generator=generator)

if __name__ == "__main__":
    features = torch.arange(20.0).reshape(10, 2)
    labels = torch.arange(10)

    loader = build_dataloader(features, labels, batch_size=4, seed=42)
    print("Batches per epoch:", len(loader))

    for epoch in range(2):
        for batch_index, (x_batch, y_batch) in enumerate(loader):
            print(f"Epoch {epoch} batch {batch_index}: features shape={tuple(x_batch.shape)} labels={y_batch.tolist()}")
```

Running it prints:

```text
Batches per epoch: 3
Epoch 0 batch 0: features shape=(4, 2) labels=[6, 5, 4, 0]
Epoch 0 batch 1: features shape=(4, 2) labels=[8, 9, 2, 1]
Epoch 0 batch 2: features shape=(2, 2) labels=[3, 7]
Epoch 1 batch 0: features shape=(4, 2) labels=[3, 6, 5, 8]
Epoch 1 batch 1: features shape=(4, 2) labels=[9, 4, 2, 0]
Epoch 1 batch 2: features shape=(2, 2) labels=[7, 1]
```

### 7.2 Code explanation

- DataLoader wraps the TensorDataset and handles shuffling and batching.
- len(loader) is the number of batches per epoch which is 3 here because 10 examples in groups of 4 leave a last batch of 2.
- shuffle=True draws a new order every epoch. The seeded generator makes those orders the same every time you run the script.

### 7.3 Best coding practices

- Always shuffle training data and typically leave validation and test data unshuffled for consistency.
- Tune batch size and num_workers based on available memory and CPU cores for the best training speed.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing DataLoader directly in torch.utils.data.
- PyTorch Lightning covered in the PyTorch Ecosystem module lets you define train_dataloader and val_dataloader methods and calls them for you.
- The Hugging Face Trainer builds its DataLoaders internally from the dataset and collator you pass in.

### 8.2 Frameworks

Every training loop covered in the Training Pipeline module iterates directly over a DataLoader to process one batch at a time.

### 8.3 Tools

The PyTorch profiler covered in the Production PyTorch module shows how much of each step is spent waiting for data. A quick manual check is to time one epoch with the model call removed. If that alone is slow the DataLoader is the bottleneck.

### 8.4 When to use each

Always wrap a dataset in a DataLoader before training using shuffle for training data and no shuffle for validation or test data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- DataLoader automatically shuffles data each epoch improving training quality.
- It groups examples into batches and can load data in parallel both speeding up training significantly.

### 9.2 Drawbacks

- Every worker holds its own copy of the dataset so many workers on a large in-memory dataset can use a lot of RAM.
- Worker processes add start up time at the beginning of each epoch unless persistent_workers=True.
- An overly large batch size can exceed GPU memory causing an out-of-memory error.

### 9.3 Trade-offs

DataLoader settings like batch size and worker count trade memory usage and CPU load against training speed requiring some tuning for a specific machine.

### 9.4 Common mistakes

- Forgetting to shuffle training data risking the model learning a pattern from the order of the file.
- Shuffling the validation loader which is harmless for the numbers but makes debugging harder.
- Running num_workers greater than 0 on macOS or Windows without the if __name__ == "__main__" guard.
- Using random numbers from NumPy inside __getitem__ without seeding per worker which on older setups could give every worker the same augmentation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always shuffles training data tunes batch size and worker count to available hardware and profiles data loading speed when training seems slow.

### 10.2 Optimization techniques

Increase num_workers gradually while monitoring training speed finding the point where more workers stop helping on your specific machine.

### 10.3 Performance recommendations

Start with the largest batch size that fits in GPU memory and that still trains well. Then raise num_workers step by step and watch GPU utilisation. When it stops going up adding more workers will not help.

---

## 11. Real Company Usage

### 11.1 PyTorch reference training scripts

The official TorchVision reference scripts for image classification build their training DataLoader with shuffling and several workers and pin_memory. They are public on GitHub and are a good real example of sensible settings.

### 11.2 PyTorch Lightning

Lightning asks you to return DataLoaders from train_dataloader and val_dataloader and handles moving batches to the right device. It also warns when num_workers looks too low for the machine.

### 11.3 Hugging Face Trainer

The Trainer creates its own DataLoader using arguments such as per_device_train_batch_size and dataloader_num_workers. Under the hood it is the same torch.utils.data.DataLoader.

### 11.4 Distributed training

When training on several GPUs each process gets a DataLoader with a DistributedSampler so every GPU sees a different slice of the data. This is covered in the distributed training lesson of the Model Optimization module.

### 11.5 Kaggle and research notebooks

Almost every PyTorch notebook on Kaggle or in research code repositories follows the same pattern: a Dataset class and a DataLoader for training with shuffle=True and one for validation without shuffling.

### 11.6 Data loading benchmarks

The PyTorch documentation and performance tuning guide recommend using workers and pin_memory to overlap data loading with GPU compute. These are the two settings people tune first when a GPU sits idle.

### 11.7 Production architecture

A typical production architecture tunes DataLoader settings specifically for its training hardware ensuring GPUs stay continuously fed with data during large-scale training runs.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small DataLoader wrapping a sample dataset and inspect its batches.

### 12.2 Step-by-step implementation

1. Create a TensorDataset from a sample features and labels tensor.
2. Wrap it in a DataLoader with a chosen batch size and shuffle enabled.
3. Iterate over the DataLoader and print the shape of each batch.
4. Discuss what would change if shuffle were set to false instead.

### 12.3 Production-ready approach

A production-ready approach shuffles training data tunes batch size and worker count carefully and profiles data loading speed to confirm it is not a bottleneck.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a batch size too large for available memory causing an out-of-memory error partway through training.

### 13.2 Debugging techniques

When training runs out of memory unexpectedly reduce the DataLoader's batch size and confirm training proceeds correctly at a smaller scale.

### 13.3 Monitoring

Monitor how much time each training step spends waiting on data versus computing revealing whether the DataLoader is a bottleneck.

### 13.4 Logging

Log the batch size and worker count used for a training run supporting reproducibility and later performance comparison.

### 13.5 Security

Worker processes inherit the environment of the main process. Keep secrets such as cloud keys in environment variables rather than printing them in dataset code and avoid logging raw examples that contain personal data while debugging a DataLoader.

### 13.6 Cost optimization

A GPU that waits for data still costs money by the hour. If profiling shows the GPU idle between steps more workers or faster storage usually give a bigger saving than a faster GPU.

---

## 14. Summary

### 14.1 Key takeaways

- DataLoader wraps any dataset automatically shuffling and batching examples for training.
- Parallel workers can load data faster keeping an expensive GPU from sitting idle.
- Batch size and worker count both need tuning for the specific hardware being used.

### 14.2 Important points to remember

- Always shuffle training data but typically not validation or test data.
- Tune batch size and worker count to your available hardware.
- The next lesson covers batch processing understanding exactly how a batch moves through a model.

### 14.3 Quick revision

DataLoader wraps any dataset automatically shuffling and batching examples keeping a training loop fed efficiently every step. The next lesson covers batch processing understanding exactly how a batch moves through a model.

