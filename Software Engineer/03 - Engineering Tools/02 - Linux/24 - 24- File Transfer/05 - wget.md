# wget

*Linux › 24: File Transfer*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/wget-file-transfer

An earlier module introduced `wget`. This one is about the download jobs it is genuinely built for.

---

## 1. Unattended Downloads

```bash
wget -c -t 10 --waitretry=30 https://example.com/huge.iso
nohup wget -c https://example.com/huge.iso &
```

`wget` retries on its own and resumes with `-c`. Started with `nohup`, it survives the terminal closing, which is what you want for a multi hour download on a server.

---

## 2. Downloading a List

```bash
wget -i urls.txt
wget -i urls.txt -P /downloads --limit-rate=500k
```

`--limit-rate` keeps a bulk download from saturating a shared connection. On a work network that is the difference between being tolerated and not.

---

## 3. Mirroring

![wget following links to build an offline copy](../images/wget-file-transfer/1785570757646-699192931.png)

```bash
wget --mirror --convert-links --page-requisites \
     --no-parent --wait=1 -P ./site https://example.com/docs/
```

`--convert-links` rewrites links to point at the local copies, so the result actually browses offline.

`--no-parent` stops it climbing above the directory you named, which is what prevents a documentation mirror from becoming the whole site.

---

## 4. A Real-Life Analogy

A persistent delivery driver.

They keep trying. They pick up where they left off. Nobody has to stand at the door supervising, which is the entire point.

---

## 5. Checking Without Downloading

```bash
wget --spider https://example.com/file.zip
wget --spider -S https://example.com     # show the headers
```

`--spider` checks that a URL exists without fetching the body. It is a reasonable way to verify a link in a script.

---

## 6. Behind Authentication

```bash
wget --user=asha --ask-password https://example.com/private
wget --header="Authorization: Bearer $TOKEN" https://api.example.com/data
wget --load-cookies cookies.txt https://example.com/members
```

`--ask-password` prompts instead of taking the password on the command line, which keeps it out of your history and out of the process list.

---

## 7. Verifying What Arrived

```bash
wget https://example.com/file.iso
wget https://example.com/file.iso.sha256
sha256sum -c file.iso.sha256
```

A download that completed is not necessarily a download that is correct. Checking the published checksum takes one command and catches both corruption and tampering.

---

