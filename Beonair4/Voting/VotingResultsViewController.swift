//
//  VotingResultsViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 21.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class VotingResultsViewController: UITableViewController {

    let vm = VotingResultsViewModel()
    var selectedIndex = -1
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = vm.title
        self.tableView.rowHeight = UITableView.automaticDimension
        
        vm.updateUI = self.refreshUI
    }
    
    func refreshUI () {
        self.tableView?.reloadData()
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return vm.votings.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }

    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId, for: indexPath) as! VotingResultCell
        let item = vm.votings[indexPath.section]
        cell.setupWithData(item)
        cell.accessoryType = item.anonymous ? .none : .disclosureIndicator

        return cell
    }
    

    // MARK: - Navigation
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = vm.votings[indexPath.section]
        if !(item.anonymous) {
            selectedIndex = indexPath.section
            performSegue(withIdentifier: "votingDetail", sender: self)
        }
    }

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "votingDetail" {
            let item = vm.votings[selectedIndex]
            if let vc = segue.destination as? VotingDetailsController {
                vc.vm.voting = item
            }
        }
    }

}
