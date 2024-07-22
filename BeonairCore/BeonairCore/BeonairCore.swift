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
    case streams,connection,options,listeners,message,log
    
    public var description:String {
        switch self {
            case .streams:
                return "Streams changed"
            case .connection:
                return "Connection changed"
            case .options:
                return "Options recieved"
            case .listeners:
                return "Listeners count changed"
            case .message:
                return "New message recieved"
            case .log:
                return "New log message"
        }
    }
}

// MARK: - Options
public struct BeonairOptions {
    var localRecording:Bool = false
    var forbidRecording:Bool = false
    var protected:Bool = false
    var passcode:String? = nil
    var audio:Int = 0
    var control:Int = 0
    var server:String? = nil
    var corp:Bool = true
    var sampleRate:Int = 16000
    var subStream:Bool = false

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
        
    private var streams:[NWBrowser.Result] = []
    
    private let reachability = Reachability()
    
    private var bonjour:Bonjour?
    
    public var audioController:AudioController?

    public var debug = false {
        didSet {
            print("BeonairCore debug: \(debug)")
        }
    }
    
    public var mode: BeonairCoreMode = .listen {
        didSet {
            log("BeonairCore set mode: \(mode)")
            setupBonjour()
        }
    }
    
    public var updateHandler:((_ change:BeonairCoreChange, _ value: Any)->Void)? = nil
    
    private var serverOptions:BeonairOptions?
    private var clientOptions:BeonairOptions?
    
    private var client_control:UDPClient?
    private var client_audio:UDPClient?
    
    private func setupBonjour() {
        bonjour = Bonjour()
        bonjour?.mode = mode
        bonjour?.updateHandler = {(change,value) in
            print("bonjour updateHandler change: \(change.description), value: \(value ?? "")")
            switch change {
                case .streams:
                    if let val = value as? [String], let handler = self.updateHandler {
                        handler(.streams, val)
                    }
                case .connection:
                    if let val = value as? BeonairCoreState, let handler = self.updateHandler {
                        handler(.connection, val)
                        if val == .ready {
                            DispatchQueue.main.async {
                                self.startAudioController()
                            }
                        }
                    }
                case .options:
                    if let val = value as? BeonairOptions {
                        if self.mode != .speak {
                            self.clientOptions = val
                            self.processRecievedOptions()
                        }
                    }
                case .log:
                    self.log(value)
                case .listeners:
                    break
                case .message:
                    break
            }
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
        setupReachability()
    }
    
    // MARK: Debug
    public func version() -> String {
        let bundle = Bundle(for: BeonairCore.self)
        let version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as! String
        let build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as! String
        return "\(version).\(build)"
    }
    
    private func log(_ value:Any?) {
        if debug {
            print(value ?? "")
        }
    }

    // MARK: Reachability
    private func setupReachability () {
        reachability?.whenReachable = { reachability in
            self.log("reachability whenReachable: \(reachability.connection)")
            
            if reachability.connection == .wifi {
                self.log("ON WiFi")
            } else {
                self.log("NO WiFi")
                if let handler = self.updateHandler { handler(.connection, BeonairCoreState.disconnected)}
            }
        }
        reachability?.whenUnreachable = { _ in
            self.log("reachability Unreachable!")
            if let handler = self.updateHandler { handler(.connection, BeonairCoreState.disconnected)}
        }
        
        do {
            try reachability?.startNotifier()
        } catch {
            self.log("Unable to start reachability notifier")
        }
    }
    
    // MARK: Actions
    
    public func start(name:String, options:BeonairOptions) {
        self.serverOptions = options
        /*
        let p = 12345
        let udpServer = UDP(address: kBroadcastHost, port: Int32(p))
        udpServer?.portBindedHandler = {port in
            print("banana port: \(port)")
            self.serverOptions?.control = port
            // self.serverOptions?.audio = 0
            self.bonjour?.startServer(name: name, options: self.serverOptions!)
        }
        */
    }
    
    public func connect(index:Int, localRecording:Bool) {
        bonjour?.connectToStream(index: index, localRecording: localRecording)
    }
    
    public func reset() {
        bonjour?.stopServer()
        bonjour?.stopBrowser()
        bonjour = nil
        self.clientOptions = nil
        self.serverOptions = nil
        self.client_audio = nil
        self.client_control = nil
        self.stopAudioController()
    }
    
    public func validate(passcode:String) -> Bool {
        var result = false
        if let options = self.clientOptions, let pass = options.passcode {
            result = passcode == pass
        }
        if result {
            print("need start udp after paas valid")
        }
        return result
    }
    
    public func send(message:[String:Any]) {
        var processedMessage:[String:Any] = message
        processedMessage["id"] = "message"
        processedMessage.removeValue(forKey: "uid")
        processedMessage.removeValue(forKey: "isFavorite")
        processedMessage.removeValue(forKey: "timestamp")
        // self.legacyAPI?.sendTextMessage(processedMessage)
        if self.mode == .listen {
            let groupSendContent = Data("helloAll".utf8)
            client_control?.send(data: groupSendContent)
        }
    }
    
    private func processRecievedOptions() {
        guard let options = self.clientOptions else {return}
        
        if options.protected {
            if let handler = self.updateHandler { handler(.connection, BeonairCoreState.wait)}
        } else {
            client_control = UDPClient(port: options.control, mode: .control)
            client_control?.onReadyHandler = {ready in
                if ready {
                    self.log("client_control ready!")
                }
            }
            client_audio = UDPClient(port: options.audio, mode: .audio)
            client_audio?.onReadyHandler = {ready in
                if ready {
                    self.log("client_audio ready!")
                }
            }
            client_audio?.audioDataRecievedHandler = {data in
                self.audioController?.recieveAudioData(data)
            }
            
            DispatchQueue.main.async {
                self.startAudioController()
                var state:BeonairCoreState = .connected
                if let handler = self.updateHandler { handler(.connection, state)}
            }
        }
    }
    
    // MARK: Audio
    func startAudioController() {
        if self.audioController == nil {
            let options:BeonairOptions? = self.mode == .speak ? self.serverOptions : self.clientOptions
            guard let opt = options else {return}
            print(opt)
            self.audioController = AudioController.init(mode: self.mode.rawValue.uppercased(), withFilePath: audioFilePath(), withAllowLocalRecord: opt.localRecording, withAllowRemoteRecord: !opt.forbidRecording)
            self.audioController?.audioControllerDelegate = self
            self.audioController?.start()
        }
    }
    
    func stopAudioController() {
        self.audioController?.stop()
        self.audioController = nil
    }
    
    func audioFilePath() -> String? {
        guard let name = bonjour?.streamName else {return nil}
        
        let fileManager = FileManager.default
        let documentsUrl =  fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMddHHmmss"
        let timestamp = dateFormatter.string(from: Date())
        
        let filename = "Stream__\(name)_\(timestamp)"
        let dest = documentsUrl.appendingPathComponent(filename)
        
        return dest.path()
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

extension BeonairCore:AudioControllerDelegate {
    public func sendUDP(_ audioData: Data!) {
        // self.legacyAPI?.sendUdpAudioData(audioData)
    }
}

/*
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
*/
