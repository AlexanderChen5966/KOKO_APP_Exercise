//
//  Friend.swift
//  KOKO_APP_Exercise
//
//  Created by Alexander Chen on 2025/9/2.
//

import Foundation

struct Friend: Decodable, Hashable {
    let fid: String
    let name: String
    let status: Int // 0:邀請送出, 1:已完成, 2:邀請中
    let isTop: String // "0" | "1"  -> 轉 Bool 給 UI
    let updateDate: String // 可能為 "20190801" 或 "2019/08/01"
}

struct APIResponse<T: Decodable>: Decodable {
    let response: [T]
}
