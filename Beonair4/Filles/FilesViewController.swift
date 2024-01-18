//
//  FilesViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 16.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class FilesViewController: UITableViewController {

    let vm = FilesViewModel()
    var selectedFileIndex = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationItem.title = vm.title
        
        self.navigationController?.navigationBar.shadowImage = UIImage()
        tableView.backgroundColor = TintColors.tableBGColor

    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return vm.files.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId, for: indexPath) as! FileCell

        cell.detailTextLabel?.textColor = TintColors.grayColor
        cell.detailTextLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        
        let file = vm.files[indexPath.row]
        cell.nameLabel?.text = file.title()
        cell.dateLabel?.text = file.date()
        cell.durationLabel?.text = file.duration()
        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        selectedFileIndex = indexPath.row
        print("didSelectRowAt selectedFileIndex: \(selectedFileIndex)")
        performSegue(withIdentifier: "audioPlayer", sender: self)
    }
    
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            vm.deleteFileAtIndex(indexPath.row)
            tableView.reloadSections(IndexSet(integer: 0), with: .automatic)
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "audioPlayer" {
            let navC = segue.destination
            if let audioVC = navC.children.first as? AudioViewController {
                audioVC.vm.isPlayer = true
                let file = vm.files[selectedFileIndex]
                print("prepare fileToPlay: \(file.title())")
                audioVC.vm.fileToPlay = file
            }
        }
    }

}
