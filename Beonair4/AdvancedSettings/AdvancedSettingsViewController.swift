//
//  AdvancedSettingsViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 03.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class AdvancedSettingsViewController: UITableViewController {

    let vm = AdvancedSettingsViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.navigationItem.title = vm.title
        
        self.navigationController?.navigationBar.shadowImage = UIImage()
        tableView.backgroundColor = TintColors.tableBGColor

        self.tableView.register(BaseTableViewCell.self, forCellReuseIdentifier: vm.cellId)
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

        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }

}
