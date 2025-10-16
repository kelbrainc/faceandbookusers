//
//  UserDetailViewController.swift
//  FaceBOOK
//
//  Created by Kelly Chui on 16/10/25.
//

//import UIKit
//
//class UserDetailViewController: UIViewController {
//
//    // MARK: - Properties
//    
//    private let user: User
//
//    // MARK: - UI Components
//    
//    private let profileImageView: UIImageView = {
//        let iv = UIImageView()
//        iv.translatesAutoresizingMaskIntoConstraints = false
//        iv.contentMode = .scaleAspectFill
//        iv.layer.cornerRadius = 75
//        iv.clipsToBounds = true
//        iv.backgroundColor = .systemGray5
//        return iv
//    }()
//    
//    private let nameLabel: UILabel = {
//        let label = UILabel()
//        label.font = .systemFont(ofSize: 28, weight: .bold)
//        label.textAlignment = .center
//        return label
//    }()
//    
//    private let usernameLabel: UILabel = {
//        let label = UILabel()
//        label.font = .systemFont(ofSize: 18, weight: .regular)
//        label.textColor = .secondaryLabel
//        label.textAlignment = .center
//        return label
//    }()
//    
//    private let infoStackView: UIStackView = {
//        let sv = UIStackView()
//        sv.axis = .vertical
//        sv.spacing = 12
//        sv.alignment = .leading
//        return sv
//    }()
//
//    // MARK: - Initializer
//    
//    init(user: User) {
//        self.user = user
//        super.init(nibName: nil, bundle: nil)
//    }
//    
//    required init?(coder: NSCoder) {
//        fatalError("init(coder:) has not been implemented")
//    }
//    
//    // MARK: - Lifecycle
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        setupUI()
//        configureData()
//    }
//    
//    // MARK: - UI Setup
//    
//    private func setupUI() {
//        view.backgroundColor = .systemBackground
//        navigationItem.largeTitleDisplayMode = .never
//        
//        let mainStack = UIStackView(arrangedSubviews: [profileImageView, nameLabel, usernameLabel, infoStackView])
//        mainStack.translatesAutoresizingMaskIntoConstraints = false
//        mainStack.axis = .vertical
//        mainStack.spacing = 10
//        mainStack.alignment = .center
//        
//        view.addSubview(mainStack)
//        
//        NSLayoutConstraint.activate([
//            profileImageView.widthAnchor.constraint(equalToConstant: 150),
//            profileImageView.heightAnchor.constraint(equalToConstant: 150),
//            
//            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
//            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
//            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
//            
//            infoStackView.leadingAnchor.constraint(equalTo: mainStack.leadingAnchor),
//            infoStackView.trailingAnchor.constraint(equalTo: mainStack.trailingAnchor)
//        ])
//    }
//    
//    private func configureData() {
//        nameLabel.text = user.fullName
//        usernameLabel.text = "@\(user.username)"
//        
//        // Add info rows to the stack view
//        infoStackView.addArrangedSubview(createLabel(with: "😇", text: "Age: \(user.age)"))
//        infoStackView.addArrangedSubview(createLabel(with: "📧", text: user.email))
//        infoStackView.addArrangedSubview(createLabel(with: "📞", text: user.phone))
//        infoStackView.addArrangedSubview(createLabel(with: "👫", text: "Gender: \(user.gender.capitalized)"))
//        
//        Task {
//            profileImageView.image = try? await APIService.shared.fetchImage(for: user)
//        }
//    }
//    
//    // Helper to create styled info labels with icons
//    private func createLabel(with iconName: String, text: String) -> UIStackView {
//        let icon = UIImageView(image: UIImage(systemName: iconName))
//        icon.tintColor = .secondaryLabel
//        icon.contentMode = .scaleAspectFit
//        
//        let label = UILabel()
//        label.text = text
//        label.font = .systemFont(ofSize: 16)
//        
//        let stack = UIStackView(arrangedSubviews: [icon, label])
//        stack.spacing = 10
//        
//        icon.widthAnchor.constraint(equalToConstant: 24).isActive = true
//        
//        return stack
//    }
//}


import UIKit

class UserDetailViewController: UIViewController {

    // MARK: - Properties
    
    // The user object that this view controller will display.
    private let user: User

    // MARK: - UI Components
    
    // scroll view to ensure all content is accessible on smaller screens.
    private let scrollView = UIScrollView()
    // stack view to easily arrange all the content vertically.
    private let contentStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .center // Center content horizontally.
        return stackView
    }()
    
    private let profileImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 75
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray5
        return imageView
    }()

    // create simple labels to display user info.
    private let emailLabel = UILabel()
    private let phoneLabel = UILabel()
    private let ageLabel = UILabel()
    private let usernameLabel = UILabel()

    // MARK: - Initializer
    
    // A custom initializer is used to pass the selected user data into this view controller.
    // This is a pattern known as "dependency injection".
    init(user: User) {
        self.user = user
        super.init(nibName: nil, bundle: nil) // Required initializer for UIViewController subclasses.
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureData()
        fetchImage()
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        // Set the title of the navigation bar to the user's full name.
        title = user.fullName
        view.backgroundColor = .systemBackground
        // Use a smaller, inline title style for the detail view.
        navigationItem.largeTitleDisplayMode = .never
        
        // Add scroll view to the main view.
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        
        // Add the stack view inside the scroll view.
        scrollView.addSubview(contentStackView)
        
        // Add all our UI elements to the stack view.
        contentStackView.addArrangedSubview(profileImageView)
        
        // Create each row, add it to the stack view, and then apply the constraint.
        let emailRow = createInfoRow(iconName: "envelope.fill", textLabel: emailLabel)
        contentStackView.addArrangedSubview(emailRow)
        emailRow.widthAnchor.constraint(equalTo: contentStackView.widthAnchor).isActive = true

        let phoneRow = createInfoRow(iconName: "phone.fill", textLabel: phoneLabel)
        contentStackView.addArrangedSubview(phoneRow)
        phoneRow.widthAnchor.constraint(equalTo: contentStackView.widthAnchor).isActive = true

        let ageRow = createInfoRow(iconName: "person.fill", textLabel: ageLabel)
        contentStackView.addArrangedSubview(ageRow)
        ageRow.widthAnchor.constraint(equalTo: contentStackView.widthAnchor).isActive = true

        let usernameRow = createInfoRow(iconName: "at", textLabel: usernameLabel)
        contentStackView.addArrangedSubview(usernameRow)
        usernameRow.widthAnchor.constraint(equalTo: contentStackView.widthAnchor).isActive = true

        // --- Auto Layout Constraints ---
        NSLayoutConstraint.activate([
            // Scroll view should fill the safe area.
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            
            // Content stack view should be pinned to the scroll view with some padding.
            contentStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 20),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -20),
            // This is crucial for scrolling: the stack view's width must match the scroll view's frame width.
            contentStackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40),
            
            // Image view constraints.
            profileImageView.widthAnchor.constraint(equalToConstant: 150),
            profileImageView.heightAnchor.constraint(equalToConstant: 150)
        ])
    }
    
    // MARK: - Data Configuration
    
    /// Populates the UI elements with the user's data.
    private func configureData() {
        emailLabel.text = user.email
        phoneLabel.text = user.phone
        ageLabel.text = "Age: \(user.age), Gender: \(user.gender.capitalized)"
        usernameLabel.text = user.username
    }
    
    /// Fetches the user's image from the APIService.
    private func fetchImage() {
        Task {
            do {
                // Because we use the same shared APIService, this will be an instant
                // cache hit if the image was already loaded in the list view.
                let image = try await APIService.shared.fetchImage(for: user)
                self.profileImageView.image = image
            } catch {
                print("Failed to fetch image for detail view: \(error)")
                // If it fails, the gray background will remain.
            }
        }
    }
    
    // create a styled row with an icon and a label.
    private func createInfoRow(iconName: String, textLabel: UILabel) -> UIStackView {
        let rowStackView = UIStackView()
        rowStackView.axis = .horizontal
        rowStackView.spacing = 12
        rowStackView.alignment = .center
        
        let iconImageView = UIImageView(image: UIImage(systemName: iconName))
        iconImageView.tintColor = .secondaryLabel
        iconImageView.contentMode = .scaleAspectFit
        
        textLabel.font = UIFont.systemFont(ofSize: 16)
        textLabel.numberOfLines = 0
        
        rowStackView.addArrangedSubview(iconImageView)
        rowStackView.addArrangedSubview(textLabel)
        
        // Set a fixed width for the icon to align the text labels vertically.
        iconImageView.widthAnchor.constraint(equalToConstant: 24).isActive = true
        
        return rowStackView
    }
}

