IMG_NAME := toms-zshrc

.PHONY: build
build:
	@echo "Building image..."
	podman build --tag $(IMG_NAME) --label $(IMG_NAME)-img ./
	podman image prune --force --filter='label=$(IMG_NAME)-img'

.PHONY: run
run:
	@echo "Running container image..."
	podman run --name $(IMG_NAME) --replace --user tom --interactive --tty $(IMG_NAME) /bin/zsh

.PHONY: destroy
destroy:
	@echo "Deleting container..."
	podman container rm $(IMG_NAME)
	podman image rm $(IMG_NAME)
	podman image rm archlinux:latest
	podman image prune --force --filter='label=$(IMG_NAME)-img'
