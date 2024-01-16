//
//  FileModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 16.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

struct FileModel {
    var filePath:URL
    
    /*
    func dateFormatted() -> String {
        let dateFormatter = DateFormatter()
        //dateFormatter.dateFormat = "yyyy, MMM d, h:mm"
        dateFormatter.locale = Locale.autoupdatingCurrent
        dateFormatter.dateStyle = .long
        
        let calendar = Calendar.autoupdatingCurrent
        let components = calendar.dateComponents([.hour, .minute], from: self.date)
        return "\(dateFormatter.string(from: self.date)), \(components.hour):\(components.minute)"
        // return dateFormatter.string(from: self.date)
    }
    */
    
    func title() -> String {
        if let name = filePath.lastPathComponent.components(separatedBy: "__").last?.components(separatedBy: "_").first {
            return name
        }
        return "File"
    }
    
    func date() -> String {
        guard let dateString = filePath.lastPathComponent.components(separatedBy: "_").last?.components(separatedBy: "-").first else {
            return ""}
        let inputDateFormatter = DateFormatter()
        inputDateFormatter.dateFormat = "yyyyMMddHHmmss"
        guard let date = inputDateFormatter.date(from: dateString) else {return ""}
        
        let outputDateFormatter = DateFormatter()
        outputDateFormatter.locale = Locale.autoupdatingCurrent
        outputDateFormatter.dateStyle = .long
        outputDateFormatter.timeStyle = .short
        return outputDateFormatter.string(from: date)
    }
    
    func duration() -> String {
        if let secondsString = filePath.lastPathComponent.components(separatedBy: "-").last?.components(separatedBy: ".").first, let seconds = Int(secondsString) {
            return secondsToTimecode(seconds)
        }
        return ""
    }
}
