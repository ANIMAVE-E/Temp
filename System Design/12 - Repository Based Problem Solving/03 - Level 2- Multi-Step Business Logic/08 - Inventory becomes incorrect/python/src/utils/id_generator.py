def create_id_generator(start=1):
    counter = {'next': start}

    def gen():
        val = counter['next']
        counter['next'] += 1
        return val

    return gen
