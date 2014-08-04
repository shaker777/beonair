//
//  CellSetup.h
//  Speakermate
//
//  Created by Alexander Troitsky on 24.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CellSetup : UITableViewCell
{
    IBOutlet UILabel *titleLabel;
    IBOutlet UILabel *infoLabel;
    IBOutlet UISwitch *setSwitch;
    IBOutlet UITextField *titleTextField;
    IBOutlet UIImageView *cellImage;
}

@property (nonatomic, retain) IBOutlet UITextField *titleTextField;

- (void)setIcon:(NSString *)newIcon;
- (void)hideIcon:(BOOL) show;

- (void)setTitle:(NSString *)newTitle;
- (void)setTitleColor:(BOOL) color;
- (void)hideTitle:(BOOL) show;

- (void)hideSwitch:(BOOL) show;
- (void)setSwitchTag:(int) tag;
- (void)setSwitchState:(BOOL) state;

- (void)setInfo:(NSString *)newInfo;

- (void)hideInfoLabel:(BOOL) show;
- (void)hideTitleTextField:(BOOL) show;
- (void)setStreamName:(NSString *)newName;
- (void) setTextFieldPlaceholder:(NSString *)newPlaceholder;
- (void) setupTextFieldView:(int) tag;

@end
