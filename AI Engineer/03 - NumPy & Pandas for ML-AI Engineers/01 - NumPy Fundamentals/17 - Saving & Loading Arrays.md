# Saving & Loading Arrays

*AI Engineer › NumPy & Pandas for ML/AI Engineers › NumPy Fundamentals* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/saving-loading-arrays

Picture this. You spend ten minutes building a giant embedding matrix or running a preprocessing pipeline that cleans tokenizes and normalizes a huge dataset. It finally finishes. Then you restart your script or your notebook kernel crashes or you close your laptop for the night. NumPy does not remember any of it. Every array you built lives only in memory and the moment the process ends it is gone. You are back to square one waiting through the same ten minutes all over again.

![Saving & Loading Arrays](../images/saving-loading-arrays/1785441973622-173619079.png)

*Recomputing from scratch every time versus loading a cached array in milliseconds.*

This lesson is about closing that gap. NumPy gives you a handful of simple functions for writing an array to disk and reading it back later exactly as it was dtype and shape and all. You will reach for this constantly: caching an expensive intermediate result so you never recompute it twice saving a trained embedding matrix so a separate serving script can load it instantly or handing a processed dataset to a teammate on a different machine without making them rerun your entire pipeline.

![Saving & Loading Arrays](../images/saving-loading-arrays/1785441973622-129349571.png)

*One saved file reused by other scripts and other machines no recomputation needed.*

By the end of this lesson you will know four different ways to persist a NumPy array when each one actually makes sense and how to build a simple caching pattern you can drop into almost any project.

---

## 1. The Single Array Format: .npy

When you only need to save one array NumPy has a dedicated binary format for exactly that job and the file extension is .npy. Under the hood it stores three things together in one file: the raw bytes of your array its dtype and its shape. Nothing is left to guess. When you load the file back NumPy reconstructs the array with the exact same numbers the exact same precision and the exact same shape you started with.

---

### 1.1 np.save Writing a File

Saving an array to a .npy file takes exactly one function call. You pass a filename and the array and NumPy handles the rest.

```python
import numpy as np

rng = np.random.default_rng(0)
embeddings = rng.random((1000, 768), dtype=np.float32)
np.save("embeddings.npy", embeddings)   # about 3 MB: 1000 * 768 * 4 bytes plus a small header
```

If the filename you pass does not already end in .npy NumPy quietly appends it for you. The file that lands on disk is a compact binary blob not something you would want to open in a text editor but that compactness is exactly why it is fast to write and fast to read.

![np.save Writing a File](../images/saving-loading-arrays/1785441973623-940217732.png)

*np.save takes whatever array is in memory and writes it straight to a single binary file.*

---

### 1.2 np.load Reading It Back

Reading the array back is just as short. Point np.load at the file and you get an array indistinguishable from the one you saved.

```python
import numpy as np

embeddings = np.load("embeddings.npy")
print(embeddings.shape, embeddings.dtype)
# (1000, 768) float32
```

Notice there is no step where you tell NumPy what shape to expect or what dtype the numbers should be. The .npy file already carries that information inside it so np.load figures it out automatically every single time.

![np.load Reading It Back](../images/saving-loading-arrays/1785441973623-175518035.png)

*np.load reconstructs the array with the same shape and dtype it had before saving no guessing involved.*

---

### 1.3 Why .npy Has No Ambiguity

Compare this to writing numbers into a plain text file. If you save the value 0.1 as text and load it back was it a float32 or a float64? Was the original array shaped as a flat list of 100 numbers or as a 10 by 10 grid? Text alone cannot answer those questions unless you write extra bookkeeping code yourself. The .npy format sidesteps the entire problem by storing dtype and shape as part of the file right next to the data.

- The exact dtype is preserved so an int8 array stays int8 and a float64 array stays float64 never silently upgraded or downgraded.
- The exact shape is preserved so a 3 by 4 matrix loads back as a 3 by 4 matrix not as a flat list of 12 numbers.
- Reading is a near direct memory copy that is why loading a large npy file feels almost instantaneous compared to parsing text.

> **A quick word on allow_pickle**
> 
> By default np.load can only read plain numeric arrays safely. If a saved file contains Python objects rather than plain numbers NumPy falls back to pickle to reconstruct them and loading a pickled file means running whatever code is embedded in it. Never call np.load with allow_pickle set to True on a file you did not create yourself or do not fully trust. Treat an untrusted npy or npz file the same way you would treat an untrusted executable.

---

### 1.4 Memory Mapping Large Arrays With mmap_mode

Sometimes a saved array is bigger than the RAM you want to spend on it like a few crore token ids or a large embedding table that a script only samples from. Passing `mmap_mode="r"` to np.load does not read the file into memory at all. It returns a `memmap` that behaves like a normal read only array and the operating system pulls in only the parts you actually touch.

```python
import numpy as np

big = np.load("embeddings.npy", mmap_mode="r")
print(type(big).__name__, big.shape, big.dtype)   # memmap (1000, 768) float32

batch = np.array(big[:32])   # only these 32 rows are read from disk, then copied into RAM
print(batch.shape)           # (32, 768)
```

This works only with .npy files (and uncompressed arrays). It is a common trick in training scripts that stream batches from a large preprocessed dataset without loading the whole thing up front.

---

## 2. Bundling Multiple Arrays: .npz

Most real pipelines do not produce just one array. You might have a training set a test set and a labels array and saving three separate .npy files means juggling three separate filenames every time you load your data back. The .npz format solves this by packing several named arrays into a single archive file so one path on disk gives you everything you need.

---

### 2.1 np.savez for Several Named Arrays

You call np.savez with a filename followed by keyword arguments and each keyword becomes the name you will use to fetch that array back out later.

```python
import numpy as np

rng = np.random.default_rng(0)
train_array = rng.random((8000, 20))
test_array = rng.random((2000, 20))
label_array = rng.integers(0, 2, size=8000)

np.savez("dataset.npz", train=train_array, test=test_array, labels=label_array)
```

Behind the scenes np.savez is really just zipping up several .npy files into one container. Each array keeps its own dtype and shape exactly like it would in a standalone .npy file they are simply bundled together under one name.

![np.savez for Several Named Arrays](../images/saving-loading-arrays/1785441973624-48065759.png)

*np.savez packs several named arrays into a single archive file one path instead of three.*

---

### 2.2 np.savez_compressed for Smaller Files

If disk space or transfer bandwidth matters to you swap np.savez for np.savez_compressed. The call looks identical but NumPy writes the zip archive with deflate compression (the same algorithm behind ordinary .zip files). That usually shrinks the file noticeably especially for arrays with a lot of repeated or sparse values. Random floats on the other hand barely compress at all.

```python
import numpy as np

np.savez_compressed("dataset_compressed.npz", train=train_array, test=test_array, labels=label_array)
```

That smaller file does not come free. Compressing the data takes extra CPU time on the way in and decompressing it takes extra CPU time on the way out when you load it back. For a small array this cost is negligible. For a huge array you load thousands of times in a training loop that repeated decompression overhead can genuinely slow you down so save the compressed variant for cases where the size reduction actually matters more than raw loading speed.

![np.savez_compressed for Smaller Files](../images/saving-loading-arrays/1785441973899-929502940.png)

*Compression trims the file size but spends CPU time doing it a tradeoff worth making only when size actually matters.*

---

### 2.3 Loading an Archive and Accessing Arrays by Name

Loading an npz archive works through the same np.load function you already know but instead of handing you back one array it hands you back a dict like object. You then reach into it using the same names you saved each array under.

```python
import numpy as np

archive = np.load("dataset.npz")
print(list(archive.keys()))
# ['train', 'test', 'labels']

train_array = archive["train"]
test_array = archive["test"]
labels = archive["labels"]
```

Each array only gets read (and decompressed) the moment you actually access its key not the instant you call np.load. That means opening an archive with ten arrays inside it but only touching two of them costs you far less time and memory than you might expect. The flip side is that every access reads from disk again so store the array in a variable as above instead of writing `archive["train"]` inside a loop.

![Loading an Archive and Accessing Arrays by Name](../images/saving-loading-arrays/1785441973900-102002619.png)

*np.load returns a dict like object for npz files and each array is fetched using the name it was saved under.*

> **Close what you open**
> 
> The object returned by np.load for an npz file holds an open file handle behind the scenes. In a long running process either call `archive.close()` once you are done or open it inside a `with` block so the file handle is released automatically.

```python
import numpy as np

with np.load("dataset.npz") as archive:
    print(archive.files)        # ['train', 'test', 'labels']
    labels = archive["labels"]  # read inside the block

print(labels.shape)             # (8000,), still usable after the file is closed
```

---

## 3. Text Based Alternatives

Binary formats are fast and exact but they are not always the right tool. Sometimes you need a file a colleague can open and read without any Python installed or a file that a completely different programming language can parse on its own. For those situations NumPy offers a plain text option too.

---

### 3.1 np.savetxt and np.loadtxt

np.savetxt writes an array out as rows of plain text with a delimiter of your choice separating the values similar to a CSV file. np.loadtxt reads that same style of file back into an array.

```python
import numpy as np

scores = np.array([0.913427, 0.220981, 0.774512])
np.savetxt("scores.csv", scores, delimiter=",")

print(open("scores.csv").read())
# 9.134269999999999889e-01
# 2.209810000000000108e-01
# 7.745119999999999783e-01

loaded_scores = np.loadtxt("scores.csv", delimiter=",")
print(loaded_scores)   # [0.913427 0.220981 0.774512]
```

Open scores.csv in any plain text editor and you will actually see the numbers sitting there as readable digits. Notice two things. The default format is `%.18e` scientific notation with 18 digits after the point and a 1D array is written as one value per line. np.savetxt only handles 1D and 2D arrays. That readable output is the entire appeal of this format. It is portable across languages easy to inspect by eye and easy to hand off to anyone technical or not.

![np.savetxt and np.loadtxt](../images/saving-loading-arrays/1785441973901-514594967.png)

*np.savetxt trades binary efficiency for a file format any human or any language can read directly.*

---

### 3.2 The Cost: Precision Speed and File Size

That readability comes at a real cost and it shows up in three places. First precision. A float64 needs up to 17 significant digits to round trip exactly. The default `%.18e` format keeps them but the moment you pass a shorter format like `fmt="%.4f"` to make the file tidy the extra digits are gone for good. Second speed. Parsing text is simply slower than copying raw bytes and the gap widens fast as your array grows. Third size. The 1000 by 768 float32 embedding matrix from earlier is about 3 MB as .npy but about 19 MB as default text because every value becomes 25 characters.

![The Cost: Precision Speed and File Size](../images/saving-loading-arrays/1785441973901-741968444.png)

*Round tripping a float through a text file can quietly change the exact digits you started with.*

> **Precision is not guaranteed by default**
> 
> The default `fmt="%.18e"` already preserves every digit of a float64 so a plain np.savetxt then np.loadtxt round trip gives back identical values. Precision is lost when you pick a shorter format: saving `[0.1, 1/3, np.pi]` with `fmt="%.4f"` loads back as `[0.1, 0.3333, 3.1416]`. Text written by other tools such as a spreadsheet export often uses short formats too. When exact values matter a binary format avoids the question entirely.

None of this makes text formats bad. It just means they are the right choice for small arrays quick debugging dumps or genuine interoperability needs and the wrong choice for anything large or precision sensitive like a full embedding matrix or a big batch of training data.

---

## 4. Comparing Your Four Options

You now have four tools in front of you: npy npz npz compressed and savetxt. Here is how they stack up against each other on the things that usually matter when you are deciding which one to reach for.

| Format | Speed | File Size | Precision | Best For |
|---|---|---|---|---|
| npy | Fastest to read and write | Baseline uncompressed | Exact bit for bit | One array you reload often like a cached feature matrix |
| npz | Nearly as fast as npy | Similar to several npy files combined | Exact bit for bit | Several related arrays you want bundled under one path |
| npz compressed | Slower extra CPU on load and save | Smallest of the binary options | Exact bit for bit | Large archives where disk space or transfer time is tight |
| savetxt | Slowest by far for large arrays | Largest about 6 times npy for float32 with the default format | Exact with the default %.18e format but lost with a shorter fmt | Small 1D or 2D arrays quick inspection or sharing outside Python |

![Comparing Your Four Options](../images/saving-loading-arrays/1785441973902-488713952.png)

*Roughly how the four formats compare on disk from most compact to least compact.*

If you are ever unsure which one to pick default to npy for a single array and npz for several related arrays. Reach for the compressed variant only once file size actually becomes a problem and reach for savetxt only when a human or another language genuinely needs to read the file directly.

---

## 5. A Real Caching Pattern

Let us tie this back to the exact problem this lesson opened with: an expensive computation you do not want to repeat every time your script runs. The pattern is simple once you see it. Before computing anything check whether a cached file already exists on disk. If it does load it and skip straight to using it. If it does not do the expensive work once then save the result so the next run gets to skip it.

---

### 5.1 Check Before You Compute

The check itself is a plain file system question nothing NumPy specific about it. Python's os.path.exists tells you whether a given filename is already sitting on disk.

![Check Before You Compute](../images/saving-loading-arrays/1785441973903-853841436.png)

*The whole caching pattern in one picture: check first load if possible compute and save only when needed.*

---

### 5.2 Putting It Together

Here is a small but realistic version of the pattern. Imagine build_expensive_features represents something that genuinely takes a while a heavy preprocessing step or a large embedding computation.

```python
import os
import numpy as np

CACHE_PATH = "processed_features.npy"

def build_expensive_features():
    print("Recomputing features from scratch, this takes a while...")
    rng = np.random.default_rng(0)
    raw = rng.random((200_000, 128))
    return np.sqrt(raw) * 2.5

if os.path.exists(CACHE_PATH):
    features = np.load(CACHE_PATH)
    print("Loaded cached features from disk.")
else:
    features = build_expensive_features()
    np.save(CACHE_PATH, features)
    print("Computed features and cached them for next time.")

print(features.shape)   # (200000, 128) on both paths
```

Run this script once and you will see the slow recompute path print its message while it grinds through the work. Run it again without deleting processed_features .npy and it skips straight to the fast load path instead. That is the exact gap from the start of this lesson closed with about five lines of code.

- For several related arrays swap np.save and np.load for np.savez and the dict style access shown earlier in this lesson.
- For a shared cache across machines or teammates put the saved file somewhere everyone can reach like a shared drive or an object storage bucket rather than a local folder only you can see.
- For anything containing plain Python objects instead of plain numbers remember the pickle security note from earlier and only load files you trust.
- Delete or rename the cache file whenever the code inside build_expensive_features changes. Otherwise the script happily loads stale features computed by the old version.

> **One caveat on portability**
> 
> A npy or npz file holding plain numeric arrays loads back fine across different machines and different NumPy versions in the vast majority of cases. If your array holds Python objects rather than plain numbers that portability guarantee weakens since it depends on pickle being able to reconstruct those objects on the machine doing the loading.

That is the full toolkit. Reach for npy when you have one array to cache npz when you have several the compressed variant when size is tight and savetxt only when a human or another language truly needs to read the file. Combined with the simple exists then load or compute then save pattern above you now have everything you need to stop paying for the same computation twice.

