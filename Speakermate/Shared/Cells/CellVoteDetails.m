//
//  CellVoteDetails.m
//  Speakermate
//
//  Created by Alexander Troitsky on 09.06.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "CellVoteDetails.h"

@implementation CellVoteDetails

- (void) hideName:(BOOL) hide
{
    nameLabel.hidden = hide;
}

- (void)setName:(NSString *)newName
{
    nameLabel.text = newName;
}

- (void) hideHeader:(BOOL) hide
{
    headerLabel.hidden = hide;
}

- (void)setHeader:(NSString *)newHeader
{
    headerLabel.text = newHeader;
}

@end
