# Wallet Service

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the
business logic. Withdrawing money involves reading the current balance, then writing back the balance
minus the amount, a real round trip to storage happens between those two steps.

withdraw(amount) must stay correct when two withdrawals happen close together: the final balance must
reflect BOTH deductions, not just one. Fix src/services/WalletService.js so a concurrent second
withdrawal can't silently overwrite the first one's deduction.
