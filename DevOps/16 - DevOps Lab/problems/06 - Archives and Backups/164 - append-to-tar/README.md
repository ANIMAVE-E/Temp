# Add a File to an Existing Archive

**Topic:** Archives and Backups · **Level 2** (Medium) · **Problem #164** · Full Access

Source: https://algorithmxlr8.io/solve-devops/append-to-tar

## Task

`~/logs.tar` is an uncompressed archive of the `logs` directory. Add `~/notes/readme.txt` to it so the archive holds both, without rebuilding it from scratch.

## Checks

Your answer passes when all of these are true:

- [ ] `logs.tar` still contains `logs/app.log`
- [ ] `logs.tar` now contains `notes/readme.txt`

## Hints

<details><summary>Hint 1</summary>

`tar r` appends files to an uncompressed archive.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `logs.tar` · mode `644` · 10240 bytes
📁 `notes` · mode `755`
📄 `notes/readme.txt` · mode `644` · 21 bytes
📁 `logs` · mode `755`
📄 `logs/app.log` · mode `644` · 5 bytes

## Notes on the starting files

- logs.tar: archive (only tar timestamps differ)

## Try it

```bash
./lab.sh start append-to-tar
```
