import asyncio


class UserService:
    def __init__(self, user_repository, event_bus):
        self.user_repository = user_repository
        self.event_bus = event_bus

    async def register_user(self, user_id, email):
        # BUG: publishes the "user registered" event immediately,
        # without waiting for the database write to actually commit
        # first.
        write_task = asyncio.create_task(self.user_repository.create_user_record(user_id, email))
        self.event_bus.publish(user_id)
        await write_task
        return 'REGISTERED'
