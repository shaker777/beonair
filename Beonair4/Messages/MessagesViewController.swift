//
//  MessagesViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 19.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class MessagesViewController: UITableViewController {

    let vm = MessagesViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = vm.title
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.tableView.rowHeight = UITableView.automaticDimension
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return vm.messages.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if vm.mode == .speak {
            let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_message, for: indexPath) as! MessageCell
            let item = vm.messages[indexPath.row]
            cell.nameLabel?.text = item.name
            cell.messageLabel?.text = item.message
            return cell
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_message_my, for: indexPath) as! BaseTableViewCell
        let item = vm.messages[indexPath.row]
        cell.textLabel?.text = item.message
        return cell
    }
    
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            vm.deleteMessageAtIndex(indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .fade)
        }
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }

}
