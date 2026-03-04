//
//  SplashViewController.swift
//  GJPD
//
//  Created by Gan Jianping on 4/3/26.
//

import UIKit

/// Splash screen with a loading animation and a simulated backend API call.
/// Once loading completes the splash automatically transitions to the Home screen.
class SplashViewController: UIViewController {

    // MARK: - UI Elements

    /// Gradient background layer — frame is kept in sync in viewDidLayoutSubviews.
    private let gradientLayer: CAGradientLayer = {
        let g = CAGradientLayer()
        g.colors = [
            UIColor(red: 0.13, green: 0.44, blue: 0.95, alpha: 1).cgColor,
            UIColor(red: 0.05, green: 0.22, blue: 0.68, alpha: 1).cgColor,
        ]
        g.startPoint = CGPoint(x: 0, y: 0)
        g.endPoint   = CGPoint(x: 1, y: 1)
        return g
    }()

    /// Three animated ring layers that mirror the app-icon motif.
    private var ringLayers: [CAShapeLayer] = []

    /// Activity spinner shown during the "API call".
    private let spinner: UIActivityIndicatorView = {
        let s = UIActivityIndicatorView(style: .large)
        s.color = .white
        s.translatesAutoresizingMaskIntoConstraints = false
        s.hidesWhenStopped = true
        return s
    }()

    /// Status label ("Loading…", "Ready!", etc.)
    private let statusLabel: UILabel = {
        let l = UILabel()
        l.text = "Loading…"
        l.textColor = UIColor.white.withAlphaComponent(0.85)
        l.font = .systemFont(ofSize: 16, weight: .medium)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    /// App title label
    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = ""
        l.textColor = .white
        l.font = .systemFont(ofSize: 32, weight: .bold)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.layer.insertSublayer(gradientLayer, at: 0)
        setupUI()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startRingAnimation()
        performBackendCall()
    }

    // MARK: - Setup

    private func setupUI() {
        // Three animated rings
        let ringRadius: CGFloat = 50
        let center = CGPoint(x: view.bounds.midX, y: view.bounds.midY - 40)
        let offsets: [CGFloat] = [0, 120, 240]

        for deg in offsets {
            let ringCenter = CGPoint(
                x: center.x + 38 * cos(deg * .pi / 180),
                y: center.y + 38 * sin(deg * .pi / 180)
            )
            let ring = makeRing(center: ringCenter, radius: ringRadius)
            view.layer.addSublayer(ring)
            ringLayers.append(ring)
        }

        view.addSubview(titleLabel)
        view.addSubview(spinner)
        view.addSubview(statusLabel)
        // Hide the status label for now (keeps constraints but not visible)
        statusLabel.isHidden = true

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: view.bounds.height * 0.18),

            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.topAnchor.constraint(equalTo: view.centerYAnchor, constant: 80),

            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            statusLabel.topAnchor.constraint(equalTo: spinner.bottomAnchor, constant: 16),
        ])

//        spinner.startAnimating()
    }

    private func makeRing(center: CGPoint, radius: CGFloat) -> CAShapeLayer {
        let path = UIBezierPath(arcCenter: center, radius: radius,
                                startAngle: 0, endAngle: .pi * 2, clockwise: true)
        let layer = CAShapeLayer()
        layer.path = path.cgPath
        layer.fillColor = UIColor.white.withAlphaComponent(0.08).cgColor
        layer.strokeColor = UIColor.white.withAlphaComponent(0.7).cgColor
        layer.lineWidth = 4
        return layer
    }

    // MARK: - Animation

    private func startRingAnimation() {
        for (i, ring) in ringLayers.enumerated() {
            let scale = CABasicAnimation(keyPath: "transform.scale")
            scale.fromValue = 0.85
            scale.toValue = 1.15
            scale.duration = 1.2
            scale.autoreverses = true
            scale.repeatCount = .infinity
            scale.beginTime = CACurrentMediaTime() + Double(i) * 0.3
            scale.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            ring.add(scale, forKey: "pulse_\(i)")

            let opacity = CABasicAnimation(keyPath: "opacity")
            opacity.fromValue = 0.5
            opacity.toValue = 1.0
            opacity.duration = 1.2
            opacity.autoreverses = true
            opacity.repeatCount = .infinity
            opacity.beginTime = CACurrentMediaTime() + Double(i) * 0.3
            ring.add(opacity, forKey: "fade_\(i)")
        }
    }

    // MARK: - Backend API Call

    /// Simulates a backend health-check API call.
    /// Replace the URL with a real endpoint when available.
    private func performBackendCall() {
        let url = URL(string: "https://httpbin.org/delay/1")!   // 1-second delayed response
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.handleAPIResponse(data: data, response: response, error: error)
            }
        }
        task.resume()

        // Fallback timeout — navigate regardless after 5 seconds.
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) { [weak self] in
            self?.navigateToHome()
        }
    }

    private func handleAPIResponse(data: Data?, response: URLResponse?, error: Error?) {
        spinner.stopAnimating()

        if let error = error {
            statusLabel.text = "Offline mode"
            print("[Splash] API error: \(error.localizedDescription)")
        } else {
            statusLabel.text = "Ready!"
        }

        // Brief pause so user sees the status, then navigate.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.navigateToHome()
        }
    }

    // MARK: - Navigation

    private var didNavigate = false

    private func navigateToHome() {
        guard !didNavigate else { return }
        didNavigate = true

        let homeVC = HomeViewController()
        let nav = UINavigationController(rootViewController: homeVC)
        nav.modalPresentationStyle = .fullScreen
        nav.modalTransitionStyle = .crossDissolve

        // Swap the root so there is no "back" to the splash.
        if let sceneDelegate = view.window?.windowScene?.delegate as? SceneDelegate {
            sceneDelegate.window?.rootViewController = nav
            UIView.transition(with: sceneDelegate.window!, duration: 0.4,
                              options: .transitionCrossDissolve, animations: nil)
        } else {
            present(nav, animated: true)
        }
    }
}
