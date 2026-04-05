import pytest
import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'app'))
from app import app

@pytest.fixture
def client():
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client

def test_health_check(client):
    """Health endpoint returns 200 and healthy status."""
    response = client.get('/health')
    assert response.status_code == 200
    data = response.get_json()
    assert data['status'] == 'healthy'

def test_index_page(client):
    """Root page returns 200."""
    response = client.get('/')
    assert response.status_code == 200
    assert b'CI/CD' in response.data

def test_api_info(client):
    """API info endpoint returns correct structure."""
    response = client.get('/api/info')
    assert response.status_code == 200
    data = response.get_json()
    assert 'app' in data
    assert 'version' in data
    assert data['app'] == 'cicd-demo'

def test_health_returns_json(client):
    """Health endpoint Content-Type is JSON."""
    response = client.get('/health')
    assert 'application/json' in response.content_type
