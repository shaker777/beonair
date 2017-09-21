//
//  AppStoreManager.swift
//  BE ON AIR
//
//  Created by Alexander Troitsky on 01.08.17.
//  Copyright © 2017 shaker@me.com. All rights reserved.
//


// Shared key
// 2eca9c910ecb4483a99f25457c6bcbfc

import Foundation
import UIKit
import StoreKit

let IAPRecieved = "IAPRecieved"

enum ProductType: String {
    case week = "com.speakermate.beonair.conferencesystem.oneweek"
    case onemonth = "com.speakermate.beonair.conferencesystem.onemonth"
    case twomonths = "com.speakermate.beonair.conferencesystem.twomonths"
    case threemonths = "com.speakermate.beonair.conferencesystem.threemonths"
    case sixmonths = "com.speakermate.beonair.conferencesystem.sixmonths"
    case oneyear = "com.speakermate.beonair.conferencesystem.oneyear"
    case permanent = "com.speakermate.beonair.conferencesystem.permanent"
    
    static var all: [ProductType] {
        return [.week, .onemonth, .twomonths, .threemonths, .sixmonths, .oneyear, .permanent]
    }
}


protocol InAppManagerDelegate: class {
    func inAppLoadingStarted()
    func inAppLoadingSucceded(productType: ProductType)
    func inAppLoadingFailed(error: Swift.Error?)
    func subscriptionStatusUpdated(value: Bool)
}

enum InAppErrors: Swift.Error {
    case noSubscriptionPurchased
    case noProductsAvailable
    
    var localizedDescription: String {
        switch self {
        case .noSubscriptionPurchased:
            return "No subscription purchased"
        case .noProductsAvailable:
            return "No products available"
        }
    }
}

@objc public class AppStoreManager: NSObject, SKProductsRequestDelegate,SKPaymentTransactionObserver
{
    // MARK: - Shared Instance
    
    public static let sharedInstance: AppStoreManager = {
        let instance = AppStoreManager()
        return instance
    }()
    
    override init() {
        super.init()
        self.setup()
    }
    
    
    
    var products = [SKProduct]()
    
    // MARK: - SETUP
    func setup () {
        print("AppStoreManager setup")
        
        // Fetch IAP Products available
        fetchAvailableProducts()
        
        NotificationCenter.default.addObserver(self, selector: #selector(AppStoreManager.goToForeground), name: NSNotification.Name.UIApplicationDidBecomeActive, object: nil)
    }
    
    func goToForeground () {
        if products.count == 0 {
            fetchAvailableProducts()
        }
    }
    
    // MARK: - FETCH AVAILABLE IAP PRODUCTS
    func fetchAvailableProducts()  {
        let productIdentifiers = Set<String>(ProductType.all.map({$0.rawValue}))

        print("fetchAvailableProducts: \(productIdentifiers)")
        
        let productsRequest = SKProductsRequest(productIdentifiers: productIdentifiers)
        productsRequest.delegate = self
        productsRequest.start()
    }
    
    // MARK: - RECIEVE AVAILABLE IAP PRODUCTS
    public func productsRequest (_ request:SKProductsRequest, didReceive response:SKProductsResponse) {
        
        print("BANANA: \(response)")
        if (response.products.count > 0) {
            
            print("productsRequest didReceive response: \(response.products)")
            self.products = response.products
            
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: IAPRecieved), object:nil)
            
             for product in response.products {
                 print("product: \(product.localizedTitle)")}
            
        }
    }
    
    // MARK: - MAKE PURCHASE OF A PRODUCT
    func canMakePurchases() -> Bool {
        return SKPaymentQueue.canMakePayments()
    }
    /*
    func purchaseMyProduct(product: SKProduct) {
        if self.canMakePurchases() {
            let payment = SKPayment(product: product)
            SKPaymentQueue.default().add(self)
            SKPaymentQueue.default().add(payment)
        } else {
            print("Purchases are disabled in your device!")
        }
    }
    */
    func purchaseProduct(productType: ProductType) {
        if self.canMakePurchases() {
            guard let product = self.products.filter({$0.productIdentifier == productType.rawValue}).first else {
                print("noProductsAvailable!")
                return
            }
            let payment = SKMutablePayment(product: product)
            SKPaymentQueue.default().add(payment)
        }
        else {
            print("Purchases are disabled in your device!")
        }
    }
    
    // MARK:- IAP PAYMENT QUEUE
    public func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        for transaction:AnyObject in transactions {
            if let trans = transaction as? SKPaymentTransaction {
                switch trans.transactionState {
                case .purchased:
                    print("purchased: \(transaction.productIdentifier)")
                    //complete(transaction: trans)
                    break
                case .failed:
                    print("failed: \(transaction.productIdentifier)")
                    //fail(transaction: trans)
                    break
                case .restored:
                    print("restored: \(transaction.productIdentifier)")
                    //restore(transaction: trans)
                    break
                case .deferred:
                    print("deferred: \(transaction.productIdentifier)")
                    break
                case .purchasing:
                    print("purchasing: \(transaction.productIdentifier)")
                    break
                }
            }
        }
    }
    
    var isSubscriptionAvailable: Bool = true
    {
        didSet(value) {
            print("isSubscriptionAvailable: \(value)")
            //self.delegate?.subscriptionStatusUpdated(value: value)
        }
    }


}
