import asyncio
from repositories.user_repository import UserRepository
from repositories.event_bus import EventBus
from services.welcome_email_consumer import WelcomeEmailConsumer
from services.user_service import UserService


def setup():
    user_repository = UserRepository()
    event_bus = EventBus()
    welcome_email_consumer = WelcomeEmailConsumer(user_repository)
    event_bus.subscribe(lambda user_id: welcome_email_consumer.handle_event(user_id))
    user_service = UserService(user_repository, event_bus)
    return user_repository, welcome_email_consumer, user_service


async def case_p1():
    user_repository, welcome_email_consumer, user_service = setup()
    await user_service.register_user('user1', 'alice@example.com')
    return user_repository.get_email('user1') == 'alice@example.com'


async def case_f1():
    user_repository, welcome_email_consumer, user_service = setup()
    await user_service.register_user('user1', 'alice@example.com')
    return welcome_email_consumer.get_result('user1') == 'alice@example.com'


async def case_f2():
    user_repository, welcome_email_consumer, user_service = setup()
    await user_service.register_user('user2', 'bob@example.com')
    return welcome_email_consumer.get_result('user2') == 'bob@example.com'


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
