# zip

*Linux › 11: Compression*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/zip

`zip` bundles and compresses in one step. Its real advantage is that everyone can open the result.

---

## 1. Bundling and Compressing Together

![tar.gz for Unix systems and zip for anywhere](../images/zip/1785568891787-810758892.png)

```bash
zip archive.zip file1.txt file2.txt
zip -r archive.zip project/       # a whole directory
```

`-r` is needed for directories, same as with `cp`. Without it you get an empty archive and a confusing lack of an error.

---

## 2. Why Use It Over tar

One reason and it is enough. Someone on Windows or macOS can double click a `.zip` and it opens.

A `.tar.gz` needs a tool on Windows. If you are sending a file to a person rather than a server, `zip` is the polite choice.

---

## 3. A Real-Life Analogy

Sending a parcel in standard packaging.

Your own container may be better designed. The standard one is the one the recipient can definitely open without hunting for the right tool.

---

## 4. Useful Options

```bash
zip -r archive.zip project/ -x '*.log' '*node_modules*'
zip -9 -r archive.zip project/     # maximum compression
zip -e secret.zip private.txt      # password protect
```

`-e` prompts for a password. It is fine for casual privacy and it is not real security, since zip encryption is weak and the file names remain visible.

---

## 5. Adding and Removing

```bash
zip archive.zip newfile.txt      # add to an existing archive
zip -d archive.zip oldfile.txt   # remove one entry
zip -u archive.zip project/      # update only changed files
```

`tar` cannot easily do this with a compressed archive. Zip compresses each file separately, so individual entries can be replaced without rebuilding the whole thing.

---

## 6. The Trade Against tar.gz

|  | zip | tar.gz |
|---|---|---|
| Opens on Windows | Yes | Needs a tool |
| Preserves Unix permissions | Partly | Fully |
| Compression ratio | Lower | Higher |
| Update one file | Easy | Awkward |

That second row matters for backups. A `zip` of a Linux system may lose execute bits and ownership, which makes restoring it painful. Use `tar` for anything you might restore onto Linux.

---

