# Reify Homebrew Tap (`reify-engine/homebrew-tap`)

Official Homebrew tap for **[Reify](https://github.com/reify-engine/reify)** — the deterministic C++23 game engine built exclusively for AI Agents.

## Install

Building plugins requires a C++23 toolchain. On Linux, use Ubuntu 24.04 x86_64 with the [system packages for graphics and source builds](https://github.com/reify-engine/reify/blob/main/CONTRIBUTING.md). The prebuilt Linux CLI uses the system Vulkan loader and shaderc libraries.

```sh
brew install reify-engine/tap/reify
```

Or build directly from `main`:

```sh
brew install --HEAD reify-engine/tap/reify
```

## Verify Installation

```sh
reify --version
```

The prebuilt SDK installs `bin/` (`reify`, `ae`, and sibling `ae_plugin_worker`), `include/`, `lib/`, `lib/cmake/Reify/`, and `share/` directly into your Homebrew prefix. `reify new-game` and `reify build` automatically resolve the SDK root and sibling `ae_plugin_worker` through Homebrew's symlink with zero `--sdk` flag (select another SDK with `reify build --sdk <prefix>`), and raw CMake consumers can call `find_package(Reify 0.1 CONFIG REQUIRED COMPONENTS core)` with `-DCMAKE_PREFIX_PATH="$(brew --prefix reify-engine/tap/reify)"`.

## Supported Platforms

- **macOS Apple Silicon (`arm64`)**: Prebuilt SDK tarball (`reify-v0.1.0-macos-arm64-sdk.tar.gz`)
- **Linux `x86_64`**: Prebuilt SDK tarball (`reify-v0.1.0-linux-x86_64-sdk.tar.gz`)

## License

Dual-licensed under **Apache-2.0 OR MIT** (`LICENSE-APACHE`, `LICENSE-MIT`).
