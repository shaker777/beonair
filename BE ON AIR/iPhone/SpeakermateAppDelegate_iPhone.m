//
//  SpeakermateAppDelegate_iPhone.m
//  Speakermate
//
//  Created by Alexander Troitsky on 07.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "SpeakermateAppDelegate_iPhone.h"
#import <DropboxSDK/DropboxSDK.h>
#import "BeonairIAPHelper.h"
#import "LocalizationSystem.h"
#import "RootView_iPhone.h"

#define IS_IPHONE5 (([[UIScreen mainScreen] bounds].size.height-568)?NO:YES)
#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)
#define IS_IOS8_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 8.0)


#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]

NSString *const FBSessionStateChangedNotification =
@"com.shakerapps.speakermate:FBSessionStateChangedNotification";


//NSString * const NotificationCategoryIdent  = @"ACTIONABLE";
//NSString * const NotificationActionOneIdent = @"ACTION_ONE";
//NSString * const NotificationActionTwoIdent = @"ACTION_TWO";
//NSString * const NotificationActionThreeIdent = @"ACTION_THREE";

@implementation SpeakermateAppDelegate_iPhone

@synthesize window;
@synthesize navigationController;
@synthesize loggedInUserID = _loggedInUserID;
@synthesize loggedInSession = _loggedInSession;

#pragma mark -
#pragma mark Application lifecycle

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    
    #ifdef BeONAIR
    NSLog(@"BeONAIR CONFRENCE SYSTEM APP");
    #endif
    
    [window addSubview:navigationController.view];
    window.rootViewController = navigationController;
    [window makeKeyAndVisible];
    
    float duration = 1.5;
    
    NSString *startupImageFile = @"Default.png";
    
    if (IS_IPHONE5){
        startupImageFile = @"Default-568h.png";
    }
    
    //if (!IS_IOS8_AND_UP) {
    UIImageView* splashView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:startupImageFile]];
    splashView.frame = [self.window bounds];
    [self.window addSubview:splashView];
    
    
    [UIView animateWithDuration:duration animations:^{
        [splashView setAlpha:0.0];
    } completion:^(BOOL finished) {
        [splashView removeFromSuperview];
    }];
    //}
    
    
    // Custom navbar
    if (IS_NOT_IOS7)
    {
        [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleDefault
                                                    animated:NO];
        navigationController.navigationBar.barStyle = UIBarStyleDefault;
        navigationController.navigationBar.translucent = NO;
        navigationController.navigationBar.tintColor = BLUE_COLOR;
        
        UIImage *navBarImage = [UIImage imageNamed:@"navbar.png"];
        [[UINavigationBar appearance] setBackgroundImage:navBarImage
                                    forBarMetrics:UIBarMetricsDefault];
    }
    if (IS_IOS7_AND_UP) {
        [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleDefault
                                                animated:NO];
        
        UIImage *navBarImage = [UIImage imageNamed:@"navbar_7.png"];
        [[UINavigationBar appearance] setBackgroundImage:navBarImage
                                           forBarMetrics:UIBarMetricsDefault];
        
        navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        navigationController.navigationBar.tintColor = BLUE_COLOR;
    }
    
    if (IS_NOT_IOS7){
    UIImage *barButton = [[UIImage imageNamed:@"bar-button-bg-right.png"]
                          resizableImageWithCapInsets:UIEdgeInsetsMake(0, 0, 0, 0)];
    
    [[UIBarButtonItem appearance] setBackgroundImage:barButton forState:UIControlStateNormal
                                          barMetrics:UIBarMetricsDefault];
    [[UIBarButtonItem appearance] setBackgroundImage:barButton forState:UIControlStateSelected
                                          barMetrics:UIBarMetricsDefault];
    
    UIImage *backButton = [[UIImage imageNamed:@"bar-button-bg-left.png"]
                           resizableImageWithCapInsets:UIEdgeInsetsMake(0,0,0,0)];
    
    [[UIBarButtonItem appearance] setBackButtonBackgroundImage:backButton forState:UIControlStateNormal
                                                    barMetrics:UIBarMetricsDefault];
    [[UIBarButtonItem appearance] setBackButtonBackgroundImage:backButton forState:UIControlStateSelected
                                                    barMetrics:UIBarMetricsDefault];
    [[UIBarButtonItem appearance] setBackButtonBackgroundImage:backButton forState:UIControlStateHighlighted
                                                    barMetrics:UIBarMetricsDefault];
     
        
    [[UISlider appearance] setMaximumTrackImage:[[UIImage imageNamed:@"slider_maximum.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)] forState:UIControlStateNormal];
    [[UISlider appearance] setMinimumTrackImage:[[UIImage imageNamed:@"slider_minimum.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)] forState:UIControlStateNormal];
    
    
    
    //if (IS_NOT_IOS7){
        UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStylePlain target:self action:nil];
        navigationController.navigationItem.backBarButtonItem = backButtonItem;
        
        navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
    }
    
    
    NSDictionary *titleAttributes = @{NSFontAttributeName :
                                          [UIFont fontWithName:@"HelveticaNeue-Medium" size:18],
                                      NSForegroundColorAttributeName : [UIColor darkTextColor]};
    
    
    [[UINavigationBar appearance] setTintColor:BLUE_COLOR];
    [[UINavigationBar appearance] setTitleTextAttributes:titleAttributes];
    
    UIImage *thumbImage = [UIImage imageNamed:@"thumb.png"];
    [[UISlider appearance] setThumbImage:thumbImage forState:UIControlStateNormal];
    [[UISlider appearance] setThumbImage:thumbImage forState:UIControlStateHighlighted];
    [[UISlider appearance] setThumbImage:thumbImage forState:UIControlStateSelected];
    
    // Dropbox
    
    DBSession* dbSession =
    [[DBSession alloc]
      initWithAppKey:@"njew2k2cavqerh2"
      appSecret:@"j5g8x2lnzk2ksjo"
      root:kDBRootAppFolder] 
     ;
    [DBSession setSharedSession:dbSession];
    
    
    // Store
    [BeonairIAPHelper sharedInstance];
    
    
    
    if (![[NSUserDefaults standardUserDefaults] objectForKey:@"broadcastHost"]) {
        [[NSUserDefaults standardUserDefaults] setObject:@"228.227.226.225" forKey:@"broadcastHost"];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    
    
#ifdef TESTER
   // NSLog(@"It's Chinese version");
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"com.speakermate.beonair.fullversion"];
    [[NSUserDefaults standardUserDefaults] synchronize];
#else
   // NSLog(@"It's Worldwide version");
#endif
    
#ifdef PRO
   // NSLog(@"It's PRO version");
    
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"com.speakermate.beonair.fullversion"];
    [[NSUserDefaults standardUserDefaults] synchronize];
#endif
    
#ifdef CORPORATE
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"com.speakermate.beonair.fullversion"];
    [[NSUserDefaults standardUserDefaults] synchronize];
#endif
    
#ifdef LISTENER
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"com.speakermate.beonair.fullversion"];
    [[NSUserDefaults standardUserDefaults] synchronize];
#endif
    
    
    if ([[[UIDevice currentDevice] systemVersion] floatValue] >= 8.0) {
        [self registerForNotification];
    }
    
    // see if we've been woken by a notification
    //NSDictionary *notificationOptions = [launchOptions objectForKey:UIApplicationLaunchOptionsLocalNotificationKey];
    //NSLog(@"notificationOptions: %@", notificationOptions);
    /*
    if ([notificationOptions objectForKey:@"message"]) {
        NSLog(@"%@", [notificationOptions objectForKey:@"message"]);
    } else {
        NSLog(@"Haven't been launched as a result of my notification");
    }
     */
    return YES;
}

#pragma mark - Local Notifications

- (void)registerForNotification {
    
    UIMutableUserNotificationAction *action1;
    action1 = [[UIMutableUserNotificationAction alloc] init];
    [action1 setActivationMode:UIUserNotificationActivationModeBackground];
    [action1 setTitle:SMLocalizedString(@"yea",nil)];
    [action1 setIdentifier:@"ACTION_ONE"];
    [action1 setDestructive:NO];
    [action1 setAuthenticationRequired:NO];
    
    UIMutableUserNotificationAction *action2;
    action2 = [[UIMutableUserNotificationAction alloc] init];
    [action2 setActivationMode:UIUserNotificationActivationModeBackground];
    [action2 setTitle:SMLocalizedString(@"nay",nil)];
    [action2 setIdentifier:@"ACTION_TWO"];
    [action2 setDestructive:NO];
    [action2 setAuthenticationRequired:NO];
    
    UIMutableUserNotificationAction *action3;
    action3 = [[UIMutableUserNotificationAction alloc] init];
    [action3 setActivationMode:UIUserNotificationActivationModeBackground];
    [action3 setTitle:SMLocalizedString(@"abstain", nil)];
    [action3 setIdentifier:@"ACTION_THREE"];
    [action3 setDestructive:NO];
    [action3 setAuthenticationRequired:NO];
    
    UIMutableUserNotificationCategory *actionCategory1;
    actionCategory1 = [[UIMutableUserNotificationCategory alloc] init];
    [actionCategory1 setIdentifier:@"ACTIONABLE1"];
    [actionCategory1 setActions:@[action1, action2]
                    forContext:UIUserNotificationActionContextDefault];
    
    UIMutableUserNotificationCategory *actionCategory2;
    actionCategory2 = [[UIMutableUserNotificationCategory alloc] init];
    [actionCategory2 setIdentifier:@"ACTIONABLE2"];
    [actionCategory2 setActions:@[action1, action2,action3]
                     forContext:UIUserNotificationActionContextDefault];
    
    NSSet *categories = [NSSet setWithObjects:actionCategory1,actionCategory2,nil];
    UIUserNotificationType types = (UIUserNotificationTypeAlert|
                                    UIUserNotificationTypeSound|
                                    UIUserNotificationTypeBadge);
    
    UIUserNotificationSettings *settings;
    settings = [UIUserNotificationSettings settingsForTypes:types
                                                 categories:categories];
    
    [[UIApplication sharedApplication] registerUserNotificationSettings:settings];
}



- (void)application:(UIApplication *)application didReceiveLocalNotification:(UILocalNotification *)notification
{
    if ([[[UIDevice currentDevice] systemVersion] floatValue] < 8.0) {
        return;
    }
    
    //[[UIApplication sharedApplication]cancelAllLocalNotifications];
    [UIApplication sharedApplication].applicationIconBadgeNumber = 0;
    UIApplicationState state = [application applicationState];
    if (state == UIApplicationStateActive) {
        NSLog(@"didReceiveLocalNotification in FG");}
    else {
        NSLog(@"didReceiveLocalNotification from BG: %@", notification);
    
        NSDictionary *info = notification.userInfo;
        NSString *messageType = info[@"id"];
        if ([messageType isEqualToString:@"votingData"]) {
            FirstView_iPhone *vc = self.navigationController.childViewControllers.lastObject;
            [vc recieveVotingData];
        }
    }
}


- (void)application:(UIApplication *)application handleActionWithIdentifier:(NSString *)identifier forLocalNotification:(UILocalNotification *)notification completionHandler:(void (^)())completionHandler {
    
    NSNumber *answerInd = nil;
    if ([identifier isEqualToString:@"ACTION_ONE"]) {
        answerInd = @0;}
    else if ([identifier isEqualToString:@"ACTION_TWO"]) {
        answerInd = @1;}
    
    else if ([identifier isEqualToString:@"ACTION_THREE"]) {
        answerInd = @2;}
    
    NSNumber *votingID = notification.userInfo[@"votingID"];
    NSMutableDictionary *newAnswerObject = [[NSMutableDictionary alloc] init];
    [newAnswerObject setObject:@"votingAnswer" forKey:@"id"];
    [newAnswerObject setObject:votingID forKey:@"votingID"];
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"facebookUser"] !=nil) {
        [newAnswerObject setObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"facebookUser"] forKey:@"name"];
    }
    else {
        if ([[NSUserDefaults standardUserDefaults] objectForKey:@"userName"] != nil) {
            [newAnswerObject setObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"userName"] forKey:@"name"];
        }
        else {
            [newAnswerObject setObject:[UIDevice currentDevice].name forKey:@"name"];
        }
    }
    
    [newAnswerObject setObject:answerInd forKey:@"answer"];    
    
    FirstView_iPhone *vc = self.navigationController.childViewControllers.lastObject;
    [vc.connection sendVotingAnswer:newAnswerObject];
    
    if (completionHandler) {
        completionHandler();
    }
}

#pragma mark - Dropbox


- (BOOL)application:(UIApplication *)application handleOpenURL:(NSURL *)url {
    if ([[DBSession sharedSession] handleOpenURL:url]) {
        if ([[DBSession sharedSession] isLinked]) {
            ////NSLog(@"App linked successfully!");
            // At this point you can start making API calls

            [[NSNotificationCenter defaultCenter] postNotificationName: @"dropboxConnectedNotification" object: self];
        }
        return YES;
    }
    // Add whatever other url handling code your app requires here
    return NO;
}

- (BOOL)application:(UIApplication *)application
            openURL:(NSURL *)url
  sourceApplication:(NSString *)sourceApplication
         annotation:(id)annotation {
    
    if ([[DBSession sharedSession] handleOpenURL:url]) {
        if ([[DBSession sharedSession] isLinked]) {
            ////NSLog(@"App linked successfully!");
            // At this point you can start making API calls
            
            [[NSNotificationCenter defaultCenter] postNotificationName: @"dropboxConnectedNotification" object: self];
        }
        return YES;
    }
    // Add whatever other url handling code your app requires here
    
    
    // attempt to extract a token from the url
    return [FBAppCall handleOpenURL:url sourceApplication:sourceApplication];
    
    //return NO;
}


// For Facebook

// Callback for session changes.
- (void)sessionStateChanged:(FBSession *)session
                      state:(FBSessionState) state
                      error:(NSError *)error
{
    switch (state) {
        case FBSessionStateOpen:
            if (!error) {
                // We have a valid session
                ////NSLog(@"User session found");
                [FBRequestConnection
                 startForMeWithCompletionHandler:^(FBRequestConnection *connection,
                                                   NSDictionary<FBGraphUser> *user,
                                                   NSError *error) {
                     if (!error) {
                         self.loggedInUserID = [user objectForKey:@"id"];
                         self.loggedInSession = FBSession.activeSession;
                     }
                 }];
            }
            break;
        case FBSessionStateClosed:
        case FBSessionStateClosedLoginFailed:
            [FBSession.activeSession closeAndClearTokenInformation];
            break;
        default:
            break;
    }
    
    [[NSNotificationCenter defaultCenter]
     postNotificationName:FBSessionStateChangedNotification
     object:session];
    
    if (error) {
        CustomAlertView *alertView = [[CustomAlertView alloc]
                                  initWithTitle:@"Error"
                                  message:error.localizedDescription
                                  delegate:nil
                                  cancelButtonTitle:@"OK"
                                  otherButtonTitles:nil];
        [alertView show];
    }
}


// Opens a Facebook session and optionally shows the login UX.
 
- (BOOL)openSessionWithAllowLoginUI:(BOOL)allowLoginUI {
    return [FBSession openActiveSessionWithReadPermissions:nil
                                              allowLoginUI:allowLoginUI
                                         completionHandler:^(FBSession *session,
                                                             FBSessionState state,
                                                             NSError *error) {
                                             [self sessionStateChanged:session
                                                                 state:state
                                                                 error:error];
                                         }];
}

- (void) closeSession {
    [FBSession.activeSession closeAndClearTokenInformation];
    [[NSUserDefaults standardUserDefaults] setBool:NO forKey:@"facebookConnected"];
    [[NSUserDefaults standardUserDefaults] setObject:nil forKey:@"facebookUser"];
}



- (void)applicationWillResignActive:(UIApplication *)application
{
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
}

- (void)applicationDidEnterBackground:(UIApplication *)application
{
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later. 
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
}

- (void)applicationWillEnterForeground:(UIApplication *)application
{
    // Called as part of the transition from the background to the inactive state; here you can undo many of the changes made on entering the background.
}

- (void)applicationDidBecomeActive:(UIApplication *)application
{
    
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    [FBAppCall handleDidBecomeActive];
}

- (void)applicationWillTerminate:(UIApplication *)application
{
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    [FBSession.activeSession close];
}

@end
