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
    
    let inAppProductsIds:[String] = ["com.speakermate.beonair.conferencesystem.oneweek",
        "com.speakermate.beonair.conferencesystem.onemonth",
        "com.speakermate.beonair.conferencesystem.twomonths",
        "com.speakermate.beonair.conferencesystem.threemonths",
        "com.speakermate.beonair.conferencesystem.sixmonths",
        "com.speakermate.beonair.conferencesystem.oneyear",
        "com.speakermate.beonair.conferencesystem.permanent"]

    
    var iapProducts = [SKProduct]()
    
    // MARK: - SETUP
    func setup () {
        print("AppStoreManager setup")
        
        // Fetch IAP Products available
        fetchAvailableProducts()
        
        NotificationCenter.default.addObserver(self, selector: #selector(AppStoreManager.goToForeground), name: NSNotification.Name.UIApplicationDidBecomeActive, object: nil)
    }
    
    func goToForeground () {
        if iapProducts.count == 0 {
            fetchAvailableProducts()
        }
    }
    
    // MARK: - FETCH AVAILABLE IAP PRODUCTS
    func fetchAvailableProducts()  {
        let productIdentifiers = NSSet.init(array: inAppProductsIds)
        print("fetchAvailableProducts: \(productIdentifiers)")
        
        let productsRequest = SKProductsRequest(productIdentifiers: productIdentifiers as! Set<String>)
        productsRequest.delegate = self
        productsRequest.start()
    }
    
    // MARK: - RECIEVE AVAILABLE IAP PRODUCTS
    public func productsRequest (_ request:SKProductsRequest, didReceive response:SKProductsResponse) {
        
        print("BANANA: \(response)")
        if (response.products.count > 0) {
            
            print("productsRequest didReceive response: \(response.products)")
            iapProducts = response.products
            
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: IAPRecieved), object:nil)
            
             for product in response.products {
                 print("product: \(product.localizedTitle)")}
            
        }
    }
    
    // MARK: - MAKE PURCHASE OF A PRODUCT
    func canMakePurchases() -> Bool {
        return SKPaymentQueue.canMakePayments()
    }
    
    func purchaseMyProduct(product: SKProduct) {
        if self.canMakePurchases() {
            let payment = SKPayment(product: product)
            SKPaymentQueue.default().add(self)
            SKPaymentQueue.default().add(payment)
        } else {
            print("Purchases are disabled in your device!")
        }
    }
    
    // MARK:- IAP PAYMENT QUEUE
    public func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        for transaction:AnyObject in transactions {
            if let trans = transaction as? SKPaymentTransaction {
                switch trans.transactionState {
                case .purchased:
                    //complete(transaction: trans)
                    break
                case .failed:
                    //fail(transaction: trans)
                    break
                case .restored:
                    //restore(transaction: trans)
                    break
                case .deferred:
                    break
                case .purchasing:
                    break
                }
            }
        }
    }


}
