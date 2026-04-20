//
//  SubscriptionViewModel.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 03.01.2024.
//  Copyright © 2024 shaker@me.com. All rights reserved.
//

import Foundation
import StoreKit

class SubscriptionViewModel:NSObject {
    let cellProduct = "SubscriptionProductTableViewCell"
    let cellText = "SubscriptionTextTableViewCell"
    let title = NSLocalizedString("Subscription", comment: "")
    
    let termsTitle = NSLocalizedString("Privacy policy", comment: "")
    let privacyTitle = NSLocalizedString("Terms of use", comment: "")
    
    var formatter:NumberFormatter?
    
    var products: [Product] = []
    
    // UI callback
    var updateUI:(()->())? = nil
    
    override init () {
        super.init()
        setup()
    }
    
    deinit {
        removeObservers()
    }
    
    func setup() {
        formatter = NumberFormatter()
        formatter?.formatterBehavior = .behavior10_4
        formatter?.numberStyle = .currency
        
        addObservers()
        
    }
    
    func getProducts() {
        if AppStoreManager.sharedInstance.products.count > 0 {
            updateProductsList()
        } else {
            AppStoreManager.sharedInstance.fetchAvailableProducts()
        }
    }
    
    @objc func update() {
        if let callback = self.updateUI {callback()}
    }
    
    @objc func updateProductsList() {
        print(AppStoreManager.sharedInstance.products)
        products = AppStoreManager.sharedInstance.products.map {(p:SKProduct) in
            
            var title = p.localizedTitle.components(separatedBy: "(").last?.components(separatedBy: ")").first?.capitalizingFirstLetter()
            if (p.productIdentifier == "com.speakermate.beonair.conferencesystem.permanent") {
                title = "Permanent license"
            }
            return Product(id: p.productIdentifier, title: title ?? "", price: (formatter?.string(from: p.price))!)
        }
        
        if let callback = self.updateUI {callback()}
    }
    
    func addObservers() {
        NotificationCenter.default.addObserver(self, selector:#selector(update),
                                               name:NSNotification.Name(rawValue: AppStoreManager.sharedInstance.IAP_SubscriptionStatusUpdated), object: nil)
        NotificationCenter.default.addObserver(self, selector:#selector(update),
                                               name:NSNotification.Name(rawValue: AppStoreManager.sharedInstance.IAP_PurchaseFailed),
                                               object: nil)
        NotificationCenter.default.addObserver(self, selector:#selector(update),
                                               name:NSNotification.Name(rawValue: AppStoreManager.sharedInstance.IAP_PurchaseCompeted),
                                               object: nil)
        NotificationCenter.default.addObserver(self, selector:#selector(update),
                                               name:NSNotification.Name(rawValue: AppStoreManager.sharedInstance.IAP_RestoreCompeted),
                                               object: nil)
        NotificationCenter.default.addObserver(self, selector:#selector(update),
                                               name:NSNotification.Name(rawValue: AppStoreManager.sharedInstance.IAP_RestoreFailed),
                                               object: nil)
        NotificationCenter.default.addObserver(self, selector:#selector(updateProductsList),
                                               name:NSNotification.Name(rawValue: AppStoreManager.sharedInstance.IAP_ProductsRecieved),
                                               object: nil)
    }
    
    func removeObservers() {
        NotificationCenter.default.removeObserver(self)
    }
    
    func numberOfSection() -> Int {
        if (products.count == 0 || AppStoreManager.sharedInstance.stateFromKeychain() == true) {
            return 1
        }

        return 5
    }
    
    func numberOfRowsInSection(_ section: Int) -> Int {
        if section == 0 {
            if let purchasedProduct = AppStoreManager.sharedInstance.purchasedProduct {
                if purchasedProduct != "com.speakermate.beonair.conferencesystem.permanent" {
                    return 2
                }
                return 1
            }
        }
        if section == 2 {
            return products.count - 1
        }
        return 1
    }
    
    func sectionTitle(_ section: Int) -> String? {
        if section == 1 {
            return String(localized: "One-time purchase")
        } else if section == 2 {
            return String(localized: "Renewable subscription")
        }
        return nil
    }
    
    // let testPurchasedProduct:String? = nil // "com.speakermate.beonair.conferencesystem.permanent"
    
    func topTitle() -> String {
        if AppStoreManager.sharedInstance.products.count == 0 {
            return ""
        }
        if let purchasedProduct = AppStoreManager.sharedInstance.purchasedProduct  {// AppStoreManager.sharedInstance.purchasedProduct {
            if purchasedProduct == "com.speakermate.beonair.conferencesystem.permanent" {
                return fullAccessTitle
            }
            return manageTitle
        }
        return introTitle
    }
    
    let introTitle = String(localized: "Unlock Speaker and Interpreter modes!\nYou will be able to create sessions and connect to others for simultaneous interpreting. Choose purchase options that fits your needs.")
    let fullAccessTitle = String(localized: "You have access to all the functions of the application!")
    let manageTitle = String(localized: "Subscription is active and may be managed in user's Account Settings")
    
    
    let manageButtonTitle = String(localized: "Manage subscription")
    let restoreButtonTitle = String(localized: "Restore purchase")
    
    
    let about_subTitle1 = String(localized: "Please read about the auto-renewable nature of the subscription before buy it")
    let about_subTitle2 = String(localized: "Payment will be charged to iTunes Account at confirmation of purchase")
    let about_subTitle3 = String(localized: "Subscription automatically renews unless auto-renew is turned off at least 24-hours before the end of the current period")
    let about_subTitle4 = String(localized: "Account will be charged for renewal within 24-hours prior to the end of the current period, and identify the cost of the renewal")
    let about_subTitle5 = String(localized: "Subscriptions may be managed by the user and auto-renewal may be turned off by going to the user's Account Settings after purchase")
    let about_subTitle6 = String(localized: "Any unused portion of a free trial period, if offered, will be forfeited when the user purchases a subscription to that publication, where applicable")
    let about_newLine = ".\n- "
    
    func aboutTitle () -> String {
        return about_subTitle1 + about_newLine + about_subTitle2 + about_newLine + about_subTitle3 + about_newLine + about_subTitle4 + about_newLine + about_subTitle5 + about_newLine + about_subTitle6
        
    }
    
    func buyAction(productId: String) {
        print("Buy action for: \(productId)")
        AppStoreManager.sharedInstance.purchaseProduct(productId: productId)
    }
    
    func restoreAction() {
        print("Restore action")
        AppStoreManager.sharedInstance.restoreSubscription()
    }

}
