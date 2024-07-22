//
//  UDPClient.swift
//  BeonairCore
//
//  Created by Alexander Troitsky on 22.07.2024.
//

import Foundation
import Network

public enum UDPClientMode:String, CaseIterable,Codable  {
    case control,audio
}

class UDPClient {
    let kBroadcastHost = "228.227.226.225" // 228.227.226.225 224.0.0.251
    
    private var group:NWConnectionGroup?
    private var mode:UDPClientMode = .control
    private var legacyAPI = LegacyAPI()
    
    public var onReadyHandler:((_ ready: Bool)->Void)? = nil
    public var controlDataRecievedHandler:((_ data: Data)->Void)? = nil
    public var audioDataRecievedHandler:((_ data: Data)->Void)? = nil
    
    init?(port newPort: Int, mode: UDPClientMode) {
        self.mode = mode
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
            if let remoteEndpoint = message.remoteEndpoint,
               case .hostPort(let host, _) = remoteEndpoint {
                //print("Received message from: ", "\(host)")
                if self.selfIP("\(host)") {return}
            }
            
            if let d = data {
                // print("Received data:")
                // print(d)
                if self.mode == .control {
                    if let dh = self.controlDataRecievedHandler {dh(d)}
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
        
        self.localIP = NWInterface.InterfaceType.wifi.ipv4
    }
    
    deinit {
        group?.cancel()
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
    
    public func send(data:Data) {
        group?.send(content: data) { error in
            print("Send complete with error \(String(describing: error))")
        }
    }
}
