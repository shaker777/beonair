//
//  SettingsView_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 22.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellSettings.h"
#import "StoreView_iPad.h"
#import <AudioToolbox/AudioToolbox.h>
#import <DropboxSDK/DropboxSDK.h>
#import "MBProgressHUD.h"
#import <MessageUI/MessageUI.h>
#import <MessageUI/MFMailComposeViewController.h>
#import "Sharing.h"
#import "CustomAlertView.h"
#import "LocalizationSystem.h"
#import "LanguageView_iPad.h"
#import "SpeakermateAppDelegate_iPad.h"


@protocol SettingsDelegate;
@interface SettingsView_iPad : UIViewController <UITableViewDelegate, UITableViewDataSource, DBRestClientDelegate, UINavigationBarDelegate, UIActionSheetDelegate, MFMailComposeViewControllerDelegate>
{
    
    IBOutlet UITableView    *settingsTable;
    IBOutlet CellSettings   *cellSettings;
    
    IBOutlet UILabel        *appVersionLabel;
    IBOutlet UILabel        *copyrightLabel;
    IBOutlet UIView         *footerView;
    
    NSArray                 *settingsArray;
    NSMutableArray          *settingsAccountsArray;
    NSArray                 *settingsIconsArray;   
    DBRestClient            *restClient;
    NSString                *dropboxUserName;
    NSString                *facebookUserName;
    NSString                *userName;
    StoreView_iPad          *storeViewController;
    id <SettingsDelegate>   __unsafe_unretained delegate;
    BOOL                    dropboxConnected;
    BOOL                    facebookConnected;
    BOOL                    mailToSupport;
    Sharing                 *sharing;
    NSString                *currentLanguage;
    
    BOOL                    removeStore;
    
    //SpeakermateAppDelegate_iPad *appDelegate;
    
    
}
-(void) setupView;

@property(nonatomic, unsafe_unretained)   id <SettingsDelegate> delegate;
//@property(nonatomic, strong) SpeakermateAppDelegate_iPad *appDelegate;


- (IBAction)loginAction:(UIButton *) currentButton;

@end



@protocol SettingsDelegate <NSObject>

- (void)settingsDismissPopover;
@end