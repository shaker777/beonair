//
//  SettingsView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellSettings.h"
#import "StoreView_iPhone.h"
#import <AudioToolbox/AudioToolbox.h>
#import <DropboxSDK/DropboxSDK.h>
#import "MBProgressHUD.h"
#import <MessageUI/MessageUI.h>
#import <MessageUI/MFMailComposeViewController.h>
#import "Sharing.h"
#import "CustomAlertView.h"
#import "LocalizationSystem.h"
#import "LanguageView_iPhone.h"

@protocol SettingsDelegate;
@interface SettingsView_iPhone : UIViewController <UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource, UIActionSheetDelegate, DBRestClientDelegate, MFMailComposeViewControllerDelegate>

{
    IBOutlet UITableView    *settingsTable;
    IBOutlet CellSettings   *cellSettings;
    
    IBOutlet UILabel        *appVersionLabel;
    IBOutlet UILabel        *copyrightLabel;
    IBOutlet UIView         *footerView;
    
    id <SettingsDelegate> __unsafe_unretained delegate;
    NSArray *settingsArray;
    NSArray *settingsIconsArray;
    NSMutableArray *settingsAccountsArray;
    
    //NSString *header;
    DBRestClient *restClient;
    NSString *dropboxUserName;
    NSString *facebookUserName;
    
    BOOL dropboxConnected;
    BOOL facebookConnected;
    
    BOOL mailToSupport;
    Sharing                 *sharing;
    
    NSString *currentLanguage;
    
    BOOL removeStore;
}

@property(nonatomic, unsafe_unretained) id <SettingsDelegate> delegate;
@property (nonatomic, strong) NSString *header;

- (IBAction)loginAction:(UIButton *) currentButton;


@end
@protocol SettingsDelegate <NSObject>

- (void)settingsViewController:(SettingsView_iPhone *)settingsViewController didSettings:(BOOL) settings;

@end