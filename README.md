# OperaLinux Violin Repository Template

This directory is a static repository for Violin packages. It can be uploaded to
GitHub Pages as-is after package archives and `index.json` are generated.

Build all packages:

```sh
./build-pkg.sh
```

Build one package:

```sh
./build-pkg.sh doom
```

Package layout:

```text
packages/name/
  metadata.json
  files/
  install.sh
  remove.sh
```

Archives are `.tar.zst` files. The repository index stores the SHA256 checksums
used by `violin get`.
