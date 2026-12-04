# curl

*Linux › 24: File Transfer*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/curl-file-transfer

An earlier module covered `curl` for testing APIs. This one is about using it to move files and in scripts.

---

## 1. Downloading

```bash
curl -O https://example.com/file.zip        # keep the remote name
curl -o local.zip https://example.com/file.zip
curl -L -O https://example.com/latest       # follow redirects first
```

`-L` matters here more than anywhere. A download URL that redirects gives you a tiny HTML file without it, and the failure is silent.

---

## 2. The Right Flags for a Script

![The three flags that make curl safe in a script](../images/curl-file-transfer/1785570757646-221772262.png)

```bash
curl -sfL --max-time 60 -o data.json https://api.example.com/data || {
    echo "Download failed" >&2
    exit 1
}
```

`-s` silences the progress meter, `-f` makes an HTTP error a non-zero exit status and `-L` follows redirects.

Without `-f`, `curl` happily writes a 404 page to your file and exits successfully. That is the most common way a download script silently produces garbage.

---

## 3. A Real-Life Analogy

A courier who tells you when the address was wrong.

Without that, they leave the parcel somewhere and report success. You find out days later when you open it.

---

## 4. Uploading

```bash
curl -T file.txt ftp://server/upload/
curl -F "file=@report.pdf" https://api.example.com/upload
curl -X PUT --data-binary @backup.tar.gz https://storage.example.com/backup
```

The `@` means read from this file. It appears in both the form upload and the raw body forms.

---

## 5. Resuming

```bash
curl -C - -O https://example.com/huge.iso
```

`-C -` tells it to work out the offset and continue. It needs the server to support range requests, and most do.

---

## 6. Measuring

```bash
curl -w "@-" -o /dev/null -s https://example.com << 'EOF'
time_namelookup:  %{time_namelookup}\n
time_connect:     %{time_connect}\n
time_starttransfer: %{time_starttransfer}\n
time_total:       %{time_total}\n
EOF
```

This breaks a slow request into its stages. A large `time_namelookup` is a DNS problem and a large `time_starttransfer` is the server being slow, and they need completely different fixes.

---

## 7. curl or wget

| Task | Better |
|---|---|
| Download a file | wget or curl -O |
| Call an API | curl |
| Pipe a response into another command | curl |
| Mirror a site | wget |
| Retry stubbornly on its own | wget |

The habit worth avoiding is `curl url | bash`. It runs whatever the server sends with no chance to read it, and a compromised or wrong URL becomes arbitrary code on your machine.

---

