//
//  SettingsViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 26.12.2023.
//  Copyright © 2023 shaker@me.com. All rights reserved.
//

import UIKit
import MessageUI

class SettingsViewController: UITableViewController {
    let vm = SettingsViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationItem.title = " "
        
        self.navigationController?.navigationBar.shadowImage = UIImage()
        tableView.backgroundColor = TintColors.tableBGColor

        self.tableView.register(BaseTableViewCell.self, forCellReuseIdentifier: vm.cellId)

        self.tableView.tableFooterView = SettingsFooterView(text: vm.footerText(), frame: CGRect(x: view.frame.origin.x, y: view.frame.origin.x, width: view.frame.width, height: 60.0))
    }
    
    @IBAction func closeView() {
        self.navigationController?.dismiss(animated: true)
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return vm.items.count
    }

    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId, for: indexPath)

        let item = vm.items[indexPath.row] as! String
        cell.textLabel?.text = item
        cell.textLabel?.font = .systemFont(ofSize: 22, weight: .medium)
        
        if indexPath.row < 2 {
            cell.accessoryType = .disclosureIndicator
        }

        return cell
    }
    
    // MARK: - Navigation
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        switch indexPath.row {
        case 0:
            performSegue(withIdentifier: "subscription", sender: self)
        case 1:
            performSegue(withIdentifier: "advanced", sender: self)
        case 2:
            supportAction()
        case 3:
            rateAction()
        case 4:
            if let cell = tableView.cellForRow(at: indexPath){
                shareAction(sender: cell)}
        default:
            return
        }
    }
    
    /*
    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    
    // MARK: - Actions
    
    func supportAction() {
        if MFMailComposeViewController.canSendMail() {
            let controller = MFMailComposeViewController()
            controller.setSubject("\(vm.appName()). Support")
            controller.setToRecipients(["support@speakermate.com"])
            controller.mailComposeDelegate = self
            controller.modalPresentationStyle = .formSheet
            self.present(controller, animated: true, completion: nil)
        }
    }
    
    func rateAction() {
        let openAppStoreForRating = "itms-apps://itunes.apple.com/app/id\(vm.appId())?action=write-review&mt=8"
        if let checkURL = URL(string: openAppStoreForRating) {
            UIApplication.shared.open(checkURL, options: [:], completionHandler: nil)
        }
    }
    
    func shareAction (sender:UITableViewCell) {
        let text = vm.appName() + ". " + NSLocalizedString("Voice streaming app for iOS", comment: "")
        let app_id = vm.appId()
        let url = URL(string: "https://itunes.apple.com/app/id\(app_id)?mt=8")
        let activityItems = [ text, url! ] as [Any]

        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        controller.excludedActivityTypes = [ UIActivity.ActivityType.airDrop]
        controller.setValue(vm.appName(), forKey: "Subject")
        
        if let popoverPresentationController = controller.popoverPresentationController {
            popoverPresentationController.sourceRect = sender.frame
            popoverPresentationController.sourceView = self.view
        }
        
        present(controller, animated: true)
    }

}

extension SettingsViewController: MFMailComposeViewControllerDelegate {
    func mailComposeController(_ controller: MFMailComposeViewController,
                               didFinishWith result: MFMailComposeResult, error: Error?) {
        dismiss(animated: true, completion: nil)
    }
}
