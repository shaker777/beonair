//
//  AudioViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 16.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit
import MediaPlayer

class AudioViewController: UIViewController {

    var vm = AudioViewModel()
    
    var delegate:AudioViewControllerDelegate?
    
    @IBOutlet var displayView:UIView?
    @IBOutlet var closeButton:UIButton?
    @IBOutlet var shareButton:UIButton?
    
    @IBOutlet var titleLabel:UILabel?
    @IBOutlet var timecodeLabel:UILabel?
    @IBOutlet var subtitleLabel:UILabel?
    
    @IBOutlet var muteButton:UIButton?
    @IBOutlet var volumeViewContainer:UIView?
    var volumeControl:MPVolumeView?
    
    @IBOutlet var tableView:UITableView?
    @IBOutlet var tableHeight:NSLayoutConstraint?
    
    @IBOutlet var bigButton:UIButton?
    @IBOutlet var bigButtonVerticalPosition:NSLayoutConstraint?
    
    @IBOutlet var progressView:UISlider?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        self.navigationItem.title = ""
        view.backgroundColor = TintColors.whiteColor
        displayView?.backgroundColor = TintColors.displayColor
        tableHeight?.constant = vm.mode == .speak ? 100 : (vm.mode == .listen && !vm.isPlayer ? 50 : 0)

        setupView()
        
        vm.updateUI = self.refreshUI
    }
    
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    func setupView() {
        shareButton?.layer.opacity = vm.isPlayer ? 1 : 0
        titleLabel?.text = vm.streamTitle
        if vm.mode == .speak || vm.mode == .translate {
            subtitleLabel?.text = "\(String(localized: "Listeners")): \(vm.listenersCount)"
        }
        if vm.isPlayer {
            titleLabel?.text = vm.fileToPlay?.title()
            subtitleLabel?.text = vm.fileToPlay?.duration()
        }
        
        volumeControl = MPVolumeView(frame: volumeViewContainer!.bounds)
        volumeControl?.tintColor = TintColors.grayColor
        volumeViewContainer?.addSubview(volumeControl!)
        
        muteButton?.backgroundColor = vm.isMute ? TintColors.lightGrayColor : TintColors.grayColor
        muteButton?.layer.cornerRadius = 18
        
        progressView?.layer.opacity = vm.isPlayer ? 1 : 0
        progressView?.minimumTrackTintColor = TintColors.grayColor
        
        bigButton?.layer.opacity = (vm.mode == .listen && !vm.isPlayer) ? 0 : 1
        bigButtonVerticalPosition?.constant = vm.isPlayer ? -50 : 0
        bigButton?.layer.cornerRadius = 100
        updateBigButton()
    }
    
    @IBAction func closeView() {
        self.vm.close()
        self.delegate?.closeAudioView()
    }
    
    @IBAction func muteAction() {
        vm.isMute = !vm.isMute
        let imgName = vm.isMute ? "speaker.slash.fill" : "speaker.fill"
        muteButton?.setImage(.init(systemName: imgName), for: .normal)
        muteButton?.backgroundColor = vm.isMute ? TintColors.lightGrayColor : TintColors.grayColor
    }
    
    @IBAction func bigButtonAction() {
        if vm.isPlayer {
            vm.isPlaying = !vm.isPlaying
        } else {
            vm.isStreaming = !vm.isStreaming
        }
        updateBigButton()
    }
    
    func refreshUI() {
        if vm.mode == .speak || vm.mode == .translate {
            subtitleLabel?.text = "\(String(localized: "Listeners")): \(vm.listenersCount)"
        }
        self.tableView?.reloadData()
    }
    
    func updateBigButton() {
        var imgName = ""
        var color:UIColor = .clear
        if vm.isPlayer {
            imgName = vm.isPlaying ? "pause.fill" : "play.fill"
            color = vm.isPlaying ? TintColors.greenColor : TintColors.blueColor
        } else {
            imgName = vm.isStreaming ? "mic.fill" : "mic.slash.fill"
            color = vm.isStreaming ? TintColors.redColor : TintColors.grayColor
        }
        bigButton?.setImage(.init(systemName: imgName), for: .normal)
        bigButton?.backgroundColor = color
    }
    
    @IBAction func sliderAction(sender:UISlider) {
        print("sliderAction: \(sender.value)")
    }
    
    @IBAction func shareAction(sender:UIButton) {
        guard let file = vm.fileToPlay else {return}
        let text = file.title()
        let url = file.fileURL
        let activityItems = [ text, url ] as [Any]

        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        // controller.excludedActivityTypes = [ UIActivity.ActivityType.airDrop]
        controller.setValue(String(localized: "Audio recording from BeONAIR"), forKey: "Subject")
        
        if let popoverPresentationController = controller.popoverPresentationController {
            popoverPresentationController.sourceRect = sender.frame
            popoverPresentationController.sourceView = self.view
        }
        
        present(controller, animated: true)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "messages" {
            if let vc = segue.destination as? MessagesViewController {
                vc.vm.mode = self.vm.mode
            }
        }
    }

}

extension AudioViewController:UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch vm.mode {
            case .listen:
                return 1
            case .speak:
                return 2
            case .translate:
                return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: vm.cellId, for: indexPath) as! BaseTableViewCell
        let item = vm.tableItems[indexPath.row]
        cell.textLabel?.text = item
        if vm.mode == .speak {
            cell.detailTextLabel?.text = indexPath.row == 0 ? (vm.messages.count > 0 ? "\(vm.messages.count)" : "") : (vm.votings.count > 0 ? "\(vm.votings.count)" : "")
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.row == 0 {
            performSegue(withIdentifier: "messages", sender: self)
        } else {
            performSegue(withIdentifier: "voting", sender: self)
        }
    }
    
    
}
