ifndef CONTAINER_MK_INCLUDED
CONTAINER_MK_INCLUDED := 1

# Detect whether to use docker or podman as the container command.
ifeq ($(origin CONTAINER_CMD),undefined)
CONTAINER_CMD := $(shell podman version >/dev/null 2>&1 && echo podman)
ifeq ($(CONTAINER_CMD),)
CONTAINER_CMD := $(shell docker version >/dev/null 2>&1 && echo docker)
endif
endif

.PHONY: check.container.runtime
check.container.runtime:
	$(if $(shell $(CONTAINER_CMD) version >/dev/null 2>&1 && echo available),,$(error no usable container runtime found. Install docker or podman, or set CONTAINER_CMD to a working command.))

endif
