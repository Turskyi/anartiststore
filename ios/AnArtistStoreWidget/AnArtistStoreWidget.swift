import WidgetKit
import SwiftUI

extension View {
    @ViewBuilder
    func widgetContainerBackground<Background: View>(_ backgroundView: Background) -> some View {
        if #available(iOS 17.0, *) {
            self.containerBackground(for: .widget) {
                backgroundView
            }
        } else {
            self.background(backgroundView)
        }
    }
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(
            date: Date(),
            cartCount: 2,
            favouritesCount: 5,
            storeName: "Anna's Store",
            featuredTitle: "Eerie Soft Doll",
            featuredPrice: "$85"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        let entry = getEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        let entry = getEntry()
        let timeline = Timeline(entries: [entry], policy: .atEnd)
        completion(timeline)
    }

    private func getEntry() -> SimpleEntry {
        let userDefaults = UserDefaults(suiteName: "group.store.anartist.anartiststore")
        let cartCount = userDefaults?.integer(forKey: "cart_count") ?? 0
        let favouritesCount = userDefaults?.integer(forKey: "favourites_count") ?? 0
        let storeName = userDefaults?.string(forKey: "store_name") ?? "Anna's Store"
        let featuredTitle = userDefaults?.string(forKey: "featured_title") ?? ""
        let featuredPrice = userDefaults?.string(forKey: "featured_price") ?? ""

        return SimpleEntry(
            date: Date(),
            cartCount: cartCount,
            favouritesCount: favouritesCount,
            storeName: storeName,
            featuredTitle: featuredTitle,
            featuredPrice: featuredPrice
        )
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let cartCount: Int
    let favouritesCount: Int
    let storeName: String
    let featuredTitle: String
    let featuredPrice: String
}

struct AnArtistStoreWidgetEntryView : View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            LargeWidgetView(entry: entry)
        }
    }
}

struct SmallWidgetView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "paintpalette.fill")
                    .foregroundColor(.purple)
                Text("Anna's Store")
                    .font(.caption)
                    .fontWeight(.bold)
                Spacer()
                if entry.cartCount > 0 {
                    Text("\(entry.cartCount)")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }
            }
            Spacer()
            Text("Handmade Art & Apparel")
                .font(.footnote)
                .fontWeight(.medium)
                .foregroundColor(.secondary)

            HStack {
                Link(destination: URL(string: "anartiststore://products")!) {
                    Text("Shop Now")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background(Color.purple)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
        }
        .padding()
        .widgetContainerBackground(Color(uiColor: .systemGroupedBackground))
    }
}

struct MediumWidgetView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(spacing: 10) {
            // Header
            HStack {
                Text("\(entry.storeName.uppercased()) | SHOP HANDMADE ART")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                Spacer()
            }

            // Search Bar Link
            Link(destination: URL(string: "anartiststore://search")!) {
                HStack {
                    Text("Search art, clothes, toys...")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Spacer()
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .cornerRadius(18)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                )
            }

            // 4 Shortcut Buttons
            HStack(spacing: 8) {
                WidgetActionButton(
                    icon: "square.grid.2x2",
                    label: "Catalog",
                    destination: "anartiststore://products"
                )
                WidgetActionButton(
                    icon: "cart",
                    label: "Cart",
                    badge: entry.cartCount > 0 ? "\(entry.cartCount)" : nil,
                    destination: "anartiststore://cart"
                )
                WidgetActionButton(
                    icon: "heart",
                    label: "Favorites",
                    badge: entry.favouritesCount > 0 ? "\(entry.favouritesCount)" : nil,
                    destination: "anartiststore://favourites"
                )
                WidgetActionButton(
                    icon: "envelope",
                    label: "Contact",
                    destination: "anartiststore://contact"
                )
            }
        }
        .padding(12)
        .widgetContainerBackground(Color(uiColor: .systemGroupedBackground))
    }
}

struct WidgetActionButton: View {
    let icon: String
    let label: String
    var badge: String? = nil
    let destination: String

    var body: some View {
        Link(destination: URL(string: destination)!) {
            VStack(spacing: 4) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(.primary)
                    if let badge = badge {
                        Text(badge)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                            .padding(3)
                            .background(Color.red)
                            .clipShape(Circle())
                            .offset(x: 8, y: -6)
                    }
                }
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.vertical, 8)
            .background(Color(uiColor: .secondarySystemGroupedBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
            )
        }
    }
}

struct LargeWidgetView: View {
    var entry: Provider.Entry

    var body: some View {
        VStack(spacing: 12) {
            MediumWidgetView(entry: entry)

            if !entry.featuredTitle.isEmpty {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("FEATURED ITEM")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.purple)
                        Text(entry.featuredTitle)
                            .font(.headline)
                            .lineLimit(1)
                        Text(entry.featuredPrice)
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Link(destination: URL(string: "anartiststore://products")!) {
                        Text("View")
                            .font(.caption)
                            .fontWeight(.bold)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.purple)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                }
                .padding(12)
                .background(Color(uiColor: .secondarySystemGroupedBackground))
                .cornerRadius(12)
            }
        }
        .padding(12)
        .widgetContainerBackground(Color(uiColor: .systemGroupedBackground))
    }
}

struct AnArtistStoreWidget: Widget {
    let kind: String = "AnArtistStoreWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            AnArtistStoreWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Anna's Store Quick Actions")
        .description("Search products, view cart, favorites, and contact Anna.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
