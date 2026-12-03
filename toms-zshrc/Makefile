IMG_NAME := toms-zshrc
PYTHON ?= python3
SPEECH_PORT ?= 8765
SPEECH_TOKEN_FILE ?= $(HOME)/.local/state/podman-host-speech/token

.PHONY: build
build:
	@echo "Building image..."
	podman build --tag $(IMG_NAME) --label $(IMG_NAME)-img ./
	podman image prune --force --filter='label=$(IMG_NAME)-img'

.PHONY: run
run:
	@echo "Running container image..."
	podman run --name $(IMG_NAME) --replace --user tom --interactive --tty $(IMG_NAME) /bin/zsh

.PHONY: speech-init
speech-init:
	$(PYTHON) ../scripts/host_speech_bridge.py --token-file "$(SPEECH_TOKEN_FILE)" --init-token

.PHONY: speech-bridge
speech-bridge:
	$(PYTHON) ../scripts/host_speech_bridge.py --token-file "$(SPEECH_TOKEN_FILE)" --port "$(SPEECH_PORT)"

.PHONY: run-speech
run-speech:
	$(PYTHON) ../scripts/run_speech_container.py --token-file "$(SPEECH_TOKEN_FILE)" --port "$(SPEECH_PORT)" --image "$(IMG_NAME)" --name "$(IMG_NAME)"

.PHONY: test-speech
test-speech:
	$(PYTHON) -m unittest discover -s ../tests -v

.PHONY: test-speech-container
test-speech-container:
	RUN_PODMAN_SPEECH_TESTS=1 $(PYTHON) -m unittest discover -s ../tests -p test_host_speech_container.py -v

.PHONY: destroy
destroy:
	@echo "Deleting container..."
	podman container rm $(IMG_NAME)
	podman image rm $(IMG_NAME)
	podman image rm archlinux:latest
	podman image prune --force --filter='label=$(IMG_NAME)-img'
