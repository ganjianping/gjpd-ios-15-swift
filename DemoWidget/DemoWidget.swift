//
//  DemoWidget.swift
//  DemoWidget
//
//  Created by Gan Jianping on 4/3/26.
//

import WidgetKit
import SwiftUI
import Darwin   // sysctlbyname

// MARK: - Device Info Model

struct DeviceInfoEntry: TimelineEntry {
    let date: Date
    let deviceName: String
    let systemVersion: String
    let modelName: String
    let processorCount: String
    let memory: String
    let storage: String
}

// MARK: - Timeline Provider

struct DeviceInfoProvider: TimelineProvider {

    func placeholder(in context: Context) -> DeviceInfoEntry {
        DeviceInfoEntry(
            date: .now,
            deviceName: "iPhone",
            systemVersion: "iOS 18.0",
            modelName: "iPhone",
            processorCount: "6 cores",
            memory: "6 GB",
            storage: "128 GB"
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (DeviceInfoEntry) -> Void) {
        completion(collectDeviceInfo())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DeviceInfoEntry>) -> Void) {
        let entry = collectDeviceInfo()
        // Refresh every 30 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: .now)!
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func collectDeviceInfo() -> DeviceInfoEntry {
        let process = ProcessInfo.processInfo
        let memoryGB = String(format: "%.1f GB", Double(process.physicalMemory) / 1_073_741_824)

        var storageSummary = "N/A"
        if let attrs = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()),
           let total = attrs[.systemSize] as? Int64,
           let free = attrs[.systemFreeSize] as? Int64 {
            let fmt = ByteCountFormatter()
            fmt.countStyle = .file
            storageSummary = "\(fmt.string(fromByteCount: free)) free of \(fmt.string(fromByteCount: total))"
        }

        // NOTE: UIDevice.current is NOT safe in widget extensions.
        // Use ProcessInfo + system version string instead.
        let osVersion = process.operatingSystemVersion
        let systemVersion = "iOS \(osVersion.majorVersion).\(osVersion.minorVersion)"
        let modelName = modelIdentifier()

        return DeviceInfoEntry(
            date: .now,
            deviceName: modelName,
            systemVersion: systemVersion,
            modelName: modelName,
            processorCount: "\(process.processorCount) cores",
            memory: memoryGB,
            storage: storageSummary
        )
    }

    /// Safe hardware identifier via sysctl — works in extensions.
    private func modelIdentifier() -> String {
        var size = 0
        sysctlbyname("hw.machine", nil, &size, nil, 0)
        var machine = [CChar](repeating: 0, count: size)
        sysctlbyname("hw.machine", &machine, &size, nil, 0)
        let id = String(cString: machine)
        return id.isEmpty ? "iPhone" : id
    }
}

// MARK: - Widget Views

struct DemoWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: DeviceInfoProvider.Entry

    var body: some View {
        switch family {
        case .systemMedium:
            mediumView
        default:
            smallView
        }
    }

    // MARK: Small Widget

    private var smallView: some View {
        Link(destination: URL(string: "gjpd://deviceinfo")!) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "iphone")
                        .font(.title2)
                        .foregroundStyle(.blue)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(entry.systemVersion)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(entry.memory)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("View Device Info")
                    .font(.caption2)
                    .foregroundStyle(.blue)
            }
            .padding(2)
        }
    }

    // MARK: Medium Widget

    private var mediumView: some View {
        Link(destination: URL(string: "gjpd://deviceinfo")!) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "iphone")
                        .font(.title2)
                        .foregroundStyle(.blue)
                    Text("Device Info")
                        .font(.headline)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Divider()

                HStack(spacing: 16) {
                    infoColumn(
                        items: [
                            ("gear", entry.systemVersion),
                            ("cpu", entry.processorCount),
                        ]
                    )
                    infoColumn(
                        items: [
                            ("memorychip", entry.memory),
                            ("internaldrive", entry.storage),
                        ]
                    )
                }

                Spacer(minLength: 0)
                Text("Tap to view full details")
                    .font(.caption2)
                    .foregroundStyle(.blue)
            }
            .padding(2)
        }
    }

    private func infoColumn(items: [(icon: String, text: String)]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(items, id: \.icon) { item in
                HStack(spacing: 4) {
                    Image(systemName: item.icon)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(width: 16)
                    Text(item.text)
                        .font(.caption)
                        .lineLimit(1)
                }
            }
        }
    }
}

// MARK: - Widget Definition

struct DemoWidget: Widget {
    let kind: String = "DemoWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DeviceInfoProvider()) { entry in
            DemoWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Device Info")
        .description("Shows device information at a glance. Tap to view full details.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Previews

#Preview(as: .systemSmall) {
    DemoWidget()
} timeline: {
    DeviceInfoEntry(
        date: .now,
        deviceName: "iPhone 16 Pro",
        systemVersion: "iOS 18.3",
        modelName: "iPhone",
        processorCount: "6 cores",
        memory: "8.0 GB",
        storage: "87 GB free of 256 GB"
    )
}

#Preview(as: .systemMedium) {
    DemoWidget()
} timeline: {
    DeviceInfoEntry(
        date: .now,
        deviceName: "iPhone 16 Pro",
        systemVersion: "iOS 18.3",
        modelName: "iPhone",
        processorCount: "6 cores",
        memory: "8.0 GB",
        storage: "87 GB free of 256 GB"
    )
}
