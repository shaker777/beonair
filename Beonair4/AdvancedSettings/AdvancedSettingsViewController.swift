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
    
    @IBOutlet var resetButton:UIButton?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.navigationItem.title = vm.title
        
        self.navigationController?.navigationBar.shadowImage = UIImage()
        tableView.backgroundColor = TintColors.tableBGColor

        self.tableView.sectionHeaderHeight = UITableView.automaticDimension
        
        self.hideKeyboardWhenTappedAround()
        
        setupView()
    }
    
    func setupView() {
        let font = UIFont.systemFont(ofSize: 24, weight: .bold)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font
        ]
        
        resetButton?.tintColor = TintColors.blueColor
        resetButton?.setAttributedTitle(NSAttributedString(string: vm.resetButtonTitle.uppercased(), attributes: attributes), for: .normal)
    }
    
    @IBAction func resetAction() {
        vm.reset()
        tableView.reloadData()
    }
    
    @IBAction func switchAction(sender:UISwitch) {
        vm.sampleRate = sender.isOn ? 16000 : 8000
        tableView.reloadData()
    }
    
    @IBAction func stepAction(sender:UIStepper) {
        if sender.tag == 0 {
            vm.ttl = (sender.value) as NSNumber
        } else {
            vm.bufferSize = (sender.value) as NSNumber
        }
        tableView.reloadData()
    }
    
    func processTextFieldInput(_ textField:UITextField) {
        switch textField.tag {
            case 0:
                vm.broadcastHost = textField.text
            case 1:
                if let text = textField.text, let myInteger = Int(text) {
                    vm.audioPort = NSNumber(value:myInteger)
                } else {vm.audioPort = nil}
            case 2:
                if let text = textField.text, let myInteger = Int(text) {
                    vm.controlPort = NSNumber(value:myInteger)
                } else {vm.controlPort = nil}
            default:
                return
        }
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return vm.sectionsTitles.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 4 ? 2 : 1
    }
    
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return vm.sectionsTitles[section]
    }


    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let item = (indexPath.section == 4 && indexPath.row == 1) ? vm.titles.last : vm.titles[indexPath.section]
        if indexPath.section < 2 {
            let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_stepper, for: indexPath) as! StepperCell
            cell.stepper?.tag = indexPath.section
            cell.stepper?.minimumValue = indexPath.section == 0 ? 1 : 2
            let val = indexPath.section == 0 ? vm.ttl!.doubleValue : vm.bufferSize!.doubleValue
            cell.stepper?.value = val
            if let title = item {
                cell.textLabel?.text = title + ": \(Int(val))"
            }
            return cell
        }
        if indexPath.section == 2 {
            let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_switch, for: indexPath) as! SwitchCell
            cell.textLabel?.text = vm.sampleRate!.intValue > 8000 ? item : NSLocalizedString("Low",comment: "")
            cell.switcher?.isOn = vm.sampleRate!.intValue > 8000
            return cell
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_textfield, for: indexPath) as! TextFieldWithLabelCell
        cell.label?.text = item
        let tag = indexPath.section == 3 ? 0 : (indexPath.row == 0 ? 1 : 2)
        cell.textField?.tag = tag
        if indexPath.section == 4 {
            cell.textField?.keyboardType = .numberPad
        }
        switch tag {
            case 0:
                if let host = vm.broadcastHost {
                    cell.textField?.text = "\(host)"
                } else {cell.textField?.text = nil}
            case 1:
                if let port = vm.audioPort {
                    cell.textField?.text = "\(port)"
                } else {cell.textField?.text = nil}
            case 2:
                if let port = vm.controlPort {
                    cell.textField?.text = "\(port)"
                } else {cell.textField?.text = nil}
        default:
            break
        }

        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }

}

extension AdvancedSettingsViewController:UITextFieldDelegate {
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
