# Wallet Service

A small layered wallet backend: repositories/ hold in-memory balance state, services/ implement the
business logic. Both deposit and withdrawal read the current balance, then write back a new balance, a
real round trip to storage happens between those two steps.

deposit(amount) and withdraw(amount) must stay correct when they happen close together: the final
balance must reflect BOTH changes. Fix src/services/WalletService.js so a concurrent deposit and
withdrawal can't overwrite each other's result.
