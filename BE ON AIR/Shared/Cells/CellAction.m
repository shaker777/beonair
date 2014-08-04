//
//  CellAction.m
//  Speakermate
//
//  Created by Alexander Troitsky on 25.07.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "CellAction.h"

@interface CellAction ()

@end

@implementation CellAction

- (void)setTitle:(NSString *)newTitle
{
    titleLabel.text = newTitle;
}

- (void)setCounter:(NSString *)newCounter
{
    counterLabel.text = newCounter;
}
- (void)hideCounter:(BOOL) show
{
    counterLabel.hidden = show;
   // counterBg.hidden = show;
}

@end
