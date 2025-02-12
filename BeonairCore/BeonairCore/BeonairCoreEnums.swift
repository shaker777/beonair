//
//  BeonairCoreEnums.swift
//  BeonairCore
//
//  Created by Alexander Troitsky on 23.07.2024.
//

import Foundation

// MARK: - Mode
public enum BeonairCoreMode:String, CaseIterable,Codable  {
    case listen,speak,translate, player
    
    public var displayName:String {
        switch self {
            case .listen:
                return String(localized: "Listen")
            case .speak:
                return String(localized: "Speak")
            case .translate:
                return String(localized: "Translate")
            case .player:
                return String(localized: "Player")
        }
    }
}

// MARK: - State
public enum BeonairCoreState:String, CaseIterable,Codable  {
    case ready,failed,connected,disconnected,wait,none
    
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
            case .none:
                return "None"
        }
    }
}

// MARK: - Change
public enum BeonairCoreChange:String, CaseIterable,Codable  {
    case streams,connection,options,listeners,controlData,log
    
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
            case .controlData:
                return "New control data recieved"
            case .log:
                return "New log message"
        }
    }
}

// MARK: - UDP mode
public enum BeonairCoreUDPMode:String, CaseIterable,Codable  {
    case control,audio
}

// MARK: - Control message type
public enum BeonairCoreControlDataType:String, CaseIterable,Codable  {
    case message,listener,interpreter,bye,end,votingData,finishedVotingResult,votingAnswer
    
    public var description:String {
        switch self {
            case .message:
                return "Message"
            case .listener:
                return "Listener"
            case .interpreter:
                return "Interpreter"
            case .bye:
                return "Bye"
            case .end:
                return "End"
            case .votingData:
                return "Voting data"
            case .finishedVotingResult:
                return "Finished voting result"
            case .votingAnswer:
                return "Voting answer"
        }
    }

}
