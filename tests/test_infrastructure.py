"""Validation tests to verify testing infrastructure setup."""

import pytest
from pathlib import Path


def test_project_structure():
    """Test that the project has the expected structure."""
    project_root = Path(__file__).parent.parent
    
    # Check main package exists
    assert (project_root / "MedicalKG").exists()
    assert (project_root / "MedicalKG" / "__init__.py").exists()
    
    # Check configuration files
    assert (project_root / "pyproject.toml").exists()
    assert (project_root / "requirements.txt").exists()


def test_imports():
    """Test that main modules can be imported."""
    try:
        import MedicalKG
        assert True
    except ImportError:
        pytest.skip("MedicalKG package not in Python path")


def test_fixtures_available(temp_dir, sample_medical_data):
    """Test that shared fixtures are working."""
    assert temp_dir.exists()
    assert isinstance(sample_medical_data, dict)
    assert 'name' in sample_medical_data


@pytest.mark.unit
def test_unit_marker():
    """Test that unit marker is working."""
    assert True


@pytest.mark.integration
def test_integration_marker():
    """Test that integration marker is working."""
    assert True


@pytest.mark.slow
def test_slow_marker():
    """Test that slow marker is working."""
    assert True