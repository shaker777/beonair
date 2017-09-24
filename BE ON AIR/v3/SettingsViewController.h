//
//  SettingsViewController.h
//  BE ON AIR
//
//  Created by Alexander Troitsky on 14.08.17.
//  Copyright © 2017 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellSettings.h"
#import <AudioToolbox/AudioToolbox.h>
#import "MBProgressHUD.h"
#import <MessageUI/MessageUI.h>
#import <MessageUI/MFMailComposeViewController.h>
#import "Sharing.h"
#import "CustomAlertView.h"

@protocol SettingsDelegate;

@interface SettingsViewController : UITableViewController <UIActionSheetDelegate, MFMailComposeViewControllerDelegate>

    {
        IBOutlet CellSettings   *cellSettings;
        
        IBOutlet UILabel        *appVersionLabel;
        IBOutlet UILabel        *copyrightLabel;
        IBOutlet UIView         *footerView;
        
        
        NSArray *settingsArray;
        NSArray *settingsIconsArray;
        NSMutableArray *settingsAccountsArray;
        
        BOOL mailToSupport;
        Sharing                 *sharing;
                
    }

@property (nonatomic, unsafe_unretained) id <SettingsDelegate> delegate;

@end

@protocol SettingsDelegate <NSObject>
- (void)settingsViewController:(SettingsViewController *)settingsViewController didSettings:(BOOL) settings;
@end
