//
//  CellMessage.m
//  Speakermate
//
//  Created by Alexander Troitsky on 25.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "CellMessage.h"

@implementation CellMessage

- (void)setMessage:(NSString *)newMessage
{
    messageText.text = newMessage;
}

- (void) setTag:(NSInteger)tag
{
    starButton.tag = tag;
}

- (void) setStarButtonImage:(BOOL) status
{
    if (status == YES) {
        [starButton setImage:[UIImage imageNamed:@"star_yellow.png"] forState:UIControlStateNormal];
        [starButton setImage:[UIImage imageNamed:@"star_yellow.png"] forState:UIControlStateHighlighted];

    }
    if (status == NO) {
        [starButton setImage:[UIImage imageNamed:@"star_gray.png"] forState:UIControlStateNormal];
        [starButton setImage:[UIImage imageNamed:@"star_gray.png"] forState:UIControlStateHighlighted];

    }

}

@end
