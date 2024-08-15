//
//  AppDelegate.swift
//  Beonair4
//
//  Created by Alexander Troitsky on 25.12.2023.
//  Copyright © 2023 shaker@me.com. All rights reserved.
//

import UIKit
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate {



    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        UIBarButtonItem.appearance().tintColor = UIColor.label
        
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                if granted {
                    print("Notification authorization granted")
                    UNUserNotificationCenter.current().delegate = self
                } else {
                    print("Notification authorization denied")
                }
            }
        
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    // MARK: Notifications
    
    func scheduleMessageNotification(message:MessageModel) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                let content = UNMutableNotificationContent()
                guard let name = message.name, let msg = message.message else {return}
                content.title = name
                content.body = msg
                content.sound = UNNotificationSound.default

                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
                let request = UNNotificationRequest(identifier: "messageNotification", content: content, trigger: trigger)

                UNUserNotificationCenter.current().add(request) { error in
                    if let error = error {
                        print("Error scheduling notification: \(error.localizedDescription)")
                    }
                }
            }
        }
    }
    
    func scheduleVotingNotification(voting:VotingModel) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                guard let question = voting.questionText else {return}
                let content = UNMutableNotificationContent()
                content.title = String(localized: "Voting")
                content.body = question
                content.sound = UNNotificationSound.default
                content.userInfo = voting.toDictionary()
                
                let action1 = UNNotificationAction(identifier: "ACTION_ONE", title: String(localized: "yea"), options: [])
                let action2 = UNNotificationAction(identifier: "ACTION_TWO", title: String(localized: "nay"), options: [])
                let action3 = UNNotificationAction(identifier: "ACTION_THREE", title: String(localized: "abstain"), options: [])
                
                var actions = [action1, action2]
                if voting.answerType == true {
                    actions.append(action3)
                }
                
                let category = UNNotificationCategory(identifier: "votingCategory", actions: actions, intentIdentifiers: [], options: [])
                UNUserNotificationCenter.current().setNotificationCategories([category])
                content.categoryIdentifier = "votingCategory"
                
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
                
                let request = UNNotificationRequest(identifier: "votingNotification", content: content, trigger: trigger)
                
                UNUserNotificationCenter.current().add(request) { error in
                    if let error = error {
                        print("Error scheduling notification: \(error.localizedDescription)")
                    }
                }
            }
        }
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        
        var answerNumber:Int = -1
        switch response.actionIdentifier {
        case "ACTION_ONE":
            answerNumber = 0
            break
        case "ACTION_TWO":
            answerNumber = 1
            break
        case "ACTION_THREE":
            answerNumber = 2
            break
        default:
            break
        }
        
        var userName = UIDevice().name
        let settings = UserDefaults.standard
        if let savedUserName = settings.string(forKey: "userName") {
            userName = savedUserName
        }
        
        let userInfo = response.notification.request.content.userInfo
        
        if answerNumber == -1 {
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "votingDataNotification"), object: nil, userInfo: userInfo)
        } else {
            guard let votingId = userInfo["votingID"] as? Int else {return}
            let answer = VotingAnswerModel(votingID: votingId, answer: answerNumber, name: userName)
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "votingAnswerNotification"), object: nil, userInfo: answer.toDictionary())
        }

        completionHandler()
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.list, .sound, .badge, .banner])
    }
}

