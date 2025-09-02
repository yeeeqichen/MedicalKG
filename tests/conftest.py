"""Shared pytest fixtures for the MedicalKG project."""

import tempfile
import shutil
from pathlib import Path
from unittest.mock import Mock, patch
import pytest


@pytest.fixture
def temp_dir():
    """Create a temporary directory for tests."""
    temp_path = tempfile.mkdtemp()
    yield Path(temp_path)
    shutil.rmtree(temp_path)


@pytest.fixture
def mock_scrapy_settings():
    """Mock Scrapy settings for testing."""
    return {
        'BOT_NAME': 'MedicalKG',
        'SPIDER_MODULES': ['MedicalKG.spiders'],
        'NEWSPIDER_MODULE': 'MedicalKG.spiders',
        'ROBOTSTXT_OBEY': True,
    }


@pytest.fixture
def mock_neo4j_connection():
    """Mock Neo4j database connection."""
    with patch('py2neo.Graph') as mock_graph:
        mock_instance = Mock()
        mock_graph.return_value = mock_instance
        yield mock_instance


@pytest.fixture
def mock_mongodb_connection():
    """Mock MongoDB connection."""
    with patch('pymongo.MongoClient') as mock_client:
        mock_instance = Mock()
        mock_client.return_value = mock_instance
        yield mock_instance


@pytest.fixture
def sample_medical_data():
    """Sample medical data for testing."""
    return {
        'name': '阿司匹林',
        'category': '药物',
        'description': '解热镇痛药',
        'effects': ['解热', '镇痛', '抗炎'],
        'side_effects': ['胃肠道反应', '过敏反应']
    }


@pytest.fixture
def mock_response():
    """Mock Scrapy response object."""
    response = Mock()
    response.url = 'https://example.com/test'
    response.status = 200
    response.text = '<html><body>Test content</body></html>'
    response.css.return_value.extract.return_value = ['Test data']
    return response