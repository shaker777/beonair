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

    override func viewDidLoad() {
        super.viewDidLoad()

        self.navigationItem.title = vm.appName()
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
                vc.vm.mode = .listen
            case "speak":
                vc.vm.mode = .speak
            case "translate":
                vc.vm.mode = .translate
        case .none:
            break
        case .some(_):
            break
        }
    }

}
