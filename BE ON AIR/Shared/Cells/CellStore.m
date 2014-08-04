//
//  CellStore.m
//  Speakermate
//
//  Created by Alexander Troitsky on 23.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "CellStore.h"
#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@implementation CellStore

- (void)setupButton:(int) tag
{
    [buyButton setBackgroundImage:[[UIImage imageNamed:@"small_button.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)] forState:UIControlStateNormal];
    buyButton.titleLabel.textColor = BLUE_COLOR;
    buyButton.titleLabel.shadowOffset = CGSizeMake (0,0);
    buyButton.titleLabel.shadowColor = [UIColor blackColor];
    [buyButton setTag:tag];
}

- (void)setItemName:(NSString *)newItemName
{
    nameLabel.text = newItemName;
}

- (void)setItemDescription:(NSString *)newItemDescription
{
    NSMutableString *descriptionBody = [[NSMutableString alloc] initWithString:@"<html><body>"];
    [descriptionBody appendString:[NSString stringWithFormat:@"%@", newItemDescription]];
    
    [descriptionBody appendString:@"</body></html>"];

    [descriptionView loadHTMLString:descriptionBody baseURL:nil];
    /*
    NSData* descriptionData = [descriptionBody dataUsingEncoding:NSUTF8StringEncoding];
    [descriptionView loadData:descriptionData MIMEType:@"text/html" textEncodingName:@"UTF-8" baseURL:[NSURL URLWithString:nil]];
     */
}

- (void)setItemPrice:(NSString *)newItemPrice
{
    [buyButton setTitle:newItemPrice forState:UIControlStateNormal];
}

- (void)setStatus:(BOOL)newStatus
{
    if (newStatus) {
        buyButton.hidden = YES;
        checkmarkView.hidden = NO;
    }
    else {
        buyButton.hidden = NO;
        checkmarkView.hidden = YES;
    }
}

- (void) setupView:(BOOL)newView
{
    
    if (newView == YES) {
        separatorLabel.frame = CGRectMake(0, 60, 300, 1);
        nameLabel.frame = CGRectMake(10, 0, 220, 60);
        descriptionView.frame = CGRectMake(5, 60, 290, 105);
        buyButton.frame = CGRectMake(220, 15, 70, 30);
        checkmarkView.frame = CGRectMake(250, 15, 30, 30);
    }
    else {
        separatorLabel.frame = CGRectMake(0, 40, 300, 1);
        nameLabel.frame = CGRectMake(10, 5, 220, 30);
        descriptionView.frame = CGRectMake(5, 40, 290, 105);
        buyButton.frame = CGRectMake(220, 5, 70, 30);
        checkmarkView.frame = CGRectMake(250, 5, 30, 30);
    }
}

@end







