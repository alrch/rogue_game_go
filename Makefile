BINARY := build/rogue_game
LOG_FILE := ./debug.log
JSON_DIR := ./datalayer

.PHONY: build run test update log clean

build:
	@go build -o $(BINARY) ./cmd/rogue_game

$(JSON_DIR):
	mkdir -p $@

run: build $(JSON_DIR)
	@$(BINARY)

test:
	@go test -v ./...

log:
	cat $(LOG_FILE)

clean:
	@rm -rf $(BINARY)
	@rm -rf $(JSON_DIR)/*.json
	@rm -rf $(LOG_FILE)

txt:
	@find . -type f \( \
		-name "*.go" -o -name "go.mod" -o -name "go.sum" -o -name "README.md" \
	\) \
		! -name ".*" \
		! -path "./.git/*" \
		! -path "./vendor/*" \
	| LC_ALL=C sort \
	| xargs -I '{}' sh -c 'printf "=== %s ===\n" "$$1"; cat "$$1"; printf "\n"' _ '{}' \
	> project.txt