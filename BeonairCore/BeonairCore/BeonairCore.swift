//
//  BeonairCore.swift
//  BeonairCore
//
//  Created by Alexander Troitsky on 27.01.2024.
//

import Foundation
import UIKit
import AVFoundation

public enum BeonairCoreMode:String, CaseIterable,Codable  {
    case listen,speak,translate
    
    public var displayName:String {
        switch self {
        case .listen:
            return String(localized: "Listen")
        case .speak:
            return String(localized: "Speak")
        case .translate:
            return String(localized: "Translate")
        }
    }
}

@objc public protocol BeonairCoreDelegate:AnyObject {
    
}

@objc public class BeonairCore:NSObject {
    @objc public weak var delegate:BeonairCoreDelegate?

    @objc public var debug = false {
        didSet {
            print("BeonairCore debug: \(debug)")
        }
    }
    
    public var mode: BeonairCoreMode = .listen {
        didSet {
            log("Set mode: \(mode)")
        }
    }
    
    private var connection = Connect()
    
    // MARK: INIT
    @objc public static var shared: BeonairCore = {
        let instance = BeonairCore()

        return instance
    }()

    private override init() {
        super.init()
        log("BeonairCore init")
        connection.connectionDelegate = self
        //connection._mode = self.mode == 1 ? "SPEAK" : "TRANSLATE"
    }
    
    @objc public func version() -> String {
        let bundle = Bundle(for: BeonairCore.self)
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as! String
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as! String
        return "\(version).\(build)"
    }
    
    private func log(_ text:String) {
        if debug {
            print(text)
        }
    }
    
    // MARK: Microphone permission
    @objc public func requestMicrophoneAccess(completionHandler: @escaping (_ accessGranted: Bool) -> Void){
        switch AVAudioSession.sharedInstance().recordPermission{
            case .granted:
                completionHandler(true)
                break
            case .denied:
                showSettingsAlert(completionHandler)
                break
            case .undetermined:
                AVAudioSession.sharedInstance().requestRecordPermission({ (granted) in
                    if granted{
                        completionHandler(true)
                    }else{
                        DispatchQueue.main.async {
                            self.showSettingsAlert(completionHandler)
                        }
                    }
                })
                break
            @unknown default:
                break
            }
        }
        
        
        
        private func showSettingsAlert(_ completionHandler: @escaping (_ accessGranted: Bool) -> Void) {
            let bundle = Bundle(for: BeonairCore.self)
            let alert = UIAlertController(title: nil,
                                          message: NSLocalizedString("Require access to microphone to proceed. Would you like to open Settings and grant permission to Microphone?", bundle: bundle , comment: ""),
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: NSLocalizedString("Open Settings", bundle: bundle, comment: ""), style: .default) { action in
                completionHandler(false)
                if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                    if UIApplication.shared.canOpenURL(settingsUrl){
                        if #available(iOS 10.0, *) {
                            UIApplication.shared.open(settingsUrl)
                        } else {
                            UIApplication.shared.openURL(settingsUrl)
                        }
                    }
                }
            })
            alert.addAction(UIAlertAction(title: NSLocalizedString("Cancel", bundle: bundle, comment: ""), style: .cancel) { action in
                completionHandler(false)
            })
            
            alert.presentInKeyWindowPresentedController()
        }
    
    // MARK: Actions
    @objc public func startBrowser() {
        connection.startBrowser()
    }
    
    @objc public func startServer() {
        connection.startServer()
    }
}

extension BeonairCore:ConnectionDelegate {
    public func numberOfListeners() {
        let сount = connection.connectedSockets.count
        log("numberOfListeners: \(сount)")
    }
    
    public func updateServerList() {
        let сount = connection.serverList.count
        log("updateServerList: \(сount)")
    }
    
    public func connectionStatus() {
        let status = connection.connectStatus
        log("connectionStatus: \(status)")
    }
}
