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
    }
    
    let cellId_stream = "StreamCell"
    let cellId_switch = "SwitchCell"
    let cellId_files = "FilesCell"
    let cellId_textfield = "TextFieldCell"
    let cellId_wait = "WaitCell"
    
    let startButtonTitle = String(localized: "Start")
    
    var mode: BeonairCoreMode = .listen {
        didSet {
            BeonairCore.shared.mode = mode
        }
    }
    
    var streams: [String] = []
    
    // UI callbacks
    var updateUI:(()->())? = nil
    var showAudioView:(()->())? = nil
    var showPasswordAlert:(()->())? = nil
        
    var streamTitle: String? = UIDevice.current.name
    var passcode: String?
    var localReccording: Bool = false
    var forbidRecording: Bool = false
    var accessByPassccode: Bool = false
    
    var selectedStreamIndex = -1
    
    func validatePassword() -> Bool {
        if let pass = self.passcode {
            return BeonairCore.shared.validate(passcode: pass)
        }
        return false
    }
    
    func reset() {
        passcode = nil
        localReccording = false
        forbidRecording = false
        accessByPassccode = false
        selectedStreamIndex = -1
        BeonairCore.shared.reset()
        let currentMode = mode
        mode = currentMode
    }
    
    func close() {
        BeonairCore.shared.reset()
    }
    
    func connectToStream(index:Int) {
        BeonairCore.shared.connectToStream(index: index)
    }
    
    func start(completion: @escaping (_ allow: Bool) -> Void) {
        BeonairCore.shared.requestMicrophoneAccess(completionHandler: {granted in
            if granted {
                if let title = self.streamTitle {
                    let options:BeonairOptions = BeonairOptions(localRecording: self.localReccording, forbidRecording: self.forbidRecording, protected: self.accessByPassccode, passcode: self.passcode)
                    BeonairCore.shared.startServer(name: title, options: options)
                }
            }
            completion(granted)
        })
    }
    
    
    // MOCKUP
    
    var files: [Any] = {
        let items: [String] = ["File 1", "File 2", "File 3"]
        return items
    }()

}

enum SwitchType:Int, CaseIterable, Codable  {
    case localReccording,forbidRecording,accessByPasscode
}

extension SetupViewModel:BeonairCoreDelegate {
    func updateListeners(count: Int) {
        print("BeonairCoreDelegate Listeners count: \(count)")
    }
    
    func updateState(state: BeonairCoreState) {
        print("SetupViewModel updateState: \(state.description)")
        switch state {
        case .connected:
            if let callback = self.showAudioView{callback()}
        case .disconnected:
            print("BeonairCoreState disconnected")
        case .failed:
            print("BeonairCoreState failed")
        case .wait:
            print("BeonairCoreState wait")
            if let callback = self.showPasswordAlert{callback()}
        }
    }
    
    func updateStreamsList(streams: [String]) {
        self.streams = streams
        if let callback = self.updateUI {callback()}
    }
}
