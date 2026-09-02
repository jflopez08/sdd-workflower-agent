---
name: rust-qa
description: >-
  Comprehensive Rust quality assurance guidance covering testing (cargo test), linting (clippy),
  type checking (rustc), formatting (rustfmt), and code quality. Use when the user asks for test
  creation, clippy setup, code quality improvements, or CI/CD quality checks for Rust projects.
  Also trigger for phrases like "write a Rust test", "run clippy", "add property tests",
  "configure rustfmt", "add criterion benchmarks", "check unsafe code", or "Rust coverage".
metadata:
  author: Product Excellence Office
  version: "1.10.0"
  display_name: Rust QA
  short_description: Comprehensive Rust QA — cargo test, clippy, rustfmt, criterion benchmarks, property tests, and CI/CD integration.
  iconName: checkmark
  example_prompts:
    - "Write unit tests for this Rust module"
    - "Configure clippy with strict settings"
    - "Add criterion benchmarks to my Rust project"
    - "Set up property-based tests with proptest"
    - "Configure pre-commit hooks for Rust"
---

Comprehensive Rust quality assurance covering testing, linting, type checking, and code quality. Prefer automated tooling and clear standards.

## When to use

Use this skill when the user:
- asks for test creation, coverage improvements, or test-driven development (TDD)
- mentions cargo test, unit tests, integration tests, or test suites
- needs help with type safety, trait bounds, or lifetime annotations
- wants linting setup or code quality improvements (clippy)
- requests code formatting guidance (rustfmt)
- needs CI/CD quality check configuration
- wants to improve code maintainability and catch bugs early
- requests help with test fixtures, mocking, or property-based testing
- mentions benchmarking or performance testing

## Quality assurance tools

### Testing: cargo test

Built-in testing framework with excellent integration. Supports unit tests, integration tests, doc tests, and benchmarks.

### Linting: clippy

Official Rust linter that catches common mistakes and suggests idiomatic improvements.

### Type checking: rustc

Rust compiler with strong static type checking, ownership verification, and lifetime analysis.

### Formatting: rustfmt

Official Rust code formatter that enforces consistent style.

## Testing with cargo test

### Core standards

### File structure

```text
src/
├── lib.rs
├── main.rs
└── module.rs
tests/
├── integration_test.rs
├── common/
│   └── mod.rs
└── fixtures/
    ├── sample.json
    └── test_data.txt
benches/
└── benchmark.rs
```

### Naming

- test files: `tests/*.rs` for integration tests
- test functions: `#[test] fn test_<function>_<scenario>_<expected>()`
- test modules: `#[cfg(test)] mod tests { ... }` for unit tests
- prefer descriptive names over short names

### Test shape

Use AAA pattern:

```rust
#[test]
fn test_function_scenario_result() {
    // Arrange
    let input = vec![1, 2, 3];
    let expected = 6;

    // Act
    let result = calculate_sum(&input);

    // Assert
    assert_eq!(result, expected);
}
```

## Common patterns

### Unit tests

```rust
// In src/lib.rs or src/module.rs
pub fn add(a: i32, b: i32) -> i32 {
    a + b
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_add_positive_numbers() {
        assert_eq!(add(2, 3), 5);
    }

    #[test]
    fn test_add_negative_numbers() {
        assert_eq!(add(-2, -3), -5);
    }

    #[test]
    fn test_add_zero() {
        assert_eq!(add(0, 5), 5);
    }
}
```

### Integration tests

```rust
// In tests/integration_test.rs
use my_crate::public_api_function;

#[test]
fn test_public_api_integration() {
    let result = public_api_function("input");
    assert!(result.is_ok());
}
```

### Test helpers and fixtures

```rust
// In tests/common/mod.rs
use std::fs;
use std::path::PathBuf;

pub fn setup_test_file(content: &str) -> PathBuf {
    let path = PathBuf::from("/tmp/test_file.txt");
    fs::write(&path, content).unwrap();
    path
}

pub fn cleanup_test_file(path: &PathBuf) {
    let _ = fs::remove_file(path);
}

// In tests/integration_test.rs
mod common;

#[test]
fn test_with_fixture() {
    let file = common::setup_test_file("test content");
    // Test logic here
    common::cleanup_test_file(&file);
}
```

### Error testing

```rust
#[test]
fn test_function_returns_error() {
    let result = parse_data("invalid");
    assert!(result.is_err());
}

#[test]
#[should_panic(expected = "Invalid input")]
fn test_function_panics() {
    process_data(None);
}

#[test]
fn test_specific_error_type() {
    match parse_config("bad.toml") {
        Err(ConfigError::ParseError(_)) => (),
        _ => panic!("Expected ParseError"),
    }
}
```

### Async testing

```rust
#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn test_async_function() {
        let result = fetch_data().await;
        assert!(result.is_ok());
    }

    #[tokio::test]
    async fn test_async_timeout() {
        let result = tokio::time::timeout(
            std::time::Duration::from_secs(1),
            slow_operation()
        ).await;
        assert!(result.is_ok());
    }
}
```

### Property-based testing with proptest

```rust
use proptest::prelude::*;

proptest! {
    #[test]
    fn test_reversing_twice_gives_original(s in "\\PC*") {
        let reversed_once: String = s.chars().rev().collect();
        let reversed_twice: String = reversed_once.chars().rev().collect();
        assert_eq!(s, reversed_twice);
    }

    #[test]
    fn test_addition_commutative(a in 0..1000i32, b in 0..1000i32) {
        assert_eq!(a + b, b + a);
    }
}
```

## Project patterns

### Library crates

Focus on:
- public API behavior
- edge cases (empty input, None, boundary values)
- error handling and error types
- trait implementations
- generic type constraints
- lifetime correctness
- thread safety (Send/Sync)

### Binary crates

Test:
- CLI argument parsing
- exit codes (0 for success, non-zero for errors)
- stdout/stderr output
- file I/O behavior
- configuration loading
- error messages

### Web services (actix-web, axum, rocket)

Test:
- successful responses (200, 201, 204)
- error responses (400, 404, 500)
- request validation
- authentication/authorization
- middleware behavior
- JSON serialization/deserialization
- database interactions (with mocks)

### External systems

Mock network, database, and filesystem boundaries unless the user explicitly wants integration coverage. Use [`mockall`](https://docs.rs/mockall/) for mocking or [`wiremock`](https://docs.rs/wiremock/) for HTTP mocking.

## Coverage checklist

Aim for:
- public functions covered
- happy paths and edge cases covered
- error handling tested
- repeated setup extracted into helper functions
- mocks used for external dependencies
- tests independent and order-safe
- doc tests for public API examples
- benchmarks for performance-critical code

## Test execution

```bash
# Run all tests with output
cargo test

# Run tests with verbose output
cargo test -- --nocapture

# Run specific test
cargo test test_function_name

# Run tests matching pattern
cargo test calculate

# Run only unit tests
cargo test --lib

# Run only integration tests
cargo test --test integration_test

# Run only doc tests
cargo test --doc

# Run tests in release mode (faster)
cargo test --release

# Run tests with multiple threads
cargo test -- --test-threads=4

# Run ignored tests
cargo test -- --ignored

# Show test output even for passing tests
cargo test -- --show-output
```

## Code coverage

```bash
# Install tarpaulin
cargo install cargo-tarpaulin

# Generate coverage report
cargo tarpaulin --out Html --output-dir coverage

# Generate coverage with specific format
cargo tarpaulin --out Xml --out Lcov

# Coverage for specific package
cargo tarpaulin --package my_crate

# Exclude files from coverage
cargo tarpaulin --exclude-files "tests/*"
```

Alternative with llvm-cov:

```bash
# Install llvm-cov
cargo install cargo-llvm-cov

# Generate coverage report
cargo llvm-cov --html

# Generate coverage in lcov format
cargo llvm-cov --lcov --output-path lcov.info

# Show coverage summary
cargo llvm-cov --summary-only
```

## Best practices

- test behavior, not implementation details
- keep tests small and focused
- use descriptive test names
- prefer `assert_eq!` over `assert!` for better error messages
- use `#[ignore]` for slow tests, run with `cargo test -- --ignored`
- mock external dependencies in unit tests
- cover edge cases like empty input, None, and boundary values
- keep unit tests fast (< 1ms each)
- use doc tests for public API examples
- isolate tests from each other (no shared mutable state)
- use `#[cfg(test)]` to exclude test code from release builds
- prefer `Result<T, E>` over panicking in library code

## Recommendation pattern

When generating tests:
1. analyze the code to identify public behavior and failure modes
2. choose appropriate scope (unit vs integration vs doc test)
3. create helper functions for repeated setup
4. write the smallest useful happy-path tests first
5. add edge-case and error-path coverage
6. verify mocks are used appropriately for external dependencies
7. ensure tests are independent and can run in any order
8. include commands to run and verify the tests
9. add doc tests for public API examples

## Common testing crates

- `proptest`: property-based testing
- `quickcheck`: property-based testing (alternative)
- `mockall`: mocking framework
- `wiremock`: HTTP mocking
- `tempfile`: temporary file/directory creation
- `assert_matches`: pattern matching assertions
- `pretty_assertions`: better assertion output
- `rstest`: fixture-based testing
- `criterion`: benchmarking framework
- `tokio-test`: async testing utilities

## Linting with clippy

### Configuration

Create `clippy.toml` or add to `Cargo.toml`:

```toml
# In Cargo.toml
[lints.clippy]
all = "warn"
pedantic = "warn"
nursery = "warn"
cargo = "warn"

# Allow specific lints
too_many_arguments = "allow"
module_name_repetitions = "allow"
```

Or create `.clippy.toml`:

```toml
# Warn on all lints by default
warn-on-all-wildcard-imports = true
disallowed-methods = [
    { path = "std::env::set_var", reason = "Use environment builders instead" },
]
```

### Common commands

```bash
# Run clippy
cargo clippy

# Run clippy on all targets
cargo clippy --all-targets

# Run clippy with warnings as errors
cargo clippy -- -D warnings

# Fix auto-fixable issues
cargo clippy --fix

# Run clippy with specific lint level
cargo clippy -- -W clippy::pedantic

# Run clippy on workspace
cargo clippy --workspace

# Show clippy help
cargo clippy -- -W help
```

### Key lint categories

- `clippy::all`: all default lints
- `clippy::correctness`: code that is outright wrong
- `clippy::suspicious`: code that is most likely wrong or useless
- `clippy::style`: code that should be written in a more idiomatic way
- `clippy::complexity`: code that does something simple but in a complex way
- `clippy::perf`: code that can be written to run faster
- `clippy::pedantic`: lints which are rather strict or have false positives
- `clippy::nursery`: new lints that are still under development
- `clippy::cargo`: lints for Cargo.toml

### Common clippy lints

```rust
// Avoid unwrap in production code
// clippy::unwrap_used
let value = result.expect("descriptive error message");

// Use if let instead of match with single pattern
// clippy::single_match
if let Some(x) = option {
    println!("{}", x);
}

// Avoid unnecessary clones
// clippy::clone_on_copy
let x = 5;
let y = x; // Don't use x.clone() for Copy types

// Use is_empty() instead of len() == 0
// clippy::len_zero
if vec.is_empty() {
    // ...
}

// Avoid redundant field names
// clippy::redundant_field_names
let point = Point { x, y }; // Instead of Point { x: x, y: y }
```

## Type checking with rustc

Rust's compiler provides strong static type checking by default. Focus on:

### Type safety patterns

```rust
// Use newtype pattern for type safety
struct UserId(u64);
struct OrderId(u64);

fn get_user(id: UserId) -> User {
    // Compiler prevents passing OrderId here
}

// Use enums for state machines
enum ConnectionState {
    Disconnected,
    Connecting,
    Connected { session_id: String },
    Error { message: String },
}

// Use Result for error handling
fn parse_config(path: &str) -> Result<Config, ConfigError> {
    // ...
}

// Use Option for nullable values
fn find_user(id: u64) -> Option<User> {
    // ...
}
```

### Lifetime annotations

```rust
// Explicit lifetime when needed
fn longest<'a>(x: &'a str, y: &'a str) -> &'a str {
    if x.len() > y.len() { x } else { y }
}

// Struct with lifetime
struct Parser<'a> {
    input: &'a str,
    position: usize,
}

// Multiple lifetimes
fn parse<'a, 'b>(input: &'a str, config: &'b Config) -> Result<&'a str, Error> {
    // ...
}
```

### Trait bounds

```rust
// Simple trait bound
fn print_debug<T: std::fmt::Debug>(value: T) {
    println!("{:?}", value);
}

// Multiple trait bounds
fn process<T: Clone + Send + Sync>(value: T) -> T {
    value.clone()
}

// Where clause for complex bounds
fn complex_function<T, U>(t: T, u: U) -> i32
where
    T: Clone + std::fmt::Display,
    U: Clone + std::fmt::Debug,
{
    // ...
}
```

## Code formatting with rustfmt

### Configuration

Create `rustfmt.toml`:

```toml
# Edition
edition = "2021"

# Line width
max_width = 100

# Indentation
tab_spaces = 4
hard_tabs = false

# Imports
imports_granularity = "Crate"
group_imports = "StdExternalCrate"

# Formatting options
use_small_heuristics = "Default"
fn_single_line = false
where_single_line = false
format_code_in_doc_comments = true
format_strings = true
normalize_comments = true
wrap_comments = true
```

### Common commands

```bash
# Format all files
cargo fmt

# Check formatting without changes
cargo fmt -- --check

# Format specific file
rustfmt src/main.rs

# Format with custom config
cargo fmt -- --config-path=custom_rustfmt.toml

# Show diff
cargo fmt -- --check --verbose
```

### Formatting in CI

```bash
# Fail CI if code is not formatted
cargo fmt -- --check
```

## Benchmarking with criterion

```rust
// In benches/benchmark.rs
use criterion::{black_box, criterion_group, criterion_main, Criterion};
use my_crate::expensive_function;

fn benchmark_expensive_function(c: &mut Criterion) {
    c.bench_function("expensive_function", |b| {
        b.iter(|| expensive_function(black_box(100)))
    });
}

criterion_group!(benches, benchmark_expensive_function);
criterion_main!(benches);
```

Add to `Cargo.toml`:

```toml
[dev-dependencies]
criterion = "0.5"

[[bench]]
name = "benchmark"
harness = false
```

Run benchmarks:

```bash
# Run all benchmarks
cargo bench

# Run specific benchmark
cargo bench expensive_function

# Save baseline
cargo bench -- --save-baseline main

# Compare against baseline
cargo bench -- --baseline main
```

## Pre-commit hooks

Create `.pre-commit-config.yaml`:

```yaml
repos:
  - repo: local
    hooks:
      - id: cargo-fmt
        name: cargo fmt
        entry: cargo fmt
        language: system
        types: [rust]
        pass_filenames: false

      - id: cargo-clippy
        name: cargo clippy
        entry: cargo clippy
        language: system
        types: [rust]
        pass_filenames: false
        args: ['--', '-D', 'warnings']

      - id: cargo-test
        name: cargo test
        entry: cargo test
        language: system
        types: [rust]
        pass_filenames: false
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
      
      - name: Install Rust
        uses: dtolnay/rust-toolchain@stable
        with:
          components: rustfmt, clippy
      
      - name: Cache cargo registry
        uses: actions/cache@v3
        with:
          path: ~/.cargo/registry
          key: ${{ runner.os }}-cargo-registry-${{ hashFiles('**/Cargo.lock') }}
      
      - name: Cache cargo index
        uses: actions/cache@v3
        with:
          path: ~/.cargo/git
          key: ${{ runner.os }}-cargo-git-${{ hashFiles('**/Cargo.lock') }}
      
      - name: Cache target directory
        uses: actions/cache@v3
        with:
          path: target
          key: ${{ runner.os }}-target-${{ hashFiles('**/Cargo.lock') }}
      
      - name: Check formatting
        run: cargo fmt -- --check
      
      - name: Run clippy
        run: cargo clippy --all-targets -- -D warnings
      
      - name: Build
        run: cargo build --verbose
      
      - name: Run tests
        run: cargo test --verbose
      
      - name: Generate coverage
        run: |
          cargo install cargo-tarpaulin
          cargo tarpaulin --out Xml
      
      - name: Upload coverage
        uses: codecov/codecov-action@v3
```

### GitLab CI example

```yaml
stages:
  - check
  - test

variables:
  CARGO_HOME: $CI_PROJECT_DIR/.cargo

cache:
  paths:
    - .cargo/
    - target/

format:
  stage: check
  image: rust:latest
  script:
    - rustup component add rustfmt
    - cargo fmt -- --check

clippy:
  stage: check
  image: rust:latest
  script:
    - rustup component add clippy
    - cargo clippy -- -D warnings

test:
  stage: test
  image: rust:latest
  script:
    - cargo test --verbose
  coverage: '/^\d+\.\d+% coverage/'
```

## Quality checklist

Before committing code, ensure:
- [ ] All tests pass (`cargo test`)
- [ ] No clippy warnings (`cargo clippy -- -D warnings`)
- [ ] Code is formatted (`cargo fmt -- --check`)
- [ ] No compiler warnings (`cargo build`)
- [ ] Coverage meets threshold (typically 80%+)
- [ ] Documentation is updated
- [ ] Benchmarks run (if performance-critical)
- [ ] No unsafe code without justification
- [ ] Public API has doc comments with examples

## Development dependencies

Typical `Cargo.toml` dev dependencies:

```toml
[dev-dependencies]
# Testing
proptest = "1.4"
mockall = "0.12"
wiremock = "0.6"
tempfile = "3.8"
assert_matches = "1.5"
pretty_assertions = "1.4"
rstest = "0.18"

# Async testing
tokio-test = "0.4"

# Benchmarking
criterion = "0.5"

# Coverage
tarpaulin = "0.27"
```

## Tool comparison

| Tool | Purpose | Speed | Strictness | Ecosystem |
|------|---------|-------|------------|-----------|
| cargo test | Testing | ⚡⚡ | Flexible | Built-in |
| clippy | Linting | ⚡⚡⚡ | Configurable | Official |
| rustfmt | Formatting | ⚡⚡⚡ | Opinionated | Official |
| rustc | Type checking | ⚡⚡ | Strict | Built-in |
| criterion | Benchmarking | ⚡ | Precise | De facto |
| proptest | Property testing | ⚡ | Thorough | Popular |
| tarpaulin | Coverage | ⚡ | Accurate | Popular |

## Recommendation pattern

When setting up QA for a Rust project:
1. Start with cargo test for testing (built-in)
2. Add clippy for linting (catches common mistakes)
3. Use rustfmt for formatting (enforces consistency)
4. Configure clippy strictness based on project maturity
5. Add property-based testing for complex logic (proptest)
6. Set up benchmarks for performance-critical code (criterion)
7. Configure CI/CD pipeline with all quality checks
8. Add coverage reporting (tarpaulin or llvm-cov)
9. Document quality standards in CONTRIBUTING.md
10. Use pre-commit hooks for automatic checks

## Security considerations

```bash
# Audit dependencies for security vulnerabilities
cargo install cargo-audit
cargo audit

# Check for outdated dependencies
cargo install cargo-outdated
cargo outdated

# Deny specific dependencies
# Create deny.toml
cargo install cargo-deny
cargo deny check
```

Example `deny.toml`:

```toml
[advisories]
vulnerability = "deny"
unmaintained = "warn"
unsound = "warn"
yanked = "deny"

[licenses]
unlicensed = "deny"
allow = ["MIT", "Apache-2.0", "BSD-3-Clause"]
deny = ["GPL-3.0"]

[bans]
multiple-versions = "warn"
wildcards = "deny"
```

## Unsafe code guidelines

When using unsafe code:
- Document why unsafe is necessary
- Keep unsafe blocks minimal
- Add safety comments explaining invariants
- Test unsafe code thoroughly
- Consider using `#[deny(unsafe_code)]` for safe-only crates

```rust
/// # Safety
/// 
/// The caller must ensure that:
/// - `ptr` is valid and properly aligned
/// - `ptr` points to initialized memory
/// - No other references to this memory exist
pub unsafe fn read_raw(ptr: *const u8) -> u8 {
    // SAFETY: Caller guarantees ptr is valid and aligned
    *ptr
}
```

## Boundaries

Provide quality assurance guidance and tooling recommendations. Do not invent behavior not supported by the code or requirements. If expected behavior is ambiguous, call out the ambiguity and recommend the safest approach. When quality requirements are unclear, ask clarifying questions before generating configurations or tests.