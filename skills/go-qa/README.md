# go-qa

Comprehensive Go quality assurance covering testing, linting, and code quality.

## What it does

Provides complete guidance for Go quality assurance including testing with `go test`, linting with `golangci-lint`, static analysis with `go vet`, and formatting with `gofmt`/`goimports`. Covers unit tests, integration tests, benchmarks, table-driven tests, mocking, and CI/CD integration.

## How to invoke

```
create tests for this Go code
set up linting for Go project
help with Go testing
add benchmarks
configure golangci-lint
improve test coverage
```

## Example output

Question: "Create a test for this function"

Normal response:
> ```go
> func TestCalculateSum_ValidInput_ReturnsCorrectSum(t *testing.T) {
>     tests := []struct {
>         name     string
>         input    []int
>         expected int
>     }{
>         {"positive numbers", []int{1, 2, 3}, 6},
>         {"with zero", []int{0, 5, 10}, 15},
>         {"negative numbers", []int{-1, -2, -3}, -6},
>     }
> 
>     for _, tt := range tests {
>         t.Run(tt.name, func(t *testing.T) {
>             result := CalculateSum(tt.input)
>             if result != tt.expected {
>                 t.Errorf("got %d; want %d", result, tt.expected)
>             }
>         })
>     }
> }
> ```
> 
> Run with:
> ```bash
> go test ./... -v -race -cover
> ```

## Key features

- Table-driven tests with subtests
- Test fixtures and setup/teardown
- Mocking with interfaces
- Benchmarking and performance testing
- golangci-lint configuration
- go vet static analysis
- Code formatting with gofmt/goimports
- CI/CD integration examples
- Pre-commit hooks
- Coverage reporting

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions