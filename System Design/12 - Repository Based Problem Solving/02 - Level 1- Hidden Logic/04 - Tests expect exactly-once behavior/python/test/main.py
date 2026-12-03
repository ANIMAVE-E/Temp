from repositories.sent_key_store import SentKeyStore
from services.notification_service import NotificationService


def run_case(calls, expected_count):
    svc = NotificationService(SentKeyStore())
    for c in calls:
        svc.send_notification(c['userId'], c['message'], c['key'])
    return svc.sent_count == expected_count


cases = [
    ('P1', [{'userId':'u1','message':'hi','key':'k1'}], 1),
    ('F1', [{'userId':'u1','message':'hi','key':'k1'}, {'userId':'u1','message':'hi','key':'k1'}], 1),
    ('F2', [{'userId':'u2','message':'hey','key':'k2'}, {'userId':'u2','message':'hey','key':'k2'}, {'userId':'u3','message':'yo','key':'k3'}], 2),
]
passed = 0
for case_id, calls, expected in cases:
    ok = run_case(calls, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
