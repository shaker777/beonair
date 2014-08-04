//
//  CellSettingsGettingStarted.h
//  Speakermate
//
//  Created by Alexander Troitsky on 23.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "LocalizationSystem.h"


@interface CellSettings : UITableViewCell
{
    IBOutlet UILabel *titleLabel;
    IBOutlet UILabel *cellAccountLabel;
    IBOutlet UIImageView *cellImage;
    IBOutlet UIButton *connectButton;
    
    IBOutlet UILabel *infoLabel;
    IBOutlet UILabel *linkLabel;
}

- (void) hideButton: (BOOL) hide;
- (void) setupButton:(int) tag;
- (void) setButtonStatus:(BOOL) status;
- (void) setTitle:(NSString *)newTitle;
- (void) setIcon:(NSString *)newIcon;
- (void) setSelectedIcon:(NSString *)newIcon;
- (void) positionTitleLabel: (BOOL) position;
- (void) setAccount:(NSString *)newAccount;
- (void) hideAccountLabel: (BOOL) hide;

- (void) hideInfoLabels: (BOOL) hide;
- (void) setInfo:(NSString *)newInfo;
- (void) setLink:(NSString *)newLink;



@end
