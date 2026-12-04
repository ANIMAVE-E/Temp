# Password Policies

*Linux › 34: Security*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/password-policies

Password rules are worth setting and most organisations set the wrong ones. The guidance changed and a lot of policies did not.

---

## 1. What Actually Helps

![The three parts of a policy that genuinely helps](../images/password-policies/1785571019828-206042141.png)

- **Length** matters far more than character variety. A long passphrase beats a short complex one.
- **Blocking known breached passwords** stops the attack that actually succeeds.
- **Not forcing rotation** without a reason, because it pushes people toward predictable patterns.

The old advice of eight characters with a symbol, changed every ninety days, produced `Summer2024!` everywhere. That is worse than a long passphrase nobody rotates.

---

## 2. Setting Requirements

```bash
sudo apt install libpam-pwquality
sudo nano /etc/security/pwquality.conf

minlen = 14
minclass = 2
maxrepeat = 3
dictcheck = 1
```

`minlen 14` with `dictcheck` is a better policy than a long list of character requirements.

---

## 3. A Real-Life Analogy

A long combination against a short one with an odd symbol on the dial.

Adding one unusual character multiplies the possibilities a little. Adding four more digits multiplies them enormously.

---

## 4. Ageing

```bash
sudo chage -M 365 asha        # maximum age
sudo chage -m 1 asha          # minimum days between changes
sudo chage -W 14 asha         # warn 14 days before expiry
sudo chage -l asha            # show the settings
```

Current guidance from NIST is not to force periodic changes at all, and to require one only when there is evidence of compromise.

Many organisations still mandate rotation for compliance reasons. A long maximum age is a reasonable compromise.

---

## 5. Locking Out Repeated Failures

```bash
# /etc/security/faillock.conf
deny = 5
unlock_time = 900

faillock --user asha          # see the counter
sudo faillock --user asha --reset
```

Five failures then a fifteen minute lockout stops guessing without permanently locking out someone who mistyped.

---

## 6. Checking Existing Accounts

```bash
sudo awk -F: '$2 == "" {print $1}' /etc/shadow      # empty passwords
sudo passwd -S -a | grep -v PS                      # accounts without a usable password
sudo chage -l asha | grep -i expire
```

An empty password field is a genuine finding. It means the account can be used with no credential at all.

---

## 7. Keys and Two Factors Beat Policy

```bash
# in sshd_config
PasswordAuthentication no
```

The best password policy for a server is not having passwords. SSH keys remove the entire category of guessing attacks.

Where passwords are unavoidable, a second factor does more than any complexity rule. A stolen password alone stops being enough.

---

