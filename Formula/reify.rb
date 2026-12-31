class Reify < Formula
  desc "Deterministic C++23 game engine built exclusively for AI Agents"
  homepage "https://github.com/reify-engine/reify"
  license any_of: ["Apache-2.0", "MIT"]
  version "0.3.2"

  depends_on "cmake"
  depends_on "libpng"
  depends_on "openssl@3"

  head do
    url "https://github.com/reify-engine/reify.git", branch: "main"
    depends_on "ninja" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/reify-engine/reify/releases/download/v0.3.2/reify-v0.3.2-macos-arm64-sdk.tar.gz"
      # Stamp exact release digest via scripts/update_homebrew_formula.sh from release-out/SHA256SUMS.txt
      sha256 "85f5eeb6923784996d11db34dca57574d45979b43509b83ebfa28ac9423adf18"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/reify-engine/reify/releases/download/v0.3.2/reify-v0.3.2-linux-x86_64-sdk.tar.gz"
      # Stamp exact release digest via scripts/update_homebrew_formula.sh from release-out/SHA256SUMS.txt
      sha256 "75e33dd7b2ea117d1990e3397ea87d83aee1ff6b6d9b7ba3c873bab38901942f"
    end
  end

  def install
    if build.head?
      modules = "core;sim;physics;gfx;geo;anim;scene;audio;audio_device;world;verify;ui;platform;session;vfx;jit;continuum;consensus"
      args = std_cmake_args(install_prefix: prefix) + [
        "-G", "Ninja",
        "-DCMAKE_BUILD_TYPE=Release",
        "-DCMAKE_C_FLAGS=-Werror",
        "-DCMAKE_CXX_FLAGS=-Werror -ffp-contract=off -fno-fast-math",
        "-DAE_ENABLED_MODULES=#{modules}",
        "-DAE_BUILD_TESTS=OFF",
      ]
      if OS.mac?
        args << "-DOPENSSL_ROOT_DIR=#{Formula["openssl@3"].opt_prefix}"
        args << "-DCMAKE_PREFIX_PATH=#{Formula["openssl@3"].opt_prefix};#{Formula["libpng"].opt_prefix}"
      end
      system "cmake", "-S", ".", "-B", "build", *args
      system "cmake", "--build", "build", "--target", "install"
    else
      # Homebrew stages a single-root tarball inside its SDK directory.
      %w[
        bin/reify
        bin/ae
        bin/ae_plugin_worker
        include/ae/abi_v3.h
        include/ae/rig_pose_v1.h
        lib/cmake/Reify/ReifyConfig.cmake
        share/reify/SUPPORTED_MODULES.json
        REIFY_SDK_VERSION.json
        LICENSE-APACHE
        LICENSE-MIT
        COPYRIGHT
        THIRD_PARTY_NOTICES.md
      ].each do |entry|
        odie "Incomplete SDK: missing #{entry}" unless File.file?(entry)
      end
      # Keep reify, ae, and sibling ae_plugin_worker together in bin/ so sandbox worker resolution works.
      bin.install Dir["bin/*"] if Dir.exist?("bin")
      include.install Dir["include/*"] if Dir.exist?("include")
      lib.install Dir["lib/*"] if Dir.exist?("lib")
      share.install Dir["share/*"] if Dir.exist?("share")
      %w[
        docs
        schemas
        REIFY_SDK_VERSION.json
        LICENSE-APACHE
        LICENSE-MIT
        COPYRIGHT
        THIRD_PARTY_NOTICES.md
        PROVENANCE.tsv
      ].each do |entry|
        prefix.install entry if File.exist?(entry)
      end
    end
  end

  def caveats
    <<~EOS
      Reify v0.3.2 CLI (29 subcommands) and CMake SDK (18 selective-link modules)
      have been installed into the Homebrew prefix:
        CLI:   #{opt_bin}/reify (with sibling ae_plugin_worker)
        CMake: #{opt_lib}/cmake/Reify

      'reify new-game' and 'reify build' resolve the SDK prefix automatically through
      Homebrew's symlink (no --sdk flag needed; use --sdk to select a different SDK).

      Installed SDKs bundle 0 regional .ttf fonts (built-in ASCII fallback works out
      of the box; pass --font <path.ttf> or scene_manifest.json font.path for UTF-8).

      Note: v0.3.2 macOS ARM64 binaries use hardened ad-hoc runtime signing (--options runtime).

      For raw CMake projects, pass -DCMAKE_PREFIX_PATH=#{opt_prefix} and use:
        find_package(Reify 0.3 CONFIG REQUIRED COMPONENTS core)
    EOS
  end

  test do
    assert_match "0.3.2", shell_output("#{bin}/reify --version")
    assert_predicate bin/"ae_plugin_worker", :executable?
    out = shell_output("#{bin}/reify new-game --name brew_smoke --out #{testpath}/brew_smoke --modules core;sim;ui;audio")
    assert_match "\"status\":\"ok\"", out.gsub(/\s+/, "")
    assert_predicate testpath/"brew_smoke/src/game_v3.cpp", :exist?
  end
end
