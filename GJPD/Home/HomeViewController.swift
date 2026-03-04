//
//  HomeViewController.swift
//  GJPD
//
//  Created by Gan Jianping on 4/3/26.
//

import UIKit

/// Data model for a demo feature row.
struct DemoFeature {
    let title: String
    let subtitle: String
    let icon: String          // SF Symbol name
    let viewController: () -> UIViewController
}

/// Home screen – a grouped TableView that lists iOS native features.
/// Tapping a row pushes the corresponding feature detail screen.
class HomeViewController: UIViewController {

    // MARK: - Data

    private lazy var sections: [(header: String, features: [DemoFeature])] = [
        ("Device", [
            DemoFeature(
                title: "Device Information",
                subtitle: "Model, OS, battery & more",
                icon: "iphone",
                viewController: { DeviceInfoViewController() }
            ),
        ]),
    ]

    // MARK: - UI

    private let tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "FeatureCell")
        return tv
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "DEMO"
        navigationController?.navigationBar.prefersLargeTitles = true
        view.backgroundColor = .systemBackground
        setupTableView()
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
        tableView.delegate   = self
    }
}

// MARK: - UITableViewDataSource

extension HomeViewController: UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        sections[section].header
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sections[section].features.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FeatureCell", for: indexPath)
        let feature = sections[indexPath.section].features[indexPath.row]

        var config = cell.defaultContentConfiguration()
        config.text = feature.title
        config.secondaryText = feature.subtitle
        config.image = UIImage(systemName: feature.icon)
        config.imageProperties.tintColor = .systemBlue
        cell.contentConfiguration = config
        cell.accessoryType = .disclosureIndicator
        return cell
    }
}

// MARK: - UITableViewDelegate

extension HomeViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let feature = sections[indexPath.section].features[indexPath.row]
        let vc = feature.viewController()
        navigationController?.pushViewController(vc, animated: true)
    }
}
