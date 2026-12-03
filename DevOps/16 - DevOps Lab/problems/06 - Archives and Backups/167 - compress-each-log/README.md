# Compress Every Log Separately

**Topic:** Archives and Backups · **Level 2** (Medium) · **Problem #167** · Full Access

Source: https://algorithmxlr8.io/solve-devops/compress-each-log

## Task

Compress each `.log` file in `~/logs` with gzip, one `.gz` file per log (do not build a single archive). Other files stay as they are.

## Checks

Your answer passes when all of these are true:

- [ ] Each log has a valid `.gz` file
- [ ] No uncompressed `.log` is left
- [ ] `logs/README` is untouched

## Hints

<details><summary>Hint 1</summary>

`gzip` compresses every file you pass it separately.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/worker.log` · mode `644` · 692 bytes
📄 `logs/README` · mode `644` · 5 bytes
📄 `logs/web.log` · mode `644` · 692 bytes
📄 `logs/app.log` · mode `644` · 692 bytes

## Try it

```bash
./lab.sh start compress-each-log
```
