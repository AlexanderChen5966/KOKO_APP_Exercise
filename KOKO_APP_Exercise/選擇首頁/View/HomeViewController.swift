//
//  HomeViewController.swift
//  KOKO_APP_Exercise
//
//  Created by Alexander Chen on 2025/9/5.
//

import Foundation
import UIKit

//一個可以選擇後面頁面狀態的首頁
class HomeViewController:UIViewController {
    @IBOutlet weak var pickerView: UIPickerView!
    private var selected: FriendsSceneState = .empty
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // 預設選「無好友」
        pickerView.selectRow(0, inComponent: 0, animated: false)
    }
    
    @IBAction func goButtonHandler(_ sender: Any) {
        performSegue(withIdentifier: "goToTabBar", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        
        if segue.identifier == "goToTabBar",
           let tab = segue.destination as? UITabBarController,
           let nav = tab.viewControllers?[1] as? UINavigationController,  // 假設第二個 tab 是朋友
           let friendsVC = nav.topViewController as? FriendsViewController {
            friendsVC.initialScenario = selected
        }
    }
}






extension HomeViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        FriendsSceneState.allCases.count
    }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        FriendsSceneState.allCases[row].title
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selected = FriendsSceneState.allCases[row]
    }
}
