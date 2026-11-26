import pytest
from fastapi.testclient import TestClient

import main


@pytest.fixture()
def client(tmp_path, monkeypatch):
    monkeypatch.setattr(main, 'DB_PATH', tmp_path / 'test.db')
    with TestClient(main.app) as test_client:
        yield test_client


def register(client, email='a@test.com', password='motdepasse1'):
    response = client.post('/signup', json={'email': email, 'password': password})
    assert response.status_code == 201
    return {'Authorization': f"Bearer {response.json()['access_token']}"}


PERSON = {'nom': 'Trabelsi', 'prenom': 'Sami', 'telephone': '98123456'}


def test_health(client):
    assert client.get('/health').json() == {'status': 'ok'}


def test_login_returns_jwt(client):
    register(client)
    response = client.post('/login', data={'username': 'a@test.com', 'password': 'motdepasse1'})
    assert response.status_code == 200
    assert response.json()['token_type'] == 'bearer'


def test_login_wrong_password_is_401(client):
    register(client)
    response = client.post('/login', data={'username': 'a@test.com', 'password': 'mauvais-mdp'})
    assert response.status_code == 401


def test_signup_duplicate_email_is_409(client):
    register(client)
    response = client.post('/signup', json={'email': 'a@test.com', 'password': 'motdepasse1'})
    assert response.status_code == 409


def test_protected_route_without_token_is_401(client):
    assert client.get('/personnes').status_code == 401


def test_protected_route_with_invalid_token_is_401(client):
    response = client.get('/personnes', headers={'Authorization': 'Bearer faux.jeton.ici'})
    assert response.status_code == 401


def test_crud_flow(client):
    headers = register(client)
    created = client.post('/personnes', json=PERSON, headers=headers)
    assert created.status_code == 201
    person_id = created.json()['id']

    assert client.get('/personnes', headers=headers).json() == [{**PERSON, 'id': person_id}]
    assert client.get(f'/personnes/{person_id}', headers=headers).json()['prenom'] == 'Sami'

    updated = client.put(f'/personnes/{person_id}', json={**PERSON, 'prenom': 'Samir'}, headers=headers)
    assert updated.status_code == 200
    assert updated.json()['prenom'] == 'Samir'

    assert client.delete(f'/personnes/{person_id}', headers=headers).status_code == 204
    assert client.get('/personnes', headers=headers).json() == []


def test_duplicate_phone_is_400(client):
    headers = register(client)
    assert client.post('/personnes', json=PERSON, headers=headers).status_code == 201
    response = client.post('/personnes', json={**PERSON, 'nom': 'Autre'}, headers=headers)
    assert response.status_code == 400
    assert response.json()['detail'] == 'Ce numéro existe déjà'


def test_unknown_id_is_404(client):
    headers = register(client)
    assert client.get('/personnes/999', headers=headers).status_code == 404
    assert client.put('/personnes/999', json=PERSON, headers=headers).status_code == 404
    assert client.delete('/personnes/999', headers=headers).status_code == 404


def test_invalid_payload_is_422(client):
    headers = register(client)
    response = client.post('/personnes', json={**PERSON, 'telephone': '1'}, headers=headers)
    assert response.status_code == 422


def test_contacts_belong_to_their_owner(client):
    alice = register(client, 'alice@test.com')
    bob = register(client, 'bob@test.com')
    person_id = client.post('/personnes', json=PERSON, headers=alice).json()['id']
    assert client.get('/personnes', headers=bob).json() == []
    assert client.get(f'/personnes/{person_id}', headers=bob).status_code == 404
    assert client.delete(f'/personnes/{person_id}', headers=bob).status_code == 404
