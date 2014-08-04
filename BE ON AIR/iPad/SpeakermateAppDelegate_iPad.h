//
//  SpeakermateAppDelegate_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <FacebookSDK/FacebookSDK.h>
#import "CustomAlertView.h"


@class RootView_iPad;
@class SetupView_iPad;

extern NSString *const FacebookSessionStateChangedNotification;

@interface SpeakermateAppDelegate_iPad : NSObject 
{
    UISplitViewController *splitViewController;
    
    RootView_iPad *rootViewController;
    SetupView_iPad *setupViewController;
    
    UINavigationController *rootNav;
    UINavigationController *detailNav;
    
}
@property (nonatomic, retain) IBOutlet UIWindow *window;

@property (nonatomic, retain)  UISplitViewController *splitViewController;
@property (nonatomic, retain)  RootView_iPad *rootViewController;
@property (nonatomic, retain)  SetupView_iPad *setupViewController;
@property (nonatomic, retain)  UINavigationController *detailNav;

// For Facebook
@property (strong, nonatomic) NSString *loggedInUserID;
@property (strong, nonatomic) FBSession *loggedInSession;
- (BOOL)openSessionWithAllowLoginUI:(BOOL)allowLoginUI;
- (void) closeSession;

@end