//
//  MenuViewController.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 01.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import UIKit

class MenuViewController: UIViewController {
    
    let vm = MenuViewModel()
    
    @IBOutlet var listenButton:UIButton?
    @IBOutlet var speakButton:UIButton?
    @IBOutlet var translateButton:UIButton?

    override func viewDidLoad() {
        super.viewDidLoad()

        self.navigationItem.title = vm.appName()
        
        view.backgroundColor = TintColors.tableBGColor
        
        setupView()
    }
    
    func setupView() {
        let font = UIFont.systemFont(ofSize: 36, weight: .bold)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: UIColor.label
        ]
        let attributesHighlighted: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: UIColor.systemRed
        ]

        listenButton?.setAttributedTitle(NSAttributedString(string: vm.items[0].displayName, attributes: attributes), for: .normal)
        speakButton?.setAttributedTitle(NSAttributedString(string: vm.items[1].displayName, attributes: attributes), for: .normal)
        translateButton?.setAttributedTitle(NSAttributedString(string: vm.items[2].displayName, attributes: attributes), for: .normal)
        
        listenButton?.setAttributedTitle(NSAttributedString(string: vm.items[0].displayName, attributes: attributesHighlighted), for: .highlighted)
        speakButton?.setAttributedTitle(NSAttributedString(string: vm.items[1].displayName, attributes: attributesHighlighted), for: .highlighted)
        translateButton?.setAttributedTitle(NSAttributedString(string: vm.items[2].displayName, attributes: attributesHighlighted), for: .highlighted)
        
    }
    
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
        let nc = segue.destination as! UINavigationController
        guard let vc = nc.children.first as? SetupViewController else { return}
        
        switch segue.identifier {
            case "listen":
                vc.vm.mode = vm.items[0]
            case "speak":
                vc.vm.mode = vm.items[1]
            case "translate":
                vc.vm.mode = vm.items[2]
        case .none:
            break
        case .some(_):
            break
        }
    }

}
