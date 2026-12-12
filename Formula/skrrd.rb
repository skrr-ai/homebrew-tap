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
#   0.8.233                — numeric version, no leading "v" (e.g. 0.8.7)
#   https://updates.skrr.ai/daemon/releases/0.8.233/skrrd-darwin-arm64       — CloudFront feed URL for skrrd-darwin-arm64
#   129e394bf92be645a57239ea47c9dd0389823d54f57e0e817b12aad121a249aa       — sha256 of that asset
#   https://updates.skrr.ai/daemon/releases/0.8.233/skrrd-darwin-x64, c7f54231f7e8a06299dd1f53f2138a03cded400e1fbb60b330ba2c06d1f2ea55
#   https://updates.skrr.ai/daemon/releases/0.8.233/skrrd-linux-x64,  d789ffadc2a5c6e2a73d37a53f61f0d000106da557eb4277a1367d8c0db77978
#   https://updates.skrr.ai/daemon/releases/0.8.233/skrrd-linux-arm64, aada409e6af8f37db4d219fcc3e245593647c8d2da313c38508fa05caab08a41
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
  version "0.8.233"

  on_macos do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.233/skrrd-darwin-arm64"
      sha256 "129e394bf92be645a57239ea47c9dd0389823d54f57e0e817b12aad121a249aa"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.233/skrrd-darwin-x64"
      sha256 "c7f54231f7e8a06299dd1f53f2138a03cded400e1fbb60b330ba2c06d1f2ea55"
    end
  end

  on_linux do
    on_arm do
      url "https://updates.skrr.ai/daemon/releases/0.8.233/skrrd-linux-arm64"
      sha256 "aada409e6af8f37db4d219fcc3e245593647c8d2da313c38508fa05caab08a41"
    end
    on_intel do
      url "https://updates.skrr.ai/daemon/releases/0.8.233/skrrd-linux-x64"
      sha256 "d789ffadc2a5c6e2a73d37a53f61f0d000106da557eb4277a1367d8c0db77978"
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
