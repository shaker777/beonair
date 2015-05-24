//
//  CellSetup.m
//  Speakermate
//
//  Created by Alexander Troitsky on 24.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "CellSetup.h"

@implementation CellSetup
@synthesize titleTextField;

- (void)setIcon:(NSString *)newIcon
{
    cellImage.image = [UIImage imageNamed:(newIcon)];
    cellImage.highlightedImage = [UIImage imageNamed:(newIcon)];
}

- (void)hideIcon:(BOOL) show
{
    cellImage.hidden = show;
    if (!show) {
        titleLabel.frame = CGRectMake(55, 0, 190, 50);
    }
}

- (void)setTitle:(NSString *)newTitle
{
    titleLabel.text = newTitle;
}

- (void)setInfo:(NSString *)newInfo
{
    infoLabel.text = newInfo;
    infoLabel.frame = CGRectMake(250, 0, 40, 50);
}



- (void)setTitleColor:(BOOL) color
{
    if (color) {
        titleLabel.textColor = [UIColor colorWithRed:0 green:.4 blue:.8 alpha:1];
        titleLabel.frame = CGRectMake(10, 0, 190, 50);
        titleLabel.textAlignment = NSTextAlignmentLeft;
    }
    else {
        titleLabel.textColor = [UIColor darkGrayColor];
        titleLabel.frame = CGRectMake(10, 0, 190, 50);
        titleLabel.textAlignment = NSTextAlignmentLeft;
    }
}

- (void)setSwitchTag:(int) tag
{
    [setSwitch setTag:tag];
}

- (void)setSwitchState:(BOOL) state
{
    [setSwitch setOn:state];
}



- (void)hideTitle:(BOOL) show
{
    titleLabel.hidden = show;
}


- (void)hideSwitch:(BOOL) show
{
    setSwitch.hidden = show;
}

- (void)hideInfoLabel:(BOOL) show;
{
    infoLabel.hidden = show;
}

- (void)hideTitleTextField:(BOOL) show
{
    titleTextField.hidden = show;
}

- (void)setStreamName:(NSString *)newName
{
    titleTextField.text = newName;
}


- (void) setTextFieldPlaceholder:(NSString *)newPlaceholder
{
    titleTextField.placeholder = newPlaceholder;
}

- (void) setupTextFieldView:(int) tag
{
    titleTextField.tag = tag;
    if (tag == 2 || tag == 3) {
        titleTextField.textColor = [UIColor colorWithRed:0 green:0.4 blue:0.6 alpha:1];
        titleTextField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    }
}

@end








