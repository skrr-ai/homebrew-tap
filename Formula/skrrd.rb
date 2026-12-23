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
#   0.8.281                — numeric version, no leading "v" (e.g. 0.8.7)
#   https://updates.skrr.ai/daemon/releases/0.8.281/skrrd-darwin-arm64       — CloudFront feed URL for skrrd-darwin-arm64
#   6e33d49c7a4057867943e1eaae350b744d9803b1232bfe1a8afac112389bb161       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.281/skrrd-darwin-x64, 5a879195514ddb9e5381087a87cf338f359599b4078f5c64a1e266a14f1ad6b2
#   https://updates.skrr.ai/daemon/releases/0.8.281/skrrd-linux-x64,  eb6735fbdc30689c85c9e6ee19304eb887b1fce182545a5319b534b0572079bb
#   https://updates.skrr.ai/daemon/releases/0.8.281/skrrd-linux-arm64, 5580d474de7431bf27a5fe840d5130d95c60ca3472423a4df509f2c10ce83d96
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
  version "0.8.281"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.281/skrrd-darwin-arm64"
      sha256 "6e33d49c7a4057867943e1eaae350b744d9803b1232bfe1a8afac112389bb161"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.281/skrrd-darwin-x64"
      sha256 "5a879195514ddb9e5381087a87cf338f359599b4078f5c64a1e266a14f1ad6b2"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.281/skrrd-linux-arm64"
      sha256 "5580d474de7431bf27a5fe840d5130d95c60ca3472423a4df509f2c10ce83d96"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.281/skrrd-linux-x64"
      sha256 "eb6735fbdc30689c85c9e6ee19304eb887b1fce182545a5319b534b0572079bb"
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
