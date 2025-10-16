//
//  UserListViewController.swift
//  FaceBOOK
//
//  Created by Kelly Chui on 16/10/25.
//

import UIKit

class UserListViewController: UIViewController {
    
    private var users = [User]()
    // this holds the users that match the current search
    private var filteredUsers = [User]()
    
    // add Pagination properties
    private var totalUsers = 0
    private var currentSkip = 0 // how many users we have already loaded
    private let usersPerPage = 20 //how many users to fetch in each network request.more users
    private var isLoadingMore = false // a flag to prevent duplicate network calls while one is in progress
    
    // UI components
    private let tableView = UITableView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let searchController = UISearchController(searchResultsController: nil)
    
    // MARK: Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchInitialUsers()
    }
    
    // MARK: UI Setup
    
    private func setupUI() {
        title = "FaceBOOK 👩🏻‍🏫 Users"
        view.backgroundColor = .systemBackground
        navigationController?.navigationBar.prefersLargeTitles = true
        
        // table view
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UserTableViewCell.self, forCellReuseIdentifier: UserTableViewCell.reuseIdentifier)
        tableView.rowHeight = 88
        view.addSubview(tableView)
        
        // search controller
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search Users"
        navigationItem.searchController = searchController
        definesPresentationContext = true
        
        // activity indicator
        activityIndicator.hidesWhenStopped = true
        view.addSubview(activityIndicator)
        
        // layout
        tableView.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
            
        ])
        
    }
    
    // MARK: Data Fetching
    private func fetchInitialUsers() {
        activityIndicator.startAnimating()
        Task {
            do {
                // call APIservice to get first page
                let response = try await APIService.shared.fetchUsers(limit: usersPerPage, skip: 0)
                // update state with new data
                self.users = response.users
                self.totalUsers = response.total
                self.currentSkip = response.users.count
                //all UI updates must be on the main thread
                self.tableView.reloadData()
            } catch {
                print("Failed to fetch initial users: \(error)")
                
            }
            activityIndicator.stopAnimating()
        }
    }
    
    private func loadMoreUsers() {
        // prevent multiple fetches at the same time
        guard !isLoadingMore, currentSkip < totalUsers else {return}
        
        isLoadingMore = true
        
        // Show a small spinner in the table view's footer to indicate loading.
        let footerSpinner = UIActivityIndicatorView(style: .medium)
        footerSpinner.startAnimating()
        self.tableView.tableFooterView = footerSpinner
        
        Task {
            do {
                // fetch the next page using currentskip
                let response = try await APIService.shared.fetchUsers(limit: usersPerPage, skip: currentSkip)
                // add new users to existing array
                self.users.append(contentsOf: response.users)
                // update skip count for next fetch
                self.currentSkip += response.users.count
                self.tableView.reloadData()
            } catch {
                print("Failed to load more users: \(error)")
            }
            // ensures loading flag and footer are reset when task finishes
            isLoadingMore = false
            tableView.tableFooterView = nil
        }
    }
    
    
    // functions
    // check if search bar is empty
    private var isSearchBarEmpty: Bool {
        return searchController.searchBar.text?.isEmpty ?? true
    }
    
    // determine if to use users or filteredusers
    private var isFiltering: Bool {
        return searchController.isActive && !isSearchBarEmpty
    }
        
}

// MARK: UITableViewDataSource, UITableViewDelegate
extension UserListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // return the count of correct array based on whether user is searching
        return isFiltering ? filteredUsers.count : users.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: UserTableViewCell.reuseIdentifier, for: indexPath) as? UserTableViewCell else {
            return UITableViewCell()
        }
        
        // select correct user from correct array
        let user = isFiltering ? filteredUsers[indexPath.row] : users[indexPath.row]
        cell.configure(with: user)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let user = isFiltering ? filteredUsers[indexPath.row] : users[indexPath.row]
        
        // create an instance of detail screen, pass selected user
        let detailVC = UserDetailViewController(user: user)
        navigationController?.pushViewController(detailVC, animated: true)
        
    }
}

// MARK: UIScrollViewDelegate

extension UserListViewController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.size.height
        
        // load more when user is near the bottom and is not filtering
        if offsetY > contentHeight - height * 2 && !isFiltering {
            loadMoreUsers()
        }
        
    }
}

// MARK: UISearchResultsUpdating

extension UserListViewController: UISearchResultsUpdating {
    
    // called for every keystroke in the searchbar
    func updateSearchResults(for searchController: UISearchController) {
        let searchText = searchController.searchBar.text?.lowercased() ?? ""
        
        // filter main users array
        filteredUsers = users.filter { user in
            user.fullName.lowercased().contains(searchText) || user.email.lowercased().contains(searchText)
        }
        tableView.reloadData()
    }
}


#Preview {
    UserListViewController()
}
