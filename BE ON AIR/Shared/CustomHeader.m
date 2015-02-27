//
//  CustomHeader.m
//  Speakermate
//
//  Created by Alexander Troitsky on 12.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "CustomHeader.h"

@implementation CustomHeader

@synthesize titleLabel;

- (id)init {
    if ((self = [super init])) {
        self.backgroundColor = [UIColor clearColor];
        //self.opaque = NO;
        //self.clipsToBounds = YES;
        
        titleLabel = [[UILabel alloc] init];
        titleLabel.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        titleLabel.textAlignment = NSTextAlignmentCenter;
        titleLabel.opaque = NO;
        titleLabel.backgroundColor = [UIColor clearColor];
        titleLabel.font = [UIFont fontWithName:@"HelveticaNeue-Medium" size:16];
        titleLabel.textColor = [UIColor colorWithWhite:0.4 alpha:1.0];
        titleLabel.shadowColor = [UIColor whiteColor];
        titleLabel.shadowOffset = CGSizeMake(0, 1);
        
        [self addSubview:titleLabel];
        CGRect dateFrame = CGRectMake(-160, 0, 320, 30);
        titleLabel.frame = dateFrame;
    }
    return self;
}


@end
