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

// MARK: - Singleton
@objc public class BeonairCore:NSObject {
        
    private var streams:[NWBrowser.Result] = []
    
    private let reachability = Reachability()
    
    private var bonjour:Bonjour?
    
    public var audioController:AudioController?
    
    private var connectedListeners:NSMutableSet = NSMutableSet()
    private var messages:NSMutableSet = NSMutableSet()
    private var votings:NSMutableSet = NSMutableSet()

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
    
    // Client
    private var clientOptions:BeonairOptions?
    private var client_control:UDPClient?
    private var client_audio:UDPClient?
    
    // Server
    private var serverOptions:BeonairOptions?
    private var server_control:UDPClient?
    private var server_audio:UDPClient?
    
    // MARK: Init

    public override init() {
        super.init()
        log("BeonairCore init. Version: \(version())")
        self.setupReachability()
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
                if let handler = self.updateHandler { handler(.connection, BeonairCoreState.connected)}
            } else {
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
    
    // MARK: Setup Bonjour
    private func setupBonjour() {
        bonjour = Bonjour()
        bonjour?.mode = self.mode
        bonjour?.updateHandler = {(change,value) in
            print("bonjour updateHandler change: \(change.description), value: \(value ?? "")")
            switch change {
                case .streams:
                    if let val = value as? [String], let handler = self.updateHandler {
                        DispatchQueue.main.async {
                            handler(.streams, val)
                        }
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
                default:
                    break

            }
        }
    }
    
    // MARK: Actions
    
    public func start(name:String, options:BeonairOptions) {
        if server_control != nil {return}
        self.serverOptions = options
        // log(options)
        
        if self.mode == .translate {
            self.serverOptions?.subStream = true
        }
        
        let control_port = Int.random(in: 5000..<60000)
        self.serverOptions?.control = control_port
        server_control = UDPClient(port: control_port, mode: .control)
        server_control?.onReadyHandler = {ready in
            if ready {
                self.log("server_control ready!")
                let audio_port = Int.random(in: 5000..<60000)
                self.serverOptions?.audio = audio_port
                self.server_audio = UDPClient(port: audio_port, mode: .audio)
                self.server_audio?.onReadyHandler = {ready in
                    if ready {
                        self.log("server_audio ready!")
                        if let clientOptions = self.clientOptions {
                            self.serverOptions?.server = clientOptions.server
                        }
                        self.bonjour?.startServer(name: name, options: self.serverOptions!)
                    }
                }
            }
        }
        server_control?.controlDataRecievedHandler = {data in
            guard let id = data["id"] as? String,
                  let type:BeonairCoreControlDataType = BeonairCoreControlDataType.init(rawValue: id),
                  let ip = data["ip"] as? String else {return}
            self.log("Recieved data type: \(type.description)")
            self.log(data)

            switch type {
                case .listener:
                    self.addListener(ip)
                    break
                case .message:
                    self.addMessage(data)
                    break
                case .votingAnswer:
                    self.addVotingAnswer(data)
                    break
                case .bye:
                    self.removeListener(ip)
                    break
                default:
                    break
            }
        }
    }
    
    func addMessage(_ data: Any) {
        DispatchQueue.main.async {
            if !self.messages.contains(data) {
                self.messages.add(data)
                if let handler = self.updateHandler { handler(.controlData, data as Any)}
            }
        }
    }
    
    func addVotingAnswer(_ data: Any) {
        DispatchQueue.main.async {
            if let handler = self.updateHandler { handler(.controlData, data as Any)}
        }
    }
    
    func addListener(_ ip:String) {
        DispatchQueue.main.async {
            if !self.connectedListeners.contains(ip) {
                self.connectedListeners.add(ip)
                if let handler = self.updateHandler { handler(.listeners, self.connectedListeners.count)}
            }
        }
    }
    
    func removeListener(_ ip:String) {
        DispatchQueue.main.async {
            if self.connectedListeners.contains(ip) {
                self.connectedListeners.remove(ip)
                if let handler = self.updateHandler { handler(.listeners, self.connectedListeners.count)}
            }
        }
    }
    
    public func connected () -> Bool {
        return self.client_control != nil && self.client_audio != nil && self.bonjour?.selectedStream != nil
    }
    
    public func started () -> Bool {
        if self.mode == .listen {
            return self.client_control != nil && self.client_audio != nil
        }
        return self.server_control != nil && self.server_audio != nil
    }
    
    public func reconnect(localRecording:Bool) {
        self.bonjour?.reconnect(localRecording:localRecording)
    }
    
    public func connect(index:Int, localRecording:Bool) {
        bonjour?.connectToStream(index: index, localRecording: localRecording)
    }
    
    public func reset() {
        bonjour?.stopServer()
        bonjour?.stopBrowser()
        bonjour?.selectedStream = nil
        bonjour = nil
        
        self.clientOptions = nil
        self.client_audio = nil
        self.client_control?.close(message: .bye)
        self.client_control = nil
        
        self.serverOptions = nil
        self.server_audio = nil
        self.server_control?.close(message: .end)
        self.server_control = nil
        
        self.stopAudioController()
    }
    
    public func validate(passcode:String) -> Bool {
        var result = false
        if let options = self.clientOptions, let pass = options.passcode {
            result = passcode == pass
        }
        if result {
            self.openClientUDPports()
        }
        return result
    }
    
    public func sendMessage(_ message:[String:Any]) {
        var processedMessage:[AnyHashable:Any] = message
        processedMessage.removeValue(forKey: "uid")
        processedMessage.removeValue(forKey: "isFavorite")
        processedMessage.removeValue(forKey: "timestamp")
        processedMessage.removeValue(forKey: "numberOfListeners")
        // processedMessage.removeValue(forKey: "isFinished")
        // processedMessage.removeValue(forKey: "answers")
        
        // log("sendMessage:")
        // log(processedMessage)
        if self.mode == .listen {
            client_control?.sendControlData(processedMessage)
        }
        if self.mode == .speak {
            server_control?.sendControlData(processedMessage)
        }
    }
    
    private func processRecievedOptions() {
        guard let options = self.clientOptions else {return}
        // print("processRecievedOptions:")
        // print(options)
        UserDefaults.standard.setValue(options.sampleRate, forKey: "sampleRate")
        UserDefaults.standard.synchronize()
        
        if options.protected {
            if let handler = self.updateHandler { handler(.connection, BeonairCoreState.wait)}
        } else {
            self.openClientUDPports()
        }
    }
    
    func openClientUDPports() {
        guard let options = self.clientOptions else {return}
        client_control = UDPClient(port: options.control, mode: .control)
        client_control?.onReadyHandler = {ready in
            if ready {
                self.log("client_control ready!")
                self.client_audio = UDPClient(port: options.audio, mode: .audio)
                self.client_audio?.onReadyHandler = {ready in
                    if ready {
                        self.log("client_audio ready!")
                        DispatchQueue.main.async {
                            self.startAudioController()
                            let state:BeonairCoreState = .ready
                            if let handler = self.updateHandler { handler(.connection, state)}
                        }
                    }
                }
                self.client_audio?.audioDataRecievedHandler = {data in
                    self.audioController?.recieveAudioData(data)
                }
                
                // Ping server
                if self.mode == .listen {
                    var message:[AnyHashable:Any] = [:]
                    let type:BeonairCoreControlDataType = .listener
                    message["id"] = type.rawValue
                    self.client_control?.sendControlData(message)
                }
                
                if self.mode == .translate {
                    //print("Connected to Speaker. Need start translate")
                }
            }
        }
        client_control?.controlDataRecievedHandler = {data in
            guard let id = data["id"] as? String, let type:BeonairCoreControlDataType = BeonairCoreControlDataType.init(rawValue: id) else {return}
            self.log("Recieved data type: \(type.description)")
            self.log(data)
            switch type {
                case .end:
                    self.client_control = nil
                    self.client_audio = nil
                    DispatchQueue.main.async {
                        self.stopAudioController()
                        let state:BeonairCoreState = .disconnected
                        if let handler = self.updateHandler { handler(.connection, state)}
                    }
                    if self.mode == .translate {
                        print("Speaker end. Need stop translate")
                    }
                    break
                case .votingData, .finishedVotingResult:
                    if self.mode == .listen {
                        if let handler = self.updateHandler { handler(.controlData, data)}
                    }
                    break
                default:
                    break
            }
        }
    }
    
    // MARK: Audio
    func startAudioController() {
        DispatchQueue.main.async {
            if self.audioController == nil {
                let options:BeonairOptions? = self.mode == .speak ? self.serverOptions : self.clientOptions
                guard let opt = options else {return}
                print("AudioController options:")
                print(opt)
                self.audioController = AudioController.init(mode: self.mode.rawValue.uppercased(), withFilePath: self.audioFilePath(), withAllowLocalRecord: opt.localRecording, withAllowRemoteRecord: !opt.forbidRecording)
                self.audioController?.audioControllerDelegate = self
                self.audioController?.start()
            }
        }
    }
    
    func saveAudioFile() {
                
        
    }
    
    func stopAudioController() {
        DispatchQueue.main.async {
            self.saveAudioFile()
            self.audioController?.closeAudioSession()
            self.audioController = nil
        }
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
        self.server_audio?.send(data: audioData)
    }
}
