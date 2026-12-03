class IdempotencyKeyStore:
    def __init__(self):
        self.keys = {}

    def has(self, key):
        return key in self.keys

    def get(self, key):
        return self.keys.get(key)

    def set(self, key, value):
        self.keys[key] = value
