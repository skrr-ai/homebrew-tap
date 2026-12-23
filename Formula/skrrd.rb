# Homebrew formula template for the skrr daemon.
#
# This file is a TEMPLATE. The release workflow (.github/workflows/
# daemon-release.yml, bump-formula job) renders it with the tag's version
# + each asset's sha256 and commits the result to the tap repo at
#   github.com/skrr-ai/homebrew-tap:Formula/skrrd.rb
#
# WHY THE FORMULA IS `skrrd` AND NOT `skrr`
# -----------------------------------------
# The naming map's row 202 said `skrr.rb`, and that would install a binary the
# formula is not named after. This tap ships ONE thing: the local runtime,
# whose binary is `skrrd` (row 102). The CLI called `skrr` is a different
# artifact on a different channel — `npm i -g @skrr-ai/cli` — and the CLI FINDS
# this daemon by binary name (cli/src/lib/exec-oversky.ts, RUNTIME_BINARY_NAMES).
# Naming the formula `skrr` would mean `brew install skrr-ai/tap/skrr` leaves no
# `skrr` command on the machine, while a `skrr` from npm is a different program.
# One name, one thing.
#
# WHY THE TAP REPO IS `homebrew-tap` AND NOT `homebrew-skrr`
# ----------------------------------------------------------
# Homebrew renders the coordinate as <owner>/<repo minus "homebrew-">/<formula>,
# so `homebrew-skrr` under the skrr-ai org would read
# `brew install skrr-ai/skrr/skrr`. The bare `skrr` org name is not available on
# GitHub (held by an unrelated account since 2012), so that stutter would be
# permanent rather than transitional. `homebrew-tap` gives
# `brew install skrr-ai/tap/skrrd`, and holds every future formula in ONE tap
# the user adds once.
#
# The rendered per-arch url/sha256 values point at the PUBLIC CloudFront feed,
# NOT at github.com — the GitHub repo is private, so its Release assets 404 for
# public users. The bump-formula job sets BASE to
#   https://updates.skrr.ai/daemon/releases/<version>
# and each URL resolves to <BASE>/skrrd-<platform>-<arch> — the stem the signed
# manifest names. The release publishes the same bytes under both
# `skrrd-<platform>` and the `oversky-<platform>` compat copy, so this formula
# and the legacy `oversky.rb` beside it describe identical binaries with
# identical checksums.
#
# Placeholders (all single-quoted so shell interpolation can't clash):
#   0.8.283                — numeric version, no leading "v" (e.g. 0.8.7)
#   https://updates.skrr.ai/daemon/releases/0.8.283/skrrd-darwin-arm64       — CloudFront feed URL for skrrd-darwin-arm64
#   03c303fe07a683f8aa0d8c73cb7cdc6b4150f668a35c26355e6218eef76fdd0c       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.283/skrrd-darwin-x64, 10bd906d9a19267af59c70e8ec26c4729aace87e58d1185b1e6a4ee59b0f9a5e
#   https://updates.skrr.ai/daemon/releases/0.8.283/skrrd-linux-x64,  6544b35580f61122b4a73cf8fda8830a9992c6d95ce27223824bea7beeb721d7
#   https://updates.skrr.ai/daemon/releases/0.8.283/skrrd-linux-arm64, 3b0f85b5a3e7104e1afaf2b5e07ec38e36b71a0da43f0a011077eeacf6c79e8b
#
# Install path for users:
#   brew tap skrr-ai/tap
#   brew install skrrd
#   skrrd setup
#
# Upgrade path:
#   brew upgrade skrrd
#
# `skrrd setup` combines login + OS service install into one step (see
# daemon/src/index.ts). Users should never have to edit config files manually.

class Skrrd < Formula
  desc "Local AI agent runtime for skrr"
  homepage "https://github.com/skrr-ai/OverSky"
  license "UNLICENSED"
  version "0.8.283"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.283/skrrd-darwin-arm64"
      sha256 "03c303fe07a683f8aa0d8c73cb7cdc6b4150f668a35c26355e6218eef76fdd0c"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.283/skrrd-darwin-x64"
      sha256 "10bd906d9a19267af59c70e8ec26c4729aace87e58d1185b1e6a4ee59b0f9a5e"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.283/skrrd-linux-arm64"
      sha256 "3b0f85b5a3e7104e1afaf2b5e07ec38e36b71a0da43f0a011077eeacf6c79e8b"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.283/skrrd-linux-x64"
      sha256 "6544b35580f61122b4a73cf8fda8830a9992c6d95ce27223824bea7beeb721d7"
    end
  end

  def install
    # Bun-compiled binaries ship as a single file named by platform + arch.
    # Normalize to "skrrd" at install time so the tap's entry point is stable
    # regardless of the user's platform.
    binaries = Dir["skrrd-*"]
    odie "no skrrd-* binary in release asset" if binaries.empty?
    odie "multiple skrrd-* binaries in release asset: #{binaries}" if binaries.size > 1
    bin.install binaries.first => "skrrd"
  end

  test do
    # Smoke test — verifies the binary loads and the embedded version matches
    # the formula version. If this ever drifts, the release workflow is broken.
    assert_match version.to_s, shell_output("#{bin}/skrrd --version")
  end
end
