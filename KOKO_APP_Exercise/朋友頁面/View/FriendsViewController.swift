//
//  ViewController.swift
//  KOKO_APP_Exercise
//
//  Created by Alexander Chen on 2025/9/1.
//

import UIKit
import Combine

class FriendsViewController: UIViewController {
    //使用者資訊UI
    @IBOutlet weak var userName: UILabel!
    @IBOutlet weak var userPhoto: UIImageView!
    @IBOutlet weak var setUserKOKOIDButton: UIButton!
    
    //StackView，用來加入已經邀請朋友的UI
    @IBOutlet weak var inviteFriendStackView: UIStackView!
    
    //顯示朋友和聊天數量的Label
    @IBOutlet weak var inviteFriendCountLabel: UILabel!
    @IBOutlet weak var chatCountLabel: UILabel!
    
    //tableHeaderView、tableView
    @IBOutlet weak var tableHeaderView: UIView!
    @IBOutlet weak var tableView: UITableView!
    
    //下拉刷新元件
    private let refreshControl = UIRefreshControl()
    
    //ViewModel
    private let viewModel = FriendsViewModel()
    private var bag = Set<AnyCancellable>()
    
    var initialScenario: FriendsSceneState = .empty
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        // 綁定 ViewModel → 更新 UI
        bindViewModel()
        
        //根據前一頁的選擇呼叫API
        switch initialScenario {
        case .empty: viewModel.loadEmptyScenario()
        case .friendsOnly: viewModel.loadFriendsOnlyScenario()
        case .friendsWithInvites: viewModel.loadFriendsWithInvitesScenario()
        }
        
        // 初始載入
//        viewModel.loadFriendsOnlyScenario()
//        viewModel.loadFriendsWithInvitesScenario()
//        viewModel.loadEmptyScenario()
        
        // 下拉更新
        self.refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        tableView.refreshControl = refreshControl
        
    }
    
    
}
//MARK:FriendsViewController UI相關方法
extension FriendsViewController {
    // 綁定 ViewModel 輸出
    private func bindViewModel() {
        //
        inviteFriendCountLabel.layer.masksToBounds = true
        inviteFriendCountLabel.layer.cornerRadius = inviteFriendCountLabel.frame.width/2
        
        chatCountLabel.layer.masksToBounds = true
        chatCountLabel.layer.cornerRadius = chatCountLabel.frame.height/2
        
        viewModel.$friends
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                
                // 1) 邀請中清單（status == 2）
                let invitees = self.viewModel.friends.filter { $0.status == 2 }
                
                // 2) 邀請數量 badge
                self.inviteFriendCountLabel.text = "\(invitees.count)"
                
                // 3) 依數量渲染 header 內的 invite views（展開狀態）
                self.renderInvites(invitees)
                
                // 4) 刷新列表
                self.tableView.reloadData()
                self.refreshControl.endRefreshing()
            }
            .store(in: &bag)
        
        viewModel.$headerUser
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { user in
                self.userName.text = user.name
                self.setUserKOKOIDButton.setTitle("KOKO ID：\(user.kokoid)", for: .normal)
            }
            .store(in: &bag)
        
        
    }
    
    // 下拉更新呼叫 ViewModel.refresh()
    @objc private func refreshData() {
        // 先清空資料陣列
        viewModel.clearFriends()        // 先 reload 一次讓畫面變空白
        tableView.reloadData()
        viewModel.refresh()
    }
    
    private func renderInvites(_ invitees: [Friend]) {
        // 這裡得做法是在tableHeaderView使用一個StackView加入InviteFriendItemView，來顯示已經邀請的朋友，tableHeaderView的height會根據已經邀請的朋友數量增減
        // 清空舊的
        inviteFriendStackView.arrangedSubviews.forEach { v in
            inviteFriendStackView.removeArrangedSubview(v)
            v.removeFromSuperview()
        }
        
        // 逐一從 nib 產生並加入
        for f in invitees {
            let card = InviteFriendItemView.instantiate()
            card.configure(friend: f)
            inviteFriendStackView.addArrangedSubview(card)
        }
        
        tableHeaderView.frame = CGRect(origin: tableHeaderView.frame.origin, size: CGSize(width: tableHeaderView.frame.width, height: (170 + CGFloat(invitees.count)*70 )))
    }
}

// MARK: UITableViewDelegate,UITableViewDataSource
extension FriendsViewController: UITableViewDelegate,UITableViewDataSource{
    
    private enum Reuse {
        static let friendHeader = "friendHeaderCell"// Storyboard 的 reuseIdentifier
        static let friend = "friendCell"
        static let empty  = "emptyCell"
    }
    
    // MARK: numberOfSections
    func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
        
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        switch viewModel.state{
        case.empty:
            return 1
        case.friendsOnly,.friendsWithInvites(_):
            return viewModel.filteredFriends.count + 1
        }
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.row == 0 && viewModel.state != .empty   {
            let cell = tableView.dequeueReusableCell(withIdentifier: Reuse.friendHeader, for: indexPath) as! FriendHeaderCell
            return cell
        }
        
        switch viewModel.state{
        case.empty:
            let cell = tableView.dequeueReusableCell(withIdentifier: Reuse.empty, for: indexPath) as! EmptyCell
            return cell
            
        case.friendsOnly,.friendsWithInvites(_):
            let cell = tableView.dequeueReusableCell(withIdentifier: Reuse.friend, for: indexPath) as! FriendCell
            cell.configure(with: viewModel.filteredFriends[indexPath.row-1])
            return cell
            
        }
        
    }
    
    
    // MARK: 行高（用 Auto Layout 自動計算）
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.row == 0 && viewModel.state != .empty   {
            return 60
        }
        
        switch viewModel.state{
        case.empty:
            return 445
        case.friendsOnly,.friendsWithInvites(_):
            return 60
        }
        
    }
}

// MARK: UISearchBarDelegate
extension FriendsViewController: UISearchBarDelegate {
    
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.searchQuery = searchText
        //簡單
        if searchText.isEmpty {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                searchBar.text = ""
                self.viewModel.searchQuery = ""
                self.tableView.reloadData()
                searchBar.resignFirstResponder()
            }
            
        }
    }
    
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        tableView.reloadData()
    }
    //       func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
    //           searchBar.text = ""
    //           viewModel.searchQuery = ""
    //           tableView.reloadData()
    //           searchBar.resignFirstResponder()
    //       }
    //
    //       func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
    //           searchBar.showsCancelButton = true
    //       }
    //       func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
    //           searchBar.showsCancelButton = false
    //       }
    
}
