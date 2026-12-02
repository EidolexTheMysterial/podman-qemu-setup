# Podman QEMU setup on macOS Monterey

Recorded December 2, 2026. This documents the working setup on this Mac, not a general compatibility guarantee for these older client versions.

## Repository contents

- `README.md`: setup history, compatibility fixes, and operating instructions.
- `config/containers.conf`: snapshot of the host's provider and default-connection settings.
- `config/podman-qemu.json`: snapshot of the machine configuration, including the corrected guest mount targets.
- `config/guest/subuid` and `config/guest/subgid`: intended guest subordinate-ID mappings, including terminating newlines.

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
