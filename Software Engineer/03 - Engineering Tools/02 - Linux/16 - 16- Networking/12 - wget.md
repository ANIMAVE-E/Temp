# wget

*Linux › 16: Networking*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/wget

`wget` downloads files. It is built for exactly that, which is why it handles interruptions and whole directories better than `curl` does.

---

## 1. Downloading

```bash
wget https://example.com/file.zip
wget -O custom.zip https://example.com/file.zip    # choose the name
wget -q https://example.com/file.zip               # quiet
wget -P /tmp https://example.com/file.zip          # into a directory
```

Unlike `curl`, the default is to save to a file named after the URL. No flag is needed for the common case.

---

## 2. Resuming

![wget continuing an interrupted download](../images/wget/1785569602505-815961582.png)

```bash
wget -c https://example.com/huge.iso
```

`-c` continues a partial download from where it stopped. On a large file over an unreliable connection this is the difference between finishing and starting again.

---

## 3. A Real-Life Analogy

A delivery service that keeps trying.

If nobody is in, it comes back. If the van breaks down halfway it carries on from there rather than returning to the depot with everything.

---

## 4. Retrying

```bash
wget --tries=5 --waitretry=10 https://example.com/file.zip
wget --timeout=30 --tries=3 -c https://example.com/big.iso
```

`wget` retries by default. Being explicit about how many times and how long to wait makes it reliable in an unattended script.

---

## 5. Downloading Many Things

```bash
wget -i urls.txt                     # one URL per line
wget -r -np -nH --cut-dirs=2 https://example.com/files/
```

`-r` is recursive, `-np` stops it walking up to the parent directory and `-nH` avoids creating a folder named after the host.

Recursive downloads are easy to point at something enormous by accident. Add `-l` to limit the depth.

---

## 6. Mirroring a Site

```bash
wget --mirror --convert-links --page-requisites -P ./copy https://example.com
```

This produces a browsable offline copy with images and stylesheets, and with links rewritten to point locally.

It also hits the server hard. Add `--wait=1` to be polite, and check that you are allowed to do it before pointing it at somebody else's site.

---

## 7. Behind a Proxy or Authentication

```bash
wget --user=asha --password=secret https://example.com/private
wget --header="Authorization: Bearer $TOKEN" https://api.example.com/data
```

Passing a password on the command line puts it in your shell history and in the process list, where any other user can read it. Use a header with a variable, or `~/.netrc`, for anything that matters.

---

