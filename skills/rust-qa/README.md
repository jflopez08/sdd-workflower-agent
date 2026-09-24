# rust-qa

Comprehensive Rust quality assurance covering testing, linting, and type checking.

## What it does

Provides complete guidance for Rust quality assurance including testing with `cargo test`, linting with `clippy`, type checking with `rustc`, and formatting with `rustfmt`. Covers unit tests, integration tests, doc tests, benchmarks, property-based testing, and CI/CD integration.

## How to invoke

```
create tests for this Rust code
set up clippy for Rust project
help with cargo test
add benchmarks
configure rustfmt
improve test coverage
help with Rust testing
```

## Example output

Question: "Create a test for this function"

Normal response:
> ```rust
> #[cfg(test)]
> mod tests {
>     use super::*;
> 
>     #[test]
>     fn test_calculate_sum_valid_input_returns_correct_sum() {
>         // Arrange
>         let input = vec![1, 2, 3];
>         let expected = 6;
> 
>         // Act
>         let result = calculate_sum(&input);
> 
>         // Assert
>         assert_eq!(result, expected);
>     }
> 
>     #[test]
>     fn test_calculate_sum_empty_input_returns_zero() {
>         let result = calculate_sum(&[]);
>         assert_eq!(result, 0);
>     }
> 
>     #[test]
>     #[should_panic(expected = "overflow")]
>     fn test_calculate_sum_overflow_panics() {
>         let input = vec![i32::MAX, 1];
>         calculate_sum(&input);
>     }
> }
> ```
> 
> Run with:
> ```bash
> cargo test -- --nocapture
> cargo test --release
> ```

## Key features

- Unit tests with `#[test]` attribute
- Integration tests in `tests/` directory
- Doc tests in documentation comments
- Benchmarks with criterion
- Property-based testing with proptest
- Clippy linting with custom rules
- rustfmt formatting configuration
- CI/CD integration examples
- Coverage with tarpaulin or llvm-cov
- Mocking with mockall

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions