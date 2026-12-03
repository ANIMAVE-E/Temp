import asyncio
from repositories.wallet_repository import WalletRepository
from services.wallet_service import WalletService


async def case_p1():
    repo = WalletRepository(100)
    svc = WalletService(repo)
    result = await svc.deposit(50)
    final_balance = await repo.get_balance()
    return result == 'DEPOSITED' and final_balance == 150


async def case_f1():
    repo = WalletRepository(100)
    svc = WalletService(repo)
    r_dep, r_wd = await asyncio.gather(svc.deposit(50), svc.withdraw(30))
    final_balance = await repo.get_balance()
    return r_dep == 'DEPOSITED' and r_wd == 'WITHDRAWN' and final_balance == 120


async def case_f2():
    repo = WalletRepository(200)
    svc = WalletService(repo)
    r_dep, r_wd = await asyncio.gather(svc.deposit(80), svc.withdraw(60))
    final_balance = await repo.get_balance()
    return r_dep == 'DEPOSITED' and r_wd == 'WITHDRAWN' and final_balance == 220


async def main():
    cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
    passed = 0
    for case_id, fn in cases:
        ok = await fn()
        if ok:
            passed += 1
        print(('PASS' if ok else 'FAIL') + ' ' + case_id)
    print(f'RESULT {passed}/{len(cases)}')


asyncio.run(main())
