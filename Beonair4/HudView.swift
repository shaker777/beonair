//
//  HudView.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 03.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import UIKit

enum HudMode {
    case none
    case progress
    case done
    case failed
    case end
}

final class HUDView: UIView {
    private let spinnerView = UIActivityIndicatorView(style: .large)
    private let imageView = UIImageView()
    private let labelView = UILabel()
    private var text:String?
    
    private var mode: HudMode = .none {
        didSet {
            switch mode {
                case .none:
                    break
                case .progress:
                    if spinnerView.superview == nil {
                        addSubview(spinnerView)
                        spinnerView.tintColor = .white
                        spinnerView.color = .white
                        spinnerView.hidesWhenStopped = true
                        
                        spinnerView.translatesAutoresizingMaskIntoConstraints = false
                        spinnerView.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
                        spinnerView.centerYAnchor.constraint(equalTo: centerYAnchor).isActive = true
                        spinnerView.startAnimating()
                    }
                    break
                case .done:
                    let feedbackGenerator = UINotificationFeedbackGenerator()
                    feedbackGenerator.notificationOccurred(.success)
                    addImage()
                    imageView.tintColor = TintColors.greenColor
                    imageView.image = .init(systemName: "checkmark.circle.fill")
                    if self.text != nil {
                        addText()
                    }
                    break
                case .failed:
                    let feedbackGenerator = UINotificationFeedbackGenerator()
                    feedbackGenerator.notificationOccurred(.error)
                    addImage()
                    imageView.tintColor = TintColors.yellowColor
                    imageView.image = .init(systemName: "exclamationmark.triangle.fill")
                    if self.text != nil {
                        addText()
                    }
                    break
                case .end:
                    spinnerView.stopAnimating()
                    self.hide(delay: 0)
            }
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        backgroundColor = UIColor.black.withAlphaComponent(0.7)
        layer.cornerRadius = 8
    }
    
    func addImage() {
        if imageView.superview == nil {
            addSubview(imageView)
            
            let shift = self.text != nil ? -10 : 0
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor, constant: CGFloat(shift)).isActive = true
            imageView.widthAnchor.constraint(equalToConstant: 60).isActive = true
            imageView.heightAnchor.constraint(equalToConstant: 60).isActive = true
        }
    }
    
    func addText() {
        if labelView.superview == nil {
            addSubview(labelView)
            labelView.textAlignment = .center
            labelView.font = .systemFont(ofSize: 14, weight: .medium)
            labelView.textColor = .white
            labelView.text = self.text
            
            labelView.translatesAutoresizingMaskIntoConstraints = false
            labelView.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -15).isActive = true
            labelView.leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: 10).isActive = true
            labelView.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -10).isActive = true
        }
    }
    
    func show(mode: HudMode, autoHide:Bool, text: String?) {
        self.text = text
        self.mode = mode
        
        alpha = 0
        transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
        UIView.animate(withDuration: 0.2, delay: 0,
        usingSpringWithDamping: 0.7,
        initialSpringVelocity: 0.3,
        options: [.curveEaseInOut],
        animations: {
            self.alpha = 1
            self.transform = CGAffineTransform.identity},
                       completion: {_ in
            if autoHide {
                self.hide(delay: 1.0)
            }
        })
    }
    
    func hide (delay: Double) {
        UIView.animate(withDuration: 0.2,
        delay: delay,
        options: [.curveEaseInOut],
        animations: {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
        },
        completion: {_ in
            self.removeFromSuperview()
        })
    }
    
}

/*

 
 class HudView: UIView {
 var delay = 0.75
 var imageLabel: UILabel!
 var titleLabel: UILabel!
 var spinner: UIActivityIndicatorView!
 var text: String? {
 didSet {
 titleLabel?.text = text
 }
 }
 
 let checkmarkString = "\u{2713}"
 let warningString = "⚠️"
 
 var state: OperationState = .none {
 didSet {
 switch state {
 case .none:
 return
 case .progress:
 spinner?.startAnimating()
 return
 case .done:
 let feedbackGenerator = UINotificationFeedbackGenerator()
 feedbackGenerator.notificationOccurred(.success)
 imageLabel?.text = checkmarkString
 spinner?.stopAnimating()
 self.hide(delay: 1.0)
 case .failed:
 let feedbackGenerator = UINotificationFeedbackGenerator()
 feedbackGenerator.notificationOccurred(.error)
 imageLabel?.text = warningString
 spinner?.stopAnimating()
 self.hide(delay: 1.5)
 case .end:
 imageLabel?.text = nil
 spinner?.stopAnimating()
 self.hide(delay: 0)
 }
 
 }
 }
 
 class func hud(inView view: UIView, state: OperationState) -> HudView {
 let hudView = HudView(frame: view.frame)
 hudView.isOpaque = false
 hudView.isUserInteractionEnabled = false
 hudView.tintColor = UIColor.white
 hudView.delay = 0.9
 view.addSubview(hudView)
 hudView.setupView()
 hudView.state = state
 
 hudView.show()
 return hudView
 }
 
 //override func draw(_ rect: CGRect) {
 func setupView() {
 // Box
 
 let boxWidth: CGFloat = 130
 let boxHeight: CGFloat = 130
 
 let back = UILabel()
 back.frame = CGRect(x: 0, y: 0, width: boxWidth, height: boxHeight)
 back.center = CGPoint(x: center.x, y: center.y+20)
 back.backgroundColor = UIColor(white: 0.0, alpha: 0.7)
 back.layer.cornerRadius = 10
 back.layer.masksToBounds = true
 back.clipsToBounds = true
 self.addSubview(back)
 
 // Image label
 imageLabel = UILabel()
 imageLabel.frame = CGRect(x: 0, y: 0, width: 60, height: 60)
 imageLabel.center = CGPoint(x: back.center.x, y: back.center.y-5)
 imageLabel.textAlignment = .center
 imageLabel.font = UIFont.boldSystemFont(ofSize: 48)
 imageLabel.textColor = TintColors.greenColor
 self.addSubview(imageLabel)
 
 // Spinner
 if #available(iOS 13.0, *) {
 spinner = UIActivityIndicatorView(style: .large)
 } else {
 spinner = UIActivityIndicatorView(style: .whiteLarge)
 }
 spinner.color = .white
 spinner.hidesWhenStopped = true
 spinner.center = CGPoint(x: back.center.x, y: back.center.y)
 self.addSubview(spinner)
 
 // Text
 titleLabel = UILabel()
 titleLabel.frame = CGRect(x: 5, y: 0, width: boxWidth-10, height: 50)
 titleLabel.center = CGPoint(x: back.center.x, y: back.center.y+35)
 titleLabel.textAlignment = .center
 titleLabel.numberOfLines = 0
 titleLabel.lineBreakMode = NSLineBreakMode.byWordWrapping
 titleLabel.textColor=UIColor.white
 titleLabel.font=UIFont.boldSystemFont(ofSize: 10)
 titleLabel.adjustsFontSizeToFitWidth = true
 titleLabel.minimumScaleFactor = 0.5
 titleLabel.backgroundColor=UIColor.clear
 titleLabel.text = text
 self.addSubview(titleLabel)
 
 }
 
 func show() {
 alpha = 0
 transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
 UIView.animate(withDuration: 0.3, delay: 0,
 usingSpringWithDamping: 0.7,
 initialSpringVelocity: 0.3,
 options: [.curveEaseInOut],
 animations: {
 self.alpha = 1
 self.transform = CGAffineTransform.identity},
 completion: {_ in
 })
 }
 
 func hide (delay: Double) {
 UIView.animate(withDuration: 0.25,
 delay: delay,
 options: [.curveEaseInOut],
 animations: {
 self.alpha = 0
 self.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
 },
 completion: {_ in
 self.removeFromSuperview()
 })
 }
 
 }
 */
