//
//  UserTableViewCell.swift
//  FaceBOOK
//
//  Created by Kelly Chui on 16/10/25.
//

import UIKit

class UserTableViewCell: UITableViewCell {

    static let reuseIdentifier = "UserTableViewCell"
    
    // MARK: - UI Components
    
    private let profileImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.contentMode = .scaleAspectFill
        iv.layer.cornerRadius = 30 // Make it circular
        iv.clipsToBounds = true
        iv.backgroundColor = .systemGray5
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 18, weight: .bold)
        return label
    }()
    
    private let emailLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let ageLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 14)
        label.textColor = .tertiaryLabel
        return label
    }()
    
    private let infoStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 4
        return stackView
    }()

    // MARK: - Initializer
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        contentView.addSubview(profileImageView)
        
        infoStackView.addArrangedSubview(nameLabel)
        infoStackView.addArrangedSubview(emailLabel)
        infoStackView.addArrangedSubview(ageLabel)
        
        contentView.addSubview(infoStackView)
        
        accessoryType = .disclosureIndicator // The ">" arrow on the right
        
        NSLayoutConstraint.activate([
            profileImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            profileImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 60),
            profileImageView.heightAnchor.constraint(equalToConstant: 60),
            
            infoStackView.leadingAnchor.constraint(equalTo: profileImageView.trailingAnchor, constant: 16),
            infoStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            infoStackView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    // MARK: - Configuration
    
    // Configures the cell with user data and fetches the image.
    func configure(with user: User) {
        nameLabel.text = user.fullName
        emailLabel.text = user.email
        ageLabel.text = "Age: \(user.age)"
        
        // Set a placeholder image initially
        profileImageView.image = UIImage(systemName: "person.circle")
        
        // Asynchronously fetch the user's profile image
        Task {
            do {
                let image = try await APIService.shared.fetchImage(for: user)
                // Ensure the cell is still displaying this user before setting the image
                if self.nameLabel.text == user.fullName {
                    self.profileImageView.image = image
                }
            } catch {
                // If image fails, keep the placeholder
                print("Failed to fetch image for user \(user.id): \(error)")
            }
        }
    }
    
    // Reset the image when the cell is prepared for reuse to prevent showing stale images.
    override func prepareForReuse() {
        super.prepareForReuse()
        profileImageView.image = nil
        nameLabel.text = nil
        emailLabel.text = nil
        ageLabel.text = nil
    }
}
