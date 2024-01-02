//
//  SettingsViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 26.12.2023.
//  Copyright © 2023 shaker@me.com. All rights reserved.
//

import UIKit

class SettingsViewController: UITableViewController {
    let vm = SettingsViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationItem.title = nil
        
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
    }
    
    /*
    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
