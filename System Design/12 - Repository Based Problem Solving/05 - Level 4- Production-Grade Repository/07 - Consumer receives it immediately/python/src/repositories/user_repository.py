import asyncio


class UserRepository:
    def __init__(self):
        self.users = {}

    async def create_user_record(self, user_id, email):
        await asyncio.sleep(0)
        self.users[user_id] = email

    def get_email(self, user_id):
        return self.users.get(user_id)
