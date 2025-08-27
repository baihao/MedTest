import Foundation

struct Workspace: Codable, Identifiable {
    let id: Int
    let name: String
    let userId: Int
    let createdAt: String
    let updatedAt: String
    var reportCount: Int = 0
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case userId
        case createdAt
        case updatedAt
        case reportCount
    }

    init(id: Int, name: String, userId: Int, createdAt: String, updatedAt: String, reportCount: Int = 0) {
        self.id = id
        self.name = name
        self.userId = userId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.reportCount = reportCount
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        userId = try container.decode(Int.self, forKey: .userId)
        createdAt = try container.decode(String.self, forKey: .createdAt)
        updatedAt = try container.decode(String.self, forKey: .updatedAt)
        reportCount = try container.decodeIfPresent(Int.self, forKey: .reportCount) ?? 0
    }
}

struct CreateWorkspaceRequest: Codable {
    let name: String
}

struct CreateWorkspaceResponse: Codable {
    let id: Int
    let name: String
    let userId: Int
    let createdAt: String
    let updatedAt: String
}

struct DeleteWorkspaceResponse: Codable {
    let id: Int
}
