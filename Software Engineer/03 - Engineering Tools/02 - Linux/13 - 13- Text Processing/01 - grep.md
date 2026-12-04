# grep

*Linux › 13: Text Processing*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/grep-text-processing

An earlier topic covered `grep` as a search tool. This one is about its other job, which is being the first stage of almost every text pipeline you will write.

---

## 1. Filtering a Stream

![grep as the first stage of a pipeline feeding cut sort and uniq](../images/grep-text-processing/1785569134109-487242911.png)

```bash
grep ERROR app.log | cut -d' ' -f1 | sort | uniq -c | sort -rn
```

Five commands, one line, and it answers a real question. Which sources produced the most errors.

`grep` narrows a million lines to the few thousand that matter. Everything after it works on a much smaller set.

---

## 2. Filter Early

Order matters in a pipeline. Put the cheapest and most aggressive filter first.

```bash
sort huge.log | grep ERROR      # sorts a million lines then throws most away
grep ERROR huge.log | sort      # sorts only the matches
```

Both give the same answer. The second is dramatically faster on a large file, because sorting is expensive and `grep` is not.

---

## 3. A Real-Life Analogy

Sifting before weighing.

You do not weigh every stone in the pile. You sieve first so that only the pieces you care about reach the scale.

---

## 4. Getting Just the Match

```bash
grep -o 'user=[a-z]*' app.log        # only the matching part
grep -oE '[0-9]{1,3}(\.[0-9]{1,3}){3}' access.log | sort -u
```

`-o` prints only what matched rather than the whole line. That turns `grep` from a filter into an extractor, which is often what a pipeline actually needs.

The second line pulls every distinct IP address out of a log in one command.

---

## 5. Counting Without Printing

```bash
grep -c ERROR app.log              # how many lines matched
grep -c '' app.log                 # total lines, like wc -l
grep -rc TODO src/ | grep -v ':0'  # per file, hiding the zeros
```

That last one gives a per file count and drops the files with no matches, which is a quick way to see where the work is concentrated.

---

## 6. Exit Status in Scripts

```bash
if grep -q "ERROR" app.log; then
    echo "Errors found"
fi
```

`-q` prints nothing and exits as soon as it finds a match. It is the right form for a test, because it stops reading a huge file the moment the answer is known.

---

## 7. Excluding Directories

```bash
grep -rn "apiKey" . --exclude-dir={node_modules,.git,vendor}
grep -rn "TODO" . --include='*.py'
```

Searching a real project without these is unusable. `node_modules` alone can be a hundred thousand files and none of them are yours.

---

