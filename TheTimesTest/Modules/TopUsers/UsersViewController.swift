//
//  UsersViewController.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//

import UIKit

enum Section {
    case main
}

final class UsersViewController: UIViewController {

    private let viewModel: UsersViewModel
    private let imageLoader: ImageLoading

    private lazy var tableView: UITableView = {
        let t = UITableView(frame: .zero, style: .plain)
        t.translatesAutoresizingMaskIntoConstraints = false
        t.register(UserCell.self, forCellReuseIdentifier: UserCell.reuseID)
        t.rowHeight = 72
        t.separatorInset = UIEdgeInsets(top: 0, left: 76, bottom: 0, right: 0)
        return t
    }()

    private lazy var searchController: UISearchController = {
        let s = UISearchController(searchResultsController: nil)
        s.obscuresBackgroundDuringPresentation = false
        s.searchResultsUpdater = self
        s.searchBar.placeholder = "Search"
        s.searchBar.delegate = self
        if #available(iOS 16.0, *) {
            s.scopeBarActivation = .onSearchActivation
        } else {
            s.automaticallyShowsScopeBar = true
        }
        s.searchBar.scopeButtonTitles = ["All", "Followed", "Unfollowed"]
        return s
    }()

    private lazy var dataSource: UITableViewDiffableDataSource<Section, UserCellModel> = {
        let ds = UITableViewDiffableDataSource<Section, UserCellModel>(tableView: tableView) { [weak self] tv, indexPath, model in
            guard let self,
                  let cell = tv.dequeueReusableCell(withIdentifier: UserCell.reuseID, for: indexPath) as? UserCell
            else { return UITableViewCell() }
            cell.configure(with: model, imageLoader: self.imageLoader)
            cell.onFollowTapped = { [weak self] id in self?.viewModel.toggleFollow(userID: id) }
            return cell
        }
        ds.defaultRowAnimation = .fade
        return ds
    }()

    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let emptyStateView = EmptyStateView()

    init(viewModel: UsersViewModel, imageLoader: ImageLoading) {
        self.viewModel = viewModel
        self.imageLoader = imageLoader
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Top Users"
        view.backgroundColor = .systemBackground
        setupViews()
        viewModel.onStateChange = { [weak self] state in self?.render(state) }
        emptyStateView.onRetry = { [weak self] in Task { await self?.viewModel.load() } }
        Task { await viewModel.load() }
    }

    private func setupViews() {
        navigationItem.searchController = searchController
        if #available(iOS 16.0, *) {
            navigationItem.preferredSearchBarPlacement = .stacked
        }

        [tableView, emptyStateView, loadingIndicator].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        emptyStateView.isHidden = true
        loadingIndicator.hidesWhenStopped = true

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            emptyStateView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            emptyStateView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func render(_ state: UsersViewModel.State) {
        switch state {
        case .loading:
            emptyStateView.isHidden = true
            tableView.isHidden = false
            loadingIndicator.startAnimating()
        case .loaded(let models):
            loadingIndicator.stopAnimating()
            if models.isEmpty {
                tableView.isHidden = true
                emptyStateView.isHidden = false
                emptyStateView.configure(message: "No users to show.")
            } else {
                emptyStateView.isHidden = true
                tableView.isHidden = false
                applySnapshot(models)
            }
        case .error(let message):
            loadingIndicator.stopAnimating()
            tableView.isHidden = true
            emptyStateView.isHidden = false
            emptyStateView.configure(message: message)
        }
    }

    private func applySnapshot(_ models: [UserCellModel]) {
        let current = dataSource.snapshot()
        let existing = current.sectionIdentifiers.contains(Section.main) ? current.itemIdentifiers(inSection: Section.main) : []
        let sameIdentifiers = existing == models

        var snapshot = NSDiffableDataSourceSnapshot<Section, UserCellModel>()
        snapshot.appendSections([Section.main])
        snapshot.appendItems(models)

        if sameIdentifiers {
            snapshot.reconfigureItems(models)
            dataSource.apply(snapshot, animatingDifferences: false)
        } else {
            dataSource.apply(snapshot, animatingDifferences: true)
        }
    }
}

extension UsersViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        let text = searchController.searchBar.text ?? ""
        let scope = searchController.searchBar.selectedScopeButtonIndex
        viewModel.applySearch(query: text, followFilter: UsersViewModel.FollowFilter(rawValue: scope) ?? .all)
    }
}

extension UsersViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, selectedScopeButtonIndexDidChange selectedScope: Int) {
        updateSearchResults(for: searchController)
    }
}
