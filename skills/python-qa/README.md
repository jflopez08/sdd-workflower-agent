# python-qa

Comprehensive Python quality assurance covering testing, linting, and type checking.

## What it does

Provides complete guidance for Python quality assurance including testing with `pytest`, linting with `ruff`, type checking with `mypy`/`pyright`, and formatting with `ruff format`/`black`. Covers unit tests, integration tests, fixtures, parametrization, mocking, and CI/CD integration.

## How to invoke

```
create tests for this Python code
set up linting for Python project
help with pytest
add type annotations
configure ruff
improve test coverage
set up mypy
```

## Example output

Question: "Create a test for this function"

Normal response:
> ```python
> import pytest
> 
> @pytest.mark.parametrize("input_val,expected", [
>     ([1, 2, 3], 6),
>     ([0, 5, 10], 15),
>     ([-1, -2, -3], -6),
>     ([], 0),
> ])
> def test_calculate_sum_returns_correct_sum(input_val, expected):
>     # Act
>     result = calculate_sum(input_val)
>     
>     # Assert
>     assert result == expected
> 
> def test_calculate_sum_with_none_raises_error():
>     # Act & Assert
>     with pytest.raises(TypeError):
>         calculate_sum(None)
> ```
> 
> Run with:
> ```bash
> pytest tests/ -v --cov=src --cov-report=html
> ```

## Key features

- Parametrized tests with pytest
- Fixtures and conftest.py
- Mocking with unittest.mock and pytest-mock
- Type annotations and mypy/pyright checking
- Ruff linting and formatting
- Coverage reporting with pytest-cov
- CI/CD integration examples
- Pre-commit hooks
- Property-based testing with hypothesis

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions