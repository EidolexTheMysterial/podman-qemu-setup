# Podman QEMU setup on macOS Monterey

[ created via Warp v0.2026.11.18.08.17.stable_06 -
https://app.warp.dev/conversation/59b747f1-bc8f-49ef-8448-a03c94a54668 ]

[ podman Containerfile, Makefile and setup provided by Steven Benner ]

[ incorporates https://github.com/EidolexTheMysterial/AZEEAW ]

<img width="863" height="828" alt="iTerm2-podman-AZEEAW" src="https://github.com/user-attachments/assets/afda4a2a-5e6b-47d3-83f6-39ea96e00670" />

Recorded December 2, 2026. This documents the working setup on this Mac (MacBook Pro, Mid 2015), not a general compatibility guarantee for these older client versions.

## Repository contents

- `README.md`: setup history, compatibility fixes, and operating instructions.
- `config/containers.conf`: snapshot of the host's provider and default-connection settings.
- `config/podman-qemu.json`: snapshot of the machine configuration, including the corrected guest mount targets.
- `config/guest/subuid` and `config/guest/subgid`: intended guest subordinate-ID mappings, including terminating newlines.
- `toms-zshrc/`: Arch Linux Containerfile, Makefile, and custom zsh configuration with the McFly first-start fix.

These are reference snapshots, not live configuration files or a complete VM backup. Editing them does not change the running machine. Host-specific paths, ports, timestamps, and disk references must be reviewed before reuse; do not copy the machine JSON onto a different installation blindly. The guest mapping files are specific to this VM's `core` account.

SSH keys, ignition files, VM disks, binaries, sockets, and runtime state files are intentionally excluded. Original live configuration and the standalone README remain in their existing locations.

## Working configuration

- Host: Intel Mac, macOS 12.7.6 (Monterey).
- Host Podman client: 4.9.4, downloaded from the official release and checksum-verified.
- QEMU: 11.1.3, installed through MacPorts.
- gvproxy: 0.9.0, installed through the MacPorts `gvisor-tap-vsock` port.
- Machine: `podman-qemu`, using QEMU, rootless mode, 4 CPUs, 2 GiB RAM, and a 100 GiB virtual disk.
- Guest image: Fedora CoreOS `45.20261118.2.1` from the testing stream.
- Guest Podman server: 6.2.0 when initially verified.
- Default connection: `podman-qemu`.

The guest image was downloaded by Podman during initialization. Future initialization can select a different testing image and may need different compatibility fixes. The host client and guest server versions differ; basic operations were tested successfully, but not every feature is guaranteed compatible.

## Why QEMU and Podman 4.9.4 were used

The original Podman 5.1.2 executable used the `applehv` provider. Its EFI boot path requires macOS 13 or later; on this host, vfkit failed with `unsupported macOS version`.

That Podman executable also rejected `CONTAINERS_MACHINE_PROVIDER=qemu` with `unsupported virtualization provider: qemu`. Installing gvproxy alone did not resolve these provider limitations.

MacPorts reported Podman 4.9.4 as installed, but both its active and stored executables actually reported version 5.1.2. A separate official Podman 4.9.4 installation was therefore used without overwriting the MacPorts binary.

References:

- https://github.com/podman-container-tools/podman/releases/tag/v4.9.4
- https://github.com/crc-org/vfkit/blob/main/doc/usage.md#efi-bootloader

## Installation steps performed

These are records of the installation, not a script to rerun blindly on the existing setup. Check for existing files and machines before repeating them.

### 1. Make the installed gvproxy discoverable

MacPorts already supplied `/opt/local/libexec/gvproxy`. A symlink exposed it on PATH:

```sh
ln -s /opt/local/libexec/gvproxy /usr/local/bin/gvproxy
gvproxy -version
```

The existing MacPorts QEMU tools were available at:

- `/opt/local/bin/qemu-system-x86_64`
- `/opt/local/bin/qemu-img`

### 2. Download and verify the official Intel macOS client

The files used were:

- `https://github.com/podman-container-tools/podman/releases/download/v4.9.4/podman-remote-release-darwin_amd64.zip`
- `https://github.com/podman-container-tools/podman/releases/download/v4.9.4/shasums`

The archive's SHA256 was compared with its entry in the release's `shasums` file before extraction. For a new download, perform the same comparison and stop if the checksums differ:

```sh
shasum -a 256 podman-remote-release-darwin_amd64.zip
```

The archive was extracted into `/Users/tomdowjr/.local/opt`, producing:

```text
/Users/tomdowjr/.local/opt/podman-4.9.4/usr/bin/podman
/Users/tomdowjr/.local/opt/podman-4.9.4/usr/bin/podman-mac-helper
```

The default command was selected through a user-local symlink:

```sh
ln -s /Users/tomdowjr/.local/opt/podman-4.9.4/usr/bin/podman \
  /Users/tomdowjr/.local/bin/podman
rehash
command -v podman
podman --version
```

`rehash` is for zsh. `/Users/tomdowjr/.local/bin` was already ahead of `/opt/local/bin` on PATH. The selected command must report version 4.9.4; the original `/opt/local/bin/podman` remains untouched.

### 3. Configure the provider

This shell uses:

```text
XDG_CONFIG_HOME=/Users/tomdowjr/.local/config
```

The active user configuration is therefore:

```text
/Users/tomdowjr/.local/config/containers/containers.conf
```

Its relevant settings are:

```toml
[engine]
active_service = "podman-qemu"

[machine]
provider = "qemu"
```

This is only an excerpt. Do not replace the full configuration with it: Podman also saves service destinations and connection details there.

### 4. Initialize a separate QEMU VM

```sh
podman machine init --cpus 4 --memory 2048 --disk-size 100 podman-qemu
podman system connection default podman-qemu
```

The previous `podman-machine-default` AppleHV configuration and disk were preserved. They are stored separately under the `applehv` directories and are not shown by the QEMU provider's machine listing.

## Persistent paths and connection details

- Machine configuration: `/Users/tomdowjr/.local/config/containers/podman/machine/qemu/podman-qemu.json`
- Ignition configuration: `/Users/tomdowjr/.local/config/containers/podman/machine/qemu/podman-qemu.ign`
- VM disk and image cache: `/Users/tomdowjr/.local/share/containers/podman/machine/qemu`
- SSH identity: `/Users/tomdowjr/.ssh/podman-qemu` (private key; do not share).
- SSH endpoint: `core@127.0.0.1`, port `54590`.
- Rootless API destination in the guest: `/run/user/501/podman/podman.sock`.
- Host API socket: `/Users/tomdowjr/.local/share/containers/podman/machine/qemu/podman.sock`.

Ports and paths above describe this machine; a newly initialized machine may use different values.

## Compatibility fixes applied inside the VM

### First-boot provisioning delay

Startup initially remained at `Waiting for VM ...`. SSH and a QEMU display capture confirmed that Linux had booted.

The generated `ready.service` waits for `remove-moby.service`, which removes `moby-engine` and runs `rpm-ostree ex apply-live --allow-replacement`. That operation took several minutes on first boot and eventually completed successfully. It was not disabled.

If startup appears stalled, inspect progress before interrupting it:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=10 \
  -i /Users/tomdowjr/.ssh/podman-qemu -p 54590 core@127.0.0.1 \
  'systemctl status remove-moby.service ready.service --no-pager; systemctl list-jobs --no-pager'
```

### Rootless subordinate-ID files

The generated `/etc/subuid` and `/etc/subgid` files contained `core:100000:100000` without a terminating newline. The newer guest tools rejected these files and fell back to an insufficient single-ID mapping.

Each file was backed up inside the guest as `<filename>.podman494.bak`, and a newline was appended. Their intended contents are:

```text
core:100000:100000
```

After the repair, the existing rootless namespace still used its old mapping. With no containers running, it was refreshed using:

```sh
ssh -o BatchMode=yes -o ConnectTimeout=10 \
  -i /Users/tomdowjr/.ssh/podman-qemu -p 54590 core@127.0.0.1 \
  'systemctl --user stop podman.service podman.socket && podman system migrate && systemctl --user start podman.socket'
```

This resolved the image-unpacking error:

```text
potentially insufficient UIDs or GIDs available in user namespace
lchown /etc/shadow: invalid argument
```

Do not repeat namespace migration casually when workloads are running.

## Shared-directory fix required for successful restarts

The newer Fedora CoreOS guest uses a read-only root filesystem. Podman 4.9.4 tried to create default mount targets such as `/Users` by changing root filesystem attributes, which failed with:

```text
chattr: Operation not supported while reading flags on /
mkdir: cannot create directory '/Users': Read-only file system
```

With the VM stopped, its JSON configuration was backed up to:

```text
/Users/tomdowjr/.local/config/containers/podman/machine/qemu/podman-qemu.json.before-mount-fix-20261202025917
```

Only the `Mounts[].Target` values were changed:

- Host `/Users` → guest `/mnt/Users`
- Host `/private` → guest `/mnt/private`
- Host `/var/folders` → guest `/mnt/var/folders`

The QEMU host source paths and volume tags were left unchanged. `/mnt` resolves to `/var/mnt` in the guest, so `findmnt` displays the latter path.

For future manual changes, stop the VM and back up its JSON first. These target changes are saved in the machine configuration and survived restart.

For example, bind-mount a host project into a container using its guest-visible path:

```sh
podman run --rm -v /mnt/Users/tomdowjr/GnollHack:/work:ro \
  docker.io/library/alpine:3.22 ls /work
```

## Daily operation

### Custom zsh container

The `toms-zshrc` directory contains a copy of the container project originally maintained at `/Users/tomdowjr/Dropbox/User Settings/'Nix/pods/toms-zshrc`. The original working files were not moved. The `[api-key]` values in commented URL examples are fake placeholders and are preserved as written.

On December 3, 2026, `toms-zshrc/zshrc.zsh` was refreshed from `/Users/tomdowjr/.zshrc`. Host, build-context, and image file SHA256 hashes matched `fac7de8ca783b6d2ce52304f4dd321ba72e75ce0bcdbaaa071291bc453bcf336`. This is a snapshot, not a live link: later host edits require copying the file into the build context and rebuilding.

Subsequent repository updates, including the `lazygit` environment check, were rebuilt into image `e6312b6a0f05`. Its embedded configuration matched the source SHA256 at that time, `339cdee102f05e7df018552954ed2031b96acb7840e7eadff8c9b80967da5cb7`; these hashes describe historical snapshots.

#### Prerequisites and first launch

The host needs Git, Make, and the Monterey-compatible Podman/QEMU installation described above. Confirm `podman --version` reports the intended client and `podman info` can reach the VM. The container is not another VM: keep `podman-qemu` running while building or using it.

For a new checkout, clone the private repository using an authenticated GitHub account with access:

```sh
git clone https://github.com/EidolexTheMysterial/podman-qemu-setup.git
```

The commands below use the existing checkout at `/Users/tomdowjr/Projects/zsh/podman-qemu-setup`; adjust the path if cloning elsewhere. There is no Makefile at the repository root.

```sh
podman machine list
# Only if podman-qemu is stopped:
podman machine start podman-qemu
podman system connection default podman-qemu
podman info
```

Build and launch the environment:

```sh
make -C /Users/tomdowjr/Projects/zsh/podman-qemu-setup/toms-zshrc build
make -C /Users/tomdowjr/Projects/zsh/podman-qemu-setup/toms-zshrc run
```

The build installs Arch Linux and AUR packages; review those upstream build recipes before rebuilding. Internet access is needed for uncached downloads, and an initial build may take considerably longer than a cached rebuild. No Docker alias or `DOCKER_HOST` setting is needed for these Podman commands.

#### Additional utilities and Arch package refresh

The official-repository package list now includes `duf`, `dust`, `lazygit`, and `tmux`.

The first rebuild failed while retrieving `haskell-pandoc-3.11-58-x86_64.pkg.tar.zst`: cached package metadata referenced a version no longer available on the mirrors, producing HTTP 404 errors. The package-install step now uses `pacman --noconfirm -Syu` with the package list so database refresh, full system upgrade, and installation happen together. Avoid changing this to `-Sy` followed by package installation without a full upgrade.

The successful rebuild on December 3, 2026 produced image `5b87db4ddc8a312efc8d5ffa075b6900c35d67633f67d777fd273b06fb3b4e60`. A disposable container verified:

- `duf` 0.9.1
- `dust` 1.2.8
- `lazygit` 0.67.0
- `tmux` 3.8

Repeat package verification with:

```sh
podman run --rm --user tom localhost/toms-zshrc:latest /bin/zsh -f -c \
  'pacman -Q duf dust lazygit tmux && duf --version && dust --version && lazygit --version && tmux -V'
```

This build used the working-tree `zshrc.zsh`, which also has separate local changes. The Containerfile/documentation commit does not include those shell edits, so checking out that commit alone is not a byte-for-byte recipe for this image.

Use `make run` after rebuilding to create a container from the updated image; restarting an older container retains its old packages. Back up container-local changes before replacement.

#### Optional macOS host speech bridge

The image includes `host-say`, a Python standard-library client that sends text to `scripts/host_speech_bridge.py` on the Mac. The helper invokes `/usr/bin/say` on the Mac, so no Linux sound device or audio-server forwarding is needed. This is opt-in: normal `make run` remains unchanged. The current `figtimer` configuration selects `host-say` when `HOST_SPEECH_ENABLED=1`.

Requirements: Python 3.9 or later on the Mac, macOS `/usr/bin/say`, the running QEMU machine, and an image rebuilt with the included `host-say` client. Python is installed explicitly in the image.

From the repository root, initialize a credential once and build the image:

```sh
make -C toms-zshrc speech-init
make -C toms-zshrc build
```

`speech-init` creates a randomly generated token at `$HOME/.local/state/podman-host-speech/token`, with a private parent directory and file permissions `600`. It refuses to overwrite an existing credential and never displays its value. Keep it outside the repository. Do not paste tokens into commands or documentation.

In one Mac terminal, start the foreground helper:

```sh
make -C toms-zshrc speech-bridge
```

Leave that terminal open. In another Mac terminal, launch the speech-enabled container:

```sh
make -C toms-zshrc run-speech
```

Like `make run`, this replaces the named `toms-zshrc` container and discards its container-local changes. Back up any needed data first. Unlike normal `make run`, the launcher reads the private token file and passes `HOST_SPEECH_TOKEN`, `HOST_SPEECH_URL`, and `HOST_SPEECH_ENABLED=1` in the container's runtime environment, not command arguments or image layers.

Inside the container:

```sh
host-say "Hello from the container."
printf '%s' "Countdown complete." | host-say --stdin
```

The speech-enabled launcher also sets `HOST_SPEECH_ENABLED=1` for `figtimer`. For example, inside that container:

```zsh
figtimer -d 3 -n -s
```

This speaks the countdown ticks and completion message through the Mac helper. It uses the standard Figlet font (`-n`) without requiring the custom Shadow font. Normal `make run` does not inject the bridge token or enable this flag; it retains the Linux speech fallback. A stopped container created before this launcher change must be recreated with `run-speech` to receive the new environment.

The client waits for completion and exits nonzero on failure. Stop the helper with Ctrl-C in its Mac terminal. It is not installed as a background service or configured to start at login. Stop or recreate speech-enabled containers when disabling access, since they retain the runtime token.

To change the port, use the same override in both host terminals:

```sh
make -C toms-zshrc speech-bridge SPEECH_PORT=8766
make -C toms-zshrc run-speech SPEECH_PORT=8766
```

`SPEECH_TOKEN_FILE=/absolute/path/to/private/token` can override the credential location for all three speech targets. For rotation, stop the helper, use a new private token-file location with `speech-init`, restart the helper with that file, and recreate clients with the same setting. Old tokens then stop authenticating. Securely retire the old file outside Git after confirming access works.

Security and limitations:

- The helper binds only to `127.0.0.1`, never a LAN address. Container access through `host.containers.internal` was verified with this QEMU/gvproxy setup; do not widen the listener if it fails on another setup.
- Requests use a high-entropy bearer token and constant-time comparison. Anyone with the token can request speech; it does not uniquely identify this container. Other local processes or containers able to reach the host may attempt connections.
- Traffic is HTTP without TLS, intended only for this trusted local Mac/VM setup. Do not expose it through proxies, tunnels, forwarded ports, or untrusted networks.
- Tokens exist in the runtime container configuration/environment and are accessible to users with container-management access. Do not share container inspection output or commit/export a runtime container as a backup without considering credentials.
- Only `POST /say` with JSON containing a single `text` field is supported. Browser-origin requests, redirects in the client, and proxy environment settings are not supported.
- Text is limited to 500 characters; request bodies to 8192 bytes. Four request handlers are allowed, with only one playback at a time. Overlapping playback returns HTTP 429 instead of building an unbounded queue; connection overload can be closed immediately.
- Socket reads time out after 5 seconds, playback after 30 seconds, and client network operations after 40 seconds. There is no retry that could accidentally repeat speech.
- Text is passed through stdin to a fixed `/usr/bin/say` executable, without a shell or user-provided command options. Request text and credentials are not logged.
- If the private token file is missing, run `speech-init` once. If the port is busy, choose another with `SPEECH_PORT`. Authentication failures require matching runtime credentials; “busy” means wait until the previous speech finishes. `host-say` under ordinary `make run` fails until explicitly supplied runtime credentials.
- No sound playback is available merely by installing `espeak-ng`. Explicit `host-say` calls work in speech-enabled containers, and the current `figtimer` uses the bridge there via `HOST_SPEECH_ENABLED=1`. Ordinary containers retain the Linux `espeak` fallback.

Tests run without playing sound:

```sh
make -C toms-zshrc test-speech
# Requires the rebuilt image and running Podman VM:
make -C toms-zshrc test-speech-container
```

The opt-in container test creates a temporary loopback listener, uses the installed client in disposable containers, verifies successful authentication and rejection of a wrong token, and mocks only speech playback. It also runs `figtimer -d 0 -n -s` and checks that the bridge receives “0” followed by “count down complete.” It closes the listener and removes its test containers. These tests do not confirm speaker volume or audible output; the manual `host-say` example above does.

On December 3, 2026, all 19 unit tests and the opt-in container integration test passed. The rebuilt bridge-enabled image was `b7831eaa9498`. No persistent token was initialized and no helper listener was left running by these tests.

The existing image archives predate this bridge and do not include `host-say`. No token is needed to run the older non-speech image.

#### Makefile targets

- `make build`: builds `localhost/toms-zshrc:latest` from `Containerfile`, including `zshrc.zsh` as `/home/tom/.zshrc`, then prunes dangling images matching the project's label.
- `make run`: starts an interactive terminal as user `tom` in `/home/tom`, using container name `toms-zshrc`.
- `make build run`: builds and then opens the shell.
- Plain `make`: runs only the default `build` target.
- `make destroy`: removes the named container, the project image, the local `archlinux:latest` image, and matching dangling images. This deletes container-local data; stop the container and back up anything needed first. The base image may be shared with other projects. The target can fail if a resource is missing or still in use and is not a routine verification command.

Use `make -C /Users/tomdowjr/Projects/zsh/podman-qemu-setup/toms-zshrc TARGET` from any directory, or change into `toms-zshrc` and run the target there.

#### Shell use and persistence

At the prompt, try `bstat` for the custom environment summary or Ctrl-R for McFly history search. Type `exit` to stop the container's main shell and return to macOS; this does not stop the Podman VM.

`make run` uses `--replace`, so running it again removes the previous named container and its container-local changes. History, initialization caches, and files created in the container are not preserved across replacement by this Makefile. No persistent home volume is configured.

To reopen the existing stopped container without replacing its filesystem:

```sh
podman start --attach --interactive toms-zshrc
```

Reopening an old container does not pick up a newly rebuilt image. After editing the repository's `toms-zshrc/zshrc.zsh`, run `make build` and then `make run` to use the update, backing up any container-local work before replacement. Host project files and VM storage are separate; stopping the VM does not synchronize edits made inside the container back into this repository.

#### McFly fix and verification

The newer host configuration is copied unchanged and does not contain the earlier shell-level history-file guard. Instead, the Containerfile prepares `/home/tom/.zsh_history` with owner `tom:tom` and permissions `600` during image creation, before McFly's first startup. This creates empty history in the image; it does not modify existing containers or the host history. If a future volume replaces `/home/tom`, prepare its history file separately.

Earlier verification on December 3, 2026 ran both `make build` and `make run` from this repository's `toms-zshrc` directory and produced image `46e015221c77`. After refreshing the host configuration and adding image-level history preparation, `make build` produced `a5a5c91c4dca`. A disposable interactive container and nested shell verified the refreshed image without replacing the existing named container.

The earlier rebuild, `e6312b6a0f05`, also passed disposable interactive and nested-shell checks. Its archive was reloaded and verified against the repository configuration hash before a successful noninteractive smoke test.

Confirmed: user `tom`, working directory `/home/tom`, zsh `5.9.2`, theme `muse`, history permissions `600`, Ctrl-R bound to McFly, completion, the custom `bstat` function, and clean fresh and nested shell startup.

To repeat the checks inside `make run`:

```zsh
id -un
pwd
print -r -- "ZSH_VERSION=$ZSH_VERSION ZSH_THEME=$ZSH_THEME HISTFILE=$HISTFILE"
stat -c '%a %U %n' "$HISTFILE"
whence -w compdef bstat mcfly-history-widget mcfly_prompt_command mcfly_exit_logger
bindkey '^R'
zsh -i -c 'print REPOSITORY_NESTED_SHELL_OK'
exit
```

First-run evalcache notices and McFly's history-import message are expected. Missing-history warnings are not. Cached builds verify reuse of existing layers, not whether today's upstream Arch/AUR packages will still build from scratch. The reported image ID describes the tested build and can change on future rebuilds.

#### Archived image and recovery

The archives below predate the additional-utilities build `5b87db4ddc8a`. Restoring them does not recover that build's newly installed packages. A new archive of the additional-utilities image has not yet been created.

On December 3, 2026, the tested image was exported to an OCI archive outside Git:

- Archive: `/Users/tomdowjr/Backups/podman/toms-zshrc-2026-12-03-e6312b6a0f05.oci.tar`
- Checksum: the same path with `.sha256` appended.
- Archive size: `1,965,450,240` bytes (approximately 1.97 GB).
- Image tag: `localhost/toms-zshrc:latest`.
- Image ID: `e6312b6a0f05f23f7967b366e0cff310c937da19c2f04d29996b0290d587a076`.
- Archive SHA256: `daf1e211a765006a2deff27888c64d7ca191021521c921eeb43b0c4ebc0aae04`.

The OCI archive contains compressed image layers; it is not an outer gzip file. Its permissions were restricted to the owner. Verification checked the OCI layout, manifest references, all 11 blob digests, and the expected image configuration digest. A `podman load` round-trip into the existing image store and a disposable container smoke test succeeded; this was not a destructive empty-store or whole-VM recovery test.

Both earlier archives and their `.sha256` sidecars remain unchanged as fallbacks in `/Users/tomdowjr/Backups/podman`:

- `toms-zshrc-2026-12-03-a5a5c91c4dca.oci.tar`: SHA256 `83cb5d8b2e245eab9480d4bc351ac107bf36007ff335bd0a087bf402dd68de9f`.
- `toms-zshrc-2026-12-03-46e015221c77.oci.tar`: SHA256 `39c209733c79d205471ed374a11857d95d030617c7607ba6a9165a0fbce83f6e`.

All three archive checksums passed verification after the latest export. The older archives do not contain the current configuration.

To recover the image without rebuilding Arch/AUR packages:

1. Restore or initialize a compatible Podman/QEMU machine using the setup instructions above. Ensure `podman info` works and there is enough free space on both the host and VM; loading expands the compressed image.
2. Place the archive and checksum sidecar together on the host. Verify integrity before loading:

```sh
cd /Users/tomdowjr/Backups/podman
shasum -a 256 -c toms-zshrc-2026-12-03-e6312b6a0f05.oci.tar.sha256
```

3. Stop if the checksum fails. If it passes, load the archive:

```sh
podman load --input /Users/tomdowjr/Backups/podman/toms-zshrc-2026-12-03-e6312b6a0f05.oci.tar
podman image inspect localhost/toms-zshrc:latest --format '{{.Id}}'
```

The ID should match the full image ID above. Loading restores the archived tag and can redirect that tag if it currently points to another image; record or preserve any newer image under a separate tag first. If the expected image is loaded but its name is absent, restore the tag explicitly:

```sh
podman tag e6312b6a0f05f23f7967b366e0cff310c937da19c2f04d29996b0290d587a076 localhost/toms-zshrc:latest
```

4. Run a disposable smoke test, then launch the custom environment:

```sh
podman run --rm --pull=never --user tom localhost/toms-zshrc:latest \
  /bin/zsh -f -c 'id -un; zsh --version; test -r /home/tom/.zshrc'
make -C /Users/tomdowjr/Projects/zsh/podman-qemu-setup/toms-zshrc run
```

The smoke test deliberately skips custom startup; repeat the interactive checks in the preceding section to verify McFly and the custom functions. `make run` replaces the old named container, so back up its changes first. Do not run `make build` as part of image-only recovery: rebuilding can replace the archived image tag.

This archive preserves image layers and image configuration only. It excludes changes in the stopped `toms-zshrc` container, shell history created at runtime, named volumes, bind-mounted data, VM configuration, and SSH keys. Save those separately when needed.

Keep the archive and checksum together on another disk or an appropriately protected backup service; this local copy does not protect against loss of the Mac's disk. Treat image archives as potentially sensitive and do not add them to Git.

For future image backups, choose a new filename rather than overwriting this known-working archive, run `podman save --format oci-archive --output NEW_ARCHIVE IMAGE`, and generate and verify a fresh SHA256 sidecar. Record the corresponding full image ID, date, size, and restore-test results.

### Machine lifecycle

Use the machine name explicitly for lifecycle commands:

```sh
podman machine start podman-qemu
podman machine stop podman-qemu
podman machine ssh podman-qemu
```

The default connection lets normal engine commands omit a connection name:

```sh
podman info
podman ps
podman run --rm docker.io/library/alpine:3.22 echo "Container execution OK"
```

The VM is not configured here to start automatically when macOS boots. A persisted default connection is not an autostart setting.

### Optional Docker-compatible clients

The system-wide `podman-mac-helper` service was not installed. To point a Docker-compatible client at this VM for the current shell:

```sh
export DOCKER_HOST="unix:///Users/tomdowjr/.local/share/containers/podman/machine/qemu/podman.sock"
```

## Restart verification

The default connection was explicitly saved, the VM was stopped and started, and fresh Podman processes confirmed the persisted selection:

```sh
podman system connection default podman-qemu
podman machine stop podman-qemu
podman machine start podman-qemu
podman machine info
podman system connection list
podman info
podman run --rm --pull=never docker.io/library/alpine:3.22 \
  echo "Post-restart container test OK"
podman machine ssh podman-qemu \
  'findmnt -t 9p -o SOURCE,TARGET; systemctl --failed --no-pager'
```

`--pull=never` requires the Alpine image already downloaded during the initial smoke test.

Verified results:

- `CurrentMachine` and `DefaultMachine`: `podman-qemu`.
- `MachineState`: `Running`; `VMType`: `qemu`.
- `podman-qemu` connection marked default.
- Saved `active_service = "podman-qemu"` and `provider = "qemu"`.
- Rootless Podman API accessible from the host.
- Alpine container ran successfully and was removed.
- All three 9p directory shares mounted.
- No failed guest systemd services.

### Transient socket error observed during restart

The first start attempt after shutdown sometimes returned:

```text
dial unix .../qmp_podman-qemu.sock: connect: no such file or directory
```

Running `podman machine list` and then retrying `podman machine start podman-qemu` succeeded. This intermittent behavior was observed but its underlying cause was not fixed. Check machine state and retry once; if it persists, collect debug output rather than deleting the VM:

```sh
podman machine list
podman --log-level=debug machine start podman-qemu
```

Avoid `podman machine reset` or `podman machine rm` during troubleshooting unless intentionally deleting VM data.

## Ongoing maintenance

### Routine checks

Run these after upgrades, unexpected shutdowns, or changes to PATH:

```sh
command -v podman
podman --version
gvproxy -version
qemu-system-x86_64 --version
podman machine list
podman system connection list
podman info
podman system df
podman machine ssh podman-qemu \
  'df -h /var; systemctl --failed --no-pager; findmnt -t 9p -o SOURCE,TARGET'
```

Expected baseline: the host command resolves to `/Users/tomdowjr/.local/bin/podman`, reports 4.9.4, and connects to the rootless `podman-qemu` machine through QEMU. Compare guest server versions with the recorded baseline rather than assuming they never change.

Watch host and guest free space. The 100 GiB virtual disk capacity is not the same as available host storage. Review unused images and volumes individually; do not use broad prune commands without checking which workload data they would remove.

### Backups before changes

1. Record current client, server, QEMU, and gvproxy versions and inventory workloads with `podman ps -a`, `podman images`, and `podman volume ls`.
2. Back up databases using their application-specific tools. Quiesce or stop workloads before taking filesystem-level volume backups.
3. Stop `podman-qemu` and confirm it is stopped before copying its disk. Do not copy a live QCOW2 image as a consistency-guaranteed backup.
4. To capture this VM for same-host recovery, securely back up the active `containers.conf`, the QEMU machine configuration directory (including ignition), its disk, and the matching SSH identity and public key. The relevant paths are listed above. Preserve permissions and use an encrypted backup location outside this Git repository.
5. Copy host bind-mounted application data separately: it is not contained in the VM disk. Also protect any AppleHV data you still need.
6. Confirm the backup is readable and record matching configuration/disk versions. Restart the VM and run the smoke test.

Configuration snapshots in Git are not sufficient to restore a machine. Container image exports do not include named-volume or bind-mounted application data either.

### Controlled upgrades

This is a legacy compatibility setup, not a currently supported security baseline. Prefer a supported macOS release and a supported container stack when hardware allows.

- Review minimum macOS requirements and QEMU-provider availability before changing any component. Do not assume a newer Podman client supports this backend.
- Keep the known-working client in its versioned directory. Test candidate binaries by absolute path before changing `/Users/tomdowjr/.local/bin/podman`; verify release checksums.
- Review MacPorts QEMU and `gvisor-tap-vsock` updates separately. They are independent of the user-local Podman client.
- Fedora CoreOS guest updates can change the kernel, Podman server, filesystem behavior, and package layout. Inspect guest update policy and status rather than assuming it is pinned:

```sh
podman machine ssh podman-qemu \
  'rpm-ostree status; systemctl status zincati.service --no-pager'
```

- Back up before updates and schedule any required reboot. Test one component change at a time.
- After each change, verify default selection, restart, rootless container execution, shared mounts, and your real workloads. Record any client/server version mismatch and compatibility limitations.

### Recovery

If startup fails, inspect machine state and collect debug output using the troubleshooting section before changing configuration. Do not delete the disk or initialize another machine over existing files.

For rollback, stop the VM and retain a copy of the failing state first. Restore a matching disk/configuration backup and the corresponding client version; restoring only the old JSON is not a rollback of guest packages or application data. Keep SSH key permissions restricted. Recovery onto another host requires reviewing absolute paths, ports, credentials, and connection settings rather than blindly restoring this machine JSON.

The `before-mount-fix` JSON backup is useful for comparison, but it contains the old mount targets that failed on this guest. Do not restore it as a presumed working configuration.

### Keep the repository current

Repository: `/Users/tomdowjr/Projects/zsh/podman-qemu-setup`

Remote: https://github.com/EidolexTheMysterial/podman-qemu-setup (private).

After an intentional configuration change:

1. Update this README with the reason, versions, date, verification results, and any new recovery steps.
2. Refresh only the reviewed configuration snapshots under `config/` from their live counterparts. If capturing machine JSON, prefer a cleanly stopped VM to avoid transient startup state.
3. Confirm the guest mapping snapshots still have terminating newlines. Never copy SSH keys, ignition files, disks, tokens, or runtime logs into the repository.
4. Review changes before staging or publishing:

```sh
git -C /Users/tomdowjr/Projects/zsh/podman-qemu-setup status --short
git -C /Users/tomdowjr/Projects/zsh/podman-qemu-setup --no-pager diff -- README.md config
git -C /Users/tomdowjr/Projects/zsh/podman-qemu-setup diff --check
```

5. Stage only intended files, create a descriptive commit, and push `main` to `origin`. Verify the push succeeded and the working tree is clean. The `.gitignore` is a convenience, not a substitute for reviewing staged contents.

The standalone `/Users/tomdowjr/README-podman-qemu.md` is the original export; this repository's README is the maintained copy. Neither editing this README nor updating its snapshots changes live Podman settings.
