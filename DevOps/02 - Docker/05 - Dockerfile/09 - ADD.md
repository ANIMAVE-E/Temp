# ADD

*Docker › Dockerfile*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-add

Jiya was a platform engineer at a fintech company in Gurugram that generated monthly account statements for about 6 lakh customers. On the night of the 30th, the busiest night of the month, the statements service started crash looping at 11:05 PM. Three services had been rebuilt by a routine dependency update that evening, and all three were down. For 25 minutes, no statement could be generated and the support queue filled up.

The cause hid in one line that nobody had touched in a year: `ADD https://downloads.example-apm.com/java/latest/agent.jar /opt/apm/agent.jar`. The monitoring vendor had moved *latest* to a new major version that evening, and it refused to start on the team's Java setup. The image built fine. It just pulled a different file than yesterday. While fixing it, Jiya found a second surprise in the same Dockerfile: a sample statement archive that customers download as a template had been unpacked by `ADD`, so the download link had returned a 404 for weeks.

![Map of this topic. At the top is a black header node, ADD. Below it, a dashed box holds six parts in two rows. Top row: COPY plus extras, what ADD adds. Local archives, unpacked automatically. Remote URLs, downloads at build time. Bottom row: pinning with checksum, no more moving latest. ADD or COPY, a simple decision. And interview questions, what they really ask.](../images/docker-add/1796022835526-627780189.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ADD Does

> 💡 **In one line**
> 
> ADD copies files into the image like COPY, but it also unpacks local tar archives automatically and can download files from remote URLs or Git repositories at build time.

In the previous topic you saw that `COPY` does one thing: take files from the build context and write them into the image. `ADD` has the same syntax and the same flags like `--chown` and `--chmod`, plus extra behaviour that depends on what the source is.

![What ADD does for each kind of source. A black node, ADD source dest, what is the source, splits into three paths. A white node, plain local file or folder, leads to copied as is, same as COPY. A yellow node, remote URL over http or https, leads to downloaded, not unpacked, mode 600 by default. A yellow node, local tar archive in gzip, bzip2 or xz, leads to unpacked into the destination like tar -x.](../images/docker-add/1796022836263-413407817.png)

*One instruction, three behaviours. The source decides which one you get.*

> COPY does what it says. ADD does what it decides, based on the source.

That is the whole argument against using ADD by default. When someone reads `ADD something.tar.gz /data/`, they have to know the rules to predict the result. When they read `COPY`, they never have to guess.

---

## 2. Local Archives Are Unpacked Automatically

If the source is a local tar archive, plain or compressed with gzip, bzip2 or xz, ADD extracts it into the destination, much like `tar -x`. The archive file itself never appears in the image.

```dockerfile
ADD vendor/ifsc-data.tar.gz /opt/app/data/
```

*The archive holds ifsc.csv and README.txt. Only those two files end up in the image.*

```bash
docker run --rm --entrypoint ls statements:3.2 -l /opt/app/data
```

```plaintext
total 41236
-rw-r--r-- 1 root root     1873 Mar  4  2026 README.txt
-rw-r--r-- 1 root root 42217430 Mar  4  2026 ifsc.csv
```

*Output from Jiya's rebuilt image. Owners and dates come from the archive, so yours will differ.*

- **Detection is by content:** Docker looks at the file's bytes, not its name. A real gzip tar named data.bin is still unpacked.
- **ZIP files are not unpacked:** a .zip, .jar or .whl is copied as a single file, because ZIP is not one of the tar formats ADD knows.
- **Merging, not replacing:** the archive's files are added on top of what is already in the destination. A file with the same name is overwritten.
- **No way to keep it packed:** if you want the .tar.gz itself in the image, use COPY.

That last point is the template bug Jiya found. `ADD static/sample-statement.tar.gz /opt/app/static/` unpacked the template, so the file the download link pointed at never existed.

---

## 3. Remote URLs: Downloading at Build Time

If the source is an http or https URL, ADD downloads it during the build. Three behaviours catch people out:

| Behaviour | What happens | Why it matters |
|---|---|---|
| Permissions | The file gets mode 600 unless you set --chmod | A non root app user cannot read it |
| Archives | A remote tar.gz is saved as a file, not unpacked, by default | Different from a local archive |
| Cache | The builder contacts the URL to see whether the file changed | A moving URL silently changes your image |
| Authentication | A token placed in the URL is saved in the image history | Private downloads belong in RUN with a secret mount |

The cache row explains Jiya's outage. A URL with *latest* in it is a promise that the content will change. Every rebuild could produce a different image from the same Dockerfile, and nothing in the build output warned anyone.

```bash
docker run --rm --entrypoint stat statements:3.1 -c '%a %U %s %n' /opt/apm/agent.jar
```

```plaintext
600 root 38912204 /opt/apm/agent.jar
```

*From the old image. Mode 600 and owned by root, so only root can read it.*

> **Note**
> 
> Recent Dockerfile syntax also lets ADD clone a Git repository, for example ADD https://github.com/example-org/statement-templates.git#v2.3.0 /opt/app/templates. Pin a tag or commit, never a branch, for the same reason you never pin latest.

---

## 4. Pinning Downloads With --checksum

The fix for moving URLs is to pin two things: a versioned URL and the expected checksum. ADD supports `--checksum` for http sources. If the downloaded file does not match, the build fails with a digest mismatch error instead of quietly shipping something new.

```dockerfile
FROM eclipse-temurin:21-jre
WORKDIR /opt/app
ADD --checksum=sha256:7d61f737fd661610ccc14aea79764faa1ea94a340cbc8f0029b3d2edea3d80c1 --chmod=0644 \
    https://repo1.maven.org/maven2/io/prometheus/jmx/jmx_prometheus_javaagent/1.0.1/jmx_prometheus_javaagent-1.0.1.jar \
    /opt/jmx/jmx_prometheus_javaagent.jar
ADD vendor/ifsc-data.tar.gz /opt/app/data/
COPY static/ /opt/app/static/
COPY jmx.yaml target/statements.jar /opt/app/
USER 1000
EXPOSE 8080 9404
ENTRYPOINT ["java", "-javaagent:/opt/jmx/jmx_prometheus_javaagent.jar=9404:/opt/app/jmx.yaml", "-jar", "/opt/app/statements.jar"]
```

*Jiya's fixed Dockerfile. hadolint reports nothing on it.*

- **Versioned URL:** 1.0.1 in the path, so the URL means one exact file.
- **--checksum=sha256:...:** the build fails if a single byte is different.
- **--chmod=0644:** fixes the mode 600 default so UID 1000 can read the jar.
- **ADD for the IFSC archive:** the one place where unpacking is the point.
- **COPY for everything else:** static files, including the sample template, stay exactly as they are.

To get the checksum, download the file once on your machine and hash it, then check it against what the publisher lists. Maven Central publishes a SHA-1 next to every artifact, so you can confirm you hashed the genuine file.

```bash
curl -fsSLO https://repo1.maven.org/maven2/io/prometheus/jmx/jmx_prometheus_javaagent/1.0.1/jmx_prometheus_javaagent-1.0.1.jar
sha256sum jmx_prometheus_javaagent-1.0.1.jar
```

*On a Mac, use shasum -a 256 instead of sha256sum.*

```plaintext
7d61f737fd661610ccc14aea79764faa1ea94a340cbc8f0029b3d2edea3d80c1  jmx_prometheus_javaagent-1.0.1.jar
```

> 💡 **Upgrades become a pull request**
> 
> With the version and checksum pinned, moving to a new agent is a visible change in Git that someone reviews and tests on staging. The vendor can publish whatever they like at night; your image changes only when your team decides.

---

## 5. ADD or COPY: The Decision

![Decision flow for adding files. A black node, adding files to an image, leads to a white question, local tar to unpack? If yes, a yellow result: ADD the archive. If no, a white question, local file or folder? If yes, a yellow result: use COPY. If no, a white node, remote file, pin it with a checksum, leads to a yellow result: ADD with checksum, or RUN curl plus sha256sum.](../images/docker-add/1796022837161-760986095.png)

*COPY is the default. ADD earns its place only for local archives and pinned downloads.*

| Need | Use | Reason |
|---|---|---|
| Copy app code, configs, static files | COPY | No surprises, clear intent |
| Unpack a local tar archive | ADD | Saves a RUN tar step and the archive layer |
| Keep a tar archive as a file | COPY | ADD would unpack it |
| Download a public file | ADD --checksum | Pinned, cached, verified |
| Download and then delete in one layer | RUN curl plus sha256sum | Temporary files never reach a layer |
| Download with a token | RUN with a BuildKit secret mount | The token never lands in a layer or history |

Linters agree. `hadolint` raises DL3020 when ADD is used for ordinary local files:

```bash
hadolint Dockerfile.old
```

```plaintext
Dockerfile.old:4 DL3020 error: Use COPY instead of ADD for files and folders
Dockerfile.old:5 DL3020 error: Use COPY instead of ADD for files and folders
```

---

## 6. Common Myths

**✅ Pros**

- Reality: ADD and COPY copy local files the same way; ADD is not faster.
- Reality: only local tar archives are unpacked; ZIP files and remote archives are not by default.
- Reality: a pinned version plus --checksum makes ADD for downloads safe and repeatable.
- Reality: ADD is not deprecated; it is simply the wrong default for plain files.

**❌ Cons**

- Myth: ADD is a faster version of COPY.
- Myth: ADD unpacks every archive it sees, including .zip files.
- Myth: downloading with ADD can never be reproducible.
- Myth: Docker has deprecated ADD and will remove it.

---

## 7. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| ADD from a latest URL | Images change silently between builds | Pin a version and --checksum |
| ADD for plain files | Readers must guess the behaviour, hadolint DL3020 | Use COPY |
| ADD a tar you want to keep | It is unpacked and the archive is gone | COPY the archive |
| Forgetting the 600 mode on downloads | Non root user gets permission denied | Add --chmod=0644 |
| Expecting a remote tar.gz to unpack | You get one compressed file | ADD a local copy, or RUN tar |
| Putting a token in the ADD URL | The token is saved in image history | Use RUN with a BuildKit secret mount |

---

## 8. Interview Questions on This Topic

ADD versus COPY is a favourite short question, and good interviewers follow up on reproducibility.

| Question | What a strong answer includes |
|---|---|
| ADD vs COPY? | Same local copy; ADD unpacks local tars and fetches URLs; prefer COPY |
| When would you use ADD? | Unpacking a local tar archive, or a pinned download with --checksum |
| Does ADD unpack a remote tar.gz? | Not by default; only local archives are unpacked |
| Why are latest URLs risky? | Same Dockerfile builds different images, no review, surprise failures |
| What permissions does a downloaded file get? | 600 by default, so set --chmod for non root users |

#### A weak answer and a strong one

> ADD and COPY are basically the same, ADD is just the older one with more features.

> Both copy files from the build context. ADD also unpacks local tar archives and can download from URLs or Git, so I use COPY by default because its behaviour is obvious. I use ADD to unpack a local tarball, or to download a public artifact with a pinned version and --checksum. We once had an outage because an ADD pulled a vendor's latest agent jar during a rebuild; pinning the version and checksum made upgrades a reviewed pull request instead of a surprise.

The strong answer lists the real differences, gives a clear rule for choosing and backs it with an incident and a fix. That is exactly the judgement an interviewer is checking for.

---

## 9. Jiya's Fix, Step by Step

1. **Stop the bleeding:** roll the three services back to the previous image tag, which had the old agent baked in. Statements resumed at 11:30 PM.
2. **Pin the download:** a versioned URL plus `--checksum=sha256:...` for the agent jar.
3. **Fix permissions:** `--chmod=0644` so the app user can read the jar.
4. **Swap ADD for COPY:** for static files, configs and the app jar, which brought back the sample template.
5. **Keep ADD where it helps:** unpacking the IFSC data archive.
6. **Guard it in CI:** hadolint fails the build on DL3020, so plain ADD cannot creep back in.

The next month end went quietly. All 6 lakh statements were generated by 1:40 AM, the template download worked again, and the agent upgrade a few weeks later arrived as a two line pull request that ran on staging first.

---

## 10. Try This Today

About 15 minutes with Docker Desktop or a free tier Ubuntu instance.

- **Make an archive:** `mkdir demo && echo hello > demo/a.txt && tar -czf demo.tar.gz demo`.
- **Build two images:** `FROM alpine:3.20` with `ADD demo.tar.gz /out/` in one and `COPY demo.tar.gz /out/` in the other.
- **Compare:** run `ls -R /out` in both and see which one has the archive and which has its contents.
- **Try a download:** `ADD https://repo1.maven.org/maven2/io/prometheus/jmx/jmx_prometheus_javaagent/1.0.1/jmx_prometheus_javaagent-1.0.1.jar /agent.jar`, then check its mode with `stat -c '%a' /agent.jar`.
- **Pin it:** hash the file with `sha256sum`, add `--checksum=sha256:...`, rebuild, then change one character of the checksum and watch the build fail.

---

## 11. Key Takeaways

- ADD copies like COPY, and also unpacks local tar archives and downloads remote URLs.
- Archive detection uses file content, ZIP files are never unpacked, and remote archives are not unpacked by default.
- Downloaded files get mode 600, so set --chmod when the app runs as a non root user.
- Never ADD from a latest URL; pin a version and use --checksum so builds stay repeatable.
- Use COPY by default and ADD only when its extra behaviour is exactly what you want.
- Next up is **WORKDIR**, which sets the working directory for the instructions that follow and explains why relative paths in COPY and RUN depend on it.
