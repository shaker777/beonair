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
    
    @IBOutlet var displayView:UIView?
    @IBOutlet var closeButton:UIButton?
    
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

        view.backgroundColor = TintColors.whiteColor
        displayView?.backgroundColor = TintColors.displayColor
        tableHeight?.constant = vm.mode == .speak ? 100 : (vm.mode == .listen && !vm.isPlayer ? 50 : 0)

        setupView()
    }
    
    func setupView() {
        volumeControl = MPVolumeView(frame: volumeViewContainer!.bounds)
        volumeViewContainer?.addSubview(volumeControl!)
        progressView?.layer.opacity = vm.isPlayer ? 1 : 0
        bigButton?.layer.opacity = (vm.mode == .listen && !vm.isPlayer) ? 0 : 1
        bigButtonVerticalPosition?.constant = vm.isPlayer ? -50 : 0
        bigButton?.backgroundColor = vm.isPlayer ? TintColors.blueColor : TintColors.redColor
        bigButton?.layer.cornerRadius = 90
        let imgName = vm.isPlayer ? "play.fill" : "mic.fill"
        bigButton?.setImage(.init(systemName: imgName), for: .normal)
    }
    
    @IBAction func closeView() {
        self.navigationController?.dismiss(animated: true)
    }
    
    @IBAction func muteAction() {
        vm.mute = !vm.mute
        let imgName = vm.mute ? "speaker.slash.circle.fill" : "speaker.wave.2.circle.fill"
        muteButton?.setImage(.init(systemName: imgName), for: .normal)
        // speaker.slash.circle.fill
        // speaker.wave.2.circle.fill
    }
    
    @IBAction func bigButtonAction() {
        let imgName = vm.isPlayer ? "pause.fill" : "mic.fill"
        bigButton?.setImage(.init(systemName: imgName), for: .normal)
    }
    
    @IBAction func sliderAction(sender:UISlider) {
        print("sliderAction: \(sender.value)")
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        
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
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
