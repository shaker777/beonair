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
        setupView()
    }
    
    func setupView() {
        if vm.mode == .speak {
            let button = PushButton(type: .custom)
            button.setImage(UIImage(systemName: "star"), for: .normal)
            button.addTarget(self, action: #selector(toggleFavorites), for: .touchUpInside)
            button.frame = CGRect(x: 0, y: 0, width: 44, height: 44)
            button.tintColor = .label
            let barButton = UIBarButtonItem(customView: button)
            self.navigationItem.rightBarButtonItem = barButton
        }
    }
    
    @objc func toggleFavorites(sender:UIButton) {
        vm.favorites = !vm.favorites
        let imgName = vm.favorites ? "star.fill" : "star"
        sender.setImage(UIImage(systemName: imgName), for: .normal)
        tableView.reloadData()
    }
    
    @objc func toggleMessageFavorite(sender:UIButton) {
        if sender.tag >= vm.filteredMessages.count {return}
        var message = vm.filteredMessages[sender.tag]
        vm.toggleMessageFavorite(message.id)
        tableView.reloadData()
        //let imgName = messaage.isFavorite ? "star.fill" : "star"
        //sender.setImage(UIImage(systemName: imgName), for: .normal)
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return vm.filteredMessages.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if vm.mode == .speak {
            let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_message, for: indexPath) as! MessageCell
            let item = vm.filteredMessages[indexPath.row]
            cell.nameLabel?.text = item.name
            cell.messageLabel?.text = item.message
            cell.favoriteButton?.tag = indexPath.row
            cell.setupFavoriteButton(item.isFavorite)
            
            let button = PushButton(type: .custom)
            let imgName = item.isFavorite ? "star.fill" : "star"
            button.setImage(UIImage(systemName: imgName), for: .normal)
            button.tag = indexPath.row
            button.addTarget(self, action: #selector(toggleMessageFavorite), for: .touchUpInside)
            button.frame = CGRect(x: 0, y: 0, width: 44, height: 44)
            button.tintColor = item.isFavorite ? TintColors.yellowColor: TintColors.grayColor
            cell.accessoryView = button
            return cell
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_message_my, for: indexPath) as! BaseTableViewCell
        let item = vm.filteredMessages[indexPath.row]
        cell.textLabel?.text = item.message
        return cell
    }
    
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let item = vm.filteredMessages[indexPath.row]
            vm.deleteMessage(item.id)
            tableView.deleteRows(at: [indexPath], with: .fade)
        }
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }

}
