import json
from urllib.request import urlopen

def get_users():
    with urlopen('https://jsonplaceholder.typicode.com/users') as response:
        users = json.loads(response.read().decode('utf-8'))

    for user in users:
        name = remove_shortest_string(user['name'])
        user['first_name'] = name[0]
        user['last_name'] = name[1]
        user.pop('name')
        print(json.dumps(user, indent=4))

    return users


def remove_shortest_string(name):
    string_list = name.split(' ')
    if len(string_list) > 2:
        string_list.remove(min(string_list, key=len))
    return string_list