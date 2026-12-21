PNPM := pnpm
ifeq ($(VERCEL),1)
PNPM := npx --yes pnpm@12.8.1
INSTALL_FLAGS := --frozen-lockfile
export VITE_WEB_BASE_URL := $(or $(WEB_ORIGIN),https://$(or $(VERCEL_PROJECT_PRODUCTION_URL),$(VERCEL_URL)))
export VITE_API_BASE_URL := $(VITE_WEB_BASE_URL)/api
endif

.PHONY: install dev build build-api build-extension build-web test test-api test-extension test-web db-generate db-migrate lint format

install:
	$(PNPM) install $(INSTALL_FLAGS)

# Run both development servers in parallel. Vite provides frontend HMR.
dev:
	$(PNPM) --parallel --filter ./apps/web/api --filter ./apps/web/ui run dev

build: build-api build-extension build-web

build-api:
	$(PNPM) --filter ./apps/web/api exec tsc --noEmit false --outDir dist

build-extension:
	$(PNPM) --filter ./apps/extension build

build-web:
	$(PNPM) --filter ./apps/web/ui build

test: test-api test-extension test-web

test-api:
	$(PNPM) --filter ./apps/web/api test

test-extension:
	$(PNPM) --filter ./apps/extension build
	$(PNPM) --filter ./apps/extension test

test-web:
	$(PNPM) --filter ./apps/web/ui build
	$(PNPM) --filter ./apps/web/ui test

db-generate:
ifeq ($(strip $(NAME)),)
	@echo Usage: make db-generate NAME=create-users
	@exit 1

else
	$(PNPM) --filter ./apps/web/api db:generate "$(NAME)"
endif

db-migrate:
	$(PNPM) --filter ./apps/web/api db:migrate

lint:
	$(PNPM) -r --if-present lint

format:
	$(PNPM) -r --if-present lint:fix
