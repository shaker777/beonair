//
//  SetupViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 01.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class SetupViewController: UITableViewController, Loadable {
    
    let vm = SetupViewModel()
        
    @IBOutlet var startButton:UIButton?
    
    // var audioVC:AudioViewController?
    
    lazy var passwordAlert: UIAlertController = {
        let alert = UIAlertController(title: vm.streamTitle, message: String(localized: "Protected stream"), preferredStyle: .alert)
        alert.addTextField { (textField) in
            textField.placeholder =  String(localized: "Passcode").uppercased()
            textField.textAlignment = .center
            textField.clearButtonMode = .whileEditing
            textField.tag = 3
            textField.text = nil
            textField.isSecureTextEntry = true
            textField.delegate = self
        }

        let appendAction = self.okAction
        let cancelAction = UIAlertAction(title: String(localized: "Cancel"), style: .cancel, handler: {(_) in
                self.vm.passcode = nil
        })

        alert.addAction(appendAction)
        alert.addAction(cancelAction)
        
        return alert
    }()

    lazy var okAction: UIAlertAction = {
        let okAction = UIAlertAction(title: "OK", style: .default, handler: {(_) in
            if !self.vm.validatePassword() {
                //print("Password not valid!")
                self.showHUD(mode: .failed, autoHide: true, text: String(localized: "Wrong passcode"))
            }
        })
        okAction.isEnabled = false
        return okAction
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.navigationBar.shadowImage = UIImage()
        tableView.backgroundColor = TintColors.tableBGColor
        self.navigationItem.title = vm.mode.displayName
        
        self.hideKeyboardWhenTappedAround()
        
        setupView()
        
        vm.updateUI = self.refreshUI
        vm.showAudioView = self.showAudioView
        vm.showPasswordAlert = self.showPasswordAlert
    }
    
    override func viewWillAppear(_ animated: Bool) {
        vm.loadFilesList()
    }
    
    func setupView() {
        vm.streamTitle = vm.lastStreamName() ?? UIDevice.current.name
        startButton?.layer.opacity = vm.mode == .listen ? 0 : 1
        updateStartButton()
        
        if vm.mode == .listen {return}

        let font = UIFont.systemFont(ofSize: 24, weight: .bold)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font
        ]
        
        startButton?.tintColor = TintColors.blueColor
        startButton?.setAttributedTitle(NSAttributedString(string: vm.startButtonTitle.uppercased(), attributes: attributes), for: .normal)
        tableView.reloadData()
    }
    
    func reload() {
        vm.reset()
        updateStartButton()
        tableView.reloadData()
    }
    
    func refreshUI() {
        DispatchQueue.main.async {
            self.hideHUD()
            self.tableView.reloadData()
        }
    }
    
    func updateStartButton() {
        var enabled = false
        if vm.mode == .speak {
            if vm.accessByPassccode {
                enabled = vm.streamTitle.count > 0 && vm.passcode != nil && vm.passcode!.count > 0
            }
            else {
                enabled = vm.streamTitle.count > 0
            }
        }
        else if vm.mode == .translate {
            enabled = vm.streamTitle.count > 0 && vm.selectedStreamIndex != -1
        }
        startButton?.isEnabled = enabled
    }
    
    func processTextFieldInput(_ textField:UITextField) {
        // print("text: \(String(describing: textField.text))")
        switch textField.tag {
            case 1:
            vm.streamTitle = textField.text ?? ""
            case 2:
                vm.passcode = textField.text
            case 3:
                if self.passwordAlert.textFields?[0].text != nil && (self.passwordAlert.textFields![0].text!.count > 0) {
                    self.okAction.isEnabled = true
                    vm.passcode = textField.text
                } else {
                    self.okAction.isEnabled = false
                    vm.passcode = nil
                }
            default:
                return
        }
        updateStartButton()
    }
    
    @IBAction func startAction() {
        vm.start(completion: { (subscriptionActive, allowMicrophone) in
            if !subscriptionActive {
                self.showSubscriptionView()
            }
            if allowMicrophone {
                DispatchQueue.main.async {
                    self.showHUD(mode: .progress, autoHide: false, text: nil)
                }
            }
        })
    }
    
    @IBAction func switchAction(sender:UISwitch) {
        //print("switchAction: \(sender.tag)")
        switch sender.tag {
            case 0:
                //print("local recording: \(sender.isOn)")
            vm.localRecording = sender.isOn
            case 1:
                //print("forbid recording: \(sender.isOn)")
                vm.forbidRecording = sender.isOn
            case 2:
                //print("access by passcode: \(sender.isOn)")
                vm.accessByPassccode = sender.isOn
                tableView.reloadSections(IndexSet(integer: 1), with: .none)
                updateStartButton()
            default:
                return
        }
    }
    
    @IBAction func closeView() {
        vm.close()
        self.navigationController?.dismiss(animated: true)
    }
    
    func showPasswordAlert() {
        DispatchQueue.main.async {
            self.hideHUD()
            self.present(self.passwordAlert, animated: true, completion: nil)
        }
    }
    
    func showAudioView() {
        DispatchQueue.main.async {
            if let presentedVC = UIApplication.shared.keyWindowPresentedController as? UINavigationController {
                if let _ = presentedVC.children.first as? AudioViewController {
                    return
                }
            }
    
            self.hideHUD()
            self.tableView.reloadData()
            self.performSegue(withIdentifier: "audio", sender: self)
        }
    }
    
    func showSubscriptionView() {
        DispatchQueue.main.async {
            if let presentedVC = UIApplication.shared.keyWindowPresentedController as? UINavigationController {
                if let _ = presentedVC.children.first as? SubscriptionViewController {
                    return
                }
            }
    
            self.hideHUD()
            self.tableView.reloadData()
            self.performSegue(withIdentifier: "subscriptionSegue", sender: self)
        }
    }
    
    

    // MARK: - Table view data source
    
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch vm.mode {
            case .listen:
                return section == 0 ? String(localized: "Streams") : nil
            case .speak:
                return section == 0 ? nil : String(localized: "For recipients")
            case .translate:
                return section == 0 ? String(localized: "Streams") : String(localized: "For recipients")
            case .player:
                return nil
        }
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch vm.mode {
            case .listen:
            return section == 0 ? (vm.streams.count > 0 ? vm.streams.count : 1) : (vm.files.count > 0 ? 2 : 1)
            case .speak:
            return section == 0 ? 2 : (vm.accessByPassccode ? 3 : 2)
            case .translate:
                return section == 0 ? (vm.streams.count > 0 ? vm.streams.count : 1) : 1
            case .player:
                return 0
        }
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch vm.mode {
            case .listen:
                if indexPath.section == 0 {
                    if vm.streams.count == 0 {
                        let cell:WaitCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_wait, for: indexPath) as! WaitCell
                        cell.activityIndicator?.startAnimating()
                        return cell
                    }
                    let cell:StreamCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_stream, for: indexPath) as! StreamCell
                    let stream = vm.streams[indexPath.row]
                    cell.textLabel?.text = stream
                    return cell
                }
                if indexPath.row == 0 {
                    let cell:SwitchCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_switch, for: indexPath) as! SwitchCell
                    cell.textLabel?.text = String(localized: "Recording")
                    cell.switcher?.isOn = vm.localRecording
                    cell.switcher?.tag = SwitchType.localRecording.rawValue
                    return cell
                }
                let cell:FilesCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_files, for: indexPath) as! FilesCell
                cell.textLabel?.text = String(localized: "Saved data")
                cell.detailTextLabel?.text = "\(vm.files.count)"
                return cell
                    
            case .speak:
                if indexPath.section == 0 {
                    if indexPath.row == 0 {
                        let cell:TextFieldCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_textfield, for: indexPath) as! TextFieldCell
                        cell.textField?.placeholder = String(localized: "Title").uppercased()
                        cell.textField?.text = vm.streamTitle
                        cell.textField?.tag = 1
                        return cell
                    }
                    let cell:SwitchCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_switch, for: indexPath) as! SwitchCell
                    cell.switcher?.tag = SwitchType.localRecording.rawValue
                    cell.switcher?.isOn = vm.localRecording
                    cell.switcher?.onTintColor = TintColors.greenColor
                    cell.textLabel?.text = String(localized: "Recording")
                    return cell
                }
                if indexPath.row < 2 {
                    let cell:SwitchCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_switch, for: indexPath) as! SwitchCell
                    cell.switcher?.tag = indexPath.row == 0 ? SwitchType.forbidRecording.rawValue : SwitchType.accessByPasscode.rawValue
                    cell.switcher?.onTintColor = TintColors.redColor
                    cell.switcher?.isOn = indexPath.row == 0 ? vm.forbidRecording : vm.accessByPassccode
                    cell.textLabel?.text = indexPath.row == 0 ? String(localized: "Forbid recording") : String(localized: "Access by passcode")
                    return cell
                }
                let cell:TextFieldCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_textfield, for: indexPath) as! TextFieldCell
                cell.textField?.placeholder = String(localized: "Passcode").uppercased()
                cell.textField?.tag = 2
                return cell
            case .translate:
                if indexPath.section == 0 {
                    if vm.streams.count == 0 {
                        let cell:WaitCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_wait, for: indexPath) as! WaitCell
                        return cell
                    }
                    let cell:StreamCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_stream, for: indexPath) as! StreamCell
                    let stream = vm.streams[indexPath.row]
                    cell.textLabel?.text = stream
                    cell.accessoryType = vm.selectedStreamIndex == indexPath.row ? .checkmark : .none
                    return cell
                }
                let cell:TextFieldCell = tableView.dequeueReusableCell(withIdentifier: vm.cellId_textfield, for: indexPath) as! TextFieldCell
                cell.textField?.placeholder = String(localized: "Title").uppercased()
                cell.textField?.text = UIDevice.current.name
                cell.textField?.tag = 1
                return cell
            case .player:
                return UITableViewCell()
        }
    }


    // MARK: - Navigation
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch vm.mode {
            case .listen:
            if indexPath.section == 0 {
                if vm.streams.count == 0 {return}
                let stream = vm.streams[indexPath.row]
                vm.streamTitle = stream
                vm.connectToStream(index: indexPath.row)
                self.showHUD(mode: .progress, autoHide: false, text: nil)
            }
            case .speak:
                return
            case .translate:
                if indexPath.section == 0 {
                    vm.selectedStreamIndex = indexPath.row
                    tableView.reloadSections(IndexSet(integer: 0), with: .none)
                    updateStartButton()
                }
            case .player:
                break
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "audio" {
            let navC = segue.destination
            if let audioVC = navC.children.first as? AudioViewController {
                navC.isModalInPresentation = true
                audioVC.vm.delegate = self.vm
                audioVC.vm.mode = self.vm.mode
                var title = vm.streamTitle
                if vm.mode == .translate {
                    if vm.streams.count > 0 && vm.selectedStreamIndex != -1 {
                        let selectedStream = vm.streams[vm.selectedStreamIndex]
                        title = "\(vm.streamTitle) (\(selectedStream))"
                    }
                }
                audioVC.vm.streamTitle = title
                vm.audioViewUpdateHandler = audioVC.vm.updateHandler
                navC.transitioningDelegate = self
            }
        }
        if segue.identifier == "subscriptionSegue" {
            let navC = segue.destination
            if let storeVC = navC.children.first as? SubscriptionViewController {
                storeVC.modal = true
            }
        }
    }
}

extension SetupViewController:UITextFieldDelegate {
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

extension SetupViewController: UIViewControllerTransitioningDelegate {
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        self.reload()
        return nil
    }
}
