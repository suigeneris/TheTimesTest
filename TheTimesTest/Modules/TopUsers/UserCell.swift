//
//  UserCell.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//

import UIKit

final class UserCell: UITableViewCell {
    static let reuseID = "UserCell"

    private let avatarView: UIImageView = {
        let v = UIImageView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.contentMode = .scaleAspectFill
        v.clipsToBounds = true
        v.layer.cornerRadius = 24
        v.backgroundColor = .secondarySystemFill
        return v
    }()

    private let nameLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .preferredFont(forTextStyle: .headline)
        l.numberOfLines = 1
        return l
    }()

    private let reputationLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.font = .preferredFont(forTextStyle: .subheadline)
        l.textColor = .secondaryLabel
        return l
    }()
    
    private let followButton: UIButton = {
        let b = UIButton(type: .system)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.titleLabel?.font = .preferredFont(forTextStyle: .subheadline)
        b.setContentHuggingPriority(.required, for: .horizontal)
        return b
    }()

    private var userID: Int?
    private var imageTask: Task<Void, Never>?
    private var imageLoader: ImageLoading?
    var onFollowTapped: ((Int) -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        setupLayout()
        followButton.addTarget(self, action: #selector(followTapped), for: .touchUpInside)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    private func setupLayout() {
        contentView.addSubview(avatarView)
        let textStack = UIStackView(arrangedSubviews: [nameLabel, reputationLabel])
        textStack.axis = .vertical
        textStack.spacing = 2
        textStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(textStack)
        contentView.addSubview(followButton)

        NSLayoutConstraint.activate([
            avatarView.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            avatarView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            avatarView.widthAnchor.constraint(lessThanOrEqualToConstant: 48),
            avatarView.heightAnchor.constraint(lessThanOrEqualToConstant: 48),
            avatarView.topAnchor.constraint(greaterThanOrEqualTo: contentView.topAnchor, constant: 8),
            avatarView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -8),

            textStack.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 12),
            textStack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            textStack.trailingAnchor.constraint(lessThanOrEqualTo: followButton.leadingAnchor, constant: -12),

            followButton.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            followButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    func configure(with model: UserCellModel, imageLoader: ImageLoading) {
        self.userID = model.userID
        self.imageLoader = imageLoader
        nameLabel.text = model.displayName
        reputationLabel.text = model.reputationText
        applyFollowed(model.isFollowed)
        loadImage(from: model.profileImageURL, for: model.userID)
    }

    private func applyFollowed(_ isFollowed: Bool) {
        let title = isFollowed ? "Following" : "Follow"
        UIView.performWithoutAnimation {
            followButton.setTitle(title, for: .normal)
            followButton.tintColor = isFollowed ? .systemGreen : .systemBlue
            followButton.layoutIfNeeded()
        }
    }

    private func loadImage(from url: URL?, for id: Int) {
        avatarView.image = nil
        guard let url, let loader = imageLoader else { return }
        imageTask = Task { [weak self] in
            let image = try? await loader.image(for: url)
            guard let self, self.userID == id else { return }
            await MainActor.run { self.avatarView.image = image }
        }
    }

    @objc private func followTapped() {
        guard let userID else { return }
        onFollowTapped?(userID)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageTask = nil
        avatarView.image = nil
        userID = nil
    }
}
