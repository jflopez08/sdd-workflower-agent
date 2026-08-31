---
name: go-qa
description: >-
  Comprehensive Go quality assurance guidance covering testing (go test), linting (golangci-lint),
  type safety, formatting (gofmt/goimports), and code quality. Use when the user asks for test
  creation, linting setup, code quality improvements, or CI/CD quality checks for Go projects.
  Also trigger for phrases like "write a Go test", "set up golangci-lint", "add table-driven
  tests", "run go vet", "add benchmarks", "configure pre-commit hooks for Go", or "Go coverage".
metadata:
  author: Product Excellence Office
  version: "1.8.0"
  display_name: Go QA
  short_description: Comprehensive Go QA — go test, golangci-lint, gofmt, table-driven tests, benchmarks, and CI/CD integration.
  iconName: checkmark
  example_prompts:
    - "Write table-driven tests for this Go function"
    - "Set up golangci-lint for my Go project"
    - "How do I add benchmarks to my Go code?"
    - "Configure pre-commit hooks for Go formatting"
    - "Add race detection to my test suite"
---

Comprehensive Go quality assurance covering testing, linting, type safety, and code quality. Prefer automated tooling and clear standards.

## When to use

Use this skill when the user:
- asks for test creation, coverage improvements, or test-driven development (TDD)
- mentions go test, unit tests, integration tests, or test suites
- needs help with benchmarking or performance testing
- wants linting setup or code quality improvements (golangci-lint)
- requests code formatting guidance (gofmt, goimports)
- needs CI/CD quality check configuration
- wants to improve code maintainability and catch bugs early
- requests help with test fixtures, mocking, or table-driven tests
- needs race condition detection or memory leak analysis

## Quality assurance tools

### Testing: go test

Built-in testing framework. Provides testing, benchmarking, and example functions with minimal dependencies.

### Linting: golangci-lint

Fast Go linters aggregator. Runs multiple linters in parallel and provides unified configuration.

### Type safety: go vet

Built-in static analysis tool that examines Go source code and reports suspicious constructs.

### Formatting: gofmt / goimports

Standard Go formatters. `gofmt` formats code, `goimports` additionally manages imports.

## Testing with go test

### Core standards

### File structure

```text
project/
├── main.go
├── main_test.go
├── pkg/
│   ├── module/
│   │   ├── module.go
│   │   └── module_test.go
│   └── integration/
│       └── integration_test.go
└── testdata/
    ├── sample.json
    └── test_data.csv
```

### Naming

- test files: `*_test.go` (same package or `_test` package)
- test functions: `Test<FunctionName>_<Scenario>_<ExpectedResult>`
- benchmark functions: `Benchmark<FunctionName>`
- example functions: `Example<FunctionName>`
- prefer descriptive names over short names

### Test shape

Use table-driven tests with subtests:

```go
func TestCalculateSum_ValidInput_ReturnsCorrectSum(t *testing.T) {
    // Arrange
    input := []int{1, 2, 3}
    expected := 6

    // Act
    result := CalculateSum(input)

    // Assert
    if result != expected {
        t.Errorf("CalculateSum(%v) = %d; want %d", input, result, expected)
    }
}
```

## Common patterns

### Table-driven tests

```go
func TestDouble(t *testing.T) {
    tests := []struct {
        name     string
        input    int
        expected int
    }{
        {"positive", 1, 2},
        {"zero", 0, 0},
        {"negative", -1, -2},
    }

    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            result := Double(tt.input)
            if result != tt.expected {
                t.Errorf("Double(%d) = %d; want %d", tt.input, result, tt.expected)
            }
        })
    }
}
```

### Test fixtures and setup

```go
func TestMain(m *testing.M) {
    // Setup
    setup()
    
    // Run tests
    code := m.Run()
    
    // Teardown
    teardown()
    
    os.Exit(code)
}

func setup() {
    // Initialize test resources
}

func teardown() {
    // Clean up test resources
}
```

### Subtests

```go
func TestUserOperations(t *testing.T) {
    t.Run("Create", func(t *testing.T) {
        user := CreateUser("Alice")
        if user.Name != "Alice" {
            t.Errorf("got %s; want Alice", user.Name)
        }
    })

    t.Run("Update", func(t *testing.T) {
        user := CreateUser("Bob")
        UpdateUser(user, "Charlie")
        if user.Name != "Charlie" {
            t.Errorf("got %s; want Charlie", user.Name)
        }
    })
}
```

### Error testing

```go
func TestProcessData_InvalidInput_ReturnsError(t *testing.T) {
    _, err := ProcessData(nil)
    if err == nil {
        t.Error("expected error for nil input; got nil")
    }

    // Check specific error
    if !errors.Is(err, ErrInvalidInput) {
        t.Errorf("expected ErrInvalidInput; got %v", err)
    }
}
```

### Mocking with interfaces

```go
type DataStore interface {
    Get(key string) (string, error)
    Set(key, value string) error
}

type MockDataStore struct {
    GetFunc func(key string) (string, error)
    SetFunc func(key, value string) error
}

func (m *MockDataStore) Get(key string) (string, error) {
    return m.GetFunc(key)
}

func (m *MockDataStore) Set(key, value string) error {
    return m.SetFunc(key, value)
}

func TestService_WithMock(t *testing.T) {
    mock := &MockDataStore{
        GetFunc: func(key string) (string, error) {
            return "test-value", nil
        },
    }
    
    service := NewService(mock)
    result, err := service.Fetch("test-key")
    
    if err != nil {
        t.Fatalf("unexpected error: %v", err)
    }
    if result != "test-value" {
        t.Errorf("got %s; want test-value", result)
    }
}
```

### Testing with testify (optional)

```go
import (
    "testing"
    "github.com/stretchr/testify/assert"
    "github.com/stretchr/testify/require"
)

func TestWithTestify(t *testing.T) {
    result := Calculate(5, 3)
    
    // Assert continues on failure
    assert.Equal(t, 8, result, "calculation should be correct")
    
    // Require stops on failure
    require.NotNil(t, result, "result should not be nil")
}
```

## Project patterns

### Data-processing tools

Focus on:
- happy path behavior
- empty input and `nil` values
- malformed input
- boundary values (min/max, zero, negative)
- file I/O behavior (missing files, permissions)
- CLI argument parsing
- transformation correctness
- data type validation
- concurrent access patterns

### CLI tools

Test using `os/exec` or framework-native helpers. Verify:
- exit code (0 for success, non-zero for errors)
- stdout/stderr content
- required argument handling
- invalid input behavior
- help text and usage messages
- flag parsing

### HTTP handlers and APIs

Test:
- successful responses (200, 201)
- error responses (400, 404, 500)
- request validation
- authentication/authorization
- middleware behavior
- response schema
- concurrent requests

```go
func TestHandler(t *testing.T) {
    req := httptest.NewRequest("GET", "/api/users", nil)
    w := httptest.NewRecorder()
    
    handler := NewUserHandler()
    handler.ServeHTTP(w, req)
    
    if w.Code != http.StatusOK {
        t.Errorf("got status %d; want %d", w.Code, http.StatusOK)
    }
}
```

### External systems

Mock network, database, and external service boundaries unless the user explicitly wants integration coverage. Use interfaces for dependency injection and create mock implementations for testing.

## Coverage checklist

Aim for:
- public functions covered
- happy paths and edge cases covered
- error handling tested
- repeated setup extracted into helper functions
- mocks/interfaces used for external dependencies
- tests independent and order-safe
- table-driven tests used where they reduce duplication
- race conditions tested with `-race` flag
- benchmarks for performance-critical code

## Test execution

```bash
# Run all tests with verbose output
go test ./... -v

# Run with coverage report
go test ./... -cover
go test ./... -coverprofile=coverage.out
go tool cover -html=coverage.out

# Run specific package
go test ./pkg/module -v

# Run tests matching pattern
go test ./... -run TestCalculate -v

# Show test output (including t.Log)
go test ./... -v

# Run only failed tests (requires go 1.10+)
go test ./... -failfast

# Run tests in parallel
go test ./... -parallel 4

# Run with race detector
go test ./... -race

# Run benchmarks
go test ./... -bench=.

# Run benchmarks with memory stats
go test ./... -bench=. -benchmem

# Stop on first failure
go test ./... -failfast

# Run with timeout
go test ./... -timeout 30s

# Run with short mode (skip long tests)
go test ./... -short
```

## Benchmarking

```go
func BenchmarkCalculateSum(b *testing.B) {
    input := []int{1, 2, 3, 4, 5}
    
    b.ResetTimer()
    for i := 0; i < b.N; i++ {
        CalculateSum(input)
    }
}

func BenchmarkWithSetup(b *testing.B) {
    // Setup (not timed)
    data := generateTestData(1000)
    
    b.ResetTimer()
    for i := 0; i < b.N; i++ {
        ProcessData(data)
    }
}

// Table-driven benchmarks
func BenchmarkOperations(b *testing.B) {
    benchmarks := []struct {
        name  string
        input int
    }{
        {"small", 10},
        {"medium", 100},
        {"large", 1000},
    }

    for _, bm := range benchmarks {
        b.Run(bm.name, func(b *testing.B) {
            for i := 0; i < b.N; i++ {
                Operation(bm.input)
            }
        })
    }
}
```

## Best practices

- test behavior, not implementation details
- keep tests small and focused
- use descriptive names following `Test<Function>_<Scenario>_<Expected>` pattern
- use `t.Helper()` in test helper functions
- use table-driven tests for multiple similar cases
- mock external dependencies using interfaces
- cover edge cases like empty input, `nil`, and invalid types
- keep unit tests fast
- use subtests for logical grouping
- test concurrent code with `-race` flag
- use `t.Parallel()` for independent tests
- prefer `t.Fatalf()` for setup failures, `t.Errorf()` for assertion failures
- use `testdata/` directory for test fixtures
- avoid global state in tests

## Recommendation pattern

When generating tests:
1. analyze the code to identify public behavior and failure modes
2. choose appropriate scope (unit vs integration)
3. create table-driven tests for multiple scenarios
4. write the smallest useful happy-path tests first
5. add edge-case and error-path coverage
6. verify mocks/interfaces are used appropriately for external dependencies
7. ensure tests are independent and can run in any order
8. add benchmarks for performance-critical code
9. include commands to run and verify the tests

## Common testing packages

- `testing`: standard library testing framework
- `net/http/httptest`: HTTP testing utilities
- `github.com/stretchr/testify`: assertion and mocking library
- `github.com/golang/mock`: mock generation tool
- `github.com/DATA-DOG/go-sqlmock`: SQL mock driver
- `github.com/jarcoal/httpmock`: HTTP mock library

## Linting with golangci-lint

### Configuration

Create `.golangci.yml`:

```yaml
run:
  timeout: 5m
  tests: true
  modules-download-mode: readonly

linters:
  enable:
    - errcheck      # check for unchecked errors
    - gosimple      # simplify code
    - govet         # examine Go source code
    - ineffassign   # detect ineffectual assignments
    - staticcheck   # static analysis
    - unused        # check for unused code
    - gofmt         # check formatting
    - goimports     # check imports
    - misspell      # check for misspelled words
    - revive        # fast, configurable linter
    - gosec         # security issues
    - gocritic      # comprehensive diagnostics
    - gocyclo       # cyclomatic complexity
    - dupl          # code duplication
    - unparam       # unused function parameters
    - prealloc      # slice preallocation

linters-settings:
  errcheck:
    check-type-assertions: true
    check-blank: true
  
  govet:
    check-shadowing: true
  
  gocyclo:
    min-complexity: 15
  
  dupl:
    threshold: 100
  
  gocritic:
    enabled-tags:
      - diagnostic
      - performance
      - style
  
  revive:
    rules:
      - name: exported
        severity: warning
      - name: var-naming
        severity: warning

issues:
  exclude-rules:
    - path: _test\.go
      linters:
        - dupl
        - gosec
        - gocritic
  
  max-issues-per-linter: 0
  max-same-issues: 0

output:
  format: colored-line-number
  print-issued-lines: true
  print-linter-name: true
```

### Common commands

```bash
# Run all linters
golangci-lint run

# Run with auto-fix
golangci-lint run --fix

# Run specific linters
golangci-lint run --enable=errcheck,gosimple

# Run on specific path
golangci-lint run ./pkg/...

# Show all issues (no limit)
golangci-lint run --max-issues-per-linter=0 --max-same-issues=0

# Generate config file
golangci-lint config init
```

### Key linters

- `errcheck`: unchecked error returns
- `gosimple`: code simplification suggestions
- `govet`: suspicious constructs
- `ineffassign`: ineffectual assignments
- `staticcheck`: comprehensive static analysis
- `unused`: unused constants, variables, functions
- `gofmt`: code formatting
- `goimports`: import management
- `gosec`: security vulnerabilities
- `gocritic`: extensive diagnostics
- `revive`: fast, configurable linter (golint replacement)

## Static analysis with go vet

### Common checks

```bash
# Run go vet
go vet ./...

# Run specific checks
go vet -printf ./...

# Run with all checks
go vet -all ./...
```

### Common issues detected

- unreachable code
- suspicious function calls
- incorrect struct tags
- misuse of sync/atomic
- incorrect printf format strings
- shadowed variables
- nil pointer dereferences
- incorrect method signatures

## Code formatting

### Using gofmt

```bash
# Format all files
gofmt -w .

# Check formatting without changes
gofmt -l .

# Show diff
gofmt -d .

# Simplify code
gofmt -s -w .
```

### Using goimports

```bash
# Format and fix imports
goimports -w .

# Check formatting
goimports -l .

# Show diff
goimports -d .
```

### Using gofumpt (stricter gofmt)

```bash
# Install
go install mvdan.cc/gofumpt@latest

# Format all files
gofumpt -w .

# Extra rules
gofumpt -extra -w .
```

## Pre-commit hooks

Create `.pre-commit-config.yaml`:

```yaml
repos:
  - repo: https://github.com/golangci/golangci-lint
    rev: v1.55.2
    hooks:
      - id: golangci-lint
        args: [--fix]

  - repo: https://github.com/dnephin/pre-commit-golang
    rev: v0.5.1
    hooks:
      - id: go-fmt
      - id: go-imports
      - id: go-vet
      - id: go-unit-tests
      - id: go-build
      - id: go-mod-tidy

  - repo: local
    hooks:
      - id: go-test-race
        name: go test -race
        entry: go test -race ./...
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
      
      - uses: actions/setup-go@v5
        with:
          go-version: '1.21'
      
      - name: Install dependencies
        run: go mod download
      
      - name: Format check
        run: |
          gofmt -l .
          test -z "$(gofmt -l .)"
      
      - name: Vet
        run: go vet ./...
      
      - name: Lint
        uses: golangci/golangci-lint-action@v3
        with:
          version: latest
          args: --timeout=5m
      
      - name: Test
        run: go test ./... -v -race -coverprofile=coverage.out
      
      - name: Coverage
        run: go tool cover -func=coverage.out
      
      - name: Upload coverage
        uses: codecov/codecov-action@v3
        with:
          file: ./coverage.out
```

### GitLab CI example

```yaml
stages:
  - test
  - lint

test:
  stage: test
  image: golang:1.21
  script:
    - go mod download
    - go test ./... -v -race -coverprofile=coverage.out
    - go tool cover -func=coverage.out
  coverage: '/total:\s+\(statements\)\s+(\d+\.\d+)%/'
  artifacts:
    paths:
      - coverage.out

lint:
  stage: lint
  image: golangci/golangci-lint:latest
  script:
    - golangci-lint run --timeout=5m
```

## Quality checklist

Before committing code, ensure:
- [ ] All tests pass (`go test ./...`)
- [ ] Race detector passes (`go test ./... -race`)
- [ ] No linting errors (`golangci-lint run`)
- [ ] Code is formatted (`gofmt -l .` returns nothing)
- [ ] Imports are organized (`goimports -l .` returns nothing)
- [ ] No vet warnings (`go vet ./...`)
- [ ] Coverage meets threshold (typically 80%+)
- [ ] No security issues (`gosec ./...`)
- [ ] Documentation is updated
- [ ] Benchmarks run successfully (if applicable)

## Makefile example

```makefile
.PHONY: test lint fmt vet coverage bench clean

test:
	go test ./... -v -race

lint:
	golangci-lint run --timeout=5m

fmt:
	gofmt -s -w .
	goimports -w .

vet:
	go vet ./...

coverage:
	go test ./... -coverprofile=coverage.out
	go tool cover -html=coverage.out -o coverage.html

bench:
	go test ./... -bench=. -benchmem

clean:
	go clean -testcache
	rm -f coverage.out coverage.html

qa: fmt vet lint test
	@echo "Quality checks passed!"
```

## Tool comparison

| Tool | Purpose | Speed | Strictness | Built-in |
|------|---------|-------|------------|----------|
| go test | Testing | ⚡⚡ | Flexible | Yes |
| go vet | Static analysis | ⚡⚡⚡ | Medium | Yes |
| gofmt | Formatting | ⚡⚡⚡ | Opinionated | Yes |
| goimports | Import management | ⚡⚡⚡ | Opinionated | No |
| golangci-lint | Multi-linter | ⚡⚡ | Configurable | No |
| staticcheck | Static analysis | ⚡⚡ | Strict | No |
| gosec | Security | ⚡⚡ | Security-focused | No |

## Recommendation pattern

When setting up QA for a Go project:
1. Start with `go test` for testing (built-in, no dependencies)
2. Use `gofmt` and `goimports` for formatting (standard tools)
3. Add `go vet` for basic static analysis (built-in)
4. Install `golangci-lint` for comprehensive linting
5. Configure pre-commit hooks for automatic checks
6. Set up CI/CD pipeline with all quality checks
7. Add race detector (`-race`) to catch concurrency issues
8. Use benchmarks for performance-critical code
9. Gradually increase linter strictness as codebase matures
10. Document quality standards in CONTRIBUTING.md

## Advanced testing patterns

### Testing with contexts

```go
func TestWithContext(t *testing.T) {
    ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
    defer cancel()
    
    result, err := FetchData(ctx)
    if err != nil {
        t.Fatalf("unexpected error: %v", err)
    }
    
    if result == nil {
        t.Error("expected non-nil result")
    }
}
```

### Testing concurrent code

```go
func TestConcurrent(t *testing.T) {
    t.Parallel()
    
    var wg sync.WaitGroup
    results := make(chan int, 10)
    
    for i := 0; i < 10; i++ {
        wg.Add(1)
        go func(n int) {
            defer wg.Done()
            results <- Process(n)
        }(i)
    }
    
    wg.Wait()
    close(results)
    
    count := 0
    for range results {
        count++
    }
    
    if count != 10 {
        t.Errorf("got %d results; want 10", count)
    }
}
```

### Golden file testing

```go
func TestGoldenFile(t *testing.T) {
    result := GenerateOutput()
    
    goldenPath := filepath.Join("testdata", "golden.txt")
    
    if *update {
        os.WriteFile(goldenPath, []byte(result), 0644)
    }
    
    golden, err := os.ReadFile(goldenPath)
    if err != nil {
        t.Fatalf("failed to read golden file: %v", err)
    }
    
    if result != string(golden) {
        t.Errorf("output mismatch:\ngot:\n%s\nwant:\n%s", result, golden)
    }
}
```

## Boundaries

Provide quality assurance guidance and tooling recommendations. Do not invent behavior not supported by the code or requirements. If expected behavior is ambiguous, call out the ambiguity and recommend the safest approach. When quality requirements are unclear, ask clarifying questions before generating configurations or tests.