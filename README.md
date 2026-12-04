# Ops Snippet Pack

A standalone VS Code extension with **32 local, credential-free snippets** for
the file types edited on this host every day:

| Language | File types | Snippets |
| --- | --- | --- |
| `yaml` / `sls` | Salt states, Kubernetes manifests | `salt-file-managed`, `salt-service-running`, `salt-pkg-installed`, `salt-cmd-run`, `salt-user-present`, `salt-key-guard`, `salt-pillar`, `salt-include`, `salt-requisites`, `k8s-deployment`, `k8s-service` |
| `shellscript` | `.sh` | `sh-verify-run`, `sh-salt-apply`, `sh-aide-rebaseline`, `sh-backup-order`, `sh-ssh-policy`, `sh-ssh-failsafe`, `nft-list`, `nft-salt-apply` |
| `typescript` | Pulumi `index.ts` | `pulumi-config`, `pulumi-namespace`, `pulumi-deployment`, `pulumi-service`, `pulumi-configmap`, `pulumi-export` |
| `ini` | systemd units | `systemd-service`, `systemd-timer`, `systemd-dropin`, `systemd-hardening` |
| `python` | bridge clients | `py-loopback-get`, `py-bridge-health`, `py-bounded-json` |

Type the prefix, press `Ctrl+Space` and choose the snippet. To expand directly
with `Tab`, set `"editor.tabCompletion": "on"` yourself — VS Code leaves it
`off` by default. This extension never changes your settings. All values are
placeholders — fill in your own paths, names and image tags.

## Safety choices

- `salt-key-guard` encodes the fail-closed rule: never change SSH policy before
  public keys are confirmed present.
- `nft-list` is read-only and `nft-salt-apply` routes firewall changes through
  Salt. No snippet recommends `systemctl reload nftables`.
- `sh-backup-order` runs the host backup before the AI backup and verifies both
  checksum manifests; it never sets a local `BACKUP_REMOTE`.
- `sh-aide-rebaseline` is labelled for intentional `/etc` or `/usr` changes only
  and re-runs `aide-check.service`.
- `py-bridge-health` sends no token, cookie or Authorization header.
- No snippet contains a real key, password, token, kubeconfig or host secret.
  The `ssh-ed25519 AAAA...` text is an explicit placeholder.

## What it is not

This extension is **snippets only**. It has no activation events, no commands,
no settings, no JavaScript code, no network access, no file writes and no
dependency on any other extension. It cannot run the commands it suggests.

## Install from a local VSIX

```bash
cd /home/marootiyiy/vscode-ops-snippets
./build-vsix.sh
sha256sum -c local.ops-snippets-0.1.0.vsix.sha256
```

There is no `code` CLI on this host, so installation is a manual extract and
registration, the same method used for the other local extensions. After
installing, **reload the VS Code window** for snippets to be picked up.

## Build and verify from source

```bash
python3 -m json.tool package.json >/dev/null
for f in snippets/*.json; do python3 -m json.tool "$f" >/dev/null || exit 1; done
bash -n build-vsix.sh
./build-vsix.sh
sha256sum -c local.ops-snippets-0.1.0.vsix.sha256
```

The build script stages an explicit allow-list and writes a matching `.sha256`
sidecar. No `/etc` or `/usr` change, so no AIDE re-baseline is required.
Publisher is `local`; no GitHub or Marketplace action was taken.

## Rollback

Uninstall `local.ops-snippets` and remove the versioned directory under
`~/.vscode-server/extensions`. No state is written anywhere else.
