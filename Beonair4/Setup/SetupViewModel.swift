//
//  SetupViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 01.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import UIKit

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
    }
    
    let cellId_stream = "StreamCell"
    let cellId_switch = "SwitchCell"
    let cellId_files = "FilesCell"
    let cellId_textfield = "TextFieldCell"
    let cellId_wait = "WaitCell"
    
    let startButtonTitle = NSLocalizedString("Start", comment: "")
    
    var mode: Mode = .listen
    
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
