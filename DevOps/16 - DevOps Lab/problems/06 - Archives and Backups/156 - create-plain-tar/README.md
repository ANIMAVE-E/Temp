# Create an Uncompressed tar Archive

**Topic:** Archives and Backups · **Level 1** (Easy) · **Problem #156** · Full Access

Source: https://algorithmxlr8.io/solve-devops/create-plain-tar

## Task

Create `~/logs.tar`, a plain tar archive (no compression) of the `~/logs` directory.

## Checks

Your answer passes when all of these are true:

- [ ] `logs.tar` is a tar archive
- [ ] It is not compressed
- [ ] It contains both logs

## Hints

<details><summary>Hint 1</summary>

Leave out the `z` flag to skip compression.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/web.log` · mode `644` · 5 bytes
📄 `logs/app.log` · mode `644` · 5 bytes

## Try it

```bash
./lab.sh start create-plain-tar
```
