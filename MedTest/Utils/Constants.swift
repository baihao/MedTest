import UIKit

struct Constants {
    
    struct API {
        static let baseURL = "http://localhost:3000"
        static let healthEndpoint = "/health/test"
        static let loginEndpoint = "/login"
        static let checkTokenEndpoint = "/login/checkToken"
        static let workspaceEndpoint = "/workspace"
        static let labReportCountEndpoint = "/labreport/count"
        static let labReportEndpoint = "/labreport"
        static let labReportItemEndpoint = "/labreportitem"
        static let ocrDataEndpoint = "/ocrdata"
    }
    
    struct Keychain {
        static let service = "com.medtest.app"
        static let usernameKey = "username"
        static let tokenKey = "token"
    }
    
    struct UI {
        static let cornerRadius: CGFloat = 12
        static let buttonHeight: CGFloat = 50
        static let textFieldHeight: CGFloat = 50
        static let standardSpacing: CGFloat = 16
        static let smallSpacing: CGFloat = 8
        static let largeSpacing: CGFloat = 24
        static let extraLargeSpacing: CGFloat = 40
    }
    
    struct Colors {
        static let primary = UIColor.systemBlue
        static let secondary = UIColor.systemGray
        static let success = UIColor.systemGreen
        static let error = UIColor.systemRed
        static let warning = UIColor.systemOrange
        static let background = UIColor.systemBackground
        static let secondaryBackground = UIColor.systemGray6
        static let lightGray = UIColor.systemGray5
        static let border = UIColor.systemGray4
        static let text = UIColor.label
        static let secondaryText = UIColor.secondaryLabel
    }
    
    struct Fonts {
        static let title = UIFont.systemFont(ofSize: 28, weight: .bold)
        static let subtitle = UIFont.systemFont(ofSize: 16, weight: .regular)
        static let button = UIFont.systemFont(ofSize: 17, weight: .semibold)
        static let textField = UIFont.systemFont(ofSize: 17, weight: .regular)
        static let body = UIFont.systemFont(ofSize: 17, weight: .regular)
        static let caption = UIFont.systemFont(ofSize: 14, weight: .regular)
    }
}
