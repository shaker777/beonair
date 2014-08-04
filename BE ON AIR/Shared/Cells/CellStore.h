//
//  CellStore.h
//  Speakermate
//
//  Created by Alexander Troitsky on 23.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CellStore : UITableViewCell
{
    IBOutlet UILabel *nameLabel;
    IBOutlet UIButton *buyButton;
    IBOutlet UIImageView *checkmarkView;
    IBOutlet UIWebView *descriptionView;
    
    IBOutlet UILabel *separatorLabel;
}

- (void)setupButton:(int) tag;
- (void)setItemName:(NSString *)newItemName;
- (void)setItemDescription:(NSString *)newItemDescription;
- (void)setItemPrice:(NSString *)newItemPrice;

- (void)setStatus:(BOOL)newStatus;

- (void) setupView:(BOOL)newView;

@end
