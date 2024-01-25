//
//  Colors.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 03.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import UIKit

struct TintColors {
    static let navBarColor = UIColor(hue: 0.62, saturation: 0.75, brightness: 0.98, alpha: 1.0)
    static let greenColor = UIColor.init(hue: 0.43, saturation: 0.95, brightness: 0.77, alpha: 1.0)
    static let redColor = UIColor.systemRed//UIColor.init(hue: 0.95, saturation: 0.85, brightness: 0.9, alpha: 1.0)
    static let blueColor = UIColor.systemBlue//UIColor.init(hue: 0.6, saturation: 1.0, brightness: 1.0, alpha: 1.0)
    static let yellowColor = UIColor.systemYellow
    static let grayColor = UIColor.init(white: 0.5, alpha: 1.0)
    static let lightGrayColor = UIColor.init(white: 0.5, alpha: 0.7)
    
    public static var tableBGColor: UIColor = {
        return UIColor { (UITraitCollection: UITraitCollection) -> UIColor in
            if UITraitCollection.userInterfaceStyle == .dark {
                return UIColor.init(white: 0.15, alpha: 1.0)
            } else {
                return UIColor.init(white: 1.0, alpha: 1.0)
            }
        }
    }()

    public static var selectionColor: UIColor = {
        return UIColor { (UITraitCollection: UITraitCollection) -> UIColor in
            if UITraitCollection.userInterfaceStyle == .dark {
                return UIColor.init(white: 0.22, alpha: 1.0)
            } else {
                return UIColor.init(white: 0.95, alpha: 1.0)
            }
        }
    }()
    
    public static var whiteColor: UIColor = {
        return UIColor { (UITraitCollection: UITraitCollection) -> UIColor in
            if UITraitCollection.userInterfaceStyle == .dark {
                return UIColor.init(white: 0.15, alpha: 1.0)
            } else {
                return UIColor.init(white: 1.0, alpha: 1.0)
            }
        }
    }()
    
    public static var cellColor: UIColor = {
        return UIColor { (UITraitCollection: UITraitCollection) -> UIColor in
            if UITraitCollection.userInterfaceStyle == .dark {
                return UIColor.init(white: 0.18, alpha: 1.0)
            } else {
                return UIColor.init(white: 1.0, alpha: 1.0)
            }
        }
    }()
    
    public static var displayColor: UIColor = {
        return UIColor { (UITraitCollection: UITraitCollection) -> UIColor in
            if UITraitCollection.userInterfaceStyle == .dark {
                return UIColor.init(white: 0.12, alpha: 1.0)
            } else {
                return UIColor.init(white: 0.94, alpha: 1.0)
            }
        }
    }()
}
