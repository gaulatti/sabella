#if os(tvOS)
import Sabella
import SwiftUI

private enum TelevisionPage: String, Hashable {
    case browse = "Browse"
    case groups = "Channels"
    case detail = "Details"
    case playback = "Live TV"
    case states = "States"
    case search
    case profiles

    static let navigation: [TelevisionPage] = [.browse, .groups, .detail, .playback, .states]
}

struct SabellaTelevisionCatalog: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = TelevisionPage.browse
    @State private var selectedContentID = "coast"
    @State private var query = ""
    @State private var activeProfile = "Javier"
    @State private var isWatchlisted = false
    @State private var focusedChannelGroupID: String? = "late"
    @State private var headerFocusRequested = false

    private let content = [
        SabellaTVContent(id: "coast", title: "The Southern Coast", subtitle: "Travel · 48 min", systemImage: "water.waves"),
        SabellaTVContent(id: "city", title: "After Midnight", subtitle: "Drama · 6 episodes", systemImage: "building.2.crop.circle"),
        SabellaTVContent(id: "signal", title: "Signal Lost", subtitle: "Thriller · 1h 42m", systemImage: "antenna.radiowaves.left.and.right"),
        SabellaTVContent(id: "kitchen", title: "Sunday Table", subtitle: "Food · New episode", systemImage: "fork.knife"),
        SabellaTVContent(id: "archive", title: "The Archive", subtitle: "Documentary · 52 min", systemImage: "archivebox"),
    ]

    init() {
        let requestedPage = ProcessInfo.processInfo.environment["SABELLA_CATALOG_PAGE"]
        let initialPage: TelevisionPage = if requestedPage == "channels" {
            .groups
        } else if requestedPage == "live-tv" {
            .playback
        } else if requestedPage == "states" {
            .states
        } else {
            .browse
        }
        _page = State(initialValue: initialPage)
    }

    var body: some View {
        Group {
            if page == .playback {
                CatalogPlayback { page = .browse }
                    .transition(.opacity)
            } else {
                SabellaTVScreen {
                    VStack(alignment: .leading, spacing: 30) {
                        SabellaTVNavigationHeader(
                            productName: "Sabella",
                            selection: $page,
                            items: TelevisionPage.navigation.map { SabellaTVNavigationItem($0, title: $0.rawValue) },
                            focusRequested: $headerFocusRequested
                        ) {
                            HStack(spacing: 18) {
                                Button { page = .search } label: { Label("Search", systemImage: "magnifyingglass") }
                                    .buttonStyle(SabellaTVPrimaryButtonStyle())
                                SabellaTVUserButton(selected: page == .profiles) { page = .profiles }
                            }
                        }

                        Group {
                            switch page {
                            case .browse: browse
                            case .groups: groups
                            case .detail: detail
                            case .states: states
                            case .search: search
                            case .profiles: profiles
                            case .playback: EmptyView()
                            }
                        }
                        .id(page)
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 0.985)))
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.45), value: page)
        .preferredColorScheme(.dark)
    }

    private var browse: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 42) {
                SabellaTVHero(
                    eyebrow: "Featured tonight",
                    title: "Stories made for the big screen",
                    synopsis: "A television-first Sabella surface with remote focus, cinematic hierarchy, shelves, and playback—not a desktop catalog stretched to 16:9.",
                    metadata: ["4K", "Dolby Atmos", "New"]
                ) {
                    LinearGradient(colors: [BleeckerPalette.dark.sea, BleeckerPalette.dark.terracotta], startPoint: .topLeading, endPoint: .bottomTrailing)
                        .overlay { Image(systemName: "play.tv.fill").font(.system(size: 190)).foregroundStyle(.white.opacity(0.14)) }
                } actions: {
                    Button { page = .playback } label: { Label("Play", systemImage: "play.fill") }
                        .buttonStyle(SabellaTVPrimaryButtonStyle())
                    Button { page = .detail } label: { Label("Details", systemImage: "info.circle") }
                        .buttonStyle(SabellaTVPrimaryButtonStyle())
                }
                SabellaTVShelf("Continue watching", items: content) { item in
                    SabellaTVCard(
                        title: item.title,
                        subtitle: item.subtitle,
                        context: item.id == "coast" ? "Episode 3" : nil,
                        progress: progress(for: item.id)
                    ) { select(item) } artwork: { artwork(item) }
                }
                SabellaTVEditorialRail(
                    eyebrow: "Tonight's edit",
                    title: "Slow stories, vivid places",
                    summary: "A human-curated collection for winding down—fewer choices, with a clear point of view.",
                    items: Array(content.reversed())
                ) { item in
                    SabellaTVCard(
                        title: item.title,
                        subtitle: item.subtitle,
                        width: 230,
                        artworkRatio: .poster,
                        context: recommendation(for: item.id)
                    ) { select(item) } artwork: { artwork(item) }
                }
            }
            .padding(.bottom, 80)
        }
        .scrollIndicators(.hidden)
    }

    private var detail: some View {
        let item = selectedContent
        return SabellaTVHero(
            eyebrow: "Sabella Original",
            title: item.title,
            synopsis: "A complete television detail flow for \(item.title), with playable media and persistent watchlist state.",
            metadata: ["2026", "48 min", "Documentary", "4K"]
        ) {
            LinearGradient(colors: [BleeckerPalette.dark.deepSea, BleeckerPalette.dark.sea, BleeckerPalette.dark.desert], startPoint: .bottomLeading, endPoint: .topTrailing)
                .overlay { Image(systemName: item.systemImage).font(.system(size: 230)).foregroundStyle(.white.opacity(0.16)) }
        } actions: {
            Button { page = .playback } label: { Label("Play", systemImage: "play.fill") }
                .buttonStyle(SabellaTVPrimaryButtonStyle())
            Button { isWatchlisted.toggle() } label: {
                Label(isWatchlisted ? "In Watchlist" : "Add to Watchlist", systemImage: isWatchlisted ? "checkmark" : "plus")
            }
                .buttonStyle(SabellaTVPrimaryButtonStyle())
        }
    }

    private var states: some View {
        VStack(alignment: .leading, spacing: 42) {
            VStack(alignment: .leading, spacing: 20) {
                Text("Kolibri 0.1.0 · button.primary")
                    .font(BleeckerTypography.primary(28, weight: .semibold))
                HStack(spacing: 24) {
                    Button("Continue") { }
                        .buttonStyle(SabellaTVPrimaryButtonStyle())
                    Button("Disabled") { }
                        .buttonStyle(SabellaTVPrimaryButtonStyle())
                        .disabled(true)
                }
            }
            HStack(spacing: 36) {
                stateCard(icon: "wifi.slash", title: "Connection lost", message: "Check the network and try again.", action: "Retry")
                stateCard(icon: "checkmark.circle", title: "You’re all caught up", message: "New episodes will appear here.", action: "Browse")
                stateCard(icon: "lock.fill", title: "Subscription required", message: "Choose a plan to keep watching.", action: "View plans")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .focusSection()
    }

    private var groups: some View {
        SabellaTVChannelGroupDirectory(
            groups: catalogChannelGroups,
            focusedGroupID: $focusedChannelGroupID,
            headerFocusRequested: $headerFocusRequested
        ) { _ in page = .playback }
    }

    private var catalogChannelGroups: [SabellaTVChannelGroupSummary] {
        [
            SabellaTVChannelGroupSummary(id: "news", name: "World news", channelCount: 12),
            SabellaTVChannelGroupSummary(id: "italy", name: "Italy", channelCount: 24),
            SabellaTVChannelGroupSummary(id: "radio", name: "Live radio", channelCount: 8, systemImage: "radio.fill"),
            SabellaTVChannelGroupSummary(id: "documentary", name: "Documentary", channelCount: 17),
            SabellaTVChannelGroupSummary(id: "local", name: "Local stations", channelCount: 31),
            SabellaTVChannelGroupSummary(id: "music", name: "Music television", channelCount: 19),
            SabellaTVChannelGroupSummary(id: "culture", name: "Arts and culture", channelCount: 14),
            SabellaTVChannelGroupSummary(id: "empty", name: "Weekend", channelCount: 0),
            SabellaTVChannelGroupSummary(id: "sports", name: "Sports", channelCount: 22),
            SabellaTVChannelGroupSummary(id: "films", name: "Films", channelCount: 11),
            SabellaTVChannelGroupSummary(id: "family", name: "Family", channelCount: 10),
            SabellaTVChannelGroupSummary(id: "travel", name: "Travel", channelCount: 13),
            SabellaTVChannelGroupSummary(id: "late", name: "Late night", channelCount: 9),
        ]
    }

    private var search: some View {
        VStack(alignment: .leading, spacing: 30) {
            Text("Search")
                .font(BleeckerTypography.primary(48, weight: .bold))
            TextField("Title, genre, or mood", text: $query)
                .font(BleeckerTypography.secondary(28))
                .padding(.horizontal, 26)
                .frame(height: 76)
                .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
            if searchResults.isEmpty {
                Text("No titles match “\(query)”.")
                    .font(BleeckerTypography.secondary(24))
                    .foregroundStyle(.white.opacity(0.7))
            } else {
                SabellaTVShelf(query.isEmpty ? "All titles" : "Results", items: searchResults) { item in
                    SabellaTVCard(title: item.title, subtitle: item.subtitle) { select(item) } artwork: { artwork(item) }
                }
            }
        }
    }

    private var profiles: some View {
        SabellaTVUserSettings(
            name: activeProfile,
            detail: "Current catalog profile",
            actions: [
                SabellaTVUserAction(id: "javier", title: "Use Javier", subtitle: "Personal viewing context", systemImage: "person.fill"),
                SabellaTVUserAction(id: "guest", title: "Use Guest", subtitle: "Temporary household context", systemImage: "person"),
                SabellaTVUserAction(id: "family", title: "Use Family", subtitle: "Shared viewing context", systemImage: "person.3.fill"),
            ],
            headerFocusRequested: $headerFocusRequested
        ) { action in
            activeProfile = action.title.replacingOccurrences(of: "Use ", with: "")
            page = .browse
        }
    }

    private func card(_ item: SabellaTVContent) -> some View {
        SabellaTVCard(title: item.title, subtitle: item.subtitle, context: recommendation(for: item.id)) { select(item) } artwork: { artwork(item) }
    }

    private var selectedContent: SabellaTVContent {
        content.first { $0.id == selectedContentID } ?? content[0]
    }

    private var searchResults: [SabellaTVContent] {
        guard !query.isEmpty else { return content }
        return content.filter { item in
            item.title.localizedCaseInsensitiveContains(query) || item.subtitle.localizedCaseInsensitiveContains(query)
        }
    }

    private func select(_ item: SabellaTVContent) {
        selectedContentID = item.id
        page = .detail
    }

    private func artwork(_ item: SabellaTVContent) -> some View {
        LinearGradient(colors: [color(for: item.id), BleeckerPalette.dark.deepSea], startPoint: .topLeading, endPoint: .bottomTrailing)
            .overlay { Image(systemName: item.systemImage).font(.system(size: 74)).foregroundStyle(.white.opacity(0.7)) }
    }

    private func progress(for id: String) -> Double {
        switch id {
        case "coast": 0.51
        case "city": 0.18
        case "signal": 0.72
        default: 0.08
        }
    }

    private func recommendation(for id: String) -> String {
        switch id {
        case "coast": "For \(activeProfile)"
        case "city": "Top 10 today"
        case "signal": "Critics' pick"
        case "kitchen": "New this week"
        default: "Award winner"
        }
    }

    private func stateCard(icon: String, title: String, message: String, action: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: icon).font(.system(size: 64)).foregroundStyle(BleeckerPalette.dark.sea)
            Text(title).font(BleeckerTypography.primary(30, weight: .bold))
            Text(message).font(BleeckerTypography.secondary(20)).foregroundStyle(.white.opacity(0.68)).multilineTextAlignment(.center)
            Button(action) { page = .browse }.buttonStyle(SabellaTVPrimaryButtonStyle())
        }
        .padding(36)
        .frame(maxWidth: .infinity, minHeight: 360)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 26))
    }

    private func color(for id: String) -> Color {
        switch id {
        case "coast": BleeckerPalette.dark.sea
        case "city": BleeckerPalette.dark.accentOxblood
        case "signal": BleeckerPalette.dark.terracotta
        case "kitchen": BleeckerPalette.dark.desert
        default: BleeckerPalette.dark.accentGold
        }
    }
}

private struct CatalogPlayback: View {
    @State private var guideVisible = true
    @State private var selectedChannelID = "sky-news"
    @State private var playbackActivities: [SabellaTVPlaybackActivity] = []
    private let close: () -> Void
    private let channels = [
        SabellaTVChannel(
            id: "sky-news",
            streamURL: URL(string: "https://linear901-oo-hls0-prd-gtm.delivery.skycdp.com/v1/master/6404a5d732e04991ed59ac7790b61cc065c9aabd/prod-gb-lin-skynews-hls-25-web/master.m3u8?ads.cdn=https://linear901-oo-hls0-prd-gtm.delivery.skycdp.com&ads.csid=sitesection:SkyNews:Web&manifest.mthost=7a38d30e7dd84cd0872ab4f691c38f58&manifest.region=mediatailor.eu-west-1.amazonaws.com")!,
            number: "001",
            name: "Sky News",
            mark: "sky",
            tone: .red,
            now: "Sky News Live",
            next: "Headlines and Weather",
            progress: 0.42,
            currentTime: "Live coverage",
            nextTime: "Following this bulletin"
        ),
        SabellaTVChannel(
            id: "tagesschau24",
            streamURL: URL(string: "https://tagesschau.akamaized.net/hls/live/2020115/tagesschau/tagesschau_1/master.m3u8")!,
            number: "002",
            name: "tagesschau24",
            mark: "t24",
            tone: .sea,
            now: "Live news",
            next: "Schedule from provider",
            progress: 0.58,
            currentTime: "Live coverage"
        ),
        SabellaTVChannel(
            id: "radio-paradise",
            streamURL: URL(string: "https://stream.radioparadise.com/aac-320")!,
            number: "003",
            name: "Radio Paradise",
            mark: "rp",
            tone: .terracotta,
            now: "Main Mix",
            next: "Listener-supported eclectic radio",
            progress: 1,
            currentTime: "Live · 320 kbps AAC",
            backgroundPlayback: .audio,
            medium: .radio
        ),
        SabellaTVChannel(
            id: "groove-salad",
            streamURL: URL(string: "https://somafm.com/m3u/groovesalad130.m3u")!,
            number: "004",
            name: "Groove Salad · Auto",
            mark: "gs",
            tone: .sea,
            now: "Ambient + downtempo",
            next: "A nicely chilled plate of ambient beats",
            progress: 1,
            currentTime: "Live · SomaFM",
            backgroundPlayback: .automatic,
            medium: .automatic
        ),
        SabellaTVChannel(
            id: "rtl-1025",
            streamURL: URL(string: "https://streamcdnc1-dd782ed59e2a4e86aabf6fc508674b59.msvdn.net/live/S97044836/tbbP8T1ZRPBL/playlist_video.m3u8")!,
            number: "005",
            name: "RTL 102.5",
            mark: "rtl",
            tone: .terracotta,
            now: "Radiovisione live",
            next: "Schedule from provider",
            progress: 0.31,
            currentTime: "Live coverage",
            medium: .radio,
            logoURL: URL(string: "https://upload.wikimedia.org/wikipedia/commons/thumb/0/0e/RTL_102.5_logo.svg/1200px-RTL_102.5_logo.svg.png")
        ),
        SabellaTVChannel(
            id: "radio-italia",
            streamURL: URL(string: "https://radioitaliatv.akamaized.net/hls/live/2093117/RadioitaliaTV/master.m3u8")!,
            number: "006",
            name: "Radio Italia TV",
            mark: "rit",
            tone: .gold,
            now: "Solo musica italiana",
            next: "Schedule from provider",
            progress: 0.74,
            currentTime: "Live coverage",
            medium: .television,
            logoURL: URL(string: "https://upload.wikimedia.org/wikipedia/commons/thumb/8/81/3sat_2019.svg/960px-3sat_2019.svg.png")
        ),
    ] + (7...24).map { number in
        SabellaTVChannel(
            id: "guide-focus-\(number)",
            streamURL: URL(string: "https://tagesschau.akamaized.net/hls/live/2020115/tagesschau/tagesschau_1/master.m3u8")!,
            number: String(format: "%03d", number),
            name: "Guide sample \(number)",
            now: "Guide focus fixture",
            progress: 1
        )
    }

    init(close: @escaping () -> Void) {
        self.close = close
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            SabellaTVLivePlayer(
                channels: channels,
                selection: $selectedChannelID,
                guideVisible: $guideVisible,
                guideTitle: "Catalog channels",
                onPlaybackActivityChanged: record,
                onExit: close
            )

            VStack(alignment: .leading, spacing: 10) {
                Text("TUNED CHANNEL: \(selectedChannelID)")
                    .font(BleeckerTypography.secondary(15, weight: .bold))
                    .foregroundStyle(.white)
                Text("CHANNEL +/-: TUNE + WRAP · CHANNEL NOTICE: 5S")
                    .font(BleeckerTypography.secondary(15, weight: .medium))
                    .foregroundStyle(BleeckerPalette.dark.sea)
                if !playbackActivities.isEmpty {
                    Text("PLAYBACK ACTIVITY CALLBACK")
                        .font(BleeckerTypography.secondary(15, weight: .bold))
                        .foregroundStyle(BleeckerPalette.dark.sea)

                    ForEach(Array(playbackActivities.suffix(4).enumerated()), id: \.offset) { _, activity in
                        HStack(spacing: 8) {
                            Text(activity.channelID)
                                .foregroundStyle(.white.opacity(0.72))
                            Text(activity.state.rawValue.uppercased())
                                .foregroundStyle(.white)
                        }
                        .font(BleeckerTypography.secondary(18, weight: .semibold))
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(BleeckerPalette.dark.deepSea.opacity(0.94), in: RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(BleeckerPalette.dark.sea.opacity(0.7), lineWidth: 1)
            }
            .padding(.top, 54)
            .padding(.trailing, 56)
            .allowsHitTesting(false)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("sabella-channel-remote-state")
        }
    }

    private func record(_ activity: SabellaTVPlaybackActivity) {
        playbackActivities.append(activity)
        if playbackActivities.count > 8 {
            playbackActivities.removeFirst(playbackActivities.count - 8)
        }
    }
}

#endif
