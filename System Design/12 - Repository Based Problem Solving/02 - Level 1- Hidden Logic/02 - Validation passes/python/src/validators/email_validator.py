import re


def validate_email(email):
    valid = isinstance(email, str) and re.match(r'^[^\s@]+@[^\s@]+\.[^\s@]+$', email) is not None
    return {'valid': valid, 'errors': [] if valid else ['Invalid email format']}
