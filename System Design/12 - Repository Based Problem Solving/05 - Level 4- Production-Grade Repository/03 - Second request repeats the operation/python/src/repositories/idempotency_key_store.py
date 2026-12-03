import asyncio


class IdempotencyKeyStore:
    def __init__(self):
        self.keys = {}

    async def has(self, key):
        await asyncio.sleep(0.01)
        return key in self.keys

    def get(self, key):
        return self.keys.get(key)

    def set(self, key, value):
        self.keys[key] = value
