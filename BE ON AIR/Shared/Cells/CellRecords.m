//
//  CellRecords.m
//  Speakermate
//
//  Created by Alexander Troitsky on 30.01.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "CellRecords.h"

@interface CellRecords ()

@end

@implementation CellRecords

- (void)setTitle:(NSString *)newTitle
{
    titleTextField.text = newTitle;
}

- (void)setSavedDate:(NSString *)newDate
{
    savedDateLabel.text = newDate;
}

- (void)setSavedDuration:(NSString *)newDuration
{
    /*
    int dur = [newDuration intValue];
    if (dur >= 3600) {
        savedDurationLabel.text = [NSString stringWithFormat:@"%02d:%02d:%02d", dur / 3600,dur / 60, dur % 60, nil];
    }
    if (dur < 3600) {
        savedDurationLabel.text = [NSString stringWithFormat:@"%02d:%02d",dur / 60, dur % 60, nil];
    }
     */
    savedDurationLabel.text = newDuration;
}

- (void)hideDurationLabel:(BOOL) show
{
    savedDurationLabel.hidden =  show;
}

- (void)hideEditImage:(BOOL) show
{
    editImage.hidden = show;
}

-(void) setTextFieldState:(BOOL) state;
{
    titleTextField.userInteractionEnabled = state;
    if (state) {
        titleTextField.textColor = [UIColor colorWithRed:0 green:.3 blue:.9 alpha:1];
    }
    else
    {
        titleTextField.textColor = [UIColor darkGrayColor];
    }
}

-(void) setTextFieldTag:(int) tag
{
    [titleTextField setTag:tag];
}

-(void) hideLabels {
    savedDurationLabel.hidden = YES;
    savedDateLabel.hidden = YES;
    editImage.hidden = YES;
}

@end
