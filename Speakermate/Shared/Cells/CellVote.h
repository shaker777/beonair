//
//  CellVote.h
//  Speakermate
//
//  Created by Alexander Troitsky on 14.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CellVote : UITableViewCell
{
    IBOutlet UITextView *questionText;
    IBOutlet UILabel *titleLabel;
    IBOutlet UISwitch *setSwitch;
    //IBOutlet UILabel *counterLabel;
}

- (void)setQuestion:(NSString *)newQuestion;
- (void)hideTextView:(BOOL) show;

- (void)setTitle:(NSString *)newTitle;
- (void)hideTitle:(BOOL) show;

- (void)hideSwitch:(BOOL) show;
- (void)setSwitchState:(BOOL) state;

//- (void)setCounter:(NSString *)newCounter;
//- (void)hideCounter:(BOOL) show;

@end
