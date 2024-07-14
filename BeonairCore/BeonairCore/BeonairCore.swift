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

// MARK: - Mode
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

// MARK: - State
public enum BeonairCoreState:String, CaseIterable,Codable  {
    case ready,failed,connected,disconnected, wait
    
    public var description:String {
        switch self {
            case .ready:
                return "Ready"
            case .connected:
                return "Connected"
            case .disconnected:
                return "Disconnected"
            case .failed:
                return "Failed"
            case .wait:
                return "Wait"
        }
    }
}

// MARK: - Change
public enum BeonairCoreChange:String, CaseIterable,Codable  {
    case streams,connection,listeners,message
    
    public var description:String {
        switch self {
            case .streams:
                return "Streams changed"
            case .connection:
                return "Connection changed"
            case .listeners:
                return "Listeners count changed"
            case .message:
                return "New message recieved"
        }
    }
}

// MARK: - Options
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

// MARK: - Message
public struct BeonairMessage {
    var name:String
    var message:String
    
    public init(name: String, message: String) {
        self.name = name
        self.message = message
    }
}

// MARK: - Singleton
@objc public class BeonairCore:NSObject {
    private let kBroadcastHost:NWEndpoint.Host = "228.227.226.225"
    
    private var legacyAPI:LegacyAPI?
    
    private var browserQ: NWBrowser? = nil
    private let serviceType = "_beonair._tcp"
    private var streams:[NWBrowser.Result] = []
    
    private var listenerQ: NWListener? = nil

    private let reachability = Reachability()!
    
    public var audioController:AudioController?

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
    
    public func sessionData() -> [String:Any]? {
        guard let legacyAPI = self.legacyAPI else {return nil}
        return legacyAPI.sessionSetupData as? [String:Any]
    }
    
    public var updateHandler:((_ change:BeonairCoreChange, _ value: Any)->Void)? = nil
    
    // MARK: Init
    public static var shared: BeonairCore = {
        let instance = BeonairCore()
        return instance
    }()

    private override init() {
        super.init()
        log("BeonairCore init")
        setupReachability()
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
    
    private func setupReachability () {
        reachability.whenReachable = { reachability in
            
            self.log("reachability whenReachable: \(reachability.connection)")
            
            if reachability.connection == .wifi {
                self.log("ON WiFi")
            } else {
                self.log("NO WiFi")
            }
        }
        reachability.whenUnreachable = { _ in
            self.log("reachability Unreachable!")
            if let handler = self.updateHandler { handler(.connection, BeonairCoreState.disconnected)}
        }
        
        do {
            try reachability.startNotifier()
        } catch {
            self.log("Unable to start notifier")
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
                    if !self.isOwnStream(result) {
                        if !self.streams.contains(result) {
                            self.streams.append(result)
                        }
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
            if self.mode == .translate {
                /*
                self.streams = self.streams.filter{service in
                    if let translatorService = self.listenerQ?.service {
                        return "\(service.endpoint)" != "\(translatorService)"
                    }
                    return true
                }
                 */
            }
            let streamNames = self.streams.map{self.nameForEndpoint($0.endpoint)}
            if let handler = self.updateHandler { handler(.streams, streamNames)}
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
    
    private func isOwnStream(_ stream:NWBrowser.Result) -> Bool {
        if case NWBrowser.Result.Metadata.bonjour(let txtRecord) = stream.metadata {
            if let setupDataEncrypted = txtRecord.dictionary["setup"],
               let setup = self.legacyAPI?.decryptData(setupDataEncrypted),
               let ip = setup["speaker"] as? String, let wip = legacyAPI?.localWiFiIPAddress() {
                    return ip == wip
            }
        }
        return false
    }
    
    public func stopBrowser() {
        if let browser = self.browserQ {
            browser.stateUpdateHandler = nil
            browser.cancel()
            self.browserQ = nil
            self.streams = []
            log("browser stopped")
        }
    }
    
    public func connectToStream(index:Int, localRecording:Bool) {
        if index < streams.count {
            let stream = self.streams[index]
            
            if case NWBrowser.Result.Metadata.bonjour(let txtRecord) = stream.metadata {
                if let setupDataEncrypted = txtRecord.dictionary["setup"] {
                    if let decrypted = self.legacyAPI?.decryptData(setupDataEncrypted) {
                        self.legacyAPI?.sessionSetupData = NSMutableDictionary.init(dictionary: decrypted)
                        self.legacyAPI?.sessionSetupData["localRecording"] = localRecording ? "1" : "0"
                        self.legacyAPI?.streamName = self.nameForEndpoint(stream.endpoint)
                        if let protected = decrypted["protected"] as? String {
                            if protected == "1" {
                                if let handler = self.updateHandler { handler(.connection, BeonairCoreState.wait)}
                            } else {
                                self.legacyAPI?.connect()
                            }
                        }
                    }
                }
            }
        }
    }
    
    public func startServer(name:String, options:BeonairOptions) {
        log("server will start")
        
        let setupData:NSMutableDictionary = NSMutableDictionary()
        setupData["localRecording"] = options.localRecording ? "1" : "0"
        setupData["allowRec"] = options.forbidRecording ? "0" : "1"
        setupData["protected"] = options.protected ? "1" : "0"
        setupData["passcode"] = options.passcode
        legacyAPI?.sessionSetupData = setupData
        legacyAPI?.streamName = name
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
                DispatchQueue.main.async {
                    if let handler = self.updateHandler { handler(.connection, BeonairCoreState.ready)}
                    self.startAudioController()
                }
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
            listener.stateUpdateHandler = nil
            listener.cancel()
            self.listenerQ = nil
        }
    }
    
    // MARK: Audio
    func startAudioController() {
        if self.audioController == nil {
            if let lRec = legacyAPI?.sessionSetupData["localRecording"] as? NSString, let rRec = legacyAPI?.sessionSetupData["allowRec"] as? NSString {
                self.audioController = AudioController.init(mode: self.mode.rawValue.uppercased(), withFilePath: audioFilePath(), withAllowLocalRecord: lRec.boolValue, withAllowRemoteRecord: rRec.boolValue)
                self.audioController?.audioControllerDelegate = self
                self.audioController?.start()
            }
        }
    }
    
    func stopAudioController() {
        self.audioController?.stop()
        self.audioController = nil
    }
    
    func audioFilePath() -> String? {
        guard let name = legacyAPI?.streamName else {return nil}
        
        let fileManager = FileManager.default
        let documentsUrl =  fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMddHHmmss"
        let timestamp = dateFormatter.string(from: Date())
        
        let filename = "Stream__\(name)_\(timestamp)"
        let dest = documentsUrl.appendingPathComponent(filename)
        
        return dest.path()
    }
    
    // MARK: Actions
    
    public func reset() {
        self.stopServer()
        self.stopBrowser()
        self.stopAudioController()
        self.legacyAPI?.closeConnections()
        self.legacyAPI = nil
    }
    
    public func validate(passcode:String) -> Bool {
        var result = false
        if let setup = sessionData(), let pass = setup["passcode"] as? String {
            result = passcode == pass
        }
        if result {
            self.legacyAPI?.connect()
        }
        return result
    }
    
    public func send(message:[String:Any]) {
        var processedMessage:[String:Any] = message
        processedMessage["id"] = "message"
        processedMessage.removeValue(forKey: "uid")
        processedMessage.removeValue(forKey: "isFavorite")
        processedMessage.removeValue(forKey: "timestamp")
        self.legacyAPI?.sendTextMessage(processedMessage)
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
    public func updateListenersCount(_ count: Int) {
        log("LegacyAPIDelegate updateListenersCount: \(count)")
        if let handler = self.updateHandler { handler(.listeners, count)}
    }
    public func updateConnectionStatus(_ status: Bool, error err: Error?) {
        log("LegacyAPIDelegate connectionStatus: \(status)")
        var state:BeonairCoreState = status ? .connected : .disconnected
        if let e = err {
            log(e.localizedDescription as Any)
            state = .failed
        }
        if let handler = self.updateHandler { handler(.connection, state)}
        if state == .connected {
            self.startAudioController()
        }
    }
    
    public func recieveUdpAudioData(_ audioData: Data!) {
        self.audioController?.recieveAudioData(audioData)
    }
    
    public func updateMessagesList(_ info: [AnyHashable : Any]!) {
        if let handler = self.updateHandler { handler(.message, info as Any)}
    }

}

extension BeonairCore:AudioControllerDelegate {
    public func sendUDP(_ audioData: Data!) {
        self.legacyAPI?.sendUdpAudioData(audioData)
    }
    
    
}
