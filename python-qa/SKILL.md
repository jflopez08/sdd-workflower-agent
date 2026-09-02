---
name: python-qa
description: >-
  Comprehensive Python quality assurance guidance covering testing (pytest), linting (ruff),
  type checking (mypy/pyright), formatting, and code quality. Use when the user asks for test
  creation, type annotations, linting setup, code quality improvements, or CI/CD quality checks
  for Python projects. Also trigger for phrases like "write a pytest test", "set up ruff",
  "add type hints", "configure mypy", "parametrize a test", "add fixtures", or "Python coverage".
metadata:
  author: Product Excellence Office
  version: "1.10.0"
  display_name: Python QA
  short_description: Comprehensive Python QA — pytest, ruff, mypy/pyright, fixtures, parametrization, and CI/CD integration.
  iconName: checkmark
  example_prompts:
    - "Write pytest tests for this Python function"
    - "Set up ruff linting for my Python project"
    - "Add type hints and configure mypy"
    - "Create parametrized test cases with pytest"
    - "Configure pre-commit hooks for Python"
---

Comprehensive Python quality assurance covering testing, linting, type checking, and code quality. Prefer automated tooling and clear standards.

## When to use

Use this skill when the user:
- asks for test creation, coverage improvements, or test-driven development (TDD)
- mentions pytest, unit tests, integration tests, or test suites
- needs help with type checking, type annotations, or mypy/pyright
- wants linting setup or code quality improvements (ruff, flake8, pylint)
- requests code formatting guidance (black, ruff format)
- needs CI/CD quality check configuration
- wants to improve code maintainability and catch bugs early
- requests help with test fixtures, mocking, or parametrization

## Quality assurance tools

### Testing: pytest

Primary testing framework for Python. Provides fixtures, parametrization, and extensive plugin ecosystem.

### Linting: ruff

Fast, modern Python linter written in Rust. Replaces flake8, isort, and many other tools.

### Type checking: mypy / pyright

Static type checkers that verify type annotations and catch type-related bugs before runtime.

### Formatting: ruff format / black

Automatic code formatters that enforce consistent style.

## Testing with pytest

### Core standards

### File structure

```text
tests/
├── __init__.py
├── conftest.py
├── test_module.py
├── test_integration.py
└── fixtures/
    ├── sample.csv
    └── test_data.json
```

### Naming

- test files: `test_*.py` or `*_test.py`
- test functions: `test_<function_name>_<scenario>_<expected_result>`
- test classes: `Test<ClassName>` (optional grouping)
- prefer descriptive names over short names

### Test shape

Use AAA pattern:

```python
def test_function_scenario_result():
    # Arrange
    input_data = [1, 2, 3]
    expected = 6

    # Act
    result = calculate_sum(input_data)

    # Assert
    assert result == expected
```

## Common patterns

### Parametrized tests

```python
import pytest

@pytest.mark.parametrize("input_val,expected", [
    (1, 2),
    (2, 4),
    (3, 6),
])
def test_double_value(input_val, expected):
    assert double(input_val) == expected
```

### Fixtures

```python
@pytest.fixture
def sample_data():
    return {"name": "test", "value": 42}

@pytest.fixture
def temp_file(tmp_path):
    """Fixture with setup and teardown."""
    file_path = tmp_path / "test.txt"
    file_path.write_text("test content")
    yield file_path
    # Cleanup happens automatically with tmp_path

def test_with_fixture(sample_data):
    assert sample_data["value"] == 42
```

### Exception testing

```python
def test_function_raises_error():
    with pytest.raises(ValueError, match="Invalid input"):
        process_data(None)
```

### Mocking

```python
from unittest.mock import patch, MagicMock

@patch("module.external_api_call")
def test_with_mock(mock_api):
    mock_api.return_value = {"status": "success"}
    result = function_using_api()
    assert result["status"] == "success"
    mock_api.assert_called_once()

def test_with_mocker(mocker):
    """Using pytest-mock plugin."""
    mock_api = mocker.patch("module.external_api_call")
    mock_api.return_value = {"status": "success"}
    result = function_using_api()
    assert result["status"] == "success"
```

## Project patterns

### Data-processing tools

Focus on:
- happy path behavior
- empty input and `None` values
- malformed input
- boundary values (min/max, zero, negative)
- file I/O behavior (missing files, permissions)
- CLI argument parsing
- transformation correctness
- data type validation

### CLI tools

Prefer subprocess or framework-native CLI test helpers. Verify:
- exit code (0 for success, non-zero for errors)
- stdout/stderr content
- required argument handling
- invalid input behavior
- help text and usage messages

### API endpoints

Test:
- successful responses (200, 201)
- error responses (400, 404, 500)
- request validation
- authentication/authorization
- rate limiting
- response schema

### External systems

Mock network, database, and subprocess boundaries unless the user explicitly wants integration coverage. Use [`responses`](https://github.com/getsentry/responses) for HTTP mocking or [`pytest-mock`](https://github.com/pytest-dev/pytest-mock/) for general mocking.

## Coverage checklist

Aim for:
- public functions covered
- happy paths and edge cases covered
- error handling tested
- repeated setup extracted into fixtures
- mocks used for external dependencies
- tests independent and order-safe
- parametrization used where it reduces duplication

## Test execution

```bash
# Run all tests with verbose output
pytest tests/ -v

# Run with coverage report
pytest tests/ --cov=module_name --cov-report=html

# Run specific test file
pytest tests/test_module.py -v

# Run tests matching pattern
pytest tests/ -k "test_calculate" -v

# Show print statements
pytest tests/ -v -s

# Run only failed tests from last run
pytest tests/ --lf

# Run tests in parallel
pytest tests/ -n auto

# Run with markers
pytest tests/ -m "slow" -v

# Stop on first failure
pytest tests/ -x
```

## Best practices

- test behavior, not implementation details
- keep tests small and focused
- use descriptive names
- use `tmp_path` fixture for file operations
- mock external dependencies in unit tests
- cover edge cases like empty input, `None`, and invalid types
- keep unit tests fast
- prefer parametrization over copy-pasted tests
- use markers (`@pytest.mark.slow`, `@pytest.mark.integration`) to categorize tests
- isolate tests from each other (no shared state)

## Recommendation pattern

When generating tests:
1. analyze the code to identify public behavior and failure modes
2. choose appropriate scope (unit vs integration)
3. create fixtures for repeated setup and shared resources
4. write the smallest useful happy-path tests first
5. add edge-case and error-path coverage
6. verify mocks are used appropriately for external dependencies
7. ensure tests are independent and can run in any order
8. include commands to run and verify the tests

## Common pytest plugins

- `pytest-cov`: coverage reporting
- `pytest-mock`: enhanced mocking with `mocker` fixture
- `pytest-xdist`: parallel test execution
- `pytest-asyncio`: async test support
- `pytest-timeout`: test timeout enforcement
- `pytest-benchmark`: performance benchmarking

## Linting with ruff

### Configuration

Create `pyproject.toml`:

```toml
[tool.ruff]
line-length = 88
target-version = "py311"

[tool.ruff.lint]
select = [
    "E",   # pycodestyle errors
    "W",   # pycodestyle warnings
    "F",   # pyflakes
    "I",   # isort
    "N",   # pep8-naming
    "UP",  # pyupgrade
    "B",   # flake8-bugbear
    "C4",  # flake8-comprehensions
    "SIM", # flake8-simplify
]
ignore = ["E501"]  # line too long (handled by formatter)

[tool.ruff.lint.per-file-ignores]
"tests/**/*.py" = ["S101"]  # allow assert in tests
```

### Common commands

```bash
# Check all files
ruff check .

# Fix auto-fixable issues
ruff check --fix .

# Format code
ruff format .

# Check and format
ruff check --fix . && ruff format .
```

### Key rule categories

- `E`, `W`: PEP 8 style violations
- `F`: logical errors (undefined names, unused imports)
- `I`: import sorting
- `N`: naming conventions
- `UP`: Python version upgrades (use modern syntax)
- `B`: common bug patterns
- `C4`: comprehension improvements
- `SIM`: code simplification suggestions

## Type checking with mypy

### Configuration

Create `pyproject.toml`:

```toml
[tool.mypy]
python_version = "3.11"
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true
disallow_incomplete_defs = true
check_untyped_defs = true
no_implicit_optional = true
warn_redundant_casts = true
warn_unused_ignores = true
warn_no_return = true
strict_equality = true

[[tool.mypy.overrides]]
module = "tests.*"
disallow_untyped_defs = false
```

### Common commands

```bash
# Check all files
mypy .

# Check specific file
mypy src/module.py

# Generate coverage report
mypy --html-report ./mypy-report .

# Show error codes
mypy --show-error-codes .
```

### Type annotation patterns

```python
from typing import Optional, List, Dict, Union, Callable

def process_data(
    items: List[str],
    config: Optional[Dict[str, int]] = None,
    callback: Callable[[str], bool] | None = None
) -> Dict[str, List[str]]:
    """Process items with optional config and callback."""
    result: Dict[str, List[str]] = {}
    # Implementation
    return result

# Type aliases for complex types
UserId = int
UserData = Dict[str, Union[str, int, bool]]

def get_user(user_id: UserId) -> UserData:
    return {"name": "Alice", "age": 30, "active": True}
```

## Type checking with pyright

### Configuration

Create `pyrightconfig.json`:

```json
{
  "include": ["src"],
  "exclude": ["**/__pycache__", "build", "dist"],
  "pythonVersion": "3.11",
  "typeCheckingMode": "strict",
  "reportMissingImports": true,
  "reportMissingTypeStubs": false,
  "reportUnusedImport": true,
  "reportUnusedVariable": true,
  "reportDuplicateImport": true
}
```

### Common commands

```bash
# Check all files
pyright

# Check specific file
pyright src/module.py

# Watch mode
pyright --watch

# Generate stats
pyright --stats
```

### Pyright vs mypy

- **pyright**: Faster, better IDE integration, stricter by default
- **mypy**: More mature, larger ecosystem, more configuration options
- Use pyright for editor integration, mypy for CI/CD

## Code formatting

### Using ruff format

```bash
# Format all files
ruff format .

# Check formatting without changes
ruff format --check .

# Format specific file
ruff format src/module.py
```

### Using black (alternative)

```bash
# Format all files
black .

# Check formatting
black --check .

# Show diff
black --diff .
```

Configuration in `pyproject.toml`:

```toml
[tool.black]
line-length = 88
target-version = ['py311']
include = '\.pyi?$'
```

## Pre-commit hooks

Create `.pre-commit-config.yaml`:

```yaml
repos:
  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.1.9
    hooks:
      - id: ruff
        args: [--fix]
      - id: ruff-format

  - repo: https://github.com/pre-commit/mirrors-mypy
    rev: v1.8.0
    hooks:
      - id: mypy
        additional_dependencies: [types-requests]

  - repo: local
    hooks:
      - id: pytest
        name: pytest
        entry: pytest
        language: system
        pass_filenames: false
        always_run: true
```

Install and run:

```bash
# Install pre-commit
pip install pre-commit

# Install hooks
pre-commit install

# Run manually
pre-commit run --all-files
```

## CI/CD integration

### GitHub Actions example

```yaml
name: Quality Checks

on: [push, pull_request]

jobs:
  qa:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      
      - name: Install dependencies
        run: |
          pip install -e ".[dev]"
      
      - name: Lint with ruff
        run: |
          ruff check .
          ruff format --check .
      
      - name: Type check with mypy
        run: mypy .
      
      - name: Test with pytest
        run: |
          pytest --cov=src --cov-report=xml
      
      - name: Upload coverage
        uses: codecov/codecov-action@v3
```

## Quality checklist

Before committing code, ensure:
- [ ] All tests pass (`pytest`)
- [ ] No linting errors (`ruff check`)
- [ ] Code is formatted (`ruff format`)
- [ ] Type checking passes (`mypy` or `pyright`)
- [ ] Coverage meets threshold (typically 80%+)
- [ ] No security issues (`bandit` for security scanning)
- [ ] Documentation is updated

## Development dependencies

Typical `pyproject.toml` dev dependencies:

```toml
[project.optional-dependencies]
dev = [
    "pytest>=7.4.0",
    "pytest-cov>=4.1.0",
    "pytest-mock>=3.11.0",
    "pytest-asyncio>=0.21.0",
    "ruff>=0.1.9",
    "mypy>=1.8.0",
    "black>=23.12.0",
    "pre-commit>=3.6.0",
]
```

Install with: `pip install -e ".[dev]"`

## Tool comparison

| Tool | Purpose | Speed | Strictness | Ecosystem |
|------|---------|-------|------------|-----------|
| ruff | Linting + Format | ⚡⚡⚡ | Medium | Growing |
| black | Formatting | ⚡⚡ | Opinionated | Mature |
| mypy | Type checking | ⚡ | Configurable | Mature |
| pyright | Type checking | ⚡⚡⚡ | Strict | Growing |
| pytest | Testing | ⚡⚡ | Flexible | Extensive |

## Recommendation pattern

When setting up QA for a Python project:
1. Start with pytest for testing
2. Add ruff for linting and formatting (replaces multiple tools)
3. Choose mypy (mature) or pyright (faster) for type checking
4. Configure pre-commit hooks for automatic checks
5. Set up CI/CD pipeline with all quality checks
6. Gradually increase strictness as codebase matures
7. Document quality standards in CONTRIBUTING.md

## Boundaries

Provide quality assurance guidance and tooling recommendations. Do not invent behavior not supported by the code or requirements. If expected behavior is ambiguous, call out the ambiguity and recommend the safest approach. When quality requirements are unclear, ask clarifying questions before generating configurations or tests.