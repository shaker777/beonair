//
//  CellVote.m
//  Speakermate
//
//  Created by Alexander Troitsky on 14.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "CellVote.h"

@implementation CellVote

- (void)setQuestion:(NSString *)newQuestion
{
    questionText.text = newQuestion;
}

- (void)hideTextView:(BOOL) show
{
    questionText.hidden = show;
}

- (void)setTitle:(NSString *)newTitle
{
    titleLabel.text = newTitle;
}
- (void)hideTitle:(BOOL) show
{
    titleLabel.hidden = show;
}

- (void)hideSwitch:(BOOL) show
{
    setSwitch.hidden = show;
}
- (void)setSwitchState:(BOOL) state
{
    [setSwitch setOn:state];
}
/*
- (void)setCounter:(NSString *)newCounter
{
    counterLabel.text = newCounter;
}

- (void)hideCounter:(BOOL) show
{
    counterLabel.hidden = show;
}
*/
@end
