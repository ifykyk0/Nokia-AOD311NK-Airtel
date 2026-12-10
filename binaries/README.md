# Binaries

These executables are kept in the repository for convenience. They are the
exact bytes from the upstream git history / release:

| File | Origin | SHA-256 |
| --- | --- | --- |
| `aod311_telnet.exe` | upstream commit `166e5ee` (first working build) | `3ef3756c4732f17ba6355bb70df78a668abf5b4663064157d63d1da3d44b3d90` |
| `aod311_unlock_version1.exe` | upstream tag `v1.0.0` / Release asset | `c78022cc699a715a364ed1befc21374751b826f55a5094ce1696822c122cc034` |
| `../aod311_unlock_version2.exe` | upstream `main` (stored as a Git LFS object) | `5f131eeb91a7c07ee1fdbab6c7b7520e526821c09ebf8486ef7d228824aa4a7a` |

`aod311_unlock_version1.exe` is also attached to the
[v1.0.0 release](../../releases/tag/v1.0.0) and
`aod311_unlock_version2.exe` to the
[v2.0.0 release](../../releases/tag/v2.0.0) of this repository.

The v2 binary is kept at the repository root, where upstream keeps the LFS
pointer. Here it is committed as a **real binary** (17,232,384 bytes), so it
works without `git-lfs`; the bytes match the upstream LFS object ID.

All three are Windows x64, stand-alone (no Python install required). See
[`../source/README.md`](../source/README.md) for what is inside them and for
the recovered device scripts.
