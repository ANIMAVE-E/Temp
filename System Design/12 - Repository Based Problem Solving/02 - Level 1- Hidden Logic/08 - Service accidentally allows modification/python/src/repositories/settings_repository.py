class SettingsRepository:
    def __init__(self):
        self.settings = {}

    def save(self, setting):
        self.settings[setting['key']] = setting

    def find_by_key(self, key):
        return self.settings.get(key)
