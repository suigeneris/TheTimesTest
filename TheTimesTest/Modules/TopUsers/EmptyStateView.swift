//
//  EmptyStateView.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//


import UIKit

final class EmptyStateView: UIView {

    private let iconView: UIImageView = {
        let v = UIImageView(image: UIImage(systemName: "exclamationmark.triangle"))
        v.translatesAutoresizingMaskIntoConstraints = false
        v.tintColor = .secondaryLabel
        v.contentMode = .scaleAspectFit
        return v
    }()

    private let messageLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .preferredFont(forTextStyle: .body)
        l.textColor = .secondaryLabel
        l.numberOfLines = 0
        l.textAlignment = .center
        return l
    }()

    private let retryButton: UIButton = {
        let b = UIButton(type: .system)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.setTitle("Retry", for: .normal)
        b.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        return b
    }()

    var onRetry: (() -> Void)?

    init() {
        super.init(frame: .zero)
        backgroundColor = .systemBackground

        let stack = UIStackView(arrangedSubviews: [iconView, messageLabel, retryButton])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)

        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 48),
            iconView.heightAnchor.constraint(equalToConstant: 48),
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -24)
        ])

        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    func configure(message: String) {
        messageLabel.text = message
    }

    @objc private func retryTapped() { onRetry?() }
}
