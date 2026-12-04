# Custom Dataset

*AI Engineer › PyTorch › Data Loading* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/custom-dataset

The previous lesson covered TensorDataset pairing simple in-memory tensors. This lesson covers custom dataset building your own Dataset subclass for data that does not already exist neatly as tensors like image files stored on disk.

![Data that does not fit neatly into tensors like image files on disk custom dataset defining exactly how to load each example resulting in any data source made compatible with PyTorch's DataLoader](../images/custom-dataset/1785934218669-923186212.png)

*This is exactly what a custom dataset does: taking any real-world data source and defining exactly how to load and return each example.*

---

## 1. Introduction

### 1.1 What is it?

A custom dataset is a class you write subclassing PyTorch's Dataset defining exactly how many examples exist and how to load one specific example given its index.

### 1.2 Why does it exist?

Custom datasets exist because real-world data like image files on disk or text records in a database rarely arrives as ready-made tensors. A custom dataset defines exactly how to turn that raw data into something a model can use.

### 1.3 Why should you learn it?

This builds directly on TensorDataset covered in the previous lesson extending that same idea to handle any data source not just data already sitting in memory as tensors.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A librarian who knows exactly where every book is shelved and how to retrieve any specific one on request provides a reliable on-demand system. A custom dataset gives a model that same reliable on-demand access to any real data source.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A computer vision team had millions of image files on disk that would never fit in memory as a single tensor. A custom dataset that loaded and processed one image at a time on demand let training proceed efficiently without ever needing to load the whole dataset at once.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> TensorDataset covered in the previous lesson only works for data already sitting in memory as tensors. A custom dataset instead handles any data source useful whenever data is too large too complex or not yet in tensor form.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dataset | The base class in torch.utils.data that every map style dataset subclasses |
| __len__ | A method reporting the total number of examples in the dataset |
| __getitem__ | A method loading and returning one specific example given its index |
| Lazy loading | Loading each example on demand rather than all at once upfront |
| Transform | A function applied to each example inside __getitem__ such as resizing or normalising |
| IterableDataset | A different base class for streams where you cannot index example number i directly |

### 3.2 Fundamental principles

A custom dataset is a contract with two methods. __len__ tells the DataLoader how many indices exist. __getitem__ turns one index into one example. PyTorch does not care where the example comes from. It can be a file path read from disk or a row from a CSV or a record fetched from a database. As long as every call returns tensors of the same shape and type the DataLoader can batch them.

![TensorDataset covered earlier only working for data already in tensors compared with custom dataset loading and processing any data source on demand](../images/custom-dataset/1785934221276-854991921.png)

*This comparison shows exactly what a custom dataset unlocks: real-world data sources TensorDataset alone could never handle.*

### 3.3 Important components

- __init__ which stores cheap things such as file paths or row lists and the label mapping. It should not load all images or audio here.
- __len__ reporting exactly how many examples the dataset contains.
- __getitem__ loading one example and converting it to tensors. Any per example transform runs here.
- An optional transform argument so the same class can apply augmentation for training data and no augmentation for validation data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Subclass Dataset and define init.
> - Implement len to report the total number of examples.
> - Implement getitem to load and return one example by index.
> - The custom dataset is ready to feed a DataLoader like any other dataset.

### 4.2 Internal processing

When the DataLoader asks for example 7 it simply calls dataset[7] which runs your __getitem__ with index 7. This happens inside the main process or inside a worker process when num_workers is more than 0. Each worker gets its own copy of the dataset object. That is another reason to keep __init__ small: a dataset that stores only a list of paths is cheap to copy into every worker. The class above is called map style because it maps an index to an example. For data that only arrives as a stream such as rows from a message queue PyTorch offers IterableDataset where you write __iter__ instead of __getitem__.

![Subclassing Dataset and defining init implementing len to report the total number of examples implementing getitem to load and return one example by index custom dataset ready to feed a DataLoader like any other dataset](../images/custom-dataset/1785934223266-951736065.png)

*This flow is exactly the practical process behind writing and using a custom PyTorch dataset.*

### 4.3 Data flow

Reasons to build a custom dataset instead of relying on TensorDataset include handling data that does not already exist as tensors loading large data on demand rather than all at once and applying custom preprocessing or augmentation during loading.

![Why build a custom dataset instead of relying on TensorDataset including handling data that does not already exist as tensors loading large data on demand rather than all at once and applying custom preprocessing or augmentation during loading](../images/custom-dataset/1785934227163-521766743.png)

*Recognizing these benefits together is exactly what a developer needs to see why a custom dataset is essential for real-world large-scale data.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Real-world data like image files needing loading for training has a custom dataset defining how to find and load each example. A DataLoader calls that custom dataset to build batches efficiently letting the training loop receive correctly loaded batches every step.

![Real-world data like image files needing loading for training custom dataset defining how to find and load each example DataLoader calling the custom dataset to build batches efficiently training loop receives correctly loaded batches every step](../images/custom-dataset/1785934229121-774490915.png)

*This end-to-end view is exactly how a custom dataset fits into a real training pipeline handling genuine large-scale data sources.*

### 5.2 Component interaction

- The next lesson covers DataLoader turning any dataset into efficient shuffled training batches.
- This builds directly on TensorDataset covered in the previous lesson.
- TorchVision covered in the PyTorch Ecosystem module ships ready made image datasets and transforms that follow exactly the same __len__ and __getitem__ pattern.

### 5.3 Scalability considerations

Because only one example is read at a time memory use stays flat whether the folder holds a thousand images or ten million. The real limit becomes read speed. If __getitem__ reads from a slow network disk the GPU waits. Teams then pack small files into larger shards or cache decoded data so each read is cheap.

### 5.4 Where it fits in production

Production teams write custom datasets for nearly every real-world data source from image directories to database-backed records whenever data does not already exist as clean tensors.

---

## 6. Examples

### 6.1 Beginner example

Text data often sits in a CSV file. This dataset keeps the rows in memory as plain strings because they are small. It builds a word to id vocabulary once in __init__ and only turns one review into a padded tensor of token ids when that review is requested.

```python
import csv
import io
import torch
from torch.utils.data import Dataset

CSV_TEXT = """review,rating
Delivery was quick and the food was hot,5
Order arrived cold and late,1
Average taste but good packaging,3
"""

class ReviewDataset(Dataset):
    def __init__(self, csv_file, max_len=8):
        self.rows = list(csv.DictReader(csv_file))
        self.max_len = max_len
        words = sorted({w for r in self.rows for w in r["review"].lower().split()})
        self.vocab = {w: i + 1 for i, w in enumerate(words)}

    def __len__(self):
        return len(self.rows)

    def __getitem__(self, index):
        row = self.rows[index]
        ids = [self.vocab[w] for w in row["review"].lower().split()][: self.max_len]
        ids += [0] * (self.max_len - len(ids))
        x = torch.tensor(ids, dtype=torch.long)
        y = torch.tensor(1 if int(row["rating"]) >= 4 else 0, dtype=torch.long)
        return x, y

dataset = ReviewDataset(io.StringIO(CSV_TEXT))
print("Reviews:", len(dataset), "| Vocabulary size:", len(dataset.vocab))
x, y = dataset[1]
print("Token ids:", x.tolist(), "| Label:", y.item())
```

Running it prints:

```text
Reviews: 3 | Vocabulary size: 16
Token ids: [11, 2, 5, 1, 10, 0, 0, 0] | Label: 0
```

The label is 0 because the second review has a rating of 1. Every example comes out with exactly 8 ids so batching works without errors.

### 6.2 Intermediate example

Images are the classic case for a custom dataset. Here __init__ only collects file paths from a folder per class layout. __getitem__ opens one PNG with Pillow and converts it to a float tensor in channels first order. It applies an optional transform. The script creates six tiny images in a temporary folder so it runs anywhere.

```python
import tempfile
from pathlib import Path

import numpy as np
import torch
from PIL import Image
from torch.utils.data import DataLoader, Dataset

class ImageFolderDataset(Dataset):
    def __init__(self, root, transform=None):
        self.paths = sorted(Path(root).glob("*/*.png"))
        self.classes = sorted({p.parent.name for p in self.paths})
        self.class_to_idx = {name: i for i, name in enumerate(self.classes)}
        self.transform = transform

    def __len__(self):
        return len(self.paths)

    def __getitem__(self, index):
        path = self.paths[index]
        image = Image.open(path).convert("RGB")
        x = torch.from_numpy(np.array(image, dtype=np.float32) / 255.0).permute(2, 0, 1)
        if self.transform is not None:
            x = self.transform(x)
        y = self.class_to_idx[path.parent.name]
        return x, y

def flip_horizontally(x):
    return torch.flip(x, dims=[2])

with tempfile.TemporaryDirectory() as root:
    for label, shade in [("cat", 40), ("dog", 200)]:
        (Path(root) / label).mkdir()
        for i in range(3):
            pixels = np.full((32, 32, 3), shade + i, dtype=np.uint8)
            Image.fromarray(pixels).save(Path(root) / label / f"{i}.png")

    dataset = ImageFolderDataset(root, transform=flip_horizontally)
    print("Images found:", len(dataset), "| Classes:", dataset.class_to_idx)

    x, y = dataset[4]
    print("One image:", tuple(x.shape), "label", y)

    loader = DataLoader(dataset, batch_size=4, shuffle=False)
    images, labels = next(iter(loader))
    print("One batch:", tuple(images.shape), labels.tolist())
```

Running it prints:

```text
Images found: 6 | Classes: {'cat': 0, 'dog': 1}
One image: (3, 32, 32) label 1
One batch: (4, 3, 32, 32) [0, 0, 0, 1]
```

Each image becomes a tensor of shape (3, 32, 32) and the DataLoader stacks four of them into (4, 3, 32, 32). The folder name becomes the label through class_to_idx.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A computer vision team writes a custom dataset that loads millions of image files from cloud storage on demand applying resizing and normalization inside getitem letting training proceed without ever loading the full dataset into memory.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the smallest possible custom dataset. It wraps two Python lists and turns one item into tensors on request.

```python
import torch
from torch.utils.data import Dataset

# A simplified illustration of a custom dataset

class SimpleCustomDataset(Dataset):
    def __init__(self, values, labels):
        self.values = values
        self.labels = labels

    def __len__(self):
        return len(self.values)

    def __getitem__(self, index):
        x = torch.tensor([self.values[index]], dtype=torch.float32)
        y = torch.tensor(self.labels[index], dtype=torch.long)
        return x, y

if __name__ == "__main__":
    dataset = SimpleCustomDataset(values=[10, 20, 30], labels=[0, 1, 0])
    print("Dataset length:", len(dataset))

    for i in range(len(dataset)):
        x, y = dataset[i]
        print(f"Example {i}: value={x}, label={y}")
```

Running it prints:

```text
Dataset length: 3
Example 0: value=tensor([10.]), label=0
Example 1: value=tensor([20.]), label=1
Example 2: value=tensor([30.]), label=0
```

### 7.2 Code explanation

- __init__ stores the raw data the dataset will load examples from later.
- __len__ reports the total number of examples and __getitem__ converts one raw example into tensors on demand.
- Running this file confirms the dataset correctly reports its length and returns properly formatted examples.

### 7.3 Best coding practices

- Keep __init__ lightweight like storing file paths rather than loading all actual data upfront.
- Do the real potentially expensive loading and preprocessing work inside __getitem__ only when an example is actually requested.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch providing the base Dataset and IterableDataset classes in torch.utils.data.
- TorchVision covered in the PyTorch Ecosystem module providing ready datasets such as ImageFolder and CIFAR10 plus image transforms.
- Pillow and OpenCV for decoding images and pandas for reading tabular files inside __getitem__.
- Hugging Face datasets which can be converted to a PyTorch compatible format with its with_format method.

### 8.2 Frameworks

DataLoader covered in the next lesson works with any properly implemented custom dataset exactly as it would with TensorDataset.

### 8.3 Tools

Before training starts it is worth calling dataset[0] in a notebook and checking the shape and dtype and value range by hand. Displaying a few decoded images or printing a few decoded texts catches wrong labels and broken preprocessing early.

### 8.4 When to use each

Use a custom dataset for real-world data sources like files or databases and TensorDataset for simple already in-memory tensor data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A custom dataset handles data that does not already exist as tensors like files on disk.
- It loads large data on demand rather than requiring everything to fit in memory at once.

### 9.2 Drawbacks

- Writing a custom dataset takes more effort than using TensorDataset for simple cases.
- A poorly written getitem method doing too much expensive work can slow down training noticeably.

### 9.3 Trade-offs

A custom dataset trades some initial development effort for the flexibility to handle genuinely large or complex real-world data.

### 9.4 Common mistakes

- Loading all data eagerly inside __init__ instead of lazily inside __getitem__ defeating the purpose of on-demand loading.
- Returning images of different sizes from __getitem__ which makes the DataLoader fail with a stack error when it tries to batch them.
- Returning a NumPy array or Python list with the wrong dtype such as float64 instead of float32.
- Opening a database connection or file handle in __init__ and sharing it across worker processes which can break when num_workers is more than 0.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps init lightweight and does real loading work inside getitem keeping memory usage low for large datasets.

### 10.2 Optimization techniques

Expensive steps that do not change between epochs such as decoding a large JPEG and resizing it once can be done ahead of time and saved. Random augmentation must stay inside __getitem__ so each epoch sees a different variation.

### 10.3 Performance recommendations

Test a custom dataset's getitem method in isolation before wiring it into a full training loop confirming it returns correctly shaped data.

---

## 11. Real Company Usage

### 11.1 TorchVision ImageFolder

TorchVision's ImageFolder dataset uses the same idea as the example in 6.2. It reads a folder per class layout and stores only file paths and loads each image in __getitem__. Its source code is public and is a good reference.

### 11.2 TorchVision and TorchAudio built in datasets

Datasets such as CIFAR10 in TorchVision and LIBRISPEECH in TorchAudio are themselves subclasses of torch.utils.data.Dataset. Each one implements __len__ and __getitem__ exactly as you did here.

### 11.3 Hugging Face datasets

The Hugging Face datasets library stores data in Apache Arrow files on disk and reads rows lazily. Calling with_format with the torch option lets it return PyTorch tensors so it can be fed straight to a DataLoader.

### 11.4 Medical imaging

Projects that train on scans such as CT or MRI volumes nearly always write a custom dataset because each file is large and stored in special formats like DICOM or NIfTI. Open source libraries such as MONAI build their dataset classes on the same PyTorch Dataset base.

### 11.5 Large scale streaming

For training sets too big for a local disk teams use IterableDataset based loaders that stream sharded files from object storage. The open source WebDataset library is a well known example of this approach.

### 11.6 Database backed records

When training rows live in a database a custom dataset can store the list of primary keys in __init__ and fetch one record in __getitem__. In practice most teams export a snapshot to files first so training is repeatable and does not load the production database.

### 11.7 Production architecture

A typical setup has one custom dataset class per data source. It holds paths or ids in __init__ and loads and transforms one example in __getitem__. A DataLoader with several workers runs many __getitem__ calls in parallel.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small custom dataset wrapping a Python list and returning tensors on demand.

### 12.2 Step-by-step implementation

1. Create a custom Dataset subclass storing a list of numbers and a matching list of labels.
2. Implement len to report the total count and getitem to return tensors for one example.
3. Create an instance of the dataset and loop through printing each example.
4. Discuss why keeping init lightweight matters for a dataset with millions of examples.

### 12.3 Production-ready approach

A production-ready approach keeps init lightweight does real work inside getitem and tests the dataset in isolation before full training.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a custom dataset returning inconsistent shapes or types across different examples causing a confusing error only when batching happens.

### 13.2 Debugging techniques

When a DataLoader built from a custom dataset fails test getitem directly on a few indices to confirm consistent correctly shaped output.

### 13.3 Monitoring

Monitor how long getitem takes to execute since a slow custom dataset can become the bottleneck in an otherwise fast training pipeline.

### 13.4 Logging

Log any errors encountered while loading a specific example supporting debugging of a rare malformed data file.

### 13.5 Security

Paths built from user supplied names should be checked so a dataset cannot read files outside its data folder. Credentials for cloud storage or databases should come from environment variables or a secrets manager and never be hard coded inside the dataset class.

### 13.6 Cost optimization

A custom dataset that reads only what it needs avoids renting a machine with enough RAM for the whole dataset. Pre processing heavy steps once and caching them also saves CPU time across many epochs.

---

## 14. Summary

### 14.1 Key takeaways

- A custom dataset subclasses Dataset implementing len and getitem for any data source.
- It handles data that does not already exist as tensors loading examples lazily on demand.
- It scales to very large datasets that would never fit comfortably in memory as tensors.

### 14.2 Important points to remember

- Keep init lightweight doing real loading work inside getitem instead.
- Test getitem in isolation before wiring the dataset into a full training loop.
- The next lesson covers DataLoader turning any dataset into efficient shuffled training batches.

### 14.3 Quick revision

A custom dataset defines exactly how to load any real-world data source one example at a time making it compatible with PyTorch's DataLoader. The next lesson covers DataLoader turning any dataset into efficient shuffled training batches.

