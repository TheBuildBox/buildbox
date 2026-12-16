SHELL := /usr/bin/env bash

IMAGE_REGISTRY ?= quay.io
REGISTRY_NAMESPACE ?= buildbox

IMAGE_TAG ?= latest
IMAGE_OS ?= fedora
IMAGE_LANG ?= c
IMAGE_NAME ?= buildbox/$(IMAGE_OS)-$(IMAGE_LANG)
NSTALL_DIR ?= /usr/local/bin


MARKDOWNLINT_IMAGE_VERSION := v0.22.0
CHECKMAKE_VERSION := v0.3.2
ACTIONLINT_VERSION := v1.7.12



IMG  ?= $(IMAGE_REGISTRY)/$(REGISTRY_NAMESPACE)/$(IMAGE_NAME):$(IMAGE_TAG)

include make/container.mk
include make/shellcheck.mk

.DEFAULT_GOAL := all


LOCAL_MARKDOWNLINT := $(shell command -v markdownlint-cli2 2>/dev/null)
ifneq ($(LOCAL_MARKDOWNLINT),)
MARKDOWNLINT := $(LOCAL_MARKDOWNLINT)
else
MARKDOWNLINT := $(CONTAINER_CMD) run --rm $(if $(filter podman,$(notdir $(CONTAINER_CMD))),--userns=keep-id) -v "$$PWD:/workdir:Z" --user $$(id -u):$$(id -g) --workdir /workdir davidanson/markdownlint-cli2:$(MARKDOWNLINT_IMAGE_VERSION)
MARKDOWNLINT_REQUIREMENTS := check.container.runtime
endif

LOCAL_CHECKMAKE := $(shell command -v checkmake 2>/dev/null)

ifneq ($(LOCAL_CHECKMAKE), )
CHECKMAKE  := $(LOCAL_CHECKMAKE)
else
CHECKMAKE=go run github.com/checkmake/checkmake/cmd/checkmake@$(CHECKMAKE_VERSION)
endif

LOCAL_ACTIONLINT := $(shell command -v actionlint 2>/dev/null)

ifneq ($(LOCAL_ACTIONLINT), )
ACTIONLINT := $(LOCAL_ACTIONLINT)
else
	ACTIONLINT := go run github.com/rhysd/actionlint/cmd/actionlint@$(ACTIONLINT_VERSION)
endif


include cli/Makefile

#Options:
define HELPTEXT_OPTIONS
	IMAGE_TAG			tag to use for the image (default: latest)
	IMAGE_OS			base OS for the image(fedora|suse|debian|ubuntu|rocky|arch) (default: fedora)
	IMAGE_LANG			programming language to create image for (c|latex) (default: c)
	CONTAINER_CMD			container command (podman|docker) (default: auto-detected)
	IMAGE_REGISTRY			container registry to use (default: quay.io)
	REGISTRY_NAMESPACE		container registry namespace (default: buildbox)
endef
export HELPTEXT_OPTIONS


.PHONY: all
all: help ## default target (invokes help)

.PHONY: vars
vars: vars1 vars2 ## print values of some variables.

.PHONY: vars1
vars1: ## print values of some variables (part 1)
	@echo IMAGE_TAG: $(IMAGE_TAG)
	@echo IMAGE_OS: $(IMAGE_OS)
	@echo IMAGE_LANG $(IMAGE_LANG)
.PHONY: vars2
vars2: ## print values of some variables (part 2)
	@echo IMAGE_REGISTRY $(IMAGE_REGISTRY)
	@echo REGISTRY_NAMESPACE $(REGISTRY_NAMESPACE)
	@echo CONTAINER_CMD: $(CONTAINER_CMD)
	@echo IMG: $(IMG)

.PHONY: image-build
image-build: check.container.runtime ## build a container image.
	$(CONTAINER_CMD) build --no-cache --progress=plain -t $(IMG) --build-arg BUILD_LANG=$(IMAGE_LANG) --build-arg INSTALL_SCRIPT=install-packages_$(IMAGE_OS)_$(IMAGE_LANG).sh --build-arg VERIFY_SCRIPT=verify-install_$(IMAGE_LANG).sh  -f Containerfile.$(IMAGE_OS) .


.PHONY: image-push
image-push: check.container.runtime ## push a container image to the registry.
	$(CONTAINER_CMD) push $(IMG) 



.PHONY: install-cli
install-cli: $(INSTALL_PATH) ## install the builbo cli.
#	@install ./builbo $(INSTALL_DIR)

.PHONY: test
	test: check ## perform tests (checks/linting).


.PHONY: lint.shell
lint.shell: $(SHELLCHECK_DEPS) lint.shell.cli ## lint shell scripts
	@echo "linting shell scripts..."
	@$(SHELLCHECK) --severity=warning --format=gcc --shell=bash $(shell find .  -type f -name '*.sh')
	@echo "All shell scripts are good."

.PHONY: check
check: lint  ## perform checks (linting)

.PHONY: lint.make
lint.make: ## lint the Makefile with checkmake.
	@echo "Checking the Makefile...."
	@$(CHECKMAKE) Makefile
	@echo "The Makefile is OK"

.PHONY: lint.workflows
lint.workflows: ## lint the GitHub workflow files
	@echo "linting GitHub workflows..."
	@$(ACTIONLINT) -color
	@echo "workflows are good."

.PHONY: lint
lint: lint.make lint.shell lint.workflows lint.markdown


.PHONY: lint.markdown
lint.markdown: $(MARKDOWNLINT_REQUIREMENTS)
	@echo "linting markdown files..."
	@$(MARKDOWNLINT) --verbose "**/**.md"
	@echo "all markdown files are good."

.PHONY: fix.markdown
fix.markdown: $(MARKDOWNLINT_REQUIREMENTS)
	@$(MARKDOWNLINT) --verbose --fix "**/**.md"


.PHONY: clean

clean: ## clean the working directory (currently vain).
	@echo "Note: no generated files.  not cleaning. use git to clean."

.PHONY: help
help: ## Show usage info  for the Makefile targets.
	@echo  "Usage: make [OPTION1=value OPTION2=value  ...] [TARGET ...]"
	@echo " Available targets:"
	@grep --no-filename -E '^[a-zA-Z0-9_%-. ]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
	@echo "Options:"
	@echo "$$HELPTEXT_OPTIONS"
