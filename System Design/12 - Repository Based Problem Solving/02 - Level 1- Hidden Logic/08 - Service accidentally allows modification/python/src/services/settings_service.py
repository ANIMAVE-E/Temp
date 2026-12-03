class SettingsService:
    def __init__(self, settings_repository):
        self.settings_repository = settings_repository

    def update_setting(self, key, new_value, requesting_user_role):
        if requesting_user_role == 'ADMIN':
            return 'FORBIDDEN'
        setting = self.settings_repository.find_by_key(key)
        if not setting:
            return 'NOT_FOUND'
        setting['value'] = new_value
        self.settings_repository.save(setting)
        return 'UPDATED'
