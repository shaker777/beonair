//
//  SubscriptionViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 03.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class SubscriptionViewController: UITableViewController, Loadable {
    
    @IBOutlet var footerView:UIView?
    
    @IBOutlet var headerLabel:UILabel?
    @IBOutlet var manageButton:UIButton?
    
    @IBOutlet var termsButton:UIButton?
    @IBOutlet var privacyButton:UIButton?
    
    var modal:Bool = false

    let vm = SubscriptionViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationItem.title = vm.title
        
        self.navigationController?.navigationBar.shadowImage = UIImage()
        tableView.backgroundColor = TintColors.tableBGColor
        tableView.rowHeight = UITableView.automaticDimension
        // tableView.estimatedRowHeight = 300
        
        vm.updateUI = self.refreshUI
        
        self.showHUD(mode: .progress, autoHide: false, text: nil)
        
        self.termsButton?.setTitle(vm.termsTitle, for: .normal)
        self.privacyButton?.setTitle(vm.privacyTitle, for: .normal)
        
        vm.getProducts()
        
        if modal {
            let closeButton = UIBarButtonItem.init(image: UIImage(systemName: "xmark"), style: .plain, target: self, action: #selector(closeAction))
            self.navigationItem.rightBarButtonItem = closeButton;
        }
    }
    
    func refreshUI() {
        DispatchQueue.main.async {
            self.hideHUD()
            self.tableView.reloadData()
        }
    }
    
    @objc func closeAction() {
        self.navigationController?.dismiss(animated: true)
    }
    
    func openManageSubscriptionsLink() {
        openURL("itmss://buy.itunes.apple.com/WebObjects/MZFinance.woa/wa/manageSubscriptions")
    }

    @IBAction func openPrivacyPolicyLink() {
        openURL("http://beonairapp.com/privacy.html")
    }

    @IBAction func openTermsOfUseLink() {
        openURL("http://beonairapp.com/terms.html")
    }
    
    func openURL(_ string:String) {
        if let url = URL.init(string: string) {
            UIApplication.shared.open(url)
        }
    }

    // MARK: - Table view data source
    
    override func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
            return UITableView.automaticDimension
        }

    override func numberOfSections(in tableView: UITableView) -> Int {
        return vm.numberOfSection()
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return vm.numberOfRowsInSection(section)
    }
    
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return vm.sectionTitle(section)
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section > 0 && indexPath.section < 3 {
            let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellProduct, for: indexPath) as! BaseTableViewCell
            cell.textLabel?.font = .systemFont(ofSize: 18, weight: .medium)
            cell.detailTextLabel?.font = .systemFont(ofSize: 18, weight: .medium)
            
            let ind = indexPath.section == 1 ? indexPath.row : indexPath.row + 1
            let product = vm.products[ind]
            cell.textLabel?.text = product.title
            cell.textLabel?.font = .systemFont(ofSize: 18, weight: .medium)
            cell.detailTextLabel?.text = product.price
            cell.detailTextLabel?.font = .systemFont(ofSize: 18, weight: .medium)
            return cell
        }
        
        let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellText, for: indexPath) as! BaseTableViewCell
        cell.selectionStyle = ((indexPath.section == 0 && indexPath.row == 0) || indexPath.section == 4) ? .none : .default
        let fontSize: CGFloat = ((indexPath.section == 0 && indexPath.row == 0) || indexPath.section == 4) ? 14 : 18
        let fontWeight:UIFont.Weight = (indexPath.section == 0 && indexPath.row == 1) || indexPath.section == 3 ? .medium : .regular
        cell.textLabel?.font = .systemFont(ofSize: fontSize, weight: fontWeight)
        
        var text = ""
        if indexPath.section == 0 {
            if indexPath.row == 0  {
                text = vm.topTitle()
            }
            if indexPath.row == 1  {
                text = vm.manageButtonTitle
            }
        }
        if indexPath.section == 3 {
            text = vm.restoreButtonTitle
        }
        if indexPath.section == 4 {
            text = vm.aboutTitle()
        }
        cell.textLabel?.text = text
        
        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath.section == 0 && indexPath.row == 1 {
            openManageSubscriptionsLink()
        }
        if indexPath.section > 0 && indexPath.section < 3 {
            self.showHUD(mode: .progress, autoHide: false, text: nil)
            let ind = indexPath.section == 1 ? indexPath.row : indexPath.row + 1
            let product = vm.products[ind]
            vm.buyAction(productId: product.id)
        }
        if indexPath.section == 3 {
            self.showHUD(mode: .progress, autoHide: false, text: nil)
            vm.restoreAction()
        }
    }

}
