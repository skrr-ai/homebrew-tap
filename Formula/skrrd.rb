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
#   0.8.255                — numeric version, no leading "v" (e.g. 0.8.7)
#   https://updates.skrr.ai/daemon/releases/0.8.255/skrrd-darwin-arm64       — CloudFront feed URL for skrrd-darwin-arm64
#   88d0cd9ee0d1c5fb9803e27522e6fd6102866229be85ed3d1f13b3d5667ac8ac       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.255/skrrd-darwin-x64, 07fea9473e21e846e1684ef183265153db816a3600ad9260e7f87ba8f331abd9
#   https://updates.skrr.ai/daemon/releases/0.8.255/skrrd-linux-x64,  3a0895680b0d44748564f01e29e69d75df10e2a9d1b9c862c980b9174a8526d0
#   https://updates.skrr.ai/daemon/releases/0.8.255/skrrd-linux-arm64, d0f1b7a93db168c7a2127de775c86f136050cf07b70e2ff0fbbd6c900ff09044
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
  version "0.8.255"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.255/skrrd-darwin-arm64"
      sha256 "88d0cd9ee0d1c5fb9803e27522e6fd6102866229be85ed3d1f13b3d5667ac8ac"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.255/skrrd-darwin-x64"
      sha256 "07fea9473e21e846e1684ef183265153db816a3600ad9260e7f87ba8f331abd9"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.255/skrrd-linux-arm64"
      sha256 "d0f1b7a93db168c7a2127de775c86f136050cf07b70e2ff0fbbd6c900ff09044"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.255/skrrd-linux-x64"
      sha256 "3a0895680b0d44748564f01e29e69d75df10e2a9d1b9c862c980b9174a8526d0"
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
