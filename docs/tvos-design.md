# Television design guidance

Sabella's television API is designed for a remote, a ten-foot viewing distance,
and a shared room. It is not a responsive web layout enlarged to 16:9.
Sabella is the native expression of the same proprietary Gaulatti identity as
Bleecker and Thompson; the catalog demonstrates that identity rather than a
themeable or white-label product.

## Product principles

- Keep focus and selection distinct. Focus uses depth, contrast, and motion;
  selection changes application state only after activation. Grid and list
  highlights stay inside their allocated layout boxes so they never obscure a
  neighbor.
- Put content before chrome. Navigation stays shallow and the current screen
  preserves enough context to make the next remote movement predictable.
- Keep important content inside a five-percent 1080p safe region. Sabella's
  screen container reserves 96 horizontal and 54 vertical points so identity,
  navigation, and controls survive conservative display cropping.
- Help people decide. Context badges should explain relevance (for example,
  “Top 10 today” or “Because you watch travel”), not repeat genres already in
  metadata. Progress belongs directly on resumable artwork.
- Mix formats intentionally. Landscape cards scan quickly for episodic and live
  media; posters support cinematic browsing. Do not alternate ratios randomly
  within one shelf.
- Use editorial rails to reduce choice overload. A named collection, a short
  thesis, and a bounded set of titles should communicate a human point of view.
- Keep discovery shortcuts visible. Search, saved content, and profiles should
  not depend on a hidden edge gesture or a long remote traversal.
- Reserve a fixed header region above scrolling content. Pressing Up from the
  first channel-directory row explicitly returns focus to the selected header
  destination.
- Product names in brand lockups are bold and never smaller than primary
  navigation labels.
- Assume a shared household screen. Profile switching should be visible, while
  private account details and sensitive recommendations stay out of ambient UI.
- Treat autoplay as a product decision, not a component default. Sabella does
  not start preview audio or video. If a product adds previews, respect Reduce
  Motion, avoid surprise audio, and make stopping them immediate.
- Prefer the platform video player. `SabellaTVPlaybackOverlay` is custom chrome
  for branded or non-video demonstrations; production video should use the
  system player unless the product requires a custom transport.
- Design accessibility into the material. `SabellaTVScreen` strengthens its
  background when Reduce Transparency is enabled, and focus motion is disabled
  when Reduce Motion is enabled.

## Component roles

`SabellaTVHero` leads a browse or detail surface. `SabellaTVShelf` is a compact,
task-oriented row. `SabellaTVEditorialRail` adds a curatorial argument before a
row. `SabellaTVCard` supports landscape or poster artwork, an optional relevance
badge, and bounded watch progress. `SabellaTVContextBadge` is also available for
entitlement, ranking, and availability labels. Live broadcast state uses the
dedicated, high-contrast `SabellaTVLiveBadge`.

The catalog's Playback surface uses public Sky News, tagesschau24, RTL 102.5,
and Radio Italia TV HLS feeds. Its
overlay declares the stream live, supports Play/Pause, and intentionally omits
fabricated duration and seeking controls because the feed does not advertise a
DVR contract.

Linear television keeps playback behind a remote-navigable channel guide.
Authenticated television homes use `SabellaTVChannelGroupBrowser` beneath the
pinned `SabellaTVNavigationHeader` in `SabellaTVChannelHome` to present a
bounded set of featured groups with the same cinematic hero, typography, and
motion as the Sabella Browse surface. The header's Home and Channels
destinations are functional; `SabellaTVChannelGroupDirectory` presents the
complete multi-row group index. The header's user button opens a Sabella-owned
user and settings surface while the consuming product supplies identity and
functional actions. The directory's first row has an explicit Up route back to
the header, and restored scroll content is clipped below its reserved region.
Product apps bind the current browse page and focused group to durable view
state instead of rebuilding home chrome, navigation, group cards, or loading
and failure states. Selecting a group enters edge-to-edge playback with
`SabellaTVChannelGuide`; Menu returns to the group browser. Empty and failed
group loads must remain explicit rather than substituting demo channels.
Returning from playback restores the browse page, focused group, and containing
grid row; it must not reset the viewer to the first group. On a recreated group
list, transient tvOS focus on the first visible tile is ignored until the saved
group has been scrolled into view and refocused.
`SabellaTVLivePlayer` owns the complete live TV and radio surface: playback,
buffering and failure states, media-specific presentation, focus, remote
commands, foreground/background behavior, tuning, and the guide. Product apps
only supply authoritative channel data and observe selection; they must not
overlay their own controls or gesture capture on the component.
During group playback, a connected remote's Channel + / Channel - page commands
tune the next / previous channel in the supplied lineup, whether the guide is
open or closed. A channel change closes the guide just like Select. At the end
of a loaded page, Channel + requests the next page and tunes its first channel
once it arrives. Channel + at the final channel wraps to the first; Channel -
at the first loads any remaining pages, then wraps to the final channel. The
guide's Up / Down focus wraps at the same true ends without tuning. Select-to-tune
and Menu remain available. A pending wrap shows loading status, and a failed
page load leaves the current channel or guide focus in place with a visible error.
Guide focus wraps scroll the destination row into view before assigning focus,
including in long lineups where the opposite end begins off-screen.

Products that need truthful live-viewing duration observe
`onPlaybackActivityChanged`. The callback receives a `Sendable`
`SabellaTVPlaybackActivity` with the authoritative channel ID and one semantic
state: `starting`, `buffering`, `playing`, `paused`, `failed`, or `stopped`.
Only `playing` means the engine reports advancing media. A requested stream,
AVPlayer's waiting state, and KSPlayer preparation or buffering are explicitly
non-playing. Identical consecutive activities are coalesced.

Event ordering is stable across the AVPlayer and KSPlayer paths. A tune begins
with `starting`, then remains non-playing through `buffering` until the engine
advances. A stall produces `buffering`; an engine-reported resume produces
`playing`. Remote pause and scene suspension produce `paused` immediately, and
resume produces `starting` before the engine may report `playing` again.
Recoverable failures move through `buffering` and a new `starting` attempt;
exhausted recovery produces `failed`. Switching channels always emits
`stopped` for the old channel before `starting` for the new one. Explicit exit
and disappearance emit at most one final `stopped` activity for the active
channel.

The callback is additive and defaults to a no-op. Consumers own persistence,
identity, analytics, thresholds, and delivery, and should start or resume a
timer only for `playing`, end it for every other state, and treat events as
ordered semantic changes rather than a periodic heartbeat. Sabella performs no
consumer network request and receives no analytics identifiers through this
contract. The tvOS catalog records the latest callback transitions in an
inspectable overlay.
Sabella also owns live-stream decoder selection. HLS and standard Apple media
stay on AVPlayer; raw MPEG-TS, DASH, and RTMP are routed through the pinned
KSPlayer/FFmpeg decoder used by the proven Celesti playback path. Detection
accepts both URL extensions and normalized response content types, including
parameterized `video/mp2t` values. Opaque endpoints with neither hint are
identified from repeated 188-byte MPEG transport packet sync markers before a
decoder is chosen. Transient decoder failures are retried three times before
the failure surface is shown. Consuming products must not replace this policy
or provide a second live-channel player.
`SabellaTVChannelGuide` presents channel number and identity, the current and
next programs, schedule progress, and the selected channel. Selecting a channel
returns to unobstructed video; Menu toggles between full-screen playback and the
guide without stopping the stream. Applications provide the channel lineup,
schedule, entitlement, and stream URLs from their authoritative services.
A channel row shows the station logo (`SabellaTVChannel.logoURL`) once it loads
and keeps the text mark when there is none or it fails. Left on a guide row
steps through All, Radio and TV (`SabellaTVChannelGuideFilter`); Right still
moves focus to the Pause and Mute controls. A channel
whose medium is still unknown (`automatic`, not resolved by playback) is listed
only under All; TV and Radio list only channels known to be that medium. An empty filter keeps loading pages while more exist.
The chosen filter is kept on the TV, so the guide reopens on it; when it hides the tuned channel, focus starts on the first listed one.
The guide uses a narrow vertical tuning rail, expands the focused row, places
current-program context near the visual center, and keeps Up Next independent at
the trailing edge. It only displays remote instructions backed by implemented
actions: Up and Down browse the lineup, and Select tunes the focused channel.
The first channel in the supplied lineup sits at the bottom of the rail; higher
channel numbers appear above it, so Channel + during playback and Up in the
guide point toward the same end of the lineup. The guide requests the next page
only when focus reaches the highest loaded channel, not when that row first
appears during layout.
Moving focus changes the preview metadata but never retunes playback; the green
on-air indicator remains on the tuned row until Select commits the highlighted
channel. Reopening the guide restores focus to that tuned row. Imported channel
and program names are always line-limited and clipped to their assigned regions,
and a failed stream's full-screen error chrome is suppressed while the guide is
open so it cannot compete with selector content.
The live guide uses a neutral full-picture dimmer, a stronger leading scrim for
the channel rail, and a bottom scrim for metadata. Current and next program
details remain unboxed over the picture. The focused channel alone expands and
gains a thin high-contrast outline; unfocused channels recede into compact,
partially cropped tiles. Green is reserved for actual live status.
Color is semantic rather than decorative: sea blue identifies navigation and
focus, desert identifies future programming, muted blue-gray supports metadata,
and each channel tone is confined to its mark and a narrow identity accent. The
current program title remains the only dominant near-white text.
Playback itself is edge-to-edge and sits outside the browse/header container.
Menu reveals the guide over uninterrupted video; pressing Menu again exits to
Browse. Global navigation must never remain visible during full-screen viewing.
After a channel switch, live playback briefly shows the tuned channel number
and name in a compact lower-left notice. It clears after five seconds, resets
on another switch, and clears when the guide opens. Reduced-motion settings
remove its animation. Otherwise live viewing remains unobstructed: do not
persist a VOD transport card, duplicate channel metadata, or a fabricated
timeline over linear video. The remote Play/Pause command remains active, and
Menu restores the guide.
Channels use `.automatic` medium and background behavior by default so large
lineups do not require a manual TV/radio migration. Sabella begins on the video
surface and classifies only after the player item is ready: any video signal wins
immediately, while radio requires three consecutive checks with audio and no
video. Unknown or late track metadata keeps classification pending rather than
permanently leaving an audio-only feed on a black video surface. Classification
continues after radio is shown so a late video track can restore video. Tuning
away cancels the observer. The catalog's `Groove Salad · Auto` channel exercises
this automatic presentation alongside an explicitly declared radio channel.
Automatically resolved radio
may continue audio in the background; automatically resolved television stops
picture and sound, then resumes only if playback had been active. Products may
use `.television`, `.radio`, `.suspend`, or `.audio` only as explicit overrides;
never infer the medium from a channel name, group, logo, or URL.

Television and radio belong to one linear lineup. Declare the medium with
`SabellaTVChannel.medium`: television retains the full-bleed video plane, while
radio replaces an absent picture with a branded, low-motion now-playing surface.
The shared guide keeps tuning behavior consistent and marks each row with its
medium. Radio visualization communicates station identity, current programming,
live/paused state, and sound without fabricating video or a seekable timeline.
The catalog enables the tvOS `audio` background mode solely so channels that
explicitly declare `.audio` can continue playing after the app backgrounds.

Playback changes use a restrained ease-in-out transition: the catalog dissolves
into full-screen video, while the guide enters from the leading edge. Reduce
Motion removes this spatial transition.

The Bleecker mark uses the authoritative transparent `gaulatti.png` brand
master. Its square canvas includes the mark's optical spacing, so tvOS renders
it in a square lockup frame rather than recropping or reconstructing its paths.

## Catalog acceptance

Operational television products should compose registration, standby, radio,
failure, and monitoring surfaces from `SabellaTVAmbientBackground`,
`SabellaTVChromeHeader`, `SabellaTVSectionLabel`, `SabellaTVStatusPill`,
`SabellaTVSignalVisualizer`, `SabellaTVRadioNowPlaying`,
`SabellaTVPlaybackFailure`, and `.sabellaTVPanel()`. Product repositories own
their workflows and data, not parallel typography, palette, card, status, or
broadcast-presentation implementations.
Multi-feed products use `SabellaTVQuadLayout` and `SabellaTVBroadcastCell`;
audio or absent feeds use `SabellaTVTestPattern`. Emergency presentation uses
`SabellaTVEmergencyLayout`, `SabellaTVEmergencyHeader`, and
`SabellaTVCarouselDots`. Seekable and live transport state uses
`SabellaTVDVROverlay` with `SabellaTVDVRAction`. These views accept application
content and state without owning stream selection, networking, or player
lifecycle.

The tvOS catalog demonstrates browse, details, playback, and state surfaces.
Browse must show visible top navigation and search, landscape progress cards,
and a poster-based editorial collection. Every control must be reachable and
activatable with directional focus and Select; Play/Pause must toggle playback.
The header must keep the Bleecker mark, product name, navigation, and utility
actions in separate layout regions without collision at 1080p or 4K.
The tall Gaulatti mark must remain large enough for its detached forms to read
at viewing distance; do not place a divider beside its right-hand stroke.
`SabellaTVScreen` owns the full viewport and pins its content to the top-leading
safe region. Short pages must not vertically center the header, and overflowing
pages must scroll only their body rather than displacing global navigation.

## Research basis

- [Apple: Focus and selection](https://developer.apple.com/design/human-interface-guidelines/focus-and-selection/)
- [Apple: Playing video](https://developer.apple.com/design/human-interface-guidelines/playing-video)
- [Apple: Meet Liquid Glass](https://developer.apple.com/videos/play/wwdc2025/219/)
- [Netflix: 2025 TV experience](https://about.netflix.com/en/news/unveiling-our-innovative-new-tv-experience)
- [Google TV: conversational discovery](https://blog.google/products-and-platforms/platforms/google-tv/gemini-google-tv/)
- [Amazon Fire TV: feature rotator](https://advertising.amazon.com/en-ca/resources/ad-specs/fire-tv/feature-rotator)
- [UX Studio: TV interface practices](https://www.uxstudioteam.com/ux-blog/best-practices-for-designing-tv-interfaces)

These sources establish current platform and product patterns, not a mandate to
copy any one service. Sabella deliberately excludes recommendation algorithms,
advertising placement, autoplay policy, and generative search from its visual
component layer.
