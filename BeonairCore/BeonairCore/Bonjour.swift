//
//  Bonjour.swift
//  BeonairCore
//
//  Created by Alexander Troitsky on 14.07.2024.
//

import Foundation
import Network

class Bonjour {
    public var updateHandler:((_ change:BeonairCoreChange, _ value: Any?)->Void)? = nil
    
    public var streamName:String?
    
    private var legacyAPI = LegacyAPI()
    
    private let serviceType = "_beonair._tcp"
    
    private var browserQ: NWBrowser? = nil

    private var streams:[NWBrowser.Result] = []
    
    private var listenerQ: NWListener? = nil
        
    public var selectedStream:NWBrowser.Result?
        
    func log(_ value: Any?) {
        if let handler = self.updateHandler { handler(.log, value)}
    }
    
    public var mode: BeonairCoreMode = .listen {
        didSet {
            log("Bonjour set mode: \(mode)")

            log("LOCAL WIFI: \(NWInterface.InterfaceType.wifi.ipv4 ?? "")")
            if mode != .speak {
                self.startBrowser()
            }
        }
    }
    
    public func startBrowser() {
        let descriptor = NWBrowser.Descriptor.bonjourWithTXTRecord(type: serviceType, domain: "local.")
        let browser = NWBrowser(for: descriptor, using: .tcp)
        browser.stateUpdateHandler = { newState in
            // self.log("browser did change state, new: \(newState)")
        }
        browser.browseResultsChangedHandler = { updated, changes in
            // self.log("browser results did change:")
            for change in changes {
                switch change {
                case .added(let result):
                    if !self.streams.contains(result) && !self.isOwnStream(result) {
                        self.log("+ \(result.endpoint)")
                        self.streams.append(result)
                    }
                case .removed(let result):
                    if self.streams.contains(result) {
                        if let ind = self.streams.firstIndex(of: result) {
                            self.log("- \(result.endpoint)")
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
                self.streams = self.streams.filter{service in
                    if let translatorService = self.listenerQ?.service, let name = translatorService.name {
                        //print("nameForEndpoint: \(self.nameForEndpoint(service.endpoint))")
                        //print("translatorService.name: \(name)")
                        return "\(self.nameForEndpoint(service.endpoint))" != "\(name)"
                    }
                    return true
                }
            }
            let streamNames = self.streams.map{self.nameForEndpoint($0.endpoint)}
            // self.log("streamNames:")
            // self.log(streamNames)
            if let handler = self.updateHandler { handler(.streams, streamNames)}
        }
        browser.start(queue: .global(qos: .userInitiated))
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
               let setup = self.legacyAPI.decryptData(setupDataEncrypted),
               let ip = setup["speaker"] as? String, let wip = NWInterface.InterfaceType.wifi.ipv4 {
                //print("BANANA isOwnStream check")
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
    
    public func reconnect(localRecording:Bool) {
        print("tryReconnect")
        guard let ss = self.selectedStream else {return}
        
        var index:Int? = nil
        for (ind , element) in self.streams.enumerated() {
            if nameForEndpoint(element.endpoint) == nameForEndpoint(ss.endpoint) {
                index = ind
            }
        }
        
        if let ind = index {
            self.connectToStream(index: ind, localRecording: localRecording)
        }
    }
    
    public func connectToStream(index:Int, localRecording:Bool) {
        if index < streams.count {
            let stream = self.streams[index]
            self.streamName = self.nameForEndpoint(stream.endpoint)
            
            if case NWBrowser.Result.Metadata.bonjour(let txtRecord) = stream.metadata {
                if let setupDataEncrypted = txtRecord.dictionary["setup"],
                   let decrypted = self.legacyAPI.decryptData(setupDataEncrypted) as? NSDictionary {
                        print("Recieved setup:")
                        print(decrypted)
                        var options:BeonairOptions = setupToOptions(decrypted)
                        options.localRecording = options.forbidRecording ? false : localRecording
                        self.selectedStream = stream
                        if let handler = self.updateHandler { handler(.options, options)}
                }
            }
        }
    }
    
    public func startServer(name:String, options:BeonairOptions) {
        log("server will start")
        
        self.streamName = name
        
        let setupData = optionsToSetup(options)
        print(setupData)

        let txtData = legacyAPI.txtRecord(fromSetupData: setupData) as? [String: String]
        let rec:NWTXTRecord = NWTXTRecord(txtData!)
        guard let listener = try? NWListener(using: .tcp) else { return }
        listener.service = NWListener.Service(name: name, type: serviceType, domain: nil, txtRecord: rec)
        listener.serviceRegistrationUpdateHandler = { change in
            self.log(change)
        }
        listener.stateUpdateHandler = { newState in
            // self.log("bonjour server did change state, new: \(newState)")
            if newState == .ready {
                if let handler = self.updateHandler { handler(.connection, BeonairCoreState.ready)}
            }
        }
        listener.newConnectionHandler = { connection in
            connection.cancel()
        }
        listener.start(queue: .global(qos: .userInitiated))
        self.listenerQ = listener
    }
    
    public func stopServer() {
        if let listener = self.listenerQ {
            self.log("server will stop")
            listener.cancel()
            listener.stateUpdateHandler = nil
            self.listenerQ = nil
        }
    }
    
    func optionsToSetup(_ options : BeonairOptions) -> NSMutableDictionary {
        let setupData:NSMutableDictionary = NSMutableDictionary()
        setupData["allowRec"] = options.forbidRecording ? "0" : "1"
        setupData["protected"] = options.protected ? "1" : "0"
        setupData["passcode"] = options.passcode
        setupData["audio"] = "\(options.audio)"
        setupData["control"] = "\(options.control)"
        setupData["corp"] = options.corp ? "1" : "0"
        setupData["subStream"] = options.subStream ? "1" : "0"
        setupData["sampleRate"] = NSNumber.init(integerLiteral: options.sampleRate) //"\(options.sampleRate)"
        if let serv = options.server {
            setupData["server"] = serv
        } else {
            if let lip = NWInterface.InterfaceType.wifi.ipv4 {
                setupData["server"] = lip
            }
        }
        return setupData
    }
    
    func setupToOptions(_ setup : NSDictionary) -> BeonairOptions{
        let allowRecording = setup["allowRec"] as! NSString
        let protected = setup["protected"] as! NSString
        let passcode = setup["passcode"] as? NSString
        let audio = setup["audio"] as! NSString
        let control = setup["control"] as! NSString
        let sampleRate = setup["sampleRate"] as! NSNumber
        let corp = setup["corp"] as! NSString
        let subStream = setup["subStream"] as! NSString
        let server = setup["server"] as? NSString
        
        var options = BeonairOptions(localRecording: false, forbidRecording: !allowRecording.boolValue,
                                     protected: protected.boolValue)
        options.passcode = passcode as? String
        options.audio = audio.integerValue
        options.control = control.integerValue
        options.sampleRate = sampleRate.intValue
        options.corp = corp.boolValue
        options.subStream = subStream.boolValue
        options.server = server as? String
        return options
    }
}
