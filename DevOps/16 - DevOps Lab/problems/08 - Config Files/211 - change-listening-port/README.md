# Change the Listening Port

**Topic:** Config Files · **Level 1** (Easy) · **Problem #211** · Full Access

Source: https://algorithmxlr8.io/solve-devops/change-listening-port

## Task

The app must move from port 8080 to 9090. Change `port=8080` to `port=9090` in `~/config/app.conf`. Every other line must stay the same.

## Checks

Your answer passes when all of these are true:

- [ ] `config/app.conf` has `port=9090` and is otherwise unchanged

## Hints

<details><summary>Hint 1</summary>

`sed -i 's/old/new/' FILE` edits in place.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `config` · mode `755`
📄 `config/app.conf` · mode `644` · 63 bytes

## Try it

```bash
./lab.sh start change-listening-port
```
