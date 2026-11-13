# Shortcuts for maintaining the tap. Run `make help` to list them.
.PHONY: help check check-new check-install hooks

help: ## List available targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-14s %s\n", $$1, $$2}'

check: ## Style, load, audit, and livecheck every formula and cask
	@scripts/check.sh

check-new: ## Also run the stricter audit used for upstream submissions
	@scripts/check.sh --new

check-install: ## Also install, test, and uninstall each package
	@scripts/check.sh --install

hooks: ## Run the checks (and require signed commits) before every push
	@git config core.hooksPath .githooks
	@echo "pre-push hook enabled for this clone"
