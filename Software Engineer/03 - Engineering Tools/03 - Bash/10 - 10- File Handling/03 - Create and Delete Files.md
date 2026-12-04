# Create and Delete Files

*Bash › 10: File Handling*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/create-and-delete-files

Creating a file is trivial. Deleting one is trivial and permanent, which is worth a moment's care in a script.

---

## 1. Creating

![Creating a file and removing it with no trash](../images/create-and-delete-files/1785574094212-328204882.png)

```bash
touch newfile.txt                    # empty, or update the timestamp
echo "content" > file.txt            # create with content
> file.txt                            # create or empty it
mkdir -p path/to/dir                  # directories
```

`> file.txt` on its own creates an empty file or truncates an existing one. That is occasionally exactly what you want and occasionally a disaster.

---

## 2. Temporary Files

```bash
tmpfile=$(mktemp)
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpfile" "$tmpdir"' EXIT
```

`mktemp` creates a file with a unique name and safe permissions. Using a fixed name in `/tmp` is a real security problem, because another user can create it first.

The `trap` removes it however the script ends, including on an error or an interrupt.

---

## 3. A Real-Life Analogy

A shredder with no bin underneath.

You check the page before feeding it in, because that is the only moment you can. There is nothing to reach back into afterwards.

---

## 4. Deleting

```bash
rm file.txt
rm -f file.txt              # no error if it is missing
rm -r directory/            # recursive
rm -rf directory/           # both
```

`-f` in a script is usually right, because it means a missing file does not stop everything. It also removes the last confirmation.

---

## 5. Check Before Deleting

```bash
ls old/*.log                # look at what matches
rm old/*.log                # then delete the same thing

find /tmp -name '*.tmp' -mtime +7        # list first
find /tmp -name '*.tmp' -mtime +7 -delete
```

Run the pattern once to look and once to act. Wildcards expand before the command sees them, and the expansion is sometimes not what you pictured.

> **The space that ruins a day**
> 
> rm -rf "$dir"/* is fine. rm -rf "$dir" /* deletes the root filesystem. One space no confirmation no recovery.

---

## 6. Guard Against Empty Variables

```bash
rm -rf "$BUILD_DIR"/*        # if BUILD_DIR is empty, this is rm -rf /*

: "${BUILD_DIR:?BUILD_DIR is not set}"
rm -rf "${BUILD_DIR:?}"/*
```

`${VAR:?}` makes the script stop rather than expanding to nothing. On any `rm -rf` involving a variable, this is worth the extra characters.

---

## 7. Safer Deletion

```bash
sudo apt install trash-cli
trash-put file.txt          # recoverable
trash-list
```

Many people use this interactively and plain `rm` in scripts, where a trash folder would just fill the disk.

---

