# Edit a File and Keep a Backup

**Topic:** Config Files · **Level 2** (Medium) · **Problem #222** · Full Access

Source: https://algorithmxlr8.io/solve-devops/edit-with-backup

## Task

Change `log_level=info` to `log_level=debug` in `~/config/service.conf`, and keep the original as `~/config/service.conf.bak`.

## Checks

Your answer passes when all of these are true:

- [ ] `service.conf` has `log_level=debug`
- [ ] `service.conf.bak` holds the original

## Hints

<details><summary>Hint 1</summary>

`sed -i.bak` saves the original with a `.bak` suffix before editing.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/service.conf` · mode `644` · 38 bytes

## Try it

```bash
./lab.sh start edit-with-backup
```
