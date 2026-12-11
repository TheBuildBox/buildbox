ifndef SHELLCHECK_MK_INCLUDED
SHELLCHECK_MK_INCLUDED := 1

LOCAL_SHELLCHECK := $(shell command -v shellcheck 2>/dev/null)

ifneq ($(LOCAL_SHELLCHECK), )
SHELLCHECK := $(LOCAL_SHELLCHECK)
SHELLCHECK_DEPS :=
else
SHELLCHECK := $(CONTAINER_CMD) run --rm -i -v "$(CURDIR):/mnt:Z" docker.io/koalaman/shellcheck:v0.11.0
SHELLCHECK_DEPS := check.container.runtime
endif

endif
