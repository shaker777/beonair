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
    
    @IBOutlet weak var waveformView:WaveformView!
    
    @IBOutlet var progressView:UISlider?
    
    @IBOutlet var activityIndicator:UIActivityIndicatorView?
    
    weak var messagesVC:MessagesViewController?
    weak var votingsVC:VotingViewController?
    
    fileprivate var timer:Timer?
    fileprivate var waveformTimer: CADisplayLink? = nil
    fileprivate var reconnectTimer:Timer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        self.navigationItem.title = ""
        view.backgroundColor = TintColors.whiteColor
        displayView?.backgroundColor = TintColors.displayColor
        tableHeight?.constant = vm.mode == .speak ? 100 : (vm.mode == .listen ? 50 : 0)

        // vm.setup()
        setupView()
        
        vm.updateUI = self.refreshUI
        vm.showVotingAlert = self.showVotingAlert
        
        if vm.mode != .player {
            startTimer()
        }
        
        setupWaveform()
        self.waveformView.updateDataRaw(nil)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        UIApplication.shared.beginReceivingRemoteControlEvents()
            self.becomeFirstResponder()
    }
    
    deinit {
        UIApplication.shared.endReceivingRemoteControlEvents()
        self.resignFirstResponder()
        
        NotificationCenter.default.removeObserver(self.vm, name: NSNotification.Name(rawValue: "votingAnswerNotification"), object: nil)
        NotificationCenter.default.removeObserver(self.vm, name: NSNotification.Name(rawValue: "votingDataNotification"), object: nil)
        NotificationCenter.default.removeObserver(self.vm, name: NSNotification.Name(rawValue: "votingResultNotification"), object: nil)
    }
    
    func setupView() {
        shareButton?.layer.opacity = vm.mode == .player ? 1 : 0
        titleLabel?.text = vm.streamTitle
        subtitleLabel?.text = vm.infoText
        if vm.mode == .player {
            titleLabel?.text = vm.fileToPlay?.title()
            subtitleLabel?.text = vm.fileToPlay?.duration()
        }
        
        // MPVolumeView pinned with Auto Layout so it always tracks the container's
        // real width (fixes the slider overflowing/hitting the edges on larger
        // screens and Display Zoom, where the container differs from the
        // storyboard design-time frame). A comfortable horizontal inset keeps the
        // thumb well away from the left/right screen edges (matches the ~15pt
        // margins used elsewhere on this screen).
        volumeControl = MPVolumeView(frame: .zero)
        volumeControl?.translatesAutoresizingMaskIntoConstraints = false
        volumeControl?.tintColor = TintColors.grayColor
        if let volumeControl = volumeControl, let container = volumeViewContainer {
            volumeViewContainer?.addSubview(volumeControl)
            NSLayoutConstraint.activate([
                volumeControl.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
                volumeControl.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
                volumeControl.topAnchor.constraint(equalTo: container.topAnchor),
                volumeControl.bottomAnchor.constraint(equalTo: container.bottomAnchor)
            ])
        }
        
        muteButton?.backgroundColor = TintColors.grayColor
        muteButton?.layer.cornerRadius = 18
        
        progressView?.layer.opacity = vm.mode == .player ? 1 : 0
        progressView?.minimumTrackTintColor = TintColors.grayColor
        self.progressView?.maximumValue = vm.playerDuration()
        self.progressView?.minimumValue = 0.0;
        
        bigButton?.layer.opacity = (vm.mode == .listen) ? 0 : 1
        bigButtonVerticalPosition?.constant = vm.mode == .player ? -50 : 0
        bigButton?.layer.cornerRadius = 100
        updateBigButton(active: vm.mode == .player ? false : true)
        
        activityIndicator?.hidesWhenStopped = true
    }
    
    func setupWaveform() {
        waveformTimer = CADisplayLink(target: self, selector: #selector(self.updateWaveform))
        waveformTimer?.preferredFramesPerSecond = 15
        waveformTimer?.add(to: RunLoop.main, forMode: RunLoop.Mode.common)
    }
    
    
    @objc func updateWaveform () {
        // if !vm.isStreaming {return}
        if let data:[Float] = vm.waveformData() {
            self.waveformView.updateDataRaw(data)
        }
        else {
            self.waveformView.updateDataRaw(nil)
        }
    }
    
    @IBAction func closeView() {
        self.stopTimer()
        self.vm.close()
        self.waveformTimer?.invalidate()
        self.waveformTimer = nil
        self.reconnectTimer?.invalidate()
        self.reconnectTimer = nil
        self.navigationController?.dismiss(animated: true)
    }
    
    @IBAction func muteAction() {
        let mute:Bool = vm.mute()
        let imgName = mute ? "speaker.slash.fill" : "speaker.fill"
        muteButton?.setImage(.init(systemName: imgName), for: .normal)
        muteButton?.backgroundColor = mute ? TintColors.lightGrayColor : TintColors.grayColor
    }
    
    @IBAction func bigButtonAction() {
        if vm.mode == .player {
            let playing:Bool = vm.playing()
            if playing {
                // stopTimer()
                // self.waveformView.updateDataRaw(nil)
            } else {
                // startTimer()
            }
            updateBigButton(active: playing)
        } else {
            let streaming:Bool = vm.streaming()
            if !streaming {
                self.waveformView.updateDataRaw(nil)
            }
            updateBigButton(active: streaming)
        }
    }
    
    func refreshUI() {
        if vm.mode == .player {
            self.progressView?.value = self.vm.playerCurrentTime()
            updateBigButton(active: vm.playerIsPlaying())
            self.timecodeLabel?.text = secondsToTimecode(Int(vm.playerCurrentTime()))
            return
        }
        
        subtitleLabel?.text = vm.infoText
        self.tableView?.reloadData()
        if let mvc = self.messagesVC {
            mvc.vm.messages = self.vm.messages
        }
        
        if let vvc = self.votingsVC {
            vvc.vm.votings = self.vm.votings
        }
        
        if self.vm.mode == .listen {
            if vm.connected == true {
                self.checkConnectionStatus()
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    self.startReconnectMode()
                }
            }
        }
    }
    
    func startReconnectMode() {
        // print("startReconnectMode")
        if self.reconnectTimer == nil && self.vm.connected == false {
            self.reconnectTimer = Timer.scheduledTimer(timeInterval: 2, target: self,   selector: (#selector(self.tryReconnect)), userInfo: nil, repeats: true)
            self.activityIndicator?.startAnimating()
            self.timecodeLabel?.isHidden = true
            self.waveformView?.isHidden = true
        }
    }
    
    @objc func tryReconnect() {
        self.vm.delegate?.reconnect()
    }
    
    func checkConnectionStatus() {
        if self.vm.connected == true {
            self.activityIndicator?.stopAnimating()
            self.timecodeLabel?.isHidden = false
            self.waveformView?.isHidden = false
            self.reconnectTimer?.invalidate()
            self.reconnectTimer = nil
        }
    }
    
    func updateBigButton(active:Bool) {
        var imgName = ""
        var color:UIColor = .clear
        if vm.mode == .player {
            imgName = active ? "pause.fill" : "play.fill"
            color = active ? TintColors.greenColor : TintColors.blueColor
        } else {
            imgName = active ? "mic.fill" : "mic.slash.fill"
            color = active ? TintColors.redColor : TintColors.grayColor
        }
        bigButton?.setImage(.init(systemName: imgName), for: .normal)
        bigButton?.backgroundColor = color
    }
    
    func startTimer() {
        self.timer = Timer.scheduledTimer(timeInterval: 1, target: self,   selector: (#selector(self.updateSessionTime)), userInfo: nil, repeats: true)
    }
    
    func stopTimer() {
        if let t = self.timer {
            t.invalidate()
            self.timer = nil
        }
    }
    
    @objc func updateSessionTime () {
        vm.seconds = vm.seconds + 1;
        self.timecodeLabel?.text = secondsToTimecode(vm.seconds)
    }
    
    @IBAction func sliderAction(sender:UISlider) {
        self.vm.player_scroll(sender.value)
    }
    
    @IBAction func shareAction(sender:UIButton) {
        guard let fileToPlay = vm.fileToPlay else {return}
        let text = fileToPlay.title()
        let url = fileToPlay.fileURL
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
    
    func showVotingAlert() {
        if let al = vm.alert {
            self.present(al, animated: true)
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "messages" {
            if let vc = segue.destination as? MessagesViewController {
                vc.vm.mode = self.vm.mode
                vc.vm.messages = self.vm.messages
                vc.vm.delegate = self.vm
                self.messagesVC = vc
            }
        }
        if segue.identifier == "voting" {
            if let vc = segue.destination as? VotingViewController {
                vc.vm.votings = self.vm.votings
                vc.vm.delegate = self.vm
                self.votingsVC = vc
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
            case .player:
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
