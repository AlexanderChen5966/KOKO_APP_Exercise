//
//  FriendsViewModel.swift
//  KOKO_APP_Exercise
//
//  Created by Alexander Chen on 2025/9/2.
//
import Foundation
import Combine

// MARK: - State
enum FriendsSceneState: Equatable, CaseIterable {
    case empty
    case friendsOnly
    case friendsWithInvites(collapsed: Bool)

    // 給 Picker 用的標題
    var title: String {
        switch self {
        case .empty: return "無好友"
        case .friendsOnly: return "好友（無邀請）"
        case .friendsWithInvites: return "好友＋邀請"
        }
    }

    // 給 Picker 用的 allCases，不要帶 collapsed
    static var allCases: [FriendsSceneState] {
        [.empty, .friendsOnly, .friendsWithInvites(collapsed: false)]
    }
}

// MARK: - ViewModel
final class FriendsViewModel: ObservableObject {
    // Output
    @Published private(set) var state: FriendsSceneState = .empty
    @Published private(set) var headerUser: User?
    @Published private(set) var friends: [Friend] = []      // 當前頁面要顯示的資料（依狀態）
    @Published var searchQuery: String = ""                 // 姓名關鍵字

    // Internal
    private var bag = Set<AnyCancellable>()
    private let api: APIService

    init(api: APIService = .shared) {
        self.api = api
    }

    // MARK: - Public: 三種情境分流 (同頁不同狀態、分別打各自 JSON)
    func loadEmptyScenario() { // New Comer.png = friend4 + user
        parallel(
            userReq: api.fetchUserPublisher(),
            listReq: api.fetchFriend4Publisher()
        ) { [weak self] user, list in
            self?.headerUser = user
            self?.friends = list          // 空陣列即無好友
            self?.state = .empty
        }
    }

    func loadFriendsOnlyScenario() { // 好友_列表.png = (friend1 + friend2 合併) + user
        parallel3(
            userReq: api.fetchUserPublisher(),
            f1Req:   api.fetchFriend1Publisher(),
            f2Req:   api.fetchFriend2Publisher()
        ) { [weak self] user, f1, f2 in
            self?.headerUser = user
            self?.friends = Self.mergeFriends(f1 + f2)      // ← 規格：fid 去重、較新 updateDate 取勝
            self?.state = .friendsOnly
        }
    }

    func loadFriendsWithInvitesScenario() { // 好友_邀請展開.png = friend3 + user
        parallel(
            userReq: api.fetchUserPublisher(),
            listReq: api.fetchFriend3Publisher()
        ) { [weak self] user, list in
            self?.headerUser = user
            self?.friends = list
            self?.state = .friendsWithInvites(collapsed: false)
        }
    }

    // MARK: - UI 行為
    func toggleInvitesCollapsed() {
        if case .friendsWithInvites(let c) = state {
            state = .friendsWithInvites(collapsed: !c)
        }
    }

    // 用於 TableView 資料源：姓名關鍵字過濾（規格 3）
    var filteredFriends: [Friend] {
        guard !searchQuery.isEmpty else { return friends }
        return friends.filter { $0.name.localizedStandardContains(searchQuery) }
    }

    // 下拉更新（加分）：依目前 state 重打相應 API
    func refresh() {
        switch state {
        case .empty:                        loadEmptyScenario()
        case .friendsOnly:                  loadFriendsOnlyScenario()
        case .friendsWithInvites:           loadFriendsWithInvitesScenario()
        }
    }
    
    // 讓外部可安全清空，維持 private(set) 封裝
    @MainActor
    func clearFriends() {
        friends.removeAll()
        // 視需要也可順便清空 headerUser 或搜尋字串
        // headerUser = nil
        // searchQuery = ""
    }
}

// MARK: - 合併規則（fid 去重、較新 updateDate 取勝）
extension FriendsViewModel {
    static func mergeFriends(_ all: [Friend]) -> [Friend] {
        // 1) 解析日期（支援 "yyyyMMdd" 與 "yyyy/MM/dd" 兩種）
        func parse(_ s: String) -> Date {
            let df1 = DateFormatter(); df1.locale = .init(identifier: "en_US_POSIX"); df1.dateFormat = "yyyyMMdd"
            let df2 = DateFormatter(); df2.locale = .init(identifier: "en_US_POSIX"); df2.dateFormat = "yyyy/MM/dd"
            return df1.date(from: s) ?? df2.date(from: s) ?? .distantPast
        }
        // 2) 新到舊排序 → 3) 以 fid 去重，保留第一個（也就是「較新」那筆）
        let sorted = all.sorted { parse($0.updateDate) > parse($1.updateDate) }
        var seen = Set<String>(), out: [Friend] = []
        for item in sorted where !seen.contains(item.fid) {
            seen.insert(item.fid)
            out.append(item)
        }
        return out
    }
}

// MARK: - 便利的「並行取數據」封裝（Combine）
private extension FriendsViewModel {
    func parallel<T, U>(
        userReq: AnyPublisher<T, Error>,
        listReq: AnyPublisher<U, Error>,
        complete: @escaping (T, U) -> Void
    ) {
        userReq.combineLatest(listReq)
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { _ in }, receiveValue: { complete($0, $1) })
            .store(in: &bag)
    }

    func parallel3<T, U, V>(
        userReq: AnyPublisher<T, Error>,
        f1Req: AnyPublisher<U, Error>,
        f2Req: AnyPublisher<V, Error>,
        complete: @escaping (T, U, V) -> Void
    ) {
        userReq.combineLatest(f1Req, f2Req)
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { _ in }, receiveValue: { complete($0, $1, $2) })
            .store(in: &bag)
    }
}
