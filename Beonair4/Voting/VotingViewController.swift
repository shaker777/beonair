//
//  VotingViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 21.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class VotingViewController: UITableViewController {

    let vm = VotingViewModel()
    
    @IBOutlet var votingResultsLabel:UILabel?
    @IBOutlet var votingResultsCounterLabel:UILabel?
    
    @IBOutlet var questionTextView:UITextView?
    
    @IBOutlet var anonymousLabel:UILabel?
    @IBOutlet var anonymousSwitch:UISwitch?
    
    @IBOutlet var answer1Cell:BaseTableViewCell?
    @IBOutlet var answer2Cell:BaseTableViewCell?
    
    @IBOutlet var answer1Label:UILabel?
    @IBOutlet var answer2Label:UILabel?
    
    @IBOutlet var startButton:PushButton?
    
    weak var resultsVC:VotingResultsViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.setNavigationBarHidden(false, animated: true)
        self.hideKeyboardWhenTappedAround()
        
        setupView()

    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.refreshUI()
    }
    
    func setupView() {
        self.navigationItem.title = vm.title
        votingResultsLabel?.text = vm.votingResultsTitle
        votingResultsCounterLabel?.text = vm.votings.count > 0 ? "\(vm.votings.count)" : ""
        anonymousLabel?.text = vm.anonymousTitle
        anonymousSwitch?.isOn = false
        anonymousSwitch?.onTintColor = TintColors.greenColor
        answer1Label?.text = vm.answer1Title
        answer2Label?.text = vm.answer2Title
        answer1Cell?.accessoryType = .checkmark
        
        questionTextView?.layer.cornerRadius = 4
        questionTextView?.layer.borderWidth = 0.5
        questionTextView?.layer.borderColor = UIColor.lightGray.cgColor
        
        let font = UIFont.systemFont(ofSize: 24, weight: .bold)
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        
        startButton?.tintColor = TintColors.blueColor
        startButton?.setAttributedTitle(NSAttributedString(string: vm.startButtonTitle.uppercased(), attributes: attributes), for: .normal)
        startButton?.isEnabled = false
        
        vm.updateUI = self.refreshUI
    }
    
    func refreshUI () {
        votingResultsCounterLabel?.text = vm.votings.count > 0 ? "\(vm.votings.count)" : ""
        self.tableView?.reloadData()
        if let rvc = self.resultsVC {
            rvc.vm.votings = self.vm.votings
        }
    }
    
    @IBAction func switchAction(sender:UISwitch) {
        vm.voting.anonymous = sender.isOn
    }
    
    @IBAction func startVotingAction() {
        vm.startVoting()
        questionTextView?.text = nil
        startButton?.isEnabled = false
        performSegue(withIdentifier: "votingsResults", sender: self)
    }
    
    func updateStartButton() {
        vm.voting.questionText = questionTextView?.text
        startButton?.isEnabled = vm.voting.questionText != nil && vm.voting.questionText!.count > 0
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "votingsResults" {
            if let vc = segue.destination as? VotingResultsViewController {
                vc.vm.votings = self.vm.votings
                //vc.vm.delegate = self.vm
                self.resultsVC = vc
            }
        }
    }

    // MARK: - Table view data source
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
            case 1:
                return vm.questionTitle
            case 3:
                return vm.answersTitle
            default:
                return nil
        }
    }

    // MARK: - Navigation

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
         tableView.deselectRow(at: indexPath, animated: true)
         if indexPath.section == 0 {
             performSegue(withIdentifier: "votingResults", sender: self)
         } else if indexPath.section == 3 {
             vm.voting.answerType = indexPath.row == 1
             answer1Cell?.accessoryType = indexPath.row == 0 ? .checkmark : .none
             answer2Cell?.accessoryType = indexPath.row == 1 ? .checkmark : .none
         }
     }

}

extension VotingViewController:UITextViewDelegate {
    func textView(
        _ textView: UITextView,
        shouldChangeTextIn range: NSRange,
        replacementText text: String
    ) -> Bool {
        self.updateStartButton()
        return true
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        self.updateStartButton()
    }
}
