class WelcomeEmailConsumer:
    def __init__(self, user_repository):
        self.user_repository = user_repository
        self.results = {}

    def handle_event(self, user_id):
        email = self.user_repository.get_email(user_id)
        self.results[user_id] = email

    def get_result(self, user_id):
        return self.results.get(user_id)
