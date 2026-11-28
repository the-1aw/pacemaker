# Thin wrapper over the Go toolchain. CI runs `make check`.
GOLANGCI_LINT := go tool -modfile=tools/go.mod golangci-lint

.PHONY: fmt check-fmt vet build test lint check

fmt:
	gofmt -w .

check-fmt:
	@out="$$(gofmt -l .)"; if [ -n "$$out" ]; then echo "gofmt needed on:"; echo "$$out"; exit 1; fi

vet:
	go vet ./...

build:
	go build ./...

test:
	go test -race ./...

lint:
	$(GOLANGCI_LINT) run

check: check-fmt vet build test lint
