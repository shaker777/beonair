//
//  BeonairCore.swift
//  BeonairCore
//
//  Created by Alexander Troitsky on 27.01.2024.
//

import Foundation
import UIKit
import AVFoundation
import Network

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

public enum BeonairCoreState:String, CaseIterable,Codable  {
    case failed,ready,none
    
    public var description:String {
        switch self {
            case .none:
                return "BeonairCore state: None"
            case .ready:
                return "BeonairCore state: Ready"
            case .failed:
                return "BeonairCore state: Failed"
        }
    }
}

public struct BeonairOptions {
    var localRecording:Bool = false
    var forbidRecording:Bool = false
    var protected:Bool = false
    var passcode:String?
    
    public init(localRecording: Bool, forbidRecording: Bool, protected: Bool, passcode: String? = nil) {
        self.localRecording = localRecording
        self.forbidRecording = forbidRecording
        self.protected = protected
        self.passcode = passcode
    }
}

public protocol BeonairCoreDelegate:AnyObject {
    func updateStreamsList(streams:[String])
    func updateState(state:BeonairCoreState)
}

@objc public class BeonairCore:NSObject {
    public weak var delegate:BeonairCoreDelegate?
    private var legacyAPI:LegacyAPI?
    private var browserQ: NWBrowser? = nil
    var connection:NWConnection? = nil
    private let serviceType = "_beonair._tcp."
    private var streams:[NWBrowser.Result] = []
    
    var listenerQ: NWListener? = nil

    public var debug = false {
        didSet {
            print("BeonairCore debug: \(debug)")
        }
    }
    
    public var mode: BeonairCoreMode = .listen {
        didSet {
            log("BeonairCore set mode: \(mode)")
            legacyAPI = LegacyAPI()
            legacyAPI?.delegate = self
            legacyAPI?._mode = mode.rawValue.uppercased()
            if let wip = legacyAPI?.localWiFiIPAddress() {
                log("localWiFiIPAddress: \(wip)")
            }
            startBrowser()
        }
    }
    
    // MARK: Init
    public static var shared: BeonairCore = {
        let instance = BeonairCore()

        return instance
    }()

    private override init() {
        super.init()
        log("BeonairCore init")
    }
    
    // MARK: Debug
    public func version() -> String {
        let bundle = Bundle(for: BeonairCore.self)
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as! String
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as! String
        return "\(version).\(build)"
    }
    
    private func log(_ value:Any) {
        if debug {
            print(value)
        }
    }
    
    // MARK: Network
    public func startBrowser() {
        let descriptor = NWBrowser.Descriptor.bonjourWithTXTRecord(type: serviceType, domain: "local.")
        let browser = NWBrowser(for: descriptor, using: .tcp)
        browser.stateUpdateHandler = { newState in
            self.log("browser did change state, new: \(newState)")
        }
        browser.browseResultsChangedHandler = { updated, changes in
            self.log("browser results did change:")
            for change in changes {
                switch change {
                case .added(let result):
                    self.log("+ \(result.endpoint)")
                    if !self.streams.contains(result) {
                        self.streams.append(result)
                    }
                case .removed(let result):
                    self.log("- \(result.endpoint)")
                    if self.streams.contains(result) {
                        if let ind = self.streams.firstIndex(of: result) {
                            self.streams.remove(at: ind)
                        }
                    }
                case .changed(old: let old, new: let new, flags: _):
                    self.log("± \(old.endpoint) \(new.endpoint)")
                case .identical:
                    fallthrough
                @unknown default:
                    break
                }
            }
            let streamNames = self.streams.map{self.nameForEndpoint($0.endpoint)}
            self.delegate?.updateStreamsList(streams: streamNames)
        }
        browser.start(queue: .main)
        self.browserQ = browser
        log("browser started")
    }
    
    private func nameForEndpoint(_ endpoint: NWEndpoint) -> String {
        switch endpoint {
            case .service(let name, _, _ , _):
                return name
            default:
                return ""
        }
    }
    
    public func stopBrowser() {
        if let browser = self.browserQ {
            self.browserQ = nil
            browser.stateUpdateHandler = nil
            browser.cancel()
            log("browser stopped")
        }
    }
    
    public func connectToStream(index:Int) {
        if index < streams.count {
            let stream = self.streams[index]
            connect(stream)
        }
    }
    
    private func connect(_ result: NWBrowser.Result) {
        // Extract setup data
        if case NWBrowser.Result.Metadata.bonjour(let txtRecord) = result.metadata {
            if let setupDataEncrypted = txtRecord.dictionary["setup"] {
                if let decrypted = self.legacyAPI?.decryptData(setupDataEncrypted) {
                    self.log(decrypted)
                    self.legacyAPI?.sessionSetupData = NSMutableDictionary.init(dictionary: decrypted)
                    self.legacyAPI?.streamName = self.nameForEndpoint(result.endpoint)
                    self.legacyAPI?.connect()
                }
            }
        }
        
        /*
        let params: NWParameters = {
            let tcpOptions: NWProtocolTCP.Options = {
                let options = NWProtocolTCP.Options()
                options.connectionTimeout = 5
                return options
            }()
            let parames = NWParameters(tls: nil, tcp: tcpOptions)
            if let isOption = parames.defaultProtocolStack.internetProtocol as? NWProtocolIP.Options {
                isOption.version = .v4
            }
            return parames
        }()
        
        let con = NWConnection(to: result.endpoint, using: params)
        con.stateUpdateHandler = { state in
            switch state {
            case .ready:
                if let innerEndpoint = con.currentPath?.remoteEndpoint,
                   case .hostPort(let host, _ ) = innerEndpoint {
                    // print("Connected to", "\(host), port: \(port)")
                    if let ipString = "\(host)".components(separatedBy: "%").first {
                        self.log("Stream IP: \(ipString)")
                        self.legacyAPI?.sessionSetupData["speaker"] = ipString
                        self.legacyAPI?.connect()
                    }
                }
            default:
                break
            }
        }
        con.start(queue: .global())
        self.connection = con
        */
    }
    
    public func startServer(name:String, options:BeonairOptions) {
        log("server will start")
        
        let setupData:NSMutableDictionary = NSMutableDictionary()
        setupData["localRecording"] = options.localRecording ? 1 : 0
        setupData["allowRec"] = options.forbidRecording ? 0 : 1
        setupData["protected"] = options.protected ? 1 : 0
        setupData["passcode"] = options.passcode
        legacyAPI?.sessionSetupData = setupData
        legacyAPI?.setupSession()
        let txtData = legacyAPI?.txtRecordFromSetupData() as? [String: String]
        let rec:NWTXTRecord = NWTXTRecord(txtData!)
        guard let listener = try? NWListener(using: .tcp) else { return }
        listener.service = NWListener.Service(name: name, type: serviceType, domain: nil, txtRecord: rec)
        listener.serviceRegistrationUpdateHandler = { change in
            self.log(change)
        }
        listener.stateUpdateHandler = { newState in
            self.log("server did change state, new: \(newState)")
            if newState == .ready {
                self.delegate?.updateState(state: .ready)
            }
        }
        listener.newConnectionHandler = { connection in
            connection.cancel()
        }
        listener.start(queue: .main)
        self.listenerQ = listener
    }
    
    public func stopServer() {
        if let listener = self.listenerQ {
            self.log("server will stop")
            self.listenerQ = nil
            listener.stateUpdateHandler = nil
            listener.cancel()
        }
    }
    
    // MARK: Actions
    
    public func reset() {
        self.stopBrowser()
        self.connection?.cancel()
        self.connection = nil
        self.stopServer()
        //connection?.stopServer()
//        connection?.disconnect()
//        connection?.closeByUser()
//        connection?.restoreConnection = false
//        connection?.reconnectTimer?.invalidate()
//        connection?.activeSession = false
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
}

extension BeonairCore:LegacyAPIDelegate {
    public func numberOfListeners() {
        guard let connection = self.legacyAPI else {return}
        let сount = connection.connectedSockets.count
        log("ConnectionDelegate numberOfListeners: \(сount)")
    }
    
    public func updateServerList() {
        guard let connection = self.legacyAPI else {return}
        log("ConnectionDelegate updateServerList:")
        log(connection.serverList as Any)
    }
    
    public func connectionStatus() {
        guard let connection = self.legacyAPI else {return}
        let status = connection.connectStatus
        log("ConnectionDelegate connectionStatus: \(status)")
        log(connection.sessionSetupData as Any)
        self.delegate?.updateState(state: status ? .ready : .failed)
    }
    
    public func updateWiFiStatus(_ connected: Bool) {
        log("ConnectionDelegate updateWiFiStatus: \(connected)")
    }

}
