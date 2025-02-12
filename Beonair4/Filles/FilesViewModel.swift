//
//  FillesViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 16.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation

class FilesViewModel:NSObject {
    
    override init () {
        super.init()
        load()
    }
    
    let cellId = "FileTableViewCell"
    let title = String(localized: "Saved data")

    var selectedFileIndex = 0
    
    func deleteFileAtIndex(_ index: Int) {
        let file = self.files[index]
        do {
            try FileManager.default.removeItem(at: file.fileURL)
            self.files.remove(at: index)
        } catch {
            print("Error deleting file: \(error)")
        }
    }
    
    var files: [FileModel] = []
    
    func load(){
        print(FileManager.default.urls(for: .documentDirectory) ?? "none")
        if let urls = FileManager.default.urls(for: .documentDirectory) {
            files = urls.map{FileModel.init(fileURL:$0)}
            files.sort {
                $0.date() > $1.date()
            }
        }
    }
    
}
