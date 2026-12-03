# Wallet Service

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the
business logic. Both deposit and withdrawal are split into two phases: start (reads the balance) and
commit (writes the new balance), matching how a real queued/distributed ledger separates checking a
balance from confirming a change against it.

Deposit and withdrawal attempts must stay correct when they happen at the same time: the final balance
must reflect BOTH changes. Fix services/walletService.cpp so a concurrent deposit and withdrawal can't
overwrite each other's result.
