//
//  CellSettings.m
//  Speakermate
//
//  Created by Alexander Troitsky on 23.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "CellSettings.h"
#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@implementation CellSettings

- (void) hideButton: (BOOL) hide
{
    if (hide) {
        connectButton.hidden = YES;
    }
    else
    {
        connectButton.hidden = NO;
    }
}

- (void)setupButton:(int) tag
{
    [connectButton setBackgroundImage:[[UIImage imageNamed:@"small_button.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)] forState:UIControlStateNormal];
    connectButton.titleLabel.textColor = BLUE_COLOR;
    connectButton.titleLabel.shadowOffset = CGSizeMake (0,0);
    connectButton.titleLabel.shadowColor = [UIColor clearColor];
    connectButton.tag = tag;
    
    }

- (void) setButtonStatus:(BOOL) status
{
    ////NSLog (@"status from cell: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:status]]);
    if (connectButton.tag == 1) {
        if (!status) {
            [connectButton setTitle:SMLocalizedString(@"Log In", nil) forState:UIControlStateNormal];
        }
        else {
            [connectButton setTitle:SMLocalizedString(@"Log Off", nil) forState:UIControlStateNormal];
        }
    }
    
    else if (connectButton.tag == 2) {
        if (!status) {
            [connectButton setTitle:SMLocalizedString(@"Log In", nil) forState:UIControlStateNormal];
        }
        else {
            [connectButton setTitle:SMLocalizedString(@"Log Off", nil) forState:UIControlStateNormal];
        }
    }
     
}

- (void)setTitle:(NSString *)newTitle
{
    titleLabel.text = newTitle;
}

- (void)setIcon:(NSString *)newIcon
{
    cellImage.image = [UIImage imageNamed:(newIcon)];
    cellImage.highlightedImage = [UIImage imageNamed:(newIcon)];
}

- (void)setSelectedIcon:(NSString *)newIcon
{
    cellImage.highlightedImage = [UIImage imageNamed:(newIcon)];
}

- (void) positionTitleLabel: (BOOL) position
{
    if (position) {
        titleLabel.frame = CGRectMake(55, 15, 240, 20);
    }
    else
    {
        titleLabel.frame = CGRectMake(55, 6, 240, 20);
    }
}

- (void)setAccount:(NSString *)newAccount
{
    cellAccountLabel.text = newAccount;
}

- (void) hideAccountLabel: (BOOL) hide
{
    if (hide) {
        cellAccountLabel.hidden = YES;
    }
    else
    {
        cellAccountLabel.hidden = NO;
    }
}


- (void) hideInfoLabels: (BOOL) hide
{
    infoLabel.hidden = hide;
    linkLabel.hidden = hide;
    
    titleLabel.hidden = !hide;
    cellAccountLabel.hidden = !hide;
}

- (void) setInfo:(NSString *)newInfo
{
    infoLabel.text = newInfo;
}

- (void) setLink:(NSString *)newLink
{
    linkLabel.text = newLink;
}

@end
