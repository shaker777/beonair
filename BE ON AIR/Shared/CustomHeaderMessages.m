//
//  CustomHeaderMessages.m
//  Speakermate
//
//  Created by Alexander Troitsky on 01.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "CustomHeaderMessages.h"

@implementation CustomHeaderMessages
@synthesize titleLabel;

- (id)init {
    if ((self = [super init])) {
        self.backgroundColor = [UIColor clearColor];

        titleLabel = [[UILabel alloc] init];
        titleLabel.textAlignment = UITextAlignmentLeft;
        titleLabel.opaque = NO;
        titleLabel.backgroundColor = [UIColor clearColor];
        titleLabel.font = [UIFont fontWithName:@"HelveticaNeue-Medium" size:16];
        titleLabel.textColor = [UIColor colorWithRed:0 green:0.4 blue:0.6 alpha:1];
        titleLabel.shadowColor = [UIColor whiteColor];
        titleLabel.shadowOffset = CGSizeMake(0, 1);
        
        [self addSubview:titleLabel];
        CGRect labelFrame = CGRectMake(15, 0, 300, 24);
        titleLabel.frame = labelFrame;
        titleLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    }
    return self;
}

@end
