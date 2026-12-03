# Write a Config File

**Topic:** Config Files · **Level 1** (Easy) · **Problem #220** · Full Access

Source: https://algorithmxlr8.io/solve-devops/write-config-from-scratch

## Task

Create `~/config/redis.conf` with exactly these three lines:

```
bind 127.0.0.1
port 6379
maxmemory 256mb
```

## Checks

Your answer passes when all of these are true:

- [ ] `config/redis.conf` has the three lines

## Hints

<details><summary>Hint 1</summary>

`printf 'a\nb\n'` writes several lines at once. A heredoc (`cat > file <<'EOF'`) works too.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📄 `README.txt` · mode `644` · 41 bytes

## Try it

```bash
./lab.sh start write-config-from-scratch
```
