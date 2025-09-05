//
//  APIService.swift
//  KOKO_APP_Exercise
//
//  Created by Alexander Chen on 2025/9/3.
//

import Foundation
import Alamofire
import Combine

enum APIError: Error {
    case invalidURL
    case noData
}

final class APIService {
    static let shared = APIService()
    
    private init() {}
    
    // 使用者資料
    func fetchUser(completion: @escaping (Result<User, Error>) -> Void) {
        request("https://dimanyen.github.io/man.json", completion: completion)
    }
    
    // 好友列表1
    func fetchFriend1(completion: @escaping (Result<[Friend], Error>) -> Void) {
        requestList("https://dimanyen.github.io/friend1.json", completion: completion)
    }
    
    // 好友列表2
    func fetchFriend2(completion: @escaping (Result<[Friend], Error>) -> Void) {
        requestList("https://dimanyen.github.io/friend2.json", completion: completion)
    }
    
    // 含邀請
    func fetchFriend3(completion: @escaping (Result<[Friend], Error>) -> Void) {
        requestList("https://dimanyen.github.io/friend3.json", completion: completion)
    }
    
    // 無好友
    func fetchFriend4(completion: @escaping (Result<[Friend], Error>) -> Void) {
        requestList("https://dimanyen.github.io/friend4.json", completion: completion)
    }
    
    // 通用方法：單一 User
    private func request(_ url: String, completion: @escaping (Result<User, Error>) -> Void) {
        AF.request(url).responseDecodable(of: APIResponse<User>.self) { response in
            switch response.result {
            case .success(let result):
                guard let user = result.response.first else {
                    completion(.failure(APIError.noData)); return
                }
                completion(.success(user))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // 通用方法：好友列表
    private func requestList(_ url: String, completion: @escaping (Result<[Friend], Error>) -> Void) {
        AF.request(url).responseDecodable(of: APIResponse<Friend>.self) { response in
            switch response.result {
            case .success(let result):
                completion(.success(result.response))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}


extension APIService {
    // Publisher 版本（便於併發組裝）
    func fetchUserPublisher() -> AnyPublisher<User, Error> {
        AF.request("https://dimanyen.github.io/man.json")
            .publishDecodable(type: APIResponse<User>.self)
            .value()
            .tryMap { resp in
                guard let u = resp.response.first else { throw APIError.noData }
                return u
            }
            .eraseToAnyPublisher()
    }

    func fetchFriend1Publisher() -> AnyPublisher<[Friend], Error> {
        fetchList("https://dimanyen.github.io/friend1.json")
    }
    func fetchFriend2Publisher() -> AnyPublisher<[Friend], Error> {
        fetchList("https://dimanyen.github.io/friend2.json")
    }
    func fetchFriend3Publisher() -> AnyPublisher<[Friend], Error> {
        fetchList("https://dimanyen.github.io/friend3.json")
    }
    func fetchFriend4Publisher() -> AnyPublisher<[Friend], Error> {
        fetchList("https://dimanyen.github.io/friend4.json")
    }

    private func fetchList(_ url: String) -> AnyPublisher<[Friend], Error> {
        AF.request(url)
            .publishDecodable(type: APIResponse<Friend>.self)
            .value()
            .map(\.response)
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
}
