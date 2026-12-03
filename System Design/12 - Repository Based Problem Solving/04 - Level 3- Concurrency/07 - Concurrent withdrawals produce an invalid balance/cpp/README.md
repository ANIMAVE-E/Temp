# Wallet Service

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the
business logic. Withdrawal is split into two phases: startWithdrawal() reads the balance, and
commitWithdrawal() actually writes it back, matching how a real queued/distributed ledger separates
checking a balance from confirming a debit against it.

commitWithdrawal() must stay correct for two concurrent attempts: the final balance must reflect BOTH
deductions, not just one. Fix services/walletService.cpp so a second commit can't silently overwrite the
first one's deduction.
