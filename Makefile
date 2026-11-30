HOST_OS ?= $(shell uname -s)
HOST_ARCH ?= $(shell uname -m)
VM_SSH_PORT ?= 2222
TEST_SSH_PORT ?= 2223
VM_MEMORY ?= 2048

ifneq ($(filter $(HOST_ARCH),arm64 aarch64),)
VM_ARCH := aarch64
else ifneq ($(filter $(HOST_ARCH),x86_64 amd64),)
VM_ARCH := x86_64
else
$(error Unsupported host architecture: $(HOST_ARCH))
endif

ifeq ($(HOST_OS),Darwin)
VM_IMAGE := images/nix-training-$(VM_ARCH).qcow2
else ifeq ($(HOST_OS),Linux)
VM_IMAGE := result/nix-training-$(VM_ARCH).qcow2
else
$(error Unsupported host OS: $(HOST_OS))
endif


NIX_FLAGS :=--extra-experimental-features nix-command --extra-experimental-features flakes

.DEFAULT_GOAL := help
.PHONY: help tutorials slides slides-check slides-preview image vm run test

help:
	@printf '%s\n' \
		'make tutorials  Build and check every native tutorial output' \
		'make slides     Build the seven module PDFs and combined deck (Linux only)' \
		'make slides-check  Build and validate slide PDFs (Linux only)' \
		'make slides-preview  Serve the Markdown decks with live reload (Linux only)' \
		'make image  Build or download the $(VM_ARCH) qcow2 image' \
		'make vm     Build the NixOS VM launcher (Linux only)' \
		'make run    Boot the image in disposable QEMU state (SSH on localhost:$(VM_SSH_PORT))' \
		'make test   Check boot, SSH, offline workshop exercises, and NixOS rollback'

tutorials:
	bash scripts/build-tutorials.sh

slides:
	nix $(NIX_FLAGS) build .#slides --out-link result-slides

slides-check:
	nix $(NIX_FLAGS) build .#checks.$$(nix eval --impure --raw --expr builtins.currentSystem).slides --no-link

slides-preview:
	nix $(NIX_FLAGS) develop .#slides --command marp --server \
		--theme-set slides/theme/nix-training.css slides

$(VM_IMAGE):
ifeq ($(HOST_OS),Darwin)
	mkdir -p '$(@D)'
	curl --fail --location --retry 3 \
		'https://github.com/PerplexSystems/nix-training/releases/latest/download/$(@F)' \
		--output '$@.tmp'
	mv '$@.tmp' '$@'
else
	nix $(NIX_FLAGS) build .#qemu-image --out-link result
endif

vm:
ifeq ($(HOST_OS),Darwin)
	@printf '%s\n' 'The NixOS VM launcher requires Linux; use make run on macOS.' >&2
	@exit 1
else
	nix $(NIX_FLAGS) build .#nixosConfigurations.training-vm$(if $(filter aarch64,$(VM_ARCH)),-aarch64).config.system.build.vm --out-link result-vm
endif

run: $(VM_IMAGE)
	@printf '%s\n' 'VM login: gambi / gambi' 'SSH: ssh -p $(VM_SSH_PORT) gambi@127.0.0.1'
ifeq ($(HOST_OS),Darwin)
	VM_ARCH='$(VM_ARCH)' VM_SSH_PORT='$(VM_SSH_PORT)' VM_MEMORY='$(VM_MEMORY)' \
		bash scripts/run-vm.sh '$(VM_IMAGE)'
else
	VM_ARCH='$(VM_ARCH)' VM_SSH_PORT='$(VM_SSH_PORT)' VM_MEMORY='$(VM_MEMORY)' \
		nix $(NIX_FLAGS) develop .#ci --command bash scripts/run-vm.sh '$(VM_IMAGE)'
endif

test: $(VM_IMAGE)
	VM_ARCH='$(VM_ARCH)' VM_SSH_PORT='$(TEST_SSH_PORT)' VM_MEMORY='$(VM_MEMORY)' \
		nix $(NIX_FLAGS) develop .#ci --command bash scripts/check-vm-image.sh '$(VM_IMAGE)'

