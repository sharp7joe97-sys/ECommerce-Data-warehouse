
from pathlib import Path

import pytest

from src.ingestion import load


def test_nine_datasets_are_configured():
    """Verify all nine source datasets are configured."""
    assert len(load.DATASETS) == 9


def test_dataset_tables_are_unique():
    """Verify every dataset maps to a unique table."""
    tables = [dataset["table"] for dataset in load.DATASETS]

    assert len(tables) == len(set(tables))


def test_required_dataset_fields_exist():
    """Verify each dataset has the required configuration."""
    for dataset in load.DATASETS:
        assert "file" in dataset
        assert "table" in dataset
        assert "dtype" in dataset
        assert "dates" in dataset


def test_validate_files_detects_missing_files(monkeypatch, tmp_path):
    """Verify missing source files raise an error."""
    monkeypatch.setattr(load, "RAW_DIR", tmp_path)

    with pytest.raises(FileNotFoundError, match="Missing source files"):
        load.validate_files()
