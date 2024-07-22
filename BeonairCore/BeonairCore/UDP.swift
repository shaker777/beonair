//
//  UDP.swift
//  BeonairCore
//
//  Created by Alexander Troitsky on 20.07.2024.
//

import Foundation
import Network

class UDP {
    // var connection: NWConnection
    var address: NWEndpoint.Host
    var port: NWEndpoint.Port
    public var dataRecievedHandler:((_ data: Data)->Void)? = nil
    public var portBindedHandler: ((_ port: Int) -> Void)? = nil
    
    var group:NWConnectionGroup?
        
    var resultHandler = NWConnection.SendCompletion.contentProcessed { NWError in
        guard NWError == nil else {
            print("ERROR! Error when data (Type: Data) sending. NWError: \n \(NWError!)")
            return
        }
        print("message sent!")
    }

    init?(address newAddress: String, port newPort: Int32) {
        guard let codedAddress = IPv4Address(newAddress),
            let codedPort = NWEndpoint.Port(rawValue: NWEndpoint.Port.RawValue(newPort)) else {
                print("Failed to create connection address")
                return nil
        }
        address = .ipv4(codedAddress)
        port = codedPort
        
        guard let multicast = try? NWMulticastGroup(for:
            [ .hostPort(host: address, port: port) ])
            else { print("ERROR init multicast")
                    return}
        
        group = NWConnectionGroup(with: multicast, using: .udp)
        
        group?.setReceiveHandler(maximumMessageSize: 16384, rejectOversizedMessages: true) { (message, content, isComplete) in
            print("Received message from \(String(describing: message.remoteEndpoint))")

            let sendContent = Data("ack".utf8)
            message.reply(content: sendContent)
        }
        
        group?.stateUpdateHandler = { (newState) in
            print("Group entered state \(String(describing: newState))")
        }
        group?.start(queue: .main)
        
        /*
        connection = NWConnection(host: address, port: port, using: .udp)
        connection.stateUpdateHandler = { newState in
            switch (newState) {
            case .ready:
                print("UDPServer State: Ready")
                if let innerEndpoint = self.connection.currentPath?.localEndpoint,
                   case .hostPort(let host, let port) = innerEndpoint, let handler = self.portBindedHandler {
                            print("Connected to", "\(host):\(port)")
                    handler(Int(port.rawValue))
                }
                let data = Data("Hello message".utf8)
                self.send(data)
                return
            case .setup:
                print("UDPServer State: Setup")
            case .cancelled:
                print("UDPServer State: Cancelled")
            case .preparing:
                print("UDPServer State: Preparing")
            default:
                print("UDPServer ERROR! State not defined!\n")
            }
        }
        connection.start(queue: .global())
        */
    }
    
    deinit {
        // connection.cancel()
        group?.cancel()
    }
    
    func send(_ data: Data) {
        /*
        self.connection.send(content: data, completion: self.resultHandler)
        self.connection.receiveMessage { data, context, isComplete, error in
            if let data = data, let handler = self.dataRecievedHandler {handler(data)}
        }
         */
        
        let groupSendContent = Data("helloAll".utf8)
        group?.send(content: groupSendContent) { error in (error)
            print("Send complete with error \(String(describing: error))")
        }
    }
}
