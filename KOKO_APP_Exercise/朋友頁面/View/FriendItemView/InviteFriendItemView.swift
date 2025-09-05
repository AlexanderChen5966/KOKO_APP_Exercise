//
//  inviteFriendView.swift
//  KOKO_APP_Exercise
//
//  Created by Alexander Chen on 2025/9/4.
//

import UIKit

class InviteFriendItemView: UIView {
    @IBOutlet weak var inviteFriendLabel: UILabel!
    
    // 方便從 nib 建立
        static func instantiate() -> InviteFriendItemView {
            let nib = UINib(nibName: "InviteFriendItemView", bundle: nil)
            return nib.instantiate(withOwner: nil, options: nil).first as! InviteFriendItemView
        }

        func configure(friend: Friend) {
            inviteFriendLabel.text = friend.name
            
            layer.masksToBounds = false
            layer.shadowColor = UIColor.black.cgColor
            layer.shadowOpacity = 0.1
            layer.shadowOffset = CGSize(width: 0,height: 4)
            layer.shadowRadius = 6

        }
}
