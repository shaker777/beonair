//
//  UDPClient.swift
//  BeonairCore
//
//  Created by Alexander Troitsky on 22.07.2024.
//

import Foundation
import Network

class UDPClient {
    let kBroadcastHost = "228.227.226.225" // NWEndpoint.Host // 228.227.226.225 224.0.0.251
    
    private var group:NWConnectionGroup?
    
    public var dataRecievedHandler:((_ data: Data)->Void)? = nil
    
    init?(port newPort: Int) {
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
                        print("Received message from: ", "\(host)")
            }
            print(message)
            if let d = data {
                print("Received data:")
                print(d)
            }
        }
        group?.stateUpdateHandler = { (newState) in
            print("Group entered state \(String(describing: newState))")
        }
        group?.start(queue: .global())
    }
    
    deinit {
        group?.cancel()
    }
    
    public func send(data:Data) {
        group?.send(content: data) { error in
            print("Send complete with error \(String(describing: error))")
        }
    }
}
