//
//  BeonairCoreExtensions.swift
//  BeonairCore
//
//  Created by Alexander Troitsky on 27.01.2024.
//

import Foundation
import UIKit

extension UIApplication {
    
    var keyWindow: UIWindow? {
            // Get connected scenes
            return self.connectedScenes
                // Keep only active scenes, onscreen and visible to the user
                .filter { $0.activationState == .foregroundActive }
                // Keep only the first `UIWindowScene`
                .first(where: { $0 is UIWindowScene })
                // Get its associated windows
                .flatMap({ $0 as? UIWindowScene })?.windows
                // Finally, keep only the key window
                .first(where: \.isKeyWindow)
        }
    
    var keyWindowPresentedController: UIViewController? {
            var viewController = self.keyWindow?.rootViewController
            
            // If root `UIViewController` is a `UITabBarController`
            if let presentedController = viewController as? UITabBarController {
                // Move to selected `UIViewController`
                viewController = presentedController.selectedViewController
            }
            
            // Go deeper to find the last presented `UIViewController`
            while let presentedController = viewController?.presentedViewController {
                // If root `UIViewController` is a `UITabBarController`
                if let presentedController = presentedController as? UITabBarController {
                    // Move to selected `UIViewController`
                    viewController = presentedController.selectedViewController
                } else {
                    // Otherwise, go deeper
                    viewController = presentedController
                }
            }
            
            return viewController
        }

    /*
    class func getTopViewController(base: UIViewController? = UIWindowScene.windows.first?.rootViewController) -> UIViewController? {

        if let nav = base as? UINavigationController {
            return getTopViewController(base: nav.visibleViewController)

        } else if let tab = base as? UITabBarController, let selected = tab.selectedViewController {
            return getTopViewController(base: selected)

        } else if let presented = base?.presentedViewController {
            return getTopViewController(base: presented)
        }
        return base
    }
    */
}

extension UIViewController {
    func presentInKeyWindow(animated: Bool = true, completion: (() -> Void)? = nil) {
        DispatchQueue.main.async {
            UIApplication.shared.keyWindow?.rootViewController?
                .present(self, animated: animated, completion: completion)
        }
    }
    
    func presentInKeyWindowPresentedController(animated: Bool = true, completion: (() -> Void)? = nil) {
        DispatchQueue.main.async {
            UIApplication.shared.keyWindowPresentedController?
                .present(self, animated: animated, completion: completion)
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
