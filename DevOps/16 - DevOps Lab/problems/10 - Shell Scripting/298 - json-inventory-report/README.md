# Generate a JSON Report

**Topic:** Shell Scripting · **Level 3** (Hard) · **Problem #298** · Full Access

Source: https://algorithmxlr8.io/solve-devops/json-inventory-report

## Task

Create `~/inventory.sh DIR` that prints, on one line, a JSON array describing every regular file directly in DIR, sorted by name, like:

```
[{"name":"a.txt","size":3},{"name":"b.txt","size":10}]
```

No spaces. An empty directory prints `[]`.

## Checks

Your answer passes when all of these are true:

- [ ] `inventory.sh` is executable
- [ ] The JSON lists each file with its size
- [ ] An empty directory prints `[]`

## Hints

<details><summary>Hint 1</summary>

`stat -c %s FILE` prints the size in bytes.

</details>

<details><summary>Hint 2</summary>

`${out:+$out,}` adds a comma only when `out` is not empty.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `files` · mode `755`
📄 `files/c.log` · mode `644` · 0 bytes
📄 `files/a.txt` · mode `644` · 3 bytes
📄 `files/b.txt` · mode `644` · 10 bytes
📁 `empty` · mode `755`

## Try it

```bash
./lab.sh start json-inventory-report
```
