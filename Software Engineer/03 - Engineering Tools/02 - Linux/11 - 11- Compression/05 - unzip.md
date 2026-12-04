# unzip

*Linux › 11: Compression*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/unzip

`unzip` extracts a zip archive. It is usually not installed by default, which is worth knowing before you need it.

---

## 1. Extracting

```bash
sudo apt install unzip     # often needed first
unzip archive.zip
unzip archive.zip -d target/    # into a specific directory
```

Without `-d` everything lands in your current directory.

---

## 2. Always Look Inside First

![An archive with a folder inside against one that scatters files](../images/unzip/1785568891787-268834492.png)

```bash
unzip -l archive.zip | head
```

Some archives contain one neat folder. Others contain two hundred loose files that will mix into whatever directory you are standing in.

The second kind is a genuine mess to clean up, because you then have to work out which files were already yours. One listing avoids it.

```bash
mkdir out && unzip archive.zip -d out/    # safe either way
```

---

## 3. A Real-Life Analogy

Opening a parcel over a table rather than over your desk.

If it is packed loosely, everything spills. Doing it in a contained space costs nothing and means you never have to sort your own things back out.

---

## 4. Useful Flags

```bash
unzip -l archive.zip      # list contents
unzip -t archive.zip      # test integrity
unzip -o archive.zip      # overwrite without asking
unzip -n archive.zip      # never overwrite
unzip -j archive.zip      # ignore folders, flatten everything
```

`-o` and `-n` are for scripts. Interactively `unzip` asks about each conflict, which is safer but stops an unattended job.

---

## 5. Extracting One File

```bash
unzip archive.zip 'docs/readme.md'
unzip archive.zip '*.conf' -d configs/
```

Useful when you want one config out of a large release archive and have no interest in the rest.

---

## 6. Encoding Problems

Zip files made on Windows can carry filenames in a non-UTF-8 encoding, and extracting them on Linux produces garbled names.

```bash
unzip -O cp936 archive.zip     # tell it the encoding
sudo apt install p7zip-full && 7z x archive.zip
```

`7z` handles a wider range of archive formats and encodings. It is a good thing to have installed on any machine that receives files from elsewhere.

---

