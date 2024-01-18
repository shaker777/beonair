//
//  FillesViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 16.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class FilesViewModel {
    let cellId = "FileTableViewCell"
    let title = NSLocalizedString("Saved data", comment: "")

    var selectedFileIndex = 0
    
    func deleteFileAtIndex(_ index: Int) {
        self.files.remove(at: index)
    }
    
    func share() {
        
    }
    
    // MOCKUP
    
    var files: [FileModel] = {
        let f1 = FileModel.init(fileURL: URL.init(string:"documents/Stream__iPhone 15_20240115215756-33.wav")!)
        let f2 = FileModel.init(fileURL: URL.init(string:"documents/Stream__Lecture about enything by world long days go_20240112215756-126.wav")!)
        let f3 = FileModel.init(fileURL: URL.init(string:"documents/Stream__Long stream_20240107165756-8274.wav")!)
        return [f1, f2, f3]
    }()
}
