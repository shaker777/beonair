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
/*
class RTSubscriptionResponse: Mappable {
    var expirationDate: Date?
    var isTrial: Bool?
    var productId: String?
    
    required convenience init?(map: Map) {
        self.init()
    }
    
    func mapping(map: Map) {
        guard let latestReceiptInfo = (map.JSON["latest_receipt_info"] as? [[String: AnyObject]])?.first else {return}
        
        if let expirationDateStringWithTimeZone = latestReceiptInfo["expires_date"] as? String,
            let range = expirationDateStringWithTimeZone.range(of: "Etc/GMT") {
            let expirationDateString = expirationDateStringWithTimeZone.substring(to: range.lowerBound)
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyy-MM-dd HH:mm:ss"
            dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)
            self.expirationDate = dateFormatter.date(from: expirationDateString)
        }
        self.isTrial = Bool(latestReceiptInfo["is_trial_period"] as? String ?? "false")
        self.productId = latestReceiptInfo["product_id"] as? String
    }
    
    func checkSubscriptionAvailability(_ completionHandler: @escaping (Bool) -> Void) {
        guard let receiptUrl = Bundle.main.appStoreReceiptURL,
            let receipt = try? Data(contentsOf: receiptUrl).base64EncodedString() as AnyObject else {
                completionHandler(false)
                return
        }
        
        let _ = Router.User.sendReceipt(receipt: receipt).request(baseUrl: "https:sandbox.itunes.apple.com").responseObject { (response: DataResponse<RTSubscriptionResponse>) in
            switch response.result {
            case .success(let value):
                guard let expirationDate = value.expirationDate,
                    let productId = value.productId else {completionHandler(false); return}
                self.expirationDate = expirationDate
                self.isTrialPurchased = value.isTrial
                self.purchasedProduct = ProductType(rawValue: productId)
                completionHandler(Date().timeIntervalSince1970 < expirationDate.timeIntervalSince1970)
            case .failure(let error):
                completionHandler(false)
            }
        }
    }
    
    func updateSubscriptionStatus() {
        self.checkSubscriptionAvailability({ [weak self] (isSubscribed) in
            self?.isSubscriptionAvailable = isSubscribed
        })
    }
}
*/

/*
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
*/



/*
@objc protocol InAppManagerDelegate: class {
    func inAppLoadingStarted()
    func inAppLoadingSucceded(productType: NSString)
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
*/


class KeyChain {
    class func save(key: String, data: Data) -> OSStatus {
        let query = [
            kSecClass as String       : kSecClassGenericPassword as String,
            kSecAttrAccount as String : key,
            kSecValueData as String   : data ] as [String : Any]
        
        SecItemDelete(query as CFDictionary)
        return SecItemAdd(query as CFDictionary, nil)
    }
    
    class func load(key: String) -> Data? {
        let query = [
            kSecClass as String       : kSecClassGenericPassword,
            kSecAttrAccount as String : key,
            kSecReturnData as String  : kCFBooleanTrue,
            kSecMatchLimit as String  : kSecMatchLimitOne ] as [String : Any]
        
        var dataTypeRef: AnyObject? = nil
        
        let status: OSStatus = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == noErr {
            return dataTypeRef as! Data?
        } else {
            return nil
        }
    }
    
    class func createUniqueID() -> String {
        let uuid: CFUUID = CFUUIDCreate(nil)
        let cfStr: CFString = CFUUIDCreateString(nil, uuid)
        
        let swiftString: String = cfStr as String
        return swiftString
    }
}

extension Data {
    init<T>(from value: T) {
        var value = value
        self.init(buffer: UnsafeBufferPointer(start: &value, count: 1))
    }
    
    func to<T>(type: T.Type) -> T {
        return self.withUnsafeBytes { $0.pointee }
    }
}


@objc public class AppStoreManager: NSObject, SKProductsRequestDelegate,SKPaymentTransactionObserver
{
    // MARK: - Shared Instance
    
    @objc public static let sharedInstance: AppStoreManager = {
        let instance = AppStoreManager()
        return instance
    }()
    
    override init() {
        super.init()
        self.setup()
    }
    
    @objc let IAP_ProductsRecieved = "IAP_ProductsRecieved"
    
    @objc let IAP_PurchaseBegin = "IAP_PurchaseBegin"
    @objc let IAP_PurchaseCompeted = "IAP_PurchaseCompeted"
    @objc let IAP_PurchaseFailed = "IAP_PurchaseFailed"
    
    @objc let IAP_RestoreBegin = "IAP_RestoreBegin"
    @objc let IAP_RestoreCompeted = "IAP_RestoreCompeted"
    @objc let IAP_RestoreFailed = "IAP_RestoreFailed"
    
    @objc let IAP_SubscriptionStatusUpdated = "IAP_SubscriptionStatusUpdated"
    
    let inAppProductsIds:[String] = [
        "com.speakermate.beonair.conferencesystem.permanent",
        "com.speakermate.beonair.conferencesystem.oneyear",
        "com.speakermate.beonair.conferencesystem.sixmonths",
        "com.speakermate.beonair.conferencesystem.threemonths",
        "com.speakermate.beonair.conferencesystem.twomonths",
        "com.speakermate.beonair.conferencesystem.onemonth",
        "com.speakermate.beonair.conferencesystem.oneweek"]
    
    @objc public var products: [SKProduct] = []
    
    private var request: SKProductsRequest!
    
    public var expirationDate: Date?
    @objc public var purchasedProduct:String!
    
    // MARK:- Keychain
    func saveStateToKeychain (value:Bool) {
        let data = Data(from: value)
        _ = KeyChain.save(key: "active", data: data)
    }
    
    @objc public func stateFromKeychain () -> Bool {
        if let receivedData = KeyChain.load(key: "active") {
            let result = receivedData.to(type: Bool.self)
            //print("State From Keychain: \(result)")
            return result
        }
        return false
    }
    
    func firstStartDateFromKeychain () -> Date? {
        if let receivedData = KeyChain.load(key: "firstStart") {
            let result = receivedData.to(type: Date.self)
            return result
        }
        return nil
    }
    
    func firstStartDateToKeychain (value:Date) {
        let data = Data(from: value)
        _ = KeyChain.save(key: "firstStart", data: data)
    }
    
    
    
    func isKeyPresentInUserDefaults(key: String) -> Bool {
        return UserDefaults.standard.object(forKey: key) != nil
    }
    
    // MARK:- Check allow session
    
    @objc public func status () -> Bool {
        
        let active = stateFromKeychain ()
        /*
        if active == false {
            // Первый старт записан, проверяем
            if let firstStartDate = firstStartDateFromKeychain () {
                print("firstStart From Keychain: \(firstStartDate)")
                
                let minute:TimeInterval = 60.0
                let hour:TimeInterval = 60.0 * minute
                let day:TimeInterval = 24 * hour
                
                let dayEndDate = Date(timeInterval: day, since: firstStartDate)
                print("dayEndDate: \(dayEndDate)")
                
                let now = Date()
                print("now: \(now)")
                if now < dayEndDate {
                    return true
                }
                
            }
            // Подписка не активна, записываем текущую дату, как первый старт и разрешаем запуск
            else {
                let now = Date()
                print("Set first Start: \(now)")
                self.firstStartDateToKeychain(value: now)
                return true
            }
            
        }
        */
        return active
    }
    
    /*
    public func saveTrialInterval (seconds:Int) {
        var currentInterval = 0
        if let receivedData = KeyChain.load(key: "interval") {
            let result = receivedData.to(type: Int.self)
            currentInterval = result
        }
        
        let res = currentInterval + seconds
        
        let data = Data(from: res)
        
        print("saveTrialInterval: \(data)")
        
        _ = KeyChain.save(key: "interval", data: data)
    }
    
    public func availableTrial () -> Int {
        var currentInterval = 0
        if let receivedData = KeyChain.load(key: "interval") {
            let result = receivedData.to(type: Int.self)
            if (result > 0 ) {
                currentInterval = result
            }
        }
        let diff = maxTime - currentInterval
        
        print("availableTrial: \(diff)")
        
        return diff
    }
    */
    
    let productionURL = "https://buy.itunes.apple.com/verifyReceipt"
    let sandboxURL = "https://sandbox.itunes.apple.com/verifyReceipt"
    var iTunesURL = ""
    
    // MARK: - SETUP
    func setup () {
        //print("AppStoreManager setup")
        
        // iTunes URL
        iTunesURL = productionURL
        
        // saveStateToKeychain(value: false)
        
        // Cleanup keychain
        if isKeyPresentInUserDefaults(key: "firstSetup") == false {
            saveStateToKeychain(value: false)
            UserDefaults.standard.set(true, forKey: "firstSetup")
            UserDefaults.standard.synchronize()
        }
        
        request = SKProductsRequest()
        
        // Fetch IAP Products available
        fetchAvailableProducts()

        NotificationCenter.default.addObserver(self, selector:#selector(AppStoreManager.goToForeground), name: UIApplication.willResignActiveNotification, object: nil)

    }
    
    @objc func goToForeground () {
        if self.products.count == 0 {
            fetchAvailableProducts()
        }
    }
    
    // MARK: - FETCH AVAILABLE IAP PRODUCTS
    @objc func fetchAvailableProducts()  {
        let productIdentifiers = NSSet.init(array: inAppProductsIds)
        print("fetchAvailableProducts: \(productIdentifiers)")
        
        request = SKProductsRequest(productIdentifiers: productIdentifiers as! Set<String>)
        request.delegate = self
        request.start()
    }
    
    // MARK: - RECIEVE AVAILABLE IAP PRODUCTS
    public func productsRequest (_ request:SKProductsRequest, didReceive response:SKProductsResponse) {
        print("PRODUCTS LIST RECIEVED: \(response.products)")
        //if self.products.count > 0 {
        //    return}

        if (response.products.count > 0) {
            //print("PRODUCTS LIST RECIEVED:")
            self.products = response.products
            self.products.sort {
                return Float(truncating: $0.price) > Float(truncating: $1.price)
            }
            
             for product in self.products {
                print("\(product.localizedTitle) - price: \(product.price)")
            }
        }
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: IAP_ProductsRecieved), object:nil)
        updateSubscriptionStatus()
    }
    
    public func request(_ request: SKRequest, didFailWithError error: Error) {
        print("Request failed: \(error)")
    }
    
    // MARK: - MAKE PURCHASE OF A PRODUCT
    func canMakePurchases() -> Bool {
        return SKPaymentQueue.canMakePayments()
    }
    
    @objc public func purchaseProduct(productId: String) {
        if self.canMakePurchases() {
            guard let product = self.products.filter({$0.productIdentifier == productId as String}).first else {
                //print("noProductsAvailable!")
                return
            }
            //print("Want buy product: \(product.localizedTitle)");
            
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: IAP_PurchaseBegin), object:nil)
            let payment = SKMutablePayment(product: product)
            SKPaymentQueue.default().add(self)
            SKPaymentQueue.default().add(payment)
        }
        else {
            print("Purchases are disabled in your device!")
        }
    }
    
    
    // MARK:- IAP PAYMENT QUEUE
    public func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        
        for transaction in transactions {
            //guard let productType = ProductType(rawValue: transaction.payment.productIdentifier) else {fatalError()}
            
            switch transaction.transactionState {
            case .purchasing:
                print("paymentQueue - purchasing - \(transaction.payment.productIdentifier)")
            case .purchased:
                print("paymentQueue - purchased - \(transaction.payment.productIdentifier)")
                SKPaymentQueue.default().finishTransaction(transaction)
                self.updateSubscriptionStatus()
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: IAP_PurchaseCompeted), object:nil)
            case .failed:
                if let transactionError = transaction.error as NSError?,
                    transactionError.code != SKError.paymentCancelled.rawValue {
                    print("paymentQueue - failed - \(transaction.payment.productIdentifier) - Error:\(String(describing: transaction.error?.localizedDescription))")
                } else {
                    print("paymentQueue - canceled - \(transaction.payment.productIdentifier)") 
                }
                SKPaymentQueue.default().finishTransaction(transaction)
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: IAP_PurchaseFailed), object:nil)
            case .restored:
                print("paymentQueue - restored - \(transaction.payment.productIdentifier)")
                SKPaymentQueue.default().finishTransaction(transaction)
                self.updateSubscriptionStatus()
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: IAP_RestoreCompeted), object:nil)
            case .deferred:
                print("paymentQueue - deferred - \(transaction.payment.productIdentifier)")
            @unknown default:
                return
            }
        }
        
    }
 
    func stopMonitoring() {
        SKPaymentQueue.default().remove(self)
    }
    
    @objc func restoreSubscription() {
        SKPaymentQueue.default().add(self)
        SKPaymentQueue.default().restoreCompletedTransactions()
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: IAP_RestoreBegin), object:nil)
    }
    
    public func paymentQueue(_ queue: SKPaymentQueue, restoreCompletedTransactionsFailedWithError error: Swift.Error) {
        print("paymentQueue - restoreCompletedTransactionsFailedWithError:\(String(describing: error.localizedDescription))")
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: IAP_RestoreFailed), object:nil)
    }
    
    @objc func updateSubscriptionStatus() {
        self.checkSubscriptionAvailability({ [weak self] (isSubscribed) in
            self?.saveStateToKeychain (value:isSubscribed)
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: (self?.IAP_SubscriptionStatusUpdated)!), object:nil)
        })
    }
    
    func checkSubscriptionAvailability(_ completionHandler: @escaping (Bool) -> Void) {
        if let appStoreReceiptURL = Bundle.main.appStoreReceiptURL,
            FileManager.default.fileExists(atPath: appStoreReceiptURL.path) {
            
            do {
                let receiptData = try Data(contentsOf: appStoreReceiptURL, options: .alwaysMapped)
                let receiptString = receiptData.base64EncodedString(options: [])
                
                let dict = ["receipt-data" : receiptString, "password" : "2eca9c910ecb4483a99f25457c6bcbfc"] as [String : Any]
                
                do {
                    let jsonData = try JSONSerialization.data(withJSONObject: dict, options: .prettyPrinted)
       
                    if let myURL = Foundation.URL(string:iTunesURL) {
                        var request = URLRequest(url: myURL)
                        request.httpMethod = "POST"
                        request.httpBody = jsonData
                        let session = URLSession(configuration: URLSessionConfiguration.default)
                        let task = session.dataTask(with: request) { data, response, error in
                            
                            //print("response: \(String(describing: response)), data: \(String(describing: data))")
                            if let receivedData = data,
                                let httpResponse = response as? HTTPURLResponse,
                                error == nil,
                                httpResponse.statusCode == 200 {
                                do {
                                    if let jsonResponse = try JSONSerialization.jsonObject(with: receivedData, options: JSONSerialization.ReadingOptions.mutableContainers) as? Dictionary<String, AnyObject> {
                                        
                                        var result = false
                                        
                                        //print("json Response: \(jsonResponse)")
                                        let status = jsonResponse["status"] as! NSNumber
                                        print("STATUS: \(status)")
                                        
                                        if status.intValue == 21007 {
                                            self.iTunesURL = self.sandboxURL
                                            self.updateSubscriptionStatus()
                                            return
                                        }
                                        else if status.intValue == 21009 {
                                            completionHandler(false)
                                        }
                                        
                                        
                                        
                                        let inf = jsonResponse["receipt"] as! Dictionary<String, AnyObject>
                                        
                                        let inAppsArray:[Dictionary<String, AnyObject>] = inf["in_app"] as! [Dictionary<String, AnyObject>]
                                        
                                        for inApp in inAppsArray {
                                            let productId = inApp["product_id"] as! String
                                            print("PURCHASED PRODUCT: \(productId)")
                                            
                                            if productId == self.inAppProductsIds.first {
                                                print("Permanent license purchased. Unlock subscription")
                                                result = true
                                                self.purchasedProduct = productId
                                                break
                                            }
                                            
                                            if let expiresDate = inApp["expires_date"] {
                                                let expDate = self.convertDate(expiresDate as! String)
                                                self.expirationDate = expDate
                                                print("Expires Date: \(expDate)")
                                                
                                                if Date().timeIntervalSince1970 < expDate.timeIntervalSince1970 {
                                                    print("Actual!")
                                                    self.purchasedProduct = productId
                                                    result = true
                                                    break
                                                }
                                                else {
                                                    print("Expired!")
                                                }
                                            }
                                        }
                                        
                                        
                                        completionHandler(result)
                                        
                                    } else { print("Failed to cast serialized JSON to Dictionary<String, AnyObject>")
                                        completionHandler(false)
                                    }
                                }
                                catch { print("Couldn't serialize JSON with error: " + error.localizedDescription)
                                    completionHandler(false)
                                }
                            }
                        }
                        task.resume()
                    } else { print("Couldn't convert string into URL. Check for special characters.")
                        completionHandler(false)
                    }
                }
 
                catch { print("Couldn't create JSON with error: " + error.localizedDescription)
                    completionHandler(false)
                }
                
            }
            catch { print("Couldn't read receipt data with error: " + error.localizedDescription)
                completionHandler(false)
            }
        }
        
       
    }
    
    func convertDate(_ dateString:String) -> Date {
        let receiptDateFormat = "yyyy-MM-dd HH:mm:ss VV"
        //let theDateFormat = DateFormatter.Style.medium
        //let theTimeFormat = DateFormatter.Style.medium
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = receiptDateFormat
        let firstDate = dateFormatter.date(from: dateString)
        //dateFormatter.dateStyle = theDateFormat
        //dateFormatter.timeStyle = theTimeFormat
        //let result = dateFormatter.string(from: firstDate!)
        return firstDate!
    }


}
