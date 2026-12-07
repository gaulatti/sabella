# Sabella

Sabella is the SwiftUI sibling of [Bleecker](../bleecker): a native Apple-platform component library built from the same design tokens and contracts. It targets macOS, iOS, and tvOS and intentionally uses native interaction and accessibility behavior instead of emulating browser controls.

```swift
import Sabella

BleeckerField("Playlist URL") {
    BleeckerTextField(placeholder: "https://…", text: $url, systemImage: "link")
}

Button("Sync") { sync() }
    .buttonStyle(BleeckerButtonStyle(.primary))
```

## Sync policy

`bleecker/src/tokens/source.ts` is the canonical cross-platform token source. Every Bleecker contract has a matching Swift enum in `Contracts.swift`; parity tests lock names and counts. Component parity is tracked in [PARITY.md](PARITY.md).

Components keep the `Bleecker` prefix so product code reads identically across design-system implementations while the module name (`Sabella`) identifies the platform library.

`BleeckerAttentionSurface` carries the web feed's category hue and 0–10
urgency treatment into native dense lists. The Sabella catalog shows calm,
moderate, and urgent fixtures in both appearances. Use its `labelAccent` for
small category text on a Bleecker card; it preserves a passing accent and
otherwise adjusts it toward black or white to keep at least 4.5:1 contrast
across all hues and urgency levels. `accent` preserves the producer color for
dots, borders, and fills. The catalog shows three category-label hues and both
`compact` (16-point padding) and default `comfortable` (20-point padding)
surfaces in each appearance. The one-point border occupies additional layout.

Attention color math is pinned to Bleecker `cb891040bb40fa5668a7ccb851681396620b4d11`:
CSS HSL category/danger inputs, premultiplied OKLab mixes, three gradient stops,
24–96% coverage, and circular 11-point corners. The gradient originates in
the padding box and repeats beneath the translucent one-point border, matching
the producer CSS defaults ([background positioning and repetition](https://www.w3.org/TR/css-backgrounds-3/#background-origin)). Regenerate the browser reference
with `python3 scripts/capture-attention-reference.py --bleecker-repository PATH
--chrome-binary PATH --output Tests/SabellaTests/Snapshots/attention-color-cb89104.json`.
The fixture records the producer and generator hashes and browser version.
Tests compare all 30 accent cases exactly at eight-bit precision, mixed paint
components within 1e-5, and stop positions exactly. Only authored legacy
`rgba()` alpha operands follow the pinned Chrome parser's eight-bit
normalization (`.94` to `240/255`, `.06` to `15/255`); intermediate OKLab
mixtures retain precision. Two browser PNG references additionally check native
interior gradient samples and every straight border pixel in landscape and
portrait within two eight-bit code values for raster conversion/dithering.
Rounded-corner antialiasing, exterior shadow blur, and device interaction still
require visual acceptance.

The bounded [Kolibri primary-button contract
decision](docs/kolibri-primary-button-contract.md) pins the private neutral
0.1.0 bundle, validates its checksums and schema, and records deterministic
macOS, iOS/iPadOS, and tvOS mappings without making Kolibri a runtime dependency.

Bleecker, Sabella, and Thompson are proprietary parts of the Gaulatti identity
system for Gaulatti products and websites. They are not white-label or fungible
themes. Brand components therefore ship the authoritative Gaulatti artwork and
do not expose a consumer-supplied logo override.

## Private package consumption

Sabella is distributed as a private Swift package. The current release is
`0.2.2`; authorized consumers should accept compatible `0.2.x` fixes while
excluding the next potentially breaking pre-1.0 minor:

```swift
.package(
    url: "https://github.com/gaulatti/sabella.git",
    .upToNextMinor(from: "0.2.2")
)
```

Application targets link only `.product(name: "Sabella", package: "Sabella")`.
The equivalent version range is `>= 0.2.2, < 0.3.0`. Compatible fixes use
`0.2.x`; breaking public API changes before 1.0 use a new `0.x.0` minor. Release
tags are immutable, so a faulty release is corrected with a new version instead
of moving an existing tag.

The repository remains private. Developers and CI use their existing authorized
GitHub credentials to resolve it; never embed a token, deploy key, or other
credential in source, Xcode projects, workflow logs, or documentation.

Sabella uses Swift tools 6.0 and supports macOS 14+, iOS/iPadOS 17+, and tvOS
17+. `SabellaCatalog` and `SabellaShellExamples` are development and release-gate
executables, not dependencies of the application library.

Sabella bundles static Thin-through-Black faces for the Encode Sans and Libre
Franklin typefaces used by its typography tokens and registers them from the
package resource bundle on first use. Consumers do not need to install fonts or
add `UIAppFonts` entries. The font files are distributed under the SIL Open Font
License included beside the assets in `Sources/Sabella/Resources/Fonts`.

Hosts can set `\.bleeckerTextScale` on a view hierarchy and use
`bleeckerFont(_:size:weight:)` for text that follows the selected scale.
Sabella buttons, text inputs (including secure fields), selectors, radio
groups, steppers, and compact or standard checkboxes use the same value.
Control heights expand with larger text while keeping their normal minimum
size at compact scale. The default scale is 1.0. The catalog's Text size
fixture shows representative inputs and choices side by side.
Text fields keep their default size at standard scale (12 points for `.sm`,
14 points otherwise). An explicitly supplied custom font remains independent of the
host scale; the control still preserves its normal minimum height.

## Component catalog

`SabellaCatalog` is the canonical visual release gate for every supported Apple
platform. It is an executable target that imports `Sabella`; neither the catalog
nor its coverage manifest is included in the library product shipped to
applications.

Run the platform-native catalog from the package root:

```shell
scripts/run-catalog.sh macos
scripts/run-catalog.sh ios
scripts/run-catalog.sh ipad
scripts/run-catalog.sh tvos
```

The simulator commands build, wrap, install, and launch the Swift package
executable on their named runtime. Override the default destination when needed,
for example `SIMULATOR_NAME="iPad mini (A17 Pro)" scripts/run-catalog.sh ipad`.

On a physical iPhone, iPad or Apple TV, build, sign with the local Apple
Development identity and install (no launch unless `LAUNCH=1`, so a device that
is playing something is not interrupted):

```shell
DEVICE="Pieza (2)" scripts/install-catalog-device.sh tvos
DEVICE=termini scripts/install-catalog-device.sh ios
```

`DEVICE` is a name or UDID from `xcrun devicectl list devices`. The script uses
an installed team provisioning profile that lists the device; set `PROFILE` or
`DEVELOPMENT_TEAM` to override.

- macOS uses a resizable split view with search, keyboard navigation, pointer
  behavior, appearance controls, and Dynamic Type controls.
- iPhone uses compact touch navigation and safe-area-aware galleries.
- iPad uses the adaptive split view in portrait, landscape, and resized windows,
  with native pointer and keyboard input.
- tvOS presents a television-first showcase instead of the cross-platform
  component inventory. It exercises cinematic hero and detail layouts,
  remote-focusable content cards and shelves, playback transport, and full-screen
  TV state surfaces through the reusable `SabellaTV*` APIs.

The television surface includes `SabellaTVScreen`, `SabellaTVNavigationBar`,
`SabellaTVHero`, `SabellaTVCard`, `SabellaTVContextBadge`,
`SabellaTVShelf`, `SabellaTVEditorialRail`, `SabellaTVChannelGuide`,
`SabellaTVPrimaryButtonStyle`, `SabellaTVPlaybackOverlay`, and
`SabellaTVLivePlayer`. Live-player consumers may observe the additive
`onPlaybackActivityChanged` callback for coalesced, `Sendable` channel activity;
only the `.playing` state represents advancing media. These APIs exist only when
compiling for tvOS so application code cannot accidentally treat the television
interaction model as a desktop or touch layout.

See [`docs/tvos-design.md`](docs/tvos-design.md) for the product patterns behind
the API and guidance on focus, artwork, discovery, playback, and accessibility.

Run `swift test` before release. The catalog coverage test discovers every
public Sabella `View`, `ButtonStyle`, and `ToggleStyle` from library source and
compares it with `SabellaCatalogCoverage.registeredComponents`. The suite also
contains a deliberately omitted fake component to prove that the gate fails on
missing registration.

The catalog's primary-button fixture is also the visual acceptance surface for
the pinned Kolibri proof. Its platform snapshots and negative Dynamic Type gap
are test-owned; native focus, remote input, and accessibility remain owned by
Sabella rather than generated from the neutral manifest.

## Release gate

Every pull request and update to `main` runs the macOS package release gate. It
validates the manifest, builds the `Sabella` product, runs all tests, builds the
catalog and shell executables, and compiles a clean temporary consumer that
imports representative controls and an application shell through only the
`Sabella` library product.

Run the same gate locally:

```shell
scripts/validate-release.sh
```

After a reviewed release commit lands on remote `main`, create its immutable
semantic-version tag. The tag workflow verifies that the commit belongs to
remote `main`, resolves the private package as an external consumer using the
tagged compatible range on macOS and tvOS, and only then publishes the private
GitHub Release from `docs/releases/<version>.md`. Each release includes a
deterministic source archive and `SHA256SUMS`; verify it with
`shasum -a 256 -c SHA256SUMS`. Release `0.2.2` uses
[`docs/releases/0.2.2.md`](docs/releases/0.2.2.md).

## Adaptive application shells

Sabella translates Thompson's value-backed application-tab and administration
shell contracts into native SwiftUI behavior. Applications continue to own
routing and product state; the shell owns safe areas, header/footer composition,
navigation placement, focus, and adaptation to the available width.

```swift
@State private var destination = Destination.home

BleeckerMobileAppShell(
    selection: $destination,
    tabs: [
        BleeckerAppTab(.home, label: "Home", systemImage: "house"),
        BleeckerAppTab(.devices, label: "Devices", systemImage: "tv", badge: 2),
    ]
) {
    AppHeader()
} content: {
    screens[destination]
}
```

`BleeckerMobileAppShell` uses a safe-area bottom bar on iPhone and iPad, a
segmented toolbar on macOS, and large remote-focusable targets on tvOS.
`BleeckerAdminShell` uses a dismissible drawer at compact touch widths,
persistent navigation at wide iPad widths, a native resizable split view on
macOS, and an overscan-aware focus-driven split view on tvOS. Its
`navigationPresented` binding lets application routing close compact navigation
after a destination changes without embedding routing into Sabella.

`BleeckerShellLayout` exposes the width/platform policy for tests and previews.
Platform differences are explicit through `BleeckerShellPlatform`,
`BleeckerShellPresentation`, and the example application.

Run the examples from the package root:

```shell
scripts/run-shell-example.sh macos
scripts/run-shell-example.sh ios
SHELL_EXAMPLE_MODE=admin scripts/run-shell-example.sh ipad
scripts/run-shell-example.sh tvos
```

Set `SIMULATOR_NAME` or `SIMULATOR_ID` to choose another runtime. The simulator
commands build, wrap, install, and launch the Swift package executable. On
macOS, the sidebar uses native window resizing and a Control-Command-S keyboard
shortcut. On tvOS, tab and sidebar destinations participate in the focus engine
with visible focused and selected states. All touch shells respect safe areas,
Dynamic Type, screen-reader selection traits, and reduced-motion preferences.

## Pull request verification

Local agent review uses the shared `clouseau` skill with the developer's
authenticated coding harness and the `.clouseau-local.json` recipe; it needs no
CI provider keys. `AGENTS.md` owns the rule: run it against the final committed
change before opening a PR, repair findings, and publish the passing signed
receipt in the initial ready PR body. Never push directly to `main`.

Every PR runs:

- the package and Kolibri contract validation, `swift build --target Sabella` and `swift test`,
- `swift build` of the `SabellaCatalog` and `SabellaShellExamples` products and the local release-consumer validation,
- the workflow-contract tests in `.github/tests`.

The shared coverage gate does not support Swift: SwiftPM's LLVM export has no
branch regions and the gate requires measured branches. The local recipe records
line coverage (`scripts/clouseau-coverage.sh`) for review. The shared policy
requires a verification step named `Enforce 100% line and branch coverage`, which
here only emits a warning and enforces nothing, and the policy selects `manual`
merge mode: reviews run on every PR and the owner merges.

A PR carrying an authenticated local review stamp is verified by the pinned
Clouseau engine without AI credentials; unstamped PRs use the CI reviewer.
Reviews run on every PR and the policy selects manual merge mode, so the owner merges. Unresolved
product-direction questions go to the owner, and changes to review controls need
the owner's `/approve-intent <head SHA>` comment. See [the purpose
contract](.github/clouseau.md). The CI engine is resolved from protected
Clouseau `main` at the start of each run (see
[automatic Clouseau CI upgrades](https://github.com/gaulatti/clouseau/blob/main/docs/automatic-ci-upgrades.md)).

The existing `Package release gate` workflow is unchanged and remains the
tag-triggered release path.

CI needs these repository secrets: `DEEPSEEK_API_KEY` and `TYPESAFE_API_KEY` for
the CI reviewer, and `DEPLOYMENT_TOKEN` (a token with contents write access
from an identity other than `github-actions[bot]`) for automatic repairs.
