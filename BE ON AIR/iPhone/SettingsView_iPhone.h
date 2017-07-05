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
#import "MBProgressHUD.h"
#import <MessageUI/MessageUI.h>
#import <MessageUI/MFMailComposeViewController.h>
#import "Sharing.h"
#import "CustomAlertView.h"
#import "LocalizationSystem.h"
#import "LanguageView_iPhone.h"

@protocol SettingsDelegate;
@interface SettingsView_iPhone : UIViewController <UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource, UIActionSheetDelegate, MFMailComposeViewControllerDelegate>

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
    
    BOOL mailToSupport;
    Sharing                 *sharing;
    
    NSString *currentLanguage;
    
    BOOL removeStore;
}

@property(nonatomic, unsafe_unretained) id <SettingsDelegate> delegate;
@property (nonatomic, strong) NSString *header;


@end
@protocol SettingsDelegate <NSObject>

- (void)settingsViewController:(SettingsView_iPhone *)settingsViewController didSettings:(BOOL) settings;

@end
