//
//  SetupViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 01.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import UIKit
import BeonairCore

class SetupViewModel:NSObject {
    
    override init () {
        super.init()
        /*
        self.sessionOptions = SessionOptions()
        if let data = self.sessionOptions?.toDictionary() {
            let responseData = try! JSONSerialization.data(withJSONObject: data, options: .prettyPrinted)
            print(responseData.prettyPrintedJSONString)
        }
        */
        BeonairCore.shared.delegate = self
        print("Beonair core version: \(BeonairCore.shared.version())")
        BeonairCore.shared.debug = true
        BeonairCore.shared.mode = self.mode
        BeonairCore.shared.startBrowser()
    }
    
    let cellId_stream = "StreamCell"
    let cellId_switch = "SwitchCell"
    let cellId_files = "FilesCell"
    let cellId_textfield = "TextFieldCell"
    let cellId_wait = "WaitCell"
    
    let startButtonTitle = String(localized: "Start")
    
    var mode: BeonairCoreMode = .listen
    
    var sessionOptions:SessionOptions?
    
    var streamTitle: String? = UIDevice.current.name
    var passcode: String?
    var localReccording: Bool = false
    var forbidRecording: Bool = false
    var accessByPassccode: Bool = false
    
    var selectedStreamIndex = -1
    
    func validatePassword() -> Bool {
        return self.passcode == "123"
    }
    
    func reset() {
        passcode = nil
        localReccording = false
        forbidRecording = false
        accessByPassccode = false
        selectedStreamIndex = -1
    }
    
    func start(completion: @escaping (_ allow: Bool) -> Void) {
        BeonairCore.shared.requestMicrophoneAccess(completionHandler: {granted in
            if granted {
                BeonairCore.shared.startServer()
            }
            completion(granted)
        })
    }
    
    
    // MOCKUP
    
    var streams: [String] = {
        let items: [String] = ["Stream 1", "Stream 2"]
        return items
    }()
    
    var files: [Any] = {
        let items: [String] = ["File 1", "File 2", "File 3"]
        return items
    }()

}

enum SwitchType:Int, CaseIterable, Codable  {
    case localReccording,forbidRecording,accessByPasscode
}

extension SetupViewModel:BeonairCoreDelegate {
    
}
