# scp

*Linux › 17: SSH*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/scp

`scp` copies files over SSH. Same authentication and same encryption, with the syntax of `cp`.

---

## 1. Both Directions

![Uploading and downloading with scp](../images/scp/1785570108432-515853688.png)

```bash
scp file.txt asha@server:/home/asha/       # upload
scp asha@server:/var/log/app.log ./        # download
scp -r project/ asha@server:/opt/          # a directory
```

The colon is what marks the remote side. Forgetting it turns a remote copy into a local rename, which is a confusing five minutes.

---

## 2. A Real-Life Analogy

Posting a document through the same secure channel you already use to talk.

No separate arrangement and no new key. The connection you trust for conversation carries the parcel too.

---

## 3. Useful Flags

```bash
scp -P 2222 file.txt server:            # note the capital P
scp -C large.tar.gz server:            # compress in transit
scp -p file.txt server:                # preserve timestamps and mode
scp -v file.txt server:                # verbose, for debugging
```

The capital `-P` catches people out. `ssh` uses lowercase `-p` for the port and `scp` uses it for preserving attributes.

---

## 4. Using Your SSH Config

```bash
scp file.txt prod:/tmp/
```

If `prod` is defined in `~/.ssh/config`, `scp` picks up the hostname, user, port and key from there. No repetition needed.

---

## 5. Between Two Remote Machines

```bash
scp server1:/data/file.txt server2:/data/
```

By default this routes the data through your machine. Add `-3` to be explicit about that, or use `rsync` over SSH from one of the servers if the file is large.

---

## 6. Where rsync Is Better

```bash
rsync -avz project/ server:/opt/project/
```

`scp` copies everything every time. `rsync` copies only what changed, can resume, and shows progress properly.

For one file, `scp` is simpler. For a directory you sync repeatedly, `rsync` is much better.

---

## 7. It Is Being Retired

Recent OpenSSH releases changed `scp` to use the SFTP protocol underneath, because the original protocol had design problems.

It still works and the command is unchanged. The official advice is to prefer `sftp` or `rsync` for anything new.

---

