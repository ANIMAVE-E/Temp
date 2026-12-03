# Compress a Large Log File

**Topic:** Archives and Backups · **Level 1** (Easy) · **Problem #153** · Full Access

Source: https://algorithmxlr8.io/solve-devops/gzip-a-large-log

## Task

`~/logs/big.log` is taking space. Compress it with gzip so that `~/logs/big.log.gz` exists and the uncompressed file is gone.

## Checks

Your answer passes when all of these are true:

- [ ] `logs/big.log.gz` exists and is valid
- [ ] `logs/big.log` is gone
- [ ] The compressed content matches the original

## Hints

<details><summary>Hint 1</summary>

`gzip FILE` replaces FILE with FILE.gz.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/big.log` · mode `644` · 63893 bytes

## Try it

```bash
./lab.sh start gzip-a-large-log
```
