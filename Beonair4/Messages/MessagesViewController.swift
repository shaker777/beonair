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
    
    @IBOutlet var headerView:UIView?
    @IBOutlet var nameTextField:UITextField?
    @IBOutlet var messageTextView:UITextView?
    @IBOutlet var sendButton:PushButton?
        
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = vm.title
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.tableView.rowHeight = UITableView.automaticDimension
        self.hideKeyboardWhenTappedAround()
        
        if vm.mode == .speak {
            headerView?.removeFromSuperview()
            tableView.tableHeaderView = nil
        }
        
        vm.updateUI = self.refreshUI
        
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
        if vm.mode == .listen {
            nameTextField?.placeholder = vm.nameTextfieldPlaceholder
            nameTextField?.text = vm.userName
            messageTextView?.layer.cornerRadius = 4
            messageTextView?.layer.borderWidth = 0.5
            messageTextView?.layer.borderColor = UIColor.lightGray.cgColor
            
            let font = UIFont.systemFont(ofSize: 24, weight: .bold)
            let attributes: [NSAttributedString.Key: Any] = [.font: font]
            sendButton?.tintColor = TintColors.blueColor
            sendButton?.setAttributedTitle(NSAttributedString(string: vm.sendButtonTitle.uppercased(), attributes: attributes), for: .normal)
            
            updateSendButton()
        }
    }
    
    func refreshUI() {
        self.tableView?.reloadData()
    }
    
    @objc func toggleFavorites(sender:UIButton) {
        vm.favorites = !vm.favorites
        let imgName = vm.favorites ? "star.fill" : "star"
        sender.setImage(UIImage(systemName: imgName), for: .normal)
        tableView.reloadData()
    }
    
    @objc func toggleMessageFavorite(sender:UIButton) {
        if sender.tag >= vm.filteredMessages.count {return}
        let message = vm.filteredMessages[sender.tag]
        vm.toggleMessageFavorite(message.uid)
        tableView.reloadData()
    }
    
    func processTextFieldInput(_ textField:UITextField) {
        vm.userName = textField.text
        if self.nameTextField?.text != nil && (self.nameTextField!.text!.count > 0) {
            self.sendButton?.isEnabled = true
        } else {
            self.sendButton?.isEnabled = false
            vm.userName = nil
        }
        updateSendButton()
    }
    
    func updateSendButton() {
        sendButton?.isEnabled = vm.userName != nil && messageTextView?.text != nil && messageTextView!.text.count > 0
    }
    
    @IBAction func sendAction() {
        if let text = messageTextView?.text {
            vm.sendMessage(text)
            messageTextView?.text = nil
            updateSendButton() 
        }
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return vm.filteredMessages.count
    }
    
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch vm.mode {
            case .listen:
            return vm.filteredMessages.count > 0 ? NSLocalizedString("My messages", comment: "") : nil
            case .speak:
                return nil
            case .translate:
                return nil
        }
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
        let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_message_my, for: indexPath) as! MessageMyCell
        let item = vm.filteredMessages[indexPath.row]
        cell.messageLabel?.text = item.message
        return cell
    }
    
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let item = vm.filteredMessages[indexPath.row]
            vm.deleteMessage(item.uid)
        }
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }

}

extension MessagesViewController:UITextFieldDelegate {
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        textField.text = nil
        processTextFieldInput(textField)
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        processTextFieldInput(textField)
        textField.resignFirstResponder()
        return true
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        processTextFieldInput(textField)
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        processTextFieldInput(textField)
    }
    
    func textField(
        _ textField: UITextField,
        shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        processTextFieldInput(textField)
        return true
    }
}

extension MessagesViewController:UITextViewDelegate {
    func textView(
        _ textView: UITextView,
        shouldChangeTextIn range: NSRange,
        replacementText text: String
    ) -> Bool {
        self.updateSendButton()
        return true
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        self.updateSendButton()
    }
}
