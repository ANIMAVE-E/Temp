class UserRepository:
    def __init__(self):
        self.users = []

    def save(self, user):
        self.users.append(user)

    def find_by_email(self, email):
        for u in self.users:
            if u['email'] == email:
                return u
        return None
