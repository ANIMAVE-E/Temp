from repositories.settings_repository import SettingsRepository
from services.settings_service import SettingsService
from models.setting import create_setting


def run_case(settings, key, new_value, role, expected):
    repo = SettingsRepository()
    for s in settings:
        repo.save(create_setting(s['key'], s['value']))
    svc = SettingsService(repo)
    result = svc.update_setting(key, new_value, role)
    return result == expected


cases = [
    ('P1', [{'key':'maxUsers','value':'10'}], 'maxUsers', '20', 'ADMIN', 'UPDATED'),
    ('F1', [{'key':'maxUsers','value':'10'}], 'maxUsers', '999', 'VIEWER', 'FORBIDDEN'),
    ('F2', [], 'maxUsers', '20', 'ADMIN', 'NOT_FOUND'),
]
passed = 0
for case_id, settings, key, new_value, role, expected in cases:
    ok = run_case(settings, key, new_value, role, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
