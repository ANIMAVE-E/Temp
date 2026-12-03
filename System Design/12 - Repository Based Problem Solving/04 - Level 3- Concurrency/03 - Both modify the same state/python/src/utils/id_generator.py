def create_id_generator(start=1):
    state = {'next': start}

    def gen():
        val = state['next']
        state['next'] += 1
        return val
    return gen
