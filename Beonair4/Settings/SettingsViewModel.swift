//
//  SettingsViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 01.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class SettingsViewModel {
    
    let cellId = "SettingsTableViewCell"
    
    func appName() -> String {
        return Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as! String
    }
    
    func appId() -> String {
        return "1255105799"
    }
    
    func appVersion () -> String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as! String
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as! String
        return "\(version).\(build)"
    }
    
    func appCopyright () -> String {
        return "\u{00A9} 2024 Speakermate OU"
    }
    
    func footerText () -> String {
        return "\(appName()) \(appVersion()) \(appCopyright())"
    }
    
    var items: [Any] = {
        let items: [String] = [
            NSLocalizedString("Subscription", comment: ""),
            NSLocalizedString("Advanced settings", comment: ""),
            NSLocalizedString("Support", comment: ""),
            NSLocalizedString("Rate in the App Store", comment: ""),
            NSLocalizedString("Share", comment: "")
        ]
        return items
    }()
}
