# Search Inside a Compressed Log

**Topic:** Viewing and Searching Files · **Level 2** (Medium) · **Problem #50** · Full Access

Source: https://algorithmxlr8.io/solve-devops/search-compressed-log

## Task

Last week's log was rotated and compressed to `~/logs/old.log.gz`. Without creating an uncompressed copy, count how many of its lines contain `ERROR` and write just the number to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the right count
- [ ] No uncompressed copy was left in `logs`

## Hints

<details><summary>Hint 1</summary>

`zcat` and `zgrep` read gzip files without unpacking them on disk.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/old.log.gz` · mode `644` · 550 bytes

## Try it

```bash
./lab.sh start search-compressed-log
```
