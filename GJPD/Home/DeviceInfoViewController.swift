//
//  DeviceInfoViewController.swift
//  GJPD
//
//  Created by Gan Jianping on 4/3/26.
//

import UIKit

/// Shows comprehensive device information using iOS native APIs.
class DeviceInfoViewController: UIViewController {

    // MARK: - Data

    private var infoSections: [(header: String, rows: [(label: String, value: String)])] = []

    // MARK: - UI

    private let tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "InfoCell")
        return tv
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Device Information"
        view.backgroundColor = .systemBackground
        setupTableView()
        loadDeviceInfo()
    }

    // MARK: - Setup

    private func setupTableView() {
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        tableView.dataSource = self
    }

    // MARK: - Data Collection

    private func loadDeviceInfo() {
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true

        let screen = UIScreen.main

        // General
        let general: [(String, String)] = [
            ("Name",            device.name),
            ("Model",           device.model),
            ("Localized Model", device.localizedModel),
            ("System Name",     device.systemName),
            ("System Version",  device.systemVersion),
            ("Identifier",      modelIdentifier()),
        ]

        // Screen
        let screenInfo: [(String, String)] = [
            ("Resolution",  "\(Int(screen.bounds.width * screen.scale)) × \(Int(screen.bounds.height * screen.scale)) px"),
            ("Points",      "\(Int(screen.bounds.width)) × \(Int(screen.bounds.height)) pt"),
            ("Scale",       "\(screen.scale)x"),
            ("Brightness",  String(format: "%.0f%%", screen.brightness * 100)),
        ]

        // Battery
        let batteryState: String = {
            switch device.batteryState {
            case .unknown:    return "Unknown"
            case .unplugged:  return "Unplugged"
            case .charging:   return "Charging"
            case .full:       return "Full"
            @unknown default: return "N/A"
            }
        }()
        let batteryLevel = device.batteryLevel >= 0
            ? String(format: "%.0f%%", device.batteryLevel * 100)
            : "N/A"

        let batteryInfo: [(String, String)] = [
            ("Level", batteryLevel),
            ("State", batteryState),
        ]

        // Storage
        let storageInfo = storageDetails()

        // System
        let processInfo = ProcessInfo.processInfo
        let uptimeString = formatUptime(processInfo.systemUptime)

        let sysInfo: [(String, String)] = [
            ("Processor Count", "\(processInfo.processorCount)"),
            ("Active Processors", "\(processInfo.activeProcessorCount)"),
            ("Physical Memory", ByteCountFormatter.string(fromByteCount: Int64(processInfo.physicalMemory), countStyle: .memory)),
            ("System Uptime", uptimeString),
            ("Thermal State",  thermalStateString(processInfo.thermalState)),
            ("Low Power Mode", processInfo.isLowPowerModeEnabled ? "Yes" : "No"),
        ]

        infoSections = [
            ("General",  general),
            ("Screen",   screenInfo),
            ("Battery",  batteryInfo),
            ("Storage",  storageInfo),
            ("System",   sysInfo),
        ]

        tableView.reloadData()
    }

    // MARK: - Helpers

    /// Returns the hardware model identifier (e.g. "iPhone14,5").
    private func modelIdentifier() -> String {
        var size = 0
        sysctlbyname("hw.machine", nil, &size, nil, 0)
        var machine = [CChar](repeating: 0, count: size)
        sysctlbyname("hw.machine", &machine, &size, nil, 0)
        return String(cString: machine)
    }

    private func storageDetails() -> [(String, String)] {
        guard let attrs = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()),
              let totalSpace = attrs[.systemSize] as? Int64,
              let freeSpace  = attrs[.systemFreeSize] as? Int64
        else { return [("Storage", "Unavailable")] }

        let fmt = ByteCountFormatter()
        fmt.countStyle = .file
        let used = totalSpace - freeSpace
        return [
            ("Total",     fmt.string(fromByteCount: totalSpace)),
            ("Used",      fmt.string(fromByteCount: used)),
            ("Available", fmt.string(fromByteCount: freeSpace)),
        ]
    }

    private func formatUptime(_ interval: TimeInterval) -> String {
        let hours   = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        if hours > 0 {
            return "\(hours) h \(minutes) min"
        }
        return "\(minutes) min"
    }

    private func thermalStateString(_ state: ProcessInfo.ThermalState) -> String {
        switch state {
        case .nominal:  return "Nominal"
        case .fair:     return "Fair"
        case .serious:  return "Serious"
        case .critical: return "Critical"
        @unknown default: return "Unknown"
        }
    }
}

// MARK: - UITableViewDataSource

extension DeviceInfoViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        infoSections.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        infoSections[section].header
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        infoSections[section].rows.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "InfoCell", for: indexPath)
        let row = infoSections[indexPath.section].rows[indexPath.row]

        var config = cell.defaultContentConfiguration()
        config.text = row.label
        config.secondaryText = row.value
        config.prefersSideBySideTextAndSecondaryText = true
        config.secondaryTextProperties.color = .secondaryLabel
        cell.contentConfiguration = config
        cell.selectionStyle = .none
        return cell
    }
}
