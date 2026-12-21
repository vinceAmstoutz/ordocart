
# Everything runs in the pinned container, so a green run on a laptop and a
# green run in CI mean the same thing. No local Flutter install is required.

SHELL := /bin/bash
# Through env: bash keeps UID read-only, so a plain UID=... prefix would fail
# and leave the image built for uid 1000 whatever the host user is.
COMPOSE := env UID=$(shell id -u) GID=$(shell id -g) docker compose
# Not a login shell: /etc/profile would reset PATH and lose Flutter and melos.
RUN := $(COMPOSE) run --rm --quiet-pull toolchain bash -c

.DEFAULT_GOAL := help

.PHONY: help
help: ## List the available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-22s\033[0m %s\n", $$1, $$2}'

.PHONY: build
build: ## Build the toolchain image
	$(COMPOSE) build

.PHONY: bootstrap
bootstrap: ## Resolve the workspace (single shared lockfile)
	$(RUN) "melos bootstrap"

.PHONY: shell
shell: ## Open a shell inside the toolchain
	$(COMPOSE) run --rm toolchain bash

.PHONY: verify
verify: ## Run every quality gate, in CI order
	$(RUN) "melos bootstrap --enforce-lockfile && melos run verify"

.PHONY: format
format: ## Rewrite sources in canonical format
	$(RUN) "melos run format"

.PHONY: analyze
analyze: ## Static analysis at maximum strictness
	$(RUN) "melos run analyze"

.PHONY: architecture
architecture: ## Enforce architecture.yaml
	$(RUN) "melos run architecture"

.PHONY: test
test: ## Run every test suite
	$(RUN) "melos run test"

.PHONY: coverage
coverage: ## Run tests with coverage and enforce the threshold
	$(RUN) "melos run test:coverage"

.PHONY: mutation
mutation: ## Mutation testing on the domain, gated at 100% MSI
	$(RUN) "melos run mutation"

.PHONY: deps
deps: ## Fail if any direct dependency is behind its latest release
	$(RUN) "melos run deps:check"

.PHONY: gates
gates: ## Prove each gate actually fails on a deliberate violation
	$(RUN) "bash tool/verify_gates.sh"

.PHONY: tdd
tdd: ## Replay every cycle without its implementation and assert it was red
	$(RUN) "bash tool/verify_tdd_history.sh origin/main"

.PHONY: platforms
platforms: ## Generate the android/ tree (run once, then commit)
	$(RUN) "cd apps/mobile && flutter create --platforms=android --project-name=ordocart --org=tech.vinceamstoutz ."

.PHONY: clean
clean: ## Remove containers and cached volumes
	$(COMPOSE) down --volumes --remove-orphans
