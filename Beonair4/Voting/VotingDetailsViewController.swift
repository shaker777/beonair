//
//  VotingDetailsController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 25.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class VotingDetailsController: UITableViewController {

    var vm = VotingDetailsViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = vm.title
        vm.setupData()
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return vm.sectionTitles.count
    }
    
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return vm.sectionTitles[section].uppercased()
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
            case 0:
                return vm.yesAnswers.count
            case 1:
                return vm.noAnswers.count
            case 2:
                return vm.abstainAnswers.count
            default:
                break
        }
        return 0
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId, for: indexPath)
        
        var items:[String] = []
        switch indexPath.section {
            case 0:
                items = vm.yesAnswers
            case 1:
                items = vm.noAnswers
            case 2:
                items = vm.abstainAnswers
            default:
                break
        }
        cell.textLabel?.text = items[indexPath.row]
        
        return cell
    }

    
}
