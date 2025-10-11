//
//  Extensions.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 03.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import UIKit

extension UIView {

    func setAnchorsWithoutConstants(topAnchor: NSLayoutYAxisAnchor? = nil, leadingAnchor: NSLayoutXAxisAnchor? = nil, trailingAnchor: NSLayoutXAxisAnchor? = nil, bottomAnchor: NSLayoutYAxisAnchor? = nil, widthDimension: NSLayoutDimension? = nil, heightDimension: NSLayoutDimension? = nil, centerXAnchor: NSLayoutXAxisAnchor? = nil, centerYAnchor: NSLayoutYAxisAnchor? = nil) {

        self.translatesAutoresizingMaskIntoConstraints = false

        if let top = topAnchor {
            self.topAnchor.constraint(equalTo: top).isActive = true
        }
        if let leading = leadingAnchor {
            self.leadingAnchor.constraint(equalTo: leading).isActive = true
        }
        if let trailing = trailingAnchor {
            self.trailingAnchor.constraint(equalTo: trailing).isActive = true
        }
        if let bottom = bottomAnchor {
            self.bottomAnchor.constraint(equalTo: bottom).isActive = true
        }
        if let width = widthDimension {
            self.widthAnchor.constraint(equalTo: width).isActive = true
        }
        if let height = heightDimension {
            self.heightAnchor.constraint(equalTo: height).isActive = true
        }
        if let centerX = centerXAnchor {
            self.centerXAnchor.constraint(equalTo: centerX).isActive = true
        }
        if let centerY = centerYAnchor {
            self.centerYAnchor.constraint(equalTo: centerY).isActive = true
        }

    }

    func setAnchorsWithConstants(topAnchor: NSLayoutYAxisAnchor? = nil, paddingTop: CGFloat = 0, bottomAnchor: NSLayoutYAxisAnchor? = nil, paddingBottom: CGFloat = 0, leadingAnchor: NSLayoutXAxisAnchor? = nil, paddingLeading: CGFloat = 0, trailingAnchor: NSLayoutXAxisAnchor? = nil, paddingTrailing: CGFloat = 0, width: CGFloat = 0, height: CGFloat = 0) {

        translatesAutoresizingMaskIntoConstraints = false

        if let top = topAnchor {
            self.topAnchor.constraint(equalTo: top, constant: paddingTop).isActive = true
        }
        if let bottom = bottomAnchor {
            self.bottomAnchor.constraint(equalTo: bottom, constant: -paddingBottom).isActive = true
        }
        if let leading = leadingAnchor {
            self.leadingAnchor.constraint(equalTo: leading, constant: paddingLeading).isActive = true
        }
        if let trailing = trailingAnchor {
            self.trailingAnchor.constraint(equalTo: trailing, constant: -paddingTrailing).isActive = true
        }
        if width != 0 {
            widthAnchor.constraint(equalToConstant: width).isActive = true
        }
        if height != 0 {
            heightAnchor.constraint(equalToConstant: height).isActive = true
        }
    }

}

extension UIViewController {
    func hideKeyboardWhenTappedAround() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(UIViewController.dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
}

fileprivate struct Constants {
    fileprivate static let loadingViewTag = 1234
}

extension Loadable where Self: UIViewController {
    
    func showHUD(mode:HudMode, autoHide:Bool, text: String?) {
        var presented = false
        view.subviews.forEach { subview in
            if subview.tag == Constants.loadingViewTag {
                presented = true
            }
        }
        if presented {
            return
        }
        
        let hudView = HUDView()
        view.addSubview(hudView)
        
        let width = text != nil ? 120 : 100
        
        hudView.translatesAutoresizingMaskIntoConstraints = false
        hudView.widthAnchor.constraint(greaterThanOrEqualToConstant: CGFloat(width)).isActive = true
        hudView.heightAnchor.constraint(greaterThanOrEqualToConstant: CGFloat(width)).isActive = true
        hudView.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        hudView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -150).isActive = true
        
        hudView.tag = Constants.loadingViewTag
        hudView.show(mode: mode, autoHide: autoHide, text: text)
    }
    
    func hideHUD() {
        view.subviews.forEach { subview in
            if subview.tag == Constants.loadingViewTag {
                if let hud = subview as? HUDView {
                    hud.hide(delay: 0)}
            }
        }
    }
}

extension Data {
    var prettyPrintedJSONString: NSString? {
        guard let object = try? JSONSerialization.jsonObject(with: self, options: []),
              let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .withoutEscapingSlashes]),
              let prettyPrintedString = NSString(data: data, encoding: String.Encoding.utf8.rawValue) else { return nil }
        // prettyPrinted
        return prettyPrintedString
    }
}

extension FileManager {
    func urls(for directory: FileManager.SearchPathDirectory, skipsHiddenFiles: Bool = true ) -> [URL]? {
        let documentsURL = urls(for: directory, in: .userDomainMask)[0]
        let fileURLs = try? contentsOfDirectory(at: documentsURL, includingPropertiesForKeys: nil, options: skipsHiddenFiles ? .skipsHiddenFiles : [] )
        return fileURLs
    }
}

extension String {
    func capitalizingFirstLetter() -> String {
        return prefix(1).capitalized + dropFirst()
    }

    mutating func capitalizeFirstLetter() {
        self = self.capitalizingFirstLetter()
    }
}
