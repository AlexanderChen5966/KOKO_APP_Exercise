//
//  FriendCell.swift
//  KOKO_APP_Exercise
//
//  Created by Alexander Chen on 2025/9/2.
//

import UIKit

class FriendCell: UITableViewCell {

    @IBOutlet weak var starImageView: UIImageView!
    @IBOutlet weak var FriendPhotoImageView: UIImageView!
    @IBOutlet weak var friendNameLabel: UILabel!
    @IBOutlet weak var transferMoneyButton: UIButton!
    @IBOutlet weak var InviteButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

    func configure(with data: Friend) {
        friendNameLabel.text = data.name
        
        if data.isTop == "0" {
            starImageView.isHidden = false
        }else {
            starImageView.isHidden = true
        }
        
        switch data.status{
        case 0:
            InviteButton.setTitle("邀請送出", for: .normal)
            InviteButton.setImage(UIImage(), for: .normal)
            InviteButton.layer.borderWidth = 1.0
            InviteButton.layer.borderColor = UIColor.lightGray.cgColor


        case 1:
            InviteButton.setTitle("", for: .normal)
            InviteButton.setImage(UIImage(named: "icFriendsMore"), for: .normal)
            InviteButton.layer.borderWidth = 0.0


        case 2:
            InviteButton.setTitle("邀請中", for: .normal)
            InviteButton.setImage(UIImage(), for: .normal)
            InviteButton.layer.borderWidth = 1.0
            InviteButton.layer.borderColor = UIColor.lightGray.cgColor


        default:
            break
        }
        

        transferMoneyButton.layer.borderWidth = 1.0
        transferMoneyButton.layer.borderColor = UIColor(red: 236, green: 0, blue: 140, alpha: 1.0).cgColor
        

    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        // 清空內容
        friendNameLabel.text = nil
    }
}
