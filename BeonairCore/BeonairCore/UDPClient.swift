//
//  UDPClient.swift
//  BeonairCore
//
//  Created by Alexander Troitsky on 22.07.2024.
//

import Foundation
import Network

class UDPClient {
    let kBroadcastHost = "228.227.226.225" // 228.227.226.225 224.0.0.251
    
    private var group:NWConnectionGroup?
    private var mode:BeonairCoreUDPMode = .control
    private var legacyAPI = LegacyAPI()
    
    public var onReadyHandler:((_ ready: Bool)->Void)? = nil
    public var controlDataRecievedHandler:((_ data: [AnyHashable:Any])->Void)? = nil
    public var audioDataRecievedHandler:((_ data: Data)->Void)? = nil
    
    init?(port newPort: Int, mode: BeonairCoreUDPMode) {
        self.mode = mode
        self.localIP = NWInterface.InterfaceType.wifi.ipv4
        
        guard let codedAddress = IPv4Address(kBroadcastHost),
              let codedPort = NWEndpoint.Port(rawValue: NWEndpoint.Port.RawValue(newPort)) else {
                print("Failed to create connection address")
                return
        }
        let address: NWEndpoint.Host = .ipv4(codedAddress)
        let port: NWEndpoint.Port = codedPort
        
        guard let multicast = try? NWMulticastGroup(for:
            [ .hostPort(host: address, port: port) ])
            else { print("ERROR init multicast")
                    return}
        
        group = NWConnectionGroup(with: multicast, using: .udp)
        
        group?.setReceiveHandler(maximumMessageSize: Int.max) { message, data, b in
            
            var senderIP:NWEndpoint.Host? = nil
            if let remoteEndpoint = message.remoteEndpoint,
               case .hostPort(let host, _) = remoteEndpoint {
                senderIP = host
            }
            
            // print("Received message from: ", "\(senderIP ?? "NOPE")")
            
            guard let sIP = senderIP else {return}
            if self.selfIP("\(sIP)") {return}
            
            // print("Received message from: ", "\(sIP)")
            
            if let d = data {
                if self.mode == .control {
                    guard let recievedDataString = String(data: d, encoding: .utf8) else {return}
                    guard var decryptedData = self.legacyAPI.decryptData(recievedDataString) else {return}
                    decryptedData["ip"] = "\(sIP)"
                    print("Received message from: ", "\(sIP)")
                    print("decryptedData:")
                    print(decryptedData)
                    if let dh = self.controlDataRecievedHandler {dh(decryptedData)}
                } else {
                    let aData:NSMutableData = NSMutableData.init(data: d)
                    aData.replaceBytes(in: NSMakeRange(0, 12), withBytes: nil, length: 0)
                    if let dh = self.audioDataRecievedHandler {dh(aData as Data)}
                }
            }
        }
        group?.stateUpdateHandler = { (newState) in
            // print("Group entered state \(String(describing: newState))")
            if let sh = self.onReadyHandler {sh(newState == .ready)}
            
        }
        group?.start(queue: .global())
    }
    
    deinit {
        // group?.cancel()
    }
    
    private var localIP:String?
    
    private func selfIP(_ messageIP:String) -> Bool {
        if let lip = self.localIP {
            return messageIP == lip
        } else {
            self.localIP = NWInterface.InterfaceType.wifi.ipv4
        }
        return true
    }
    
    public func sendControlData(_ data:[AnyHashable:Any]) {
        if let dataPacket = self.legacyAPI.encryptData(data) {
            // print("sendControlData: \(data)")
            self.send(data: dataPacket)
        }
    }
    
    public func send(data:Data) {
        if self.mode == .control {
            group?.send(content: data) { error in 
                if (error != nil) {
                    print("Send error \(String(describing: error))")
                }
            }
        } else {
            let dataPacket = self.legacyAPI.packet(withAudioData: data)
            group?.send(content: dataPacket) { error in
                if (error != nil) {
                    print("Send error \(String(describing: error))")
                }
            }
        }
    }
    
    public func close(message:BeonairCoreControlDataType) {
        var info:[AnyHashable:Any] = [:]
        info["id"] = message.rawValue
        if let dataPacket = self.legacyAPI.encryptData(info) {
            group?.send(content: dataPacket) { error in
                if (error != nil) {
                    print("Send error \(String(describing: error))")}
                self.group?.cancel()
            }
        }
    }
}
