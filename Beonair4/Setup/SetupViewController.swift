//
//  SetupViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 01.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class SetupViewController: UITableViewController {
    
    let vm = SetupViewModel()
    
    @IBOutlet var startButton:UIButton?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.navigationBar.shadowImage = UIImage()
        tableView.backgroundColor = TintColors.tableBGColor

        self.tableView.register(BaseTableViewCell.self, forCellReuseIdentifier: vm.cellId)
        
        self.navigationItem.title = vm.mode.displayName
        
        setupView()
    }
    
    func setupView() {
        startButton?.layer.opacity = vm.mode == .listen ? 0 : 1
        
        if vm.mode == .listen {return}

        let font = UIFont.systemFont(ofSize: 24, weight: .bold)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font
        ]
        
        startButton?.tintColor = TintColors.blueColor

        startButton?.setAttributedTitle(NSAttributedString(string: vm.startButtonTitle.uppercased(), attributes: attributes), for: .normal)
        //startButton?.setAttributedTitle(NSAttributedString(string: vm.startButtonTitle.uppercased(), attributes: attributesHighlighted), for: .highlighted)
        
    }
    
    @IBAction func startAction() {
        print("startAction")
        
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
